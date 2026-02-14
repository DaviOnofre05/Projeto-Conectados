import 'package:app_conectados/models/chamado_model.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
          backgroundColor: const Color(0xFFF5F5F5),
          appBar: AppBar(
            toolbarHeight: 120,
            backgroundColor: const Color(0xFF2196F3),
            elevation: 0,
            automaticallyImplyLeading: false,
            flexibleSpace: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: context.canPop()
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.center,
                  children: [
                    if (context.canPop())
                      IconButton(
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => context.pop(),
                      ),
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
                                margin: const EdgeInsets.only(
                                  left: 16,
                                  right: 16,
                                  bottom: 8,
                                  top: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE3F2FD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: TextFormField(
                                  cursorColor: const Color(0xFF002AFF),
                                  decoration: InputDecoration(
                                    hintText: "Pesquisar...",
                                    border: InputBorder.none,
                                    prefixIcon: const Icon(
                                      Icons.search,
                                      color: Colors.grey,
                                    ),
                                    suffixIcon: IconButton(
                                      onPressed: () {},
                                      icon: const Icon(
                                        Icons.filter_list,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  textInputAction: TextInputAction.search,
                                  onChanged: widget.onSearch,
                                  autofocus: false,
                                ),
                              ),
                              Expanded(
                                child: widget.filteredList == null
                                    ? ListView.builder(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        itemCount: widget.list.length,
                                        itemBuilder: (context, index) {
                                          Map item = widget.list[index];

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 6,
                                            ),
                                            child: InkWell(
                                              onTap: () =>
                                                  widget.onEdit(item["id"]),
                                              child: ChamadoModel(
                                                backgroundColor: Colors.white,
                                                child: SizedBox(
                                                  height: 50,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                        ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Expanded(
                                                          child: ListTile(
                                                            contentPadding:
                                                                EdgeInsets.zero,
                                                            title: Text(
                                                              getValueOrDefault(
                                                                item["nome"]
                                                                    .toString(),
                                                              ),
                                                              style: const TextStyle(
                                                                fontSize: 18,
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
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8,
                                        ),
                                        itemCount: widget.filteredList!.length,
                                        itemBuilder: (context, index) {
                                          Map item =
                                              widget.filteredList![index];

                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 16,
                                              vertical: 6,
                                            ),
                                            child: InkWell(
                                              onTap: () =>
                                                  widget.onEdit(item["id"]),
                                              child: ChamadoModel(
                                                backgroundColor: Colors.white,
                                                child: SizedBox(
                                                  height: 50,
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 8,
                                                        ),
                                                    child: Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Expanded(
                                                          child: ListTile(
                                                            contentPadding:
                                                                EdgeInsets.zero,
                                                            title: Text(
                                                              getValueOrDefault(
                                                                item["nome"]
                                                                    .toString(),
                                                              ),
                                                              style: const TextStyle(
                                                                fontSize: 18,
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
                                                                  child:
                                                                      const Text(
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
                                                                    child: const Text(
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
