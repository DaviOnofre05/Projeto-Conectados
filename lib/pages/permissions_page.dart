import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/repository/permissions_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PermissionsPage extends StatefulWidget {
  const PermissionsPage({super.key});

  @override
  State<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends State<PermissionsPage> {
  List<Map<String, dynamic>>? filteredPermissions;
  bool _isLoading = true;

  final PermissionsRepository repository = getIt.get();

  Future<void> _select() async {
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
          "Erro ao carregar as pessoas",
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
        filteredPermissions = null;
      });
      return;
    }
    setState(() {
      filteredPermissions = repository.permissions.where((item) {
        final nome = getValueOrDefault(item["nome"]?.toString());
        return nome.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  void _goTo(String route) => context.go(route);

  @override
  void initState() {
    super.initState();
    _select();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Perfil de Permissões"),
        backgroundColor: Color(0x27002AFF),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : repository.permissions.isEmpty
          ? const Center(child: Text("Nenhum perfil encontrado."))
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
                  child: filteredPermissions == null
                      ? ListView.builder(
                          itemCount: repository.permissions.length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> item =
                                repository.permissions[index];

                            return Padding(
                              padding: const EdgeInsets.all(
                                8,
                              ).copyWith(top: 16),
                              child: InkWell(
                                onTap: () =>
                                    _goTo(Routes.permissionPath(item["id"])),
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
                      : filteredPermissions?.isNotEmpty == true
                      ? ListView.builder(
                          itemCount: filteredPermissions!.length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> item =
                                filteredPermissions![index];

                            return Padding(
                              padding: const EdgeInsets.all(
                                8,
                              ).copyWith(top: 16),
                              child: InkWell(
                                onTap: () =>
                                    _goTo(Routes.permissionPath(item["id"])),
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
                      : _onListEmpty(message: "Nenhuma pessoa encontrada."),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: "btnAddPerfil",
        backgroundColor: Color(0xFF002AFF),
        onPressed: () async {
          context.go(Routes.permissionPath());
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
