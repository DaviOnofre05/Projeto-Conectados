import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/models/tabs.dart';
import 'package:app_conectados/util/format_strings.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, String>>? listaChamadosAbertos = [
    {"id": "1", "usuario": "Davi", "data_cadastro": "06/07/2025", "palavra_chave": "Banheiro"},
    {"id": "2", "usuario": "Ana", "data_cadastro": "01/07/2025", "palavra_chave": "Fachada"},
    {"id": "3", "usuario": "Suellen", "data_cadastro": "03/07/2025", "palavra_chave": "Pupito"},
  ];

  List<Map<String, String>>? listaFiltrada;

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      listaChamadosAbertos;
    });
  }

  void _onSearch(String value) {
    if (value.isNotEmpty) {
      final String upperCaseValue = value.toUpperCase();
      setState(() {
        listaFiltrada = listaChamadosAbertos!.where((item) {
          // Verifica se o valor de pesquisa está contido em qualquer um dos campos
          final String id = getValueOrDefault(item["id"]).toLowerCase();
          final String usuario = getValueOrDefault(item["usuario"]).toLowerCase();
          final String dataCadastro = getValueOrDefault(item["data_cadastro"]).toLowerCase();
          final String palavraChave = getValueOrDefault(item["palavra_chave"]).toLowerCase();

          return id.contains(upperCaseValue) ||
              usuario.contains(upperCaseValue) ||
              dataCadastro.contains(upperCaseValue) ||
              palavraChave.contains(upperCaseValue);
        }).toList();
      });
    } else {
      setState(() {
        listaFiltrada = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tabs(
      indicatorColor: Color(0xFF002AFF),
      labelColor: Color(0xFF002AFF),
      tabsNumbers: 2,
      listTabs: [
        Tab(
          child: Text("Em Aberto", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
        Tab(
          child: Text("Fechados", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        ),
      ],
      listBody: [
        listaChamadosAbertos?.isEmpty ?? true
            ? RefreshIndicator(
                onRefresh: _onRefresh,
                child: Center(
                  child: Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 44),
                        Text("Nenhum chamado aberto.", style: TextStyle(fontSize: 20, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              )
            : RefreshIndicator(
                onRefresh: _onRefresh,
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(8).copyWith(top: 16),
                      // width: 350,
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: "Pesquisar",
                          border: const UnderlineInputBorder(),
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          suffixIcon: IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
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
                      child: (listaFiltrada?.isNotEmpty ?? false)
                          ? ListView.builder(
                              itemCount: listaFiltrada!.length,
                              itemBuilder: (context, index) {
                                Map<String, String> item = listaFiltrada![index];

                                return Padding(
                                  padding: const EdgeInsets.all(8).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () {},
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
                                                      "Chamado #${getValueOrDefault(item["id"])}",
                                                      style: TextStyle(fontSize: 20, color: Color(0xAE002AFF), fontWeight: FontWeight.bold),
                                                    ),
                                                    Text(
                                                      "Autor: ${getValueOrDefault(item["usuario"])}",
                                                      style: TextStyle(fontSize: 18, color: Color(0xAE002AFF)),
                                                    ),
                                                    Text(
                                                      "Data ${getValueOrDefault(item["data_cadastro"])}",
                                                      style: TextStyle(fontSize: 18, color: Color(0xAE002AFF)),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                getValueOrDefault(item["palavra_chave"]),
                                                style: TextStyle(fontSize: 18, color: Color(0xAE002AFF)),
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
                                Map<String, String> item = listaChamadosAbertos![index];

                                return Padding(
                                  padding: const EdgeInsets.all(8).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () {},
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
                                                      "Chamado #${getValueOrDefault(item["id"])}",
                                                      style: TextStyle(fontSize: 20, color: Color(0xAE002AFF), fontWeight: FontWeight.bold),
                                                    ),
                                                    Text(
                                                      "Autor: ${getValueOrDefault(item["usuario"])}",
                                                      style: TextStyle(fontSize: 18, color: Color(0xAE002AFF)),
                                                    ),
                                                    Text(
                                                      "Data ${getValueOrDefault(item["data_cadastro"])}",
                                                      style: TextStyle(fontSize: 18, color: Color(0xAE002AFF)),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Text(
                                                getValueOrDefault(item["palavra_chave"]),
                                                style: TextStyle(fontSize: 18, color: Color(0xAE002AFF)),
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
        Center(child: Text("2")),
      ],
    );
  }
}
