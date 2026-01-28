import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/repository/places_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlacePage extends StatefulWidget {
  const PlacePage({super.key});

  @override
  State<PlacePage> createState() => _PlacePageState();
}

class _PlacePageState extends State<PlacePage> {
  List<Map>? filteredPlaces;
  bool _isLoading = true;

  final PlacesRepository repository = getIt.get();

  Future<void> _selectPlaces() async {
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
      await repository.delete(idPlace);
      if (!mounted) return;

      CustomPopupAlert.snackBar(
        "Local deletado com sucesso",
        backgroundColor: Colors.green,
        context: context,
      );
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

  void _onSearch(String value) async {
    if (value.isEmpty) {
      setState(() {
        filteredPlaces = null;
      });
      return;
    }
    setState(() {
      filteredPlaces = repository.places.where((item) {
        final nome = getValueOrDefault(item["nome"]?.toString());
        return nome.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  void _goTo(String route) => context.go(route);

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
          : repository.places.isEmpty
          ? const Center(child: Text("Nenhum local ativo encontrado."))
          : Column(
              children: [
                Container(
                  margin: const .only(left: 8, right: 8, bottom: 8, top: 16),
                  child: TextFormField(
                    cursorColor: Colors.black,
                    decoration: InputDecoration(
                      labelText: "Pesquisar",
                      border: const UnderlineInputBorder(),
                      filled: true,
                      contentPadding: const .symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {},
                        icon: const Icon(Icons.search),
                      ),
                    ),
                    textInputAction: .search,
                    onFieldSubmitted: (value) => {},
                    onChanged: (value) {
                      _onSearch(value);
                    },
                    autofocus: false,
                  ),
                ),
                Expanded(
                  child: filteredPlaces == null
                      ? ListView.builder(
                          itemCount: repository.places.length,
                          itemBuilder: (context, index) {
                            Map item = repository.places[index];

                            return Padding(
                              padding: const EdgeInsets.all(
                                8,
                              ).copyWith(top: 16),
                              child: InkWell(
                                onTap: () =>
                                    _goTo(Routes.placePath(item["id"])),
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
                                                        () => _goTo(
                                                          Routes.placePath(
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
                      : filteredPlaces?.isNotEmpty == true
                      ? ListView.builder(
                          itemCount: filteredPlaces!.length,
                          itemBuilder: (context, index) {
                            Map item = filteredPlaces![index];

                            return Padding(
                              padding: const EdgeInsets.all(
                                8,
                              ).copyWith(top: 16),
                              child: InkWell(
                                onTap: () =>
                                    _goTo(Routes.placePath(item["id"])),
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
                                                        () => _goTo(
                                                          Routes.placePath(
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
                      : _onListEmpty(message: "Nenhum local encontrado."),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: "btnAddLugar",
        backgroundColor: Color(0xFF002AFF),
        onPressed: () async {
          context.go(Routes.placePath());
        },
        child: Icon(Icons.add, color: Colors.white, size: 32),
      ),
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
