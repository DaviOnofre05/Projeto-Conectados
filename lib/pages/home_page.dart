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
  List<Map<String, dynamic>>? _listaChamadosAbertos;
  List<Map<String, dynamic>>? _listaChamadosFechados;
  List<Map<String, dynamic>>? _listaFiltradaEmAberto;
  List<Map<String, dynamic>>? _listaFiltradaFechado;
  final _supabase = Supabase.instance.client;

  Future<void> _onRefresh() async {
    setState(() {
      _selectChamados();
    });
  }

  Future<void> _selectChamados() async {
    final response = await _supabase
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
      _listaChamadosAbertos = response
          .where((e) => e["resolvido"] == false)
          .toList();
      _listaChamadosFechados = response
          .where((e) => e["resolvido"] == true)
          .toList();
    });
  }

  void _onSearch(bool isOpen, String value) async {
    if (value.isEmpty) {
      setState(() {
        _listaFiltradaEmAberto = null;
        _listaFiltradaFechado = null;
      });
      return;
    }
    if (isOpen) {
      setState(() {
        _listaFiltradaEmAberto = _listaChamadosAbertos!.where((item) {
          final nrChamado = getValueOrDefault(item["nr_chamado"]?.toString());
          final lugar = getValueOrDefault(item["lugares"]?["nome"]);
          final pessoa = getValueOrDefault(item["pessoas"]?["nome"]);
          final nivel = getValueOrDefault(item["nivel_ocorrencia"]?["nome"]);
          final dataOcorrido = getValueOrDefault(item["data_ocorrido"]);
          final palavraChave = "$nrChamado $lugar $pessoa $dataOcorrido $nivel"
              .toLowerCase();
          return palavraChave.contains(value.toLowerCase());
        }).toList();
      });
    } else {
      setState(() {
        _listaFiltradaFechado = _listaChamadosFechados!.where((item) {
          final nrChamado = getValueOrDefault(item["nr_chamado"]?.toString());
          final lugar = getValueOrDefault(item["lugares"]?["nome"]);
          final pessoa = getValueOrDefault(item["pessoas"]?["nome"]);
          final nivel = getValueOrDefault(item["nivel_ocorrencia"]?["nome"]);
          final dataOcorrido = getValueOrDefault(item["data_ocorrido"]);
          final palavraChave = "$nrChamado $lugar $pessoa $dataOcorrido $nivel"
              .toLowerCase();
          return palavraChave.contains(value.toLowerCase());
        }).toList();
      });
    }
  }

  void _onEdit(String id, {bool? isClosed}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            ItemPage(id: id, isClosed: isClosed == null ? false : true),
      ),
    );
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
          child: _listaChamadosAbertos?.isEmpty ?? true
              ? _onListEmpty(message: "Nenhum chamado aberto")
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
                          _onSearch(true, value);
                        },
                        autofocus: false,
                      ),
                    ),
                    Expanded(
                      child: _listaFiltradaEmAberto == null
                          ? ListView.builder(
                              itemCount: _listaChamadosAbertos!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    _listaChamadosAbertos![index];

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
                                        height: 150,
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
                                                      "Nível: ${getValueOrDefault(item["nivel_ocorrencia"]?["nome"])}",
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
                          : _listaFiltradaEmAberto?.isNotEmpty == true
                          ? ListView.builder(
                              itemCount: _listaFiltradaEmAberto!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    _listaFiltradaEmAberto![index];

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
                                        height: 150,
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
                                                      "Nível: ${getValueOrDefault(item["nivel_ocorrencia"]?["nome"])}",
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
                          : _onListEmpty(message: "Nenhum chamado aberto"),
                    ),
                  ],
                ),
        ),
        RefreshIndicator(
          onRefresh: _onRefresh,
          child: _listaChamadosFechados?.isEmpty ?? true
              ? _onListEmpty(message: "Nenhum chamado fechado")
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
                          _onSearch(false, value);
                        },
                        autofocus: false,
                      ),
                    ),
                    Expanded(
                      child: _listaFiltradaFechado == null
                          ? ListView.builder(
                              itemCount: _listaChamadosFechados!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    _listaChamadosFechados![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () =>
                                        _onEdit(item["id"], isClosed: true),
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 150,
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
                                                      "Nível: ${getValueOrDefault(item["nivel_ocorrencia"]?["nome"])}",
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
                          : _listaFiltradaFechado?.isNotEmpty == true
                          ? ListView.builder(
                              itemCount: _listaFiltradaFechado!.length,
                              itemBuilder: (context, index) {
                                Map<String, dynamic> item =
                                    _listaFiltradaFechado![index];

                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () =>
                                        _onEdit(item["id"], isClosed: true),
                                    child: ChamadoModel(
                                      hasBorder: false,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: SizedBox(
                                        height: 150,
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
                                                      "Nível: ${getValueOrDefault(item["nivel_ocorrencia"]?["nome"])}",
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
                          : _onListEmpty(message: "Nenhum chamado fechado"),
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
