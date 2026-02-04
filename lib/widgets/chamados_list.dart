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

  const ChamadosList({
    super.key,
    required this.onRefresh,
    required this.listaPrincipal,
    this.listaFiltrada,
    required this.mensagemListaVazia,
    required this.onSearch,
    required this.onEdit,
    required this.dateFormatter,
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
                          onSearch(value);
                        },
                        autofocus: false,
                      ),
                    ),
                    Expanded(
                      child: listaFiltrada != null && listaParaExibir.isEmpty
                          ? _onListEmpty(message: "Nenhum resultado encontrado")
                          : ListView.builder(
                              itemCount: listaParaExibir.length,
                              itemBuilder: (context, index) {
                                final item = listaParaExibir[index];
                                return Padding(
                                  padding: const EdgeInsets.all(
                                    8,
                                  ).copyWith(top: 16),
                                  child: InkWell(
                                    onTap: () => onEdit(item["id"]),
                                    child: ChamadoModel(
                                      hasBorder: true,
                                      borderColor: hexToColor(
                                        item["nivel_ocorrencia"]?["cor"],
                                      ),
                                      borderSize: 3,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(16),
                                      ),
                                      backgroudColor: Color(0x27002AFF),
                                      child: Stack(
                                        children: [
                                          Positioned(
                                            top: 3,
                                            right: 8,
                                            child: Container(
                                              padding: EdgeInsets.all(6),
                                              decoration: BoxDecoration(
                                                color: hexToColor(
                                                  item["nivel_ocorrencia"]?["cor"],
                                                ),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Text(
                                                '${item["nivel_ocorrencia"]?["prioridade"] ?? "?"}',
                                                style: TextStyle(
                                                  color: hexToColor(
                                                    item["nivel_ocorrencia"]?["cor"],
                                                  ),
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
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
                                                    padding:
                                                        const EdgeInsets.only(
                                                          right: 40,
                                                        ), // Espaço para o badge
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
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 44),
          Text(message, style: TextStyle(fontSize: 20, color: Colors.grey)),
        ],
      ),
    );
  }
}
