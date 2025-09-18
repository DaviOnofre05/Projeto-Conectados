import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/models/tabs.dart';
import 'package:app_conectados/pages/item_page.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>>? listaChamadosAbertos;
  List<Map<String, dynamic>>? listaChamadosFechados;
  List<Map<String, dynamic>>? listaFiltradaEmAberto;
  List<Map<String, dynamic>>? listaFiltradaFechado;
  final supabase = Supabase.instance.client;

  Future<void> _onRefresh() async {
    setState(() {
      _selectChamados();
    });
  }

  Future<void> _selectChamados() async {
    final response = await supabase
        .from("chamados")
        .select(
          "id"
          ", resolvido"
          ", data_ocorrido"
          ", nr_chamado"
          ", lugares(nome)"
          ", pessoas(nome)"
          ", nivel_ocorrencia(nome)",
        );
    if (response.isEmpty) return;
    setState(() {
      listaChamadosAbertos = response
          .where((e) => e["resolvido"] == false)
          .toList();
      listaChamadosFechados = response
          .where((e) => e["resolvido"] == true)
          .toList();
    });
  }

  void _onSearch(String value, String id) {
    if (value.isNotEmpty) {
      final String upperCaseValue = value.toUpperCase();
      if (id == "A") {
        setState(() {
          listaFiltradaEmAberto = listaChamadosAbertos!.where((item) {
            final String id = getValueOrDefault(item["id"]).toUpperCase();
            final String usuario = getValueOrDefault(
              item["usuario"],
            ).toUpperCase();
            final String dataCadastro = getValueOrDefault(
              item["data_cadastro"],
            ).toUpperCase();
            final String palavraChave = getValueOrDefault(
              item["palavra_chave"],
            ).toUpperCase();

            return id.contains(upperCaseValue) ||
                usuario.contains(upperCaseValue) ||
                dataCadastro.contains(upperCaseValue) ||
                palavraChave.contains(upperCaseValue);
          }).toList();
        });
      }
      if (id == "F") {
        setState(() {
          listaFiltradaFechado = listaChamadosFechados!.where((item) {
            final String id = getValueOrDefault(item["id"]).toUpperCase();
            final String usuario = getValueOrDefault(
              item["usuario"],
            ).toUpperCase();
            final String dataCadastro = getValueOrDefault(
              item["data_cadastro"],
            ).toUpperCase();
            final String palavraChave = getValueOrDefault(
              item["palavra_chave"],
            ).toUpperCase();

            return id.contains(upperCaseValue) ||
                usuario.contains(upperCaseValue) ||
                dataCadastro.contains(upperCaseValue) ||
                palavraChave.contains(upperCaseValue);
          }).toList();
        });
      }
    } else {
      setState(() {
        listaFiltradaEmAberto = null;
        listaFiltradaFechado = null;
      });
    }
  }

  void _onEdit(String id) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => ItemPage(id: id)));
    _onRefresh();
  }

  String formataData(String date) {
    final dateTime = str2Date(date);
    if (dateTime != null) {
      return formatDate(dateTime, "dd/MM/yyyy");
    }
    return "";
  }

  @override
  void initState() {
    super.initState();
    _selectChamados();
  }

  @override
  Widget build(BuildContext context) {
    return Tabs(
      indicatorColor: Color(0xFF002AFF),
      labelColor: Color(0xFF002AFF),
      tabsNumbers: 2,
      listTabs: [
        Tab(
          child: Text(
            "Em Aberto",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
        Tab(
          child: Text(
            "Fechados",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ),
      ],
      listBody: [
        RefreshIndicator(
          onRefresh: _onRefresh,
          child: listaChamadosAbertos?.isEmpty ?? true
              ? _onListEmpty(message: "Nenhum chamado aberto")
              : Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(8).copyWith(top: 16),
                      child: TextFormField(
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
                          _onSearch(value, "A");
                        },
                        autofocus: false,
                      ),
                    ),
                    Expanded(
                      child: listaFiltradaEmAberto != null
                          ? ListView.builder(
                              itemCount: listaFiltradaEmAberto!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    listaFiltradaEmAberto![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () => _onEdit(item["id"]),
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 120,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Chamado #${getValueOrDefault(item["nr_chamado"].toString())}",
                                                      style: TextStyle(
                                                        fontSize: 20,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      "Autor: ${getValueOrDefault(item["pessoas"]?["nome"])}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Data ${getValueOrDefault(item["data_cadastro"])}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                getValueOrDefault(
                                                  item["palavra_chave"],
                                                ),
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  color: Color(0xAE002AFF),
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
                          : ListView.builder(
                              itemCount: listaChamadosAbertos!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    listaChamadosAbertos![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () => _onEdit(item["id"]),
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 120,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Chamado #${getValueOrDefault(item["nr_chamado"].toString())}",
                                                      style: TextStyle(
                                                        fontSize: 20,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      "Autor: ${getValueOrDefault(item["pessoas"]?["nome"])}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Data ${getValueOrDefault(formataData(item["data_ocorrido"]))}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                getValueOrDefault(
                                                  item["lugares"]?["nome"],
                                                ),
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  color: Color(0xAE002AFF),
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
                    ),
                  ],
                ),
        ),
        RefreshIndicator(
          onRefresh: _onRefresh,
          child: listaChamadosFechados?.isEmpty ?? true
              ? _onListEmpty(message: "Nenhum chamado fechado")
              : Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(8).copyWith(top: 16),
                      // width: 350,
                      child: TextFormField(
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
                          _onSearch(value, "F");
                        },
                        autofocus: false,
                      ),
                    ),
                    Expanded(
                      child: (listaFiltradaFechado?.isNotEmpty ?? false)
                          ? ListView.builder(
                              itemCount: listaFiltradaFechado!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    listaFiltradaFechado![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () {},
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 120,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Chamado #${getValueOrDefault(item["nr_chamado"])}",
                                                      style: TextStyle(
                                                        fontSize: 20,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      "Autor: ${getValueOrDefault(item["pessoas"]?["nome"])}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Data ${getValueOrDefault(formataData(item["data_ocorrido"]))}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                getValueOrDefault(
                                                  item["lugares"]?["nome"],
                                                ),
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  color: Color(0xAE002AFF),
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
                          : ListView.builder(
                              itemCount: listaChamadosFechados!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    listaChamadosFechados![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () {},
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 120,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      "Chamado #${getValueOrDefault(item["nr_chamado"].toString())}",
                                                      style: TextStyle(
                                                        fontSize: 20,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                    ),
                                                    Text(
                                                      "Autor: ${getValueOrDefault(item["pessoas"]?["nome"])}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      "Data ${getValueOrDefault(formataData(item["data_ocorrido"]))}",
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                getValueOrDefault(
                                                  item["lugares"]?["nome"],
                                                ),
                                                style: TextStyle(
                                                  fontSize: 18,
                                                  color: Color(0xAE002AFF),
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
                    ),
                  ],
                ),
        ),
      ],
      floatingActionButton: FloatingActionButton(
        heroTag: "btnAddChamado",
        backgroundColor: Color(0xFF002AFF),
        onPressed: () async {
          await Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (context) => ItemPage()));
          _onRefresh();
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
