import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/list_model.dart';
import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/repository/urgency_levels_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ListUrgencyLevel extends StatefulWidget {
  const ListUrgencyLevel({super.key});

  @override
  State<ListUrgencyLevel> createState() => _ListUrgencyLevelState();
}

class _ListUrgencyLevelState extends State<ListUrgencyLevel> {
  List<Map>? filteredUrgencyLevels;
  List<Map> _oldListUrgencyLevelsOrder = [];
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
        .map((e) => Map.from(e))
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
    final List<Map> items = repository.orderUrgencyLevels;
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    final Map itemMovido = items.removeAt(oldIndex);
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
    return ListModel(
      listNotifier: repository,
      title: "Níveis de Ocorrência",
      isLoading: _isLoading,
      list: repository.urgencyLevels,
      onAdd: () => _goTo(Routes.urgencyLevelPath()),
      onDelete: (id) => _onDeleteLevel(id),
      onSearch: (value) => _onSearch(value),
      onEdit: (id) => _goTo(Routes.urgencyLevelPath(id)),
      emptyMessage: "Nenhum nível ativo encontrado.",
      filteredList: filteredUrgencyLevels,
      floatingActionButton: [
        FloatingActionButton(
          heroTag: "btnReordenar",
          backgroundColor: Color(0xFF002AFF),
          onPressed: _showReorderLevels,
          child: Icon(Icons.swap_vert, color: Colors.white, size: 32),
        ),
      ],
    );
  }
}
