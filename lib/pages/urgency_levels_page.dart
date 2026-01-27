import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/repository/chamado_repository.dart';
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
  List<Map<String, dynamic>> _oldListUrgencyLevelsOrder = [];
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

  void _updateOrder() async {
    try {
      await repository.updateOrder(repository.orderUrgencyLevels);
      if (!mounted) return;
      Navigator.of(context).pop();
      CustomPopupAlert.snackBar(
        "Ordem salva com sucesso!",
        context: context,
        backgroundColor: Colors.green,
      );
      await getIt.get<ChamadoRepository>().select();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      CustomPopupAlert.snackBar(
        "Erro ao salvar a ordem",
        context: context,
        backgroundColor: Colors.redAccent,
      );
    }
  }

  void _onDeleteLevel(String idPlace) async {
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
      await repository.delete(idPlace);
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Nível deletado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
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

  void _goTo(String route) => context.go(route);

  void _showReorderLevels() {
    _oldListUrgencyLevelsOrder = repository.orderUrgencyLevels
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    showModalBottomSheet(
      useSafeArea: true,
      context: context,
      enableDrag: false,
      builder: (BuildContext contextPopup) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, dynamic result) {
            if (didPop) return;
            _onPopInvokedWithResult(contextPopup);
          },
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Column(
                  children: [
                    Expanded(
                      child: ReorderableListView.builder(
                        itemCount: repository.orderUrgencyLevels.length,
                        onReorder: _levelReorder,
                        itemBuilder: (context, index) {
                          final item = repository.orderUrgencyLevels[index];
                          return Card(
                            key: ValueKey(item),
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              title: Text(item["nome"] ?? "Parâmetro"),
                              trailing: ReorderableDragStartListener(
                                index: index,
                                child: const Icon(Icons.drag_handle),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.all(
                            const Color(0x27002AFF),
                          ),
                          minimumSize: WidgetStateProperty.all(
                            const Size(double.infinity, 50),
                          ),
                        ),
                        onPressed: _updateOrder,
                        child: Text(
                          "Salvar",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _levelReorder(int oldIndex, int newIndex) {
    final List<Map<String, dynamic>> items = repository.orderUrgencyLevels;
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final Map<String, dynamic> itemMovido = items.removeAt(oldIndex);
    items.insert(newIndex, itemMovido);
    for (int i = 0; i < items.length; i++) {
      items[i]['prioridade'] = i + 1;
    }
    setState(() {});
  }

  void _onPopInvokedWithResult(BuildContext contextPopup) async {
    if (_oldListUrgencyLevelsOrder.toString() !=
        repository.orderUrgencyLevels.toString()) {
      final response = await CustomPopupAlert.yesOrNo(
        context: contextPopup,
        title: "Sair sem salvar",
        content: "Deseja sair sem salvar as alterações?",
      );
      if (!response) return;
    }
    repository.orderUrgencyLevels = _oldListUrgencyLevelsOrder;
    if (contextPopup.mounted) Navigator.of(contextPopup).pop();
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
                                Map<String, dynamic> item =
                                    repository.urgencyLevels[index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () => _goTo(
                                      Routes.urgencyLevelPath(item["id"]),
                                    ),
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
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  trailing: PopupMenuButton(
                                                    itemBuilder: (context) => [
                                                      PopupMenuItem(
                                                        value: "edit",
                                                        onTap: () {
                                                          Future.microtask(
                                                            () => _goTo(
                                                              Routes.urgencyLevelPath(
                                                                item["id"],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        child: Text("Editar"),
                                                      ),
                                                      PopupMenuItem(
                                                        value: "delete",
                                                        onTap: () {
                                                          Future.microtask(
                                                            () =>
                                                                _onDeleteLevel(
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
                                    onTap: () => _goTo(
                                      Routes.urgencyLevelPath(item["id"]),
                                    ),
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
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  trailing: PopupMenuButton(
                                                    itemBuilder: (context) => [
                                                      PopupMenuItem(
                                                        value: "edit",
                                                        onTap: () {
                                                          Future.microtask(
                                                            () => _goTo(
                                                              Routes.urgencyLevelPath(
                                                                item["id"],
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        child: Text("Editar"),
                                                      ),
                                                      PopupMenuItem(
                                                        value: "delete",
                                                        onTap: () {
                                                          Future.microtask(
                                                            () =>
                                                                _onDeleteLevel(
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
          floatingActionButton: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: 16,
            children: [
              FloatingActionButton(
                heroTag: "btnReordenar",
                backgroundColor: Color(0xFF002AFF),
                onPressed: _showReorderLevels,
                child: Icon(Icons.swap_vert, color: Colors.white, size: 32),
              ),
              FloatingActionButton(
                heroTag: "btnAddNivel",
                backgroundColor: Color(0xFF002AFF),
                onPressed: () {
                  _goTo(Routes.urgencyLevelPath());
                },
                child: Icon(Icons.add, color: Colors.white, size: 32),
              ),
            ],
          ),
        );
      },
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
