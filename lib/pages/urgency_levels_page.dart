import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/pages/new_urgency_levels_page.dart';
import 'package:app_conectados/repository/urgency_levels_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UrgencyLevelsPage extends StatefulWidget {
  const UrgencyLevelsPage({super.key});

  @override
  State<UrgencyLevelsPage> createState() => _UrgencyLevelsPageState();
}

class _UrgencyLevelsPageState extends State<UrgencyLevelsPage> {
  List<Map<String, dynamic>>? filteredUrgencyLevels;
  bool _isLoading = true;

  final UrgencyLevelsRepository repository = getIt.get();

  Future<void> _selectUrgencyLevels() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      await repository.select();
    } catch (e) {
      if (mounted) {
        CustomPopupAlert.snackBar(
          "Erro ao carregar os níveis",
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

  void _onEditPlace(String idPlace) async {
    final response = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NewUrgencyLevels(idUrgencyLevel: idPlace),
      ),
    );
    if (response == null || !mounted) return;

    if (response == true) {
      CustomPopupAlert.snackBar(
        "Nível alterado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
      _selectUrgencyLevels(); // Recarrega a lista
    } else {
      CustomPopupAlert.snackBar(
        "Erro ao atualizar nível",
        backgroundColor: Colors.red,
        context: context,
      );
    }
  }

  void _onDeletePlace(String idPlace) async {
    final bool confirmed = await CustomPopupAlert.yesOrNo(
      context: context,
      title: "Confirmar exclusão",
      content: "Tem certeza que deseja deletar este nível?",
      isDestructive: true,
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {

      if (!mounted) return;

      CustomPopupAlert.snackBar(
        "Nível deletado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
      _selectUrgencyLevels();
    } on PostgrestException catch (e) {
      if (!mounted) return;

      if (e.code == '23503') {
        CustomPopupAlert.snackBar(
          "Não é possível deletar este nível, pois ele está associado a um chamado.",
          backgroundColor: Colors.red,
          context: context,
        );
      } else {
        CustomPopupAlert.snackBar(
          "Erro ao deletar o nível",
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

  void _onSearch(String value) async {
    if (value.isEmpty) {
      setState(() {
        filteredUrgencyLevels = null;
      });
      return;
    }
    setState(() {
      filteredUrgencyLevels = repository.urgencyLevels.where((item) {
        final nome = getValueOrDefault(item["nome"]?.toString());
        return nome.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    _selectUrgencyLevels();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text("Níveis de Ocorrência"),
            backgroundColor: Color(0x27002AFF),
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : repository.urgencyLevels.isEmpty
              ? const Center(child: Text("Nenhum nível ativo encontrado."))
              : Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(8).copyWith(top: 16),
                      child: TextFormField(
                        cursorColor: Colors.black,
                        decoration: InputDecoration(
                          labelText: "Pesquisar",
                          border: const UnderlineInputBorder(),
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.search),
                          ),
                        ),
                        textInputAction: TextInputAction.search,
                        onFieldSubmitted: (value) => {},
                        onChanged: (value) {
                          _onSearch(value);
                        },
                        autofocus: false,
                      ),
                    ),
                    Expanded(
                      child: filteredUrgencyLevels == null
                          ? ListView.builder(
                              itemCount: repository.urgencyLevels.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item = repository.urgencyLevels[index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () => _onEditPlace(item["id"]),
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 50,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: ListTile(
                                                  title: Text(
                                                    getValueOrDefault(
                                                      item["nome"].toString(),
                                                    ),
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
                                                            () => _onEditPlace(
                                                              item["id"],
                                                            ),
                                                          );
                                                        },
                                                        child: Text("Editar"),
                                                      ),
                                                      PopupMenuItem(
                                                        value: "delete",
                                                        onTap: () {
                                                          Future.microtask(
                                                            () => _onDeletePlace(
                                                              item["id"],
                                                            ),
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
                            )
                          : (filteredUrgencyLevels?.isNotEmpty == true)
                          ? ListView.builder(
                              itemCount: filteredUrgencyLevels!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    filteredUrgencyLevels![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () => _onEditPlace(item["id"]),
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 50,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: ListTile(
                                                  title: Text(
                                                    getValueOrDefault(
                                                      item["nome"].toString(),
                                                    ),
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
                                                            () => _onEditPlace(
                                                              item["id"],
                                                            ),
                                                          );
                                                        },
                                                        child: Text("Editar"),
                                                      ),
                                                      PopupMenuItem(
                                                        value: "delete",
                                                        onTap: () {
                                                          Future.microtask(
                                                            () => _onDeletePlace(
                                                              item["id"],
                                                            ),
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
                            )
                          : _onListEmpty(message: "Nenhum nível encontrado."),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton(
            heroTag: "btnAddLugar",
            backgroundColor: Color(0xFF002AFF),
            onPressed: () {
              context.go(Routes.urgencyLevelPath());
            },
            child: Icon(Icons.add, color: Colors.white, size: 32),
          ),
        );
      }
    );
  }

  Widget _onListEmpty({String message = "Nenhum resultado encontrado."}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 44),
          Text(message, style: TextStyle(fontSize: 20, color: Colors.grey)),
        ],
      ),
    );
  }
}
