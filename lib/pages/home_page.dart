import 'package:app_conectados/models/tabs.dart';
import 'package:app_conectados/pages/item_page.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/chamados_list.dart';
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
  int _abaAtual = 0;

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

  String _dateFormatter(String date) {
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
      onTabChanged: (index) {
        setState(() {
          _abaAtual = index;
        });
      },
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
        ChamadosList(
          onRefresh: _onRefresh,
          listaPrincipal: _listaChamadosAbertos ?? [],
          listaFiltrada: _listaFiltradaEmAberto,
          mensagemListaVazia: "Nenhum chamado aberto",
          onSearch: (value) => _onSearch(true, value),
          onEdit: (id) => _onEdit(id),
          dateFormatter: _dateFormatter,
        ),
        ChamadosList(
          onRefresh: _onRefresh,
          listaPrincipal: _listaChamadosFechados ?? [],
          listaFiltrada: _listaFiltradaFechado,
          mensagemListaVazia: "Nenhum chamado fechado",
          onSearch: (value) => _onSearch(false, value),
          onEdit: (id) => _onEdit(id, isClosed: true),
          dateFormatter: _dateFormatter,
        ),
      ],
      floatingActionButton: _abaAtual == 0
          ? FloatingActionButton(
              heroTag: "btnAddChamado",
              backgroundColor: Color(0xFF002AFF),
              onPressed: () async {
                await Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (context) => ItemPage()));
                _onRefresh();
              },
              child: Icon(Icons.add, color: Colors.white, size: 32),
            )
          : null,
    );
  }
}
