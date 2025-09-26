import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> people = [];
  List<Map<String, dynamic>>? filteredPeople;
  bool _isLoading = true;

  Future<void> _selectPeople() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }
    try {
      final response = await _supabase
          .from("pessoas")
          .select("id, nome, admin, email");
      if (mounted) {
        setState(() {
          people = response;
        });
      }
    } catch (e) {
      print("Erro ao buscar lugares: $e");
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
        filteredPeople = null;
      });
      return;
    }
    setState(() {
      filteredPeople = people.where((item) {
        final nome = getValueOrDefault(item["nome"]?.toString());
        return nome.toLowerCase().contains(value.toLowerCase());
      }).toList();
    });
  }

  void _goTo(String route) => context.go(route);

  @override
  void initState() {
    super.initState();
    _selectPeople();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pessoas"),
        backgroundColor: Color(0x27002AFF),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : people.isEmpty
          ? const Center(child: Text("Nenhuma pessoa encontrada."))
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
                  child: filteredPeople == null
                      ? ListView.builder(
                          itemCount: people.length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> item = people[index];

                            return Padding(
                              padding: const EdgeInsets.all(
                                8,
                              ).copyWith(top: 16),
                              child: InkWell(
                                onTap: () => _goTo(Routes.peoplePath(item["id"])),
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
                      : filteredPeople?.isNotEmpty == true
                      ? ListView.builder(
                          itemCount: filteredPeople!.length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> item = filteredPeople![index];

                            return Padding(
                              padding: const EdgeInsets.all(
                                8,
                              ).copyWith(top: 16),
                              child: InkWell(
                                onTap: () => _goTo(Routes.peoplePath(item["id"])),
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
