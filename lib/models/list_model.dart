import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:flutter/material.dart';

class ListModel extends StatefulWidget {
  const ListModel({
    super.key,
    required this.listNotifier,
    required this.isLoading,
    required this.title,
    required this.list,
    required this.onEdit,
    this.onSearch,
    this.onDelete,
    this.onAdd,
    this.filteredList,
    this.emptyMessage,
    this.showAddButton = true,
    this.showDeleteButton = true,
    this.floatingActionButton,
  }) : assert(
         !showAddButton || onAdd != null,
         'Como showAddButton é true, você PRECISA fornecer a função onAdd',
       ),
       assert(
         !showDeleteButton || onDelete != null,
         'Como showDeleteButton é true, você PRECISA fornecer a função onDelete',
       );

  final ChangeNotifier listNotifier;
  final bool isLoading;
  final String title;
  final List<Map> list;
  final List<Map>? filteredList;
  final String? emptyMessage;
  final Function(String)? onSearch;
  final Function(String)? onDelete;
  final Function(String) onEdit;
  final Function()? onAdd;
  final bool showAddButton;
  final bool showDeleteButton;
  final List<Widget>? floatingActionButton;

  @override
  State<ListModel> createState() => _ListModelState();
}

class _ListModelState extends State<ListModel> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.listNotifier,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            backgroundColor: Color(0x27002AFF),
          ),
          body: widget.isLoading
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 800),
                    child: widget.list.isEmpty
                        ? _onListEmpty(message: widget.emptyMessage)
                        : Column(
                            children: [
                              Container(
                                margin: const .only(
                                  left: 8,
                                  right: 8,
                                  bottom: 8,
                                  top: 16,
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
                                  textInputAction: .search,
                                  onChanged: widget.onSearch,
                                  autofocus: false,
                                ),
                              ),
                              Expanded(
                                child: widget.filteredList == null
                                    ? ListView.builder(
                                        itemCount: widget.list.length,
                                        itemBuilder: (context, index) {
                                          Map item = widget.list[index];

                                          return Padding(
                                            padding: .only(
                                              left: 8,
                                              right: 8,
                                              bottom: 8,
                                              top: 16,
                                            ),
                                            child: InkWell(
                                              onTap: () =>
                                                  widget.onEdit(item["id"]),
                                              child: ChamadoModel(
                                                // hasBorder: false,
                                                // borderRadius: BorderRadius.all(
                                                //   Radius.circular(16),
                                                // ),
                                                // backgroudColor: Color(
                                                //   0x27002AFF,
                                                // ),
                                                child: SizedBox(
                                                  height: 50,
                                                  child: Padding(
                                                    padding: .symmetric(
                                                      horizontal: 8,
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Expanded(
                                                          child: ListTile(
                                                            title: Text(
                                                              getValueOrDefault(
                                                                item["nome"]
                                                                    .toString(),
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 20,
                                                                color: Color(
                                                                  0xAE002AFF,
                                                                ),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                            trailing: PopupMenuButton(
                                                              itemBuilder: (context) => [
                                                                PopupMenuItem(
                                                                  value: "edit",
                                                                  onTap: () {
                                                                    Future.microtask(
                                                                      () => widget
                                                                          .onEdit(
                                                                            item["id"],
                                                                          ),
                                                                    );
                                                                  },
                                                                  child: Text(
                                                                    "Editar",
                                                                  ),
                                                                ),
                                                                if (widget
                                                                    .showDeleteButton)
                                                                  PopupMenuItem(
                                                                    value:
                                                                        "delete",
                                                                    onTap: () {
                                                                      Future.microtask(
                                                                        () => widget.onDelete!(
                                                                          item["id"],
                                                                        ),
                                                                      );
                                                                    },
                                                                    child: Text(
                                                                      "Deletar",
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
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : widget.filteredList?.isNotEmpty == true
                                    ? ListView.builder(
                                        itemCount: widget.filteredList!.length,
                                        itemBuilder: (context, index) {
                                          Map item =
                                              widget.filteredList![index];

                                          return Padding(
                                            padding: .only(
                                              left: 8,
                                              right: 8,
                                              bottom: 8,
                                              top: 16,
                                            ),
                                            child: InkWell(
                                              onTap: () =>
                                                  widget.onEdit(item["id"]),
                                              child: ChamadoModel(
                                                // hasBorder: false,
                                                // borderRadius: .all(
                                                //   .circular(16),
                                                // ),
                                                // backgroudColor: Color(
                                                //   0x27002AFF,
                                                // ),
                                                child: SizedBox(
                                                  height: 50,
                                                  child: Padding(
                                                    padding: .symmetric(
                                                      horizontal: 8,
                                                    ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Expanded(
                                                          child: ListTile(
                                                            title: Text(
                                                              getValueOrDefault(
                                                                item["nome"]
                                                                    .toString(),
                                                              ),
                                                              style: TextStyle(
                                                                fontSize: 20,
                                                                color: Color(
                                                                  0xAE002AFF,
                                                                ),
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                            trailing: PopupMenuButton(
                                                              itemBuilder: (context) => [
                                                                PopupMenuItem(
                                                                  value: "edit",
                                                                  onTap: () {
                                                                    Future.microtask(
                                                                      () => widget
                                                                          .onEdit(
                                                                            item["id"],
                                                                          ),
                                                                    );
                                                                  },
                                                                  child: Text(
                                                                    "Editar",
                                                                  ),
                                                                ),
                                                                if (widget
                                                                    .showDeleteButton)
                                                                  PopupMenuItem(
                                                                    value:
                                                                        "delete",
                                                                    onTap: () {
                                                                      Future.microtask(
                                                                        () => widget.onDelete!(
                                                                          item["id"],
                                                                        ),
                                                                      );
                                                                    },
                                                                    child: Text(
                                                                      "Deletar",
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
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : _onListEmpty(
                                        message: widget.emptyMessage,
                                      ),
                              ),
                            ],
                          ),
                  ),
                ),
          floatingActionButton: Column(
            mainAxisAlignment: .end,
            spacing: 16,
            children: [
              ...widget.floatingActionButton ?? [],
              if (widget.showAddButton)
                FloatingActionButton(
                  heroTag: "btnAdd${widget.title}",
                  backgroundColor: Color(0xFF002AFF),
                  onPressed: widget.onAdd,
                  child: Icon(Icons.add, color: Colors.white, size: 32),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _onListEmpty({String? message = "Nenhum resultado encontrado."}) {
    return Center(
      child: Column(
        mainAxisAlignment: .center,
        children: [
          Icon(Icons.error_outline, size: 44),
          Text(message!, style: TextStyle(fontSize: 20, color: Colors.grey)),
        ],
      ),
    );
  }
}
