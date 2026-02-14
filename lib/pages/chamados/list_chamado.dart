import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/chamados_list.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ListChamado extends StatefulWidget {
  const ListChamado({super.key});

  @override
  State<ListChamado> createState() => _ListChamadoState();
}

class _ListChamadoState extends State<ListChamado> {
  List<Map>? _listaFiltradaEmAberto;
  List<Map>? _listaFiltradaFechado;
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
          final pessoaVisualizar = getValueOrDefault(
            item["pessoa_visualizado"],
          );
          final palavraChave =
              "$nrChamado $lugar $pessoa $dataOcorrido $nivel $pessoaVisualizar"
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
          final pessoaVisualizar = getValueOrDefault(
            item["pessoa_visualizado"],
          );
          final palavraChave =
              "$nrChamado $lugar $pessoa $dataOcorrido $nivel $pessoaVisualizar"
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
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 250,
          backgroundColor: const Color(0xFF2196F3),
          elevation: 0,
          flexibleSpace: SafeArea(
            child: Padding(
              padding: const .symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: .start,
                spacing: 25,
                children: [
                  const SizedBox(height: 25),
                  const Text(
                    "Chamados",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterButton(
                          "Abertos",
                          isSelected: _abaAtual == 0,
                          onTap: () => setState(() => _abaAtual = 0),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildFilterButton(
                          "Fechados",
                          isSelected: _abaAtual == 1,
                          onTap: () => setState(() => _abaAtual = 1),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      onChanged: (value) => _onSearch(_abaAtual == 0, value),
                      decoration: const InputDecoration(
                        hintText: "Buscar chamados...",
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        body: ListenableBuilder(
          listenable: repository,
          builder: (context, _) {
            return IndexedStack(
              index: _abaAtual,
              children: [
                ChamadosList(
                  onRefresh: repository.select,
                  listaPrincipal: repository.listaChamadosAbertos,
                  listaFiltrada: _listaFiltradaEmAberto,
                  mensagemListaVazia: "Nenhum chamado aberto",
                  onSearch: (value) => _onSearch(true, value),
                  onEdit: (id) => _goTo(id),
                  dateFormatter: _dateFormatter,
                  hasSearch: false,
                ),
                ChamadosList(
                  onRefresh: repository.select,
                  listaPrincipal: repository.listaChamadosFechados,
                  listaFiltrada: _listaFiltradaFechado,
                  mensagemListaVazia: "Nenhum chamado fechado",
                  onSearch: (value) => _onSearch(false, value),
                  onEdit: (id) => _goTo(id),
                  dateFormatter: _dateFormatter,
                  hasSearch: false,
                ),
              ],
            );
          },
        ),
        floatingActionButton: _abaAtual == 0
            ? FloatingActionButton(
                heroTag: "btnAddChamado",
                backgroundColor: const Color(0xFF002AFF),
                onPressed: () => context.go(Routes.itemPath()),
                child: const Icon(Icons.add, color: Colors.white, size: 32),
              )
            : null,
      ),
    );
  }
}

Widget _buildFilterButton(
  String label, {
  required bool isSelected,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      padding: .symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.3),
        borderRadius: .circular(10),
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF2196F3) : Colors.white,
            fontWeight: .bold,
          ),
        ),
      ),
    ),
  );
}
