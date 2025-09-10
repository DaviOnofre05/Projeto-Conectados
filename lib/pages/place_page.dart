import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/pages/new_place_page.dart';
import 'package:app_conectados/supabaseCall.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';

class PlacePage extends StatefulWidget {
  const PlacePage({super.key});

  @override
  State<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends State<PlacePage> {
  List<Map<String, dynamic>> places = [];
  bool _isLoading = true;

  Future<void> _selectPlaces() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final response = await SupabaseCall.select(
        table: "lugares",
        columns: ["id", "nome", "status"],
      );
      if (mounted) {
        setState(() {
          places = response.where((e) => e["status"] == true).toList();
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

  void _goTo(Widget widget) => Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (context) => widget));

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
                    onTap: () =>
                        _goTo(NewPlacePage(isEdit: true, idPlace: item["id"])),
                    child: ChamadoModel(
                      hasBorder: false,
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      backgroudColor: Color(0x27002AFF),
                      child: SizedBox(
                        height: 120,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      getValueOrDefault(
                                        item["nome"].toString(),
                                      ),
                                      style: TextStyle(
                                        fontSize: 20,
                                        color: Color(0xAE002AFF),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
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
