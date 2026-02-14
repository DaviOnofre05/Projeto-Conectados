import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:flutter/material.dart';

class ChamadosList extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final List<Map> listaPrincipal;
  final List<Map>? listaFiltrada;
  final String mensagemListaVazia;
  final Function(String) onSearch;
  final Function(String) onEdit;
  final Function(String) dateFormatter;
  final bool hasSearch;

  const ChamadosList({
    super.key,
    required this.onRefresh,
    required this.listaPrincipal,
    required this.mensagemListaVazia,
    required this.onSearch,
    required this.onEdit,
    required this.dateFormatter,
    this.listaFiltrada,
    this.hasSearch = true,
  });

  @override
  Widget build(BuildContext context) {
    final listaParaExibir = listaFiltrada ?? listaPrincipal;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: listaPrincipal.isEmpty
          ? _onListEmpty(message: mensagemListaVazia)
          : Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 800),
                child: Column(
                  children: [
                    hasSearch
                        ? Container(
                            margin: .only(
                              top: 16,
                              bottom: 8,
                              left: 8,
                              right: 8,
                            ),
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
                              textInputAction: TextInputAction.search,
                              onFieldSubmitted: (value) => {},
                              onChanged: (value) {
                                onSearch(value);
                              },
                              autofocus: false,
                            ),
                          )
                        : SizedBox.shrink(),
                    Expanded(
                      child: listaFiltrada != null && listaParaExibir.isEmpty
                          ? _onListEmpty(message: "Nenhum resultado encontrado")
                          : ListView.builder(
                              itemCount: listaParaExibir.length,
                              itemBuilder: (context, index) {
                                final item = listaParaExibir[index];
                                return Padding(
                                  padding: .only(
                                    top: 16,
                                    bottom: 8,
                                    left: 8,
                                    right: 8,
                                  ),
                                  child: InkWell(
                                    onTap: () => onEdit(item["id"]),
                                    child: ChamadoModel(
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            top: 3,
                                            right: 8,
                                            child: Container(
                                              padding: .all(6),
                                              decoration: BoxDecoration(
                                                color: hexToColor(
                                                  item["nivel_ocorrencia"]?["cor"],
                                                ).withValues(alpha: 0.2),
                                                shape: .rectangle,
                                                borderRadius: .all(
                                                  .circular(16),
                                                ),
                                                border: .all(
                                                  color: hexToColor(
                                                    item["nivel_ocorrencia"]?["cor"],
                                                  ).withValues(alpha: 0.2),
                                                  width: 2,
                                                ),
                                              ),
                                              child: Text(
                                                '${item["nivel_ocorrencia"]?["nome"] ?? "?"}',
                                                style: TextStyle(
                                                  color: hexToColor(
                                                    item["nivel_ocorrencia"]?["cor"],
                                                  ).darken(0.35),
                                                  fontSize: 14,
                                                  fontWeight: .bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const .only(
                                              left: 16,
                                              top: 8,
                                              right: 8,
                                              bottom: 8,
                                            ),
                                            child: SizedBox(
                                              height:
                                                  (item['visualizado'] ||
                                                      item['resolvido'])
                                                  ? 150
                                                  : 130,
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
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
                                                          "Data ${getValueOrDefault(dateFormatter(item["data_ocorrido"]))}",
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            color: Color(
                                                              0xAE002AFF,
                                                            ),
                                                          ),
                                                        ),
                                                        if (item['resolvido'])
                                                          Text(
                                                            "Fechado por: ${getValueOrDefault(item['pessoa_fechado'])}",
                                                            style: TextStyle(
                                                              fontSize: 18,
                                                              color: Color(
                                                                0xAE002AFF,
                                                              ),
                                                            ),
                                                          ),
                                                        if (item['visualizado'] &&
                                                            !item['resolvido'])
                                                          Text(
                                                            "Visualizado por: ${getValueOrDefault(item['pessoa_visualizado'])}",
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
                                                  Padding(
                                                    padding: const .only(
                                                      right: 40,
                                                    ),
                                                    child: Text(
                                                      getValueOrDefault(
                                                        item["lugares"]?["nome"],
                                                      ),
                                                      style: TextStyle(
                                                        fontSize: 18,
                                                        color: Color(
                                                          0xAE002AFF,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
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
            ),
    );
  }

  Widget _onListEmpty({String message = "Nenhum resultado encontrado."}) {
    return Center(
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(Icons.error_outline, size: 44),
          Text(message, style: TextStyle(fontSize: 20, color: Colors.grey)),
        ],
      ),
    );
  }
}
