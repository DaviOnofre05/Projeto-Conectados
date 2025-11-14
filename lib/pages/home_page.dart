import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/tabs.dart';
import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/chamados_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, dynamic>>? _listaFiltradaEmAberto;
  List<Map<String, dynamic>>? _listaFiltradaFechado;
  int _abaAtual = 0;
  final ChamadoRepository repository = getIt.get();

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
        _listaFiltradaEmAberto = repository.listaChamadosAbertos.where((item) {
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
        _listaFiltradaFechado = repository.listaChamadosFechados.where((item) {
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

  void _goTo(String id) => context.go(Routes.itemPath(id));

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      repository.select();
      repository.startRealtimeListener();
    });
  }

  @override
  void dispose() {
    super.dispose();
    repository.stopRealtimeListener();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ListenableBuilder(
        listenable: repository,
        builder: (context, _) {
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
                onRefresh: repository.select,
                listaPrincipal: repository.listaChamadosAbertos,
                listaFiltrada: _listaFiltradaEmAberto,
                mensagemListaVazia: "Nenhum chamado aberto",
                onSearch: (value) => _onSearch(true, value),
                onEdit: (id) => _goTo(id),
                dateFormatter: _dateFormatter,
              ),
              ChamadosList(
                onRefresh: repository.select,
                listaPrincipal: repository.listaChamadosFechados,
                listaFiltrada: _listaFiltradaFechado,
                mensagemListaVazia: "Nenhum chamado fechado",
                onSearch: (value) => _onSearch(false, value),
                onEdit: (id) => _goTo(id),
                dateFormatter: _dateFormatter,
              ),
            ],
            floatingActionButton: _abaAtual == 0
                ? FloatingActionButton(
                    heroTag: "btnAddChamado",
                    backgroundColor: Color(0xFF002AFF),
                    onPressed: () async {
                      context.go(Routes.itemPath());
                    },
                    child: Icon(Icons.add, color: Colors.white, size: 32),
                  )
                : null,
          );
        },
      ),
    );
  }
}
