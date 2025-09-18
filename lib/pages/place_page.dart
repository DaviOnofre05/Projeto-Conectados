import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/pages/new_place_page.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlacePage extends StatefulWidget {
  const PlacePage({super.key});

  @override
  State<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends State<PlacePage> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> places = [];
  bool _isLoading = true;

  Future<void> _selectPlaces() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final response = await supabase
          .from("lugares")
          .select("id, nome, status")
          .isFilter("status", true);
      if (mounted) {
        setState(() {
          places = response;
        });
      }
    } catch (e) {
      print("Erro ao buscar lugares: $e");
      if (mounted) {
        CustomPopupAlert.snackBar(
          "Erro ao carregar os locais",
          backgroundColor: Colors.red,
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _addPlace() async {
    final response = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => NewPlacePage(isEdit: false)),
    );
    if (response == null || !mounted) return;

    if (response == true) {
      CustomPopupAlert.snackBar(
        "Local adicionado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
      _selectPlaces(); // Recarrega a lista
    } else {
      CustomPopupAlert.snackBar(
        "Erro ao gravar local",
        backgroundColor: Colors.red,
        context: context,
      );
    }
  }

  void _onEditPlace(String idPlace) async {
    final response = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NewPlacePage(isEdit: true, idPlace: idPlace),
      ),
    );
    if (response == null || !mounted) return;

    if (response == true) {
      CustomPopupAlert.snackBar(
        "Local alterado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
      _selectPlaces(); // Recarrega a lista
    } else {
      CustomPopupAlert.snackBar(
        "Erro ao atualizar local",
        backgroundColor: Colors.red,
        context: context,
      );
    }
  }

  void _onDeletePlace(String idPlace) async {
    final bool confirmed = await CustomPopupAlert.yesOrNo(
      context: context,
      title: "Confirmar exclusão",
      content: "Tem certeza que deseja deletar este local?",
      isDestructive: true,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await supabase.from("lugares").delete().eq("id", idPlace);
      if (!mounted) return;

      CustomPopupAlert.snackBar(
        "Local deletado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
      _selectPlaces(); // Recarrega a lista
    } on PostgrestException catch (e) {
      if (!mounted) return;

      if (e.code == '23503') {
        CustomPopupAlert.snackBar(
          "Não é possível deletar este local, pois ele está associado a um chamado.",
          backgroundColor: Colors.red,
          context: context,
        );
      } else {
        CustomPopupAlert.snackBar(
          "Erro ao deletar o local",
          backgroundColor: Colors.red,
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _selectPlaces();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Lugares"),
        backgroundColor: Color(0x27002AFF),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : places.isEmpty
          ? const Center(child: Text("Nenhum local ativo encontrado."))
          : ListView.builder(
              itemCount: places.length,
              itemBuilder: (context, index) {
                Map<String, dynamic> item = places[index];

                return Padding(
                  padding: const EdgeInsets.all(8).copyWith(top: 16),
                  child: InkWell(
                    onTap: () => _onEditPlace(item["id"]),
                    child: ChamadoModel(
                      hasBorder: false,
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      backgroudColor: Color(0x27002AFF),
                      child: SizedBox(
                        height: 50,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: ListTile(
                                  title: Text(
                                    getValueOrDefault(item["nome"].toString()),
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: Color(0xAE002AFF),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  trailing: PopupMenuButton(
                                    itemBuilder: (context) => [
                                      PopupMenuItem(
                                        value: "edit",
                                        onTap: () {
                                          Future.microtask(
                                            () => _onEditPlace(item["id"]),
                                          );
                                        },
                                        child: Text("Editar"),
                                      ),
                                      PopupMenuItem(
                                        value: "delete",
                                        onTap: () {
                                          Future.microtask(
                                            () => _onDeletePlace(item["id"]),
                                          );
                                        },
                                        child: Text("Deletar"),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: "btnAddLugar",
        backgroundColor: Color(0xFF002AFF),
        onPressed: _addPlace,
        child: Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}
