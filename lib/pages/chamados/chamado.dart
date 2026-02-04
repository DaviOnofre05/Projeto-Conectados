import 'dart:typed_data';

import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/custom_date_picker.dart';
import 'package:app_conectados/widgets/custom_image_picker.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_selector_input.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../widgets/app_navigation.dart';

class Chamado extends StatefulWidget {
  const Chamado({super.key, this.id});

  final String? id;

  @override
  State<Chamado> createState() => _ChamadoState();
}

class _ChamadoState extends State<Chamado> {
  final _supabase = Supabase.instance.client;
  String? selectedPlace;
  String? selectedUrgency;
  bool isClosed = false;
  XFile? _pickedFile;
  Uint8List? _pickedBytes;
  String? imagemUrl;
  bool _isNew = false;
  final TextEditingController date = TextEditingController();
  final TextEditingController observation = TextEditingController();
  final TextEditingController nrChamado = TextEditingController();

  List<Map> optionsPlace = [];
  List<Map> urgencyLevel = [];

  bool _isLoading = true;
  final ChamadoRepository repository = getIt.get();

  @override
  void initState() {
    super.initState();
    _isNew = widget.id == "Novo Item";
    _loadInitialData();
    if (AuthProvider.instance.hasPermission(1005) && !_isNew) _addVisualizado();
  }

  void _handleImageSelection(XFile file, Uint8List bytes) {
    setState(() {
      _pickedFile = file;
      _pickedBytes = bytes;
    });
  }

  Future<void> _loadInitialData() async {
    try {
      await Future.wait([_loadPlaces(), _loadUrgencyLevels()]);
      if (widget.id?.isNotEmpty == true && widget.id != "Novo Item") {
        await _selectItem(widget.id!);
      }
    } catch (e) {
      if (mounted) {
        CustomPopupAlert.snackBar(
          "Erro ao carregar dados: ${e.toString()}",
          backgroundColor: Colors.red,
          context: context,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadPlaces() async {
    final response = await _supabase.from('lugares').select("id, nome");
    optionsPlace = response;
  }

  Future<void> _loadUrgencyLevels() async {
    final response = await _supabase
        .from('nivel_ocorrencia')
        .select("id, nome");
    urgencyLevel = response;
  }

  Future<void> _selectItem(String id) async {
    if (_isNew) return;

    final response = await _supabase
        .from('chamados')
        .select(
          'id_lugar, id_nivel, data_ocorrido, observacao, nr_chamado, resolvido, imagem_url',
        )
        .eq('id', id)
        .single();

    final data = response;

    setState(() {
      selectedPlace = data['id_lugar'];
      selectedUrgency = data['id_nivel'];
      observation.text = data['observacao'] ?? '';
      date.text = formatDate(str2Date(data['data_ocorrido']), "dd/MM/yyyy");
      nrChamado.text = data['nr_chamado'].toString();
      isClosed = data["resolvido"];
      imagemUrl = data["imagem_url"];
    });
  }

  Future<void> _addChamado() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    if (_isNew) {
      try {
        await repository.add({
          "id_lugar": selectedPlace,
          "id_nivel": selectedUrgency,
          "observacao": observation.text,
          "data_ocorrido": formatDateToBD(date.text),
          "image_file": _pickedFile,
          "image_bytes": _pickedBytes,
        });
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Chamado salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.home);
      } on PostgrestException catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Erro ao salvar: ${e.message}",
          backgroundColor: Colors.red,
          context: context,
        );
      } catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Ocorreu um erro inesperado: ${e.toString()}",
          backgroundColor: Colors.red,
          context: context,
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } else {
      try {
        await repository.update(widget.id!, {
          "id_lugar": selectedPlace,
          "id_nivel": selectedUrgency,
          "observacao": observation.text,
          "data_ocorrido": formatDateToBD(date.text),
          "imagem_url": imagemUrl,
          "image_file": _pickedFile,
          "image_bytes": _pickedBytes,
        });
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Chamado salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.home);
      } on PostgrestException catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Erro ao salvar: ${e.message}",
          backgroundColor: Colors.red,
          context: context,
        );
      } catch (e) {
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Ocorreu um erro inesperado: ${e.toString()}",
          backgroundColor: Colors.red,
          context: context,
        );
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _closeChamado() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await repository.close(widget.id!);
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Chamado fechado com sucesso!",
        backgroundColor: Colors.green,
        context: context,
      );
      context.go(Routes.home);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Erro ao fechar: ${e.message}",
        backgroundColor: Colors.red,
        context: context,
      );
    } catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Ocorreu um erro inesperado: ${e.toString()}",
        backgroundColor: Colors.red,
        context: context,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addVisualizado() async {
    try {
      await repository.addVisualizado(widget.id!);
    } on PostgrestException catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Erro ao visualizar: ${e.message}",
        backgroundColor: Colors.red,
        context: context,
      );
    } catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Ocorreu um erro inesperado: ${e.toString()}",
        backgroundColor: Colors.red,
        context: context,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 800) {
          return _buildDesktopView(context);
        } else {
          return _buildMobileView(context);
        }
      },
    );
  }

  Widget _buildMobileView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0x27002AFF),
        title: Text(
          widget.id == "Novo Item"
              ? "Novo Chamado"
              : isClosed
              ? "Chamado #${nrChamado.text} Fechado"
              : "Editar Chamado #${nrChamado.text}",
        ),
      ),
      body: _isLoading && optionsPlace.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                // spacing: 16, // Assuming spacing property
                children: [
                  const SizedBox(height: 16),
                  CustomSelectorInput(
                    enabled: !isClosed,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    underline: SizedBox(),
                    padding: const EdgeInsets.all(8),
                    value: selectedPlace,
                    hint: const Text("Selecione o local"),
                    isExpanded: true,
                    items: optionsPlace.map((Map option) {
                      return DropdownMenuItem<String>(
                        value: option["id"],
                        child: Text(option["nome"]),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      setState(() {
                        selectedPlace = value!;
                      });
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Divider(),
                  ),
                  CustomSelectorInput(
                    enabled: !isClosed,
                    borderRadius: const BorderRadius.all(Radius.circular(16)),
                    underline: SizedBox(),
                    padding: const EdgeInsets.all(8),
                    value: selectedUrgency,
                    hint: const Text("Selecione a urgência"),
                    isExpanded: true,
                    items: urgencyLevel.map((Map option) {
                      return DropdownMenuItem<String>(
                        value: option["id"],
                        child: Text(option["nome"]),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedUrgency = value!;
                      });
                    },
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Divider(),
                  ),
                  CustomTextInput(
                    enabled: !isClosed,
                    cursorColor: Colors.black,
                    label: "Observação",
                    minLines: 3,
                    maxLines: 15,
                    maxLength: 500,
                    controller: observation,
                  ),
                  const SizedBox(height: 16),
                  CustomDatePicker(
                    enabled: !isClosed,
                    cursorColor: Colors.black,
                    textAlign: TextAlign.left,
                    label: "Quando aconteceu",
                    controller: date,
                    lastDate: DateTime.now(),
                  ),
                  const SizedBox(height: 16),
                  CustomImagePicker(
                    enabled: !isClosed,
                    height: 300,
                    onImageSelected: _handleImageSelection,
                    initialValue: imagemUrl?.isEmpty ?? true ? null : imagemUrl,
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
      bottomNavigationBar: !isClosed
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: widget.id == "Novo Item"
                  ? ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all(
                          const Color(0x27002AFF),
                        ),
                        shape:
                            MaterialStateProperty.all<RoundedRectangleBorder>(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                        minimumSize: MaterialStateProperty.all(
                          const Size(double.infinity, 50),
                        ),
                      ),
                      onPressed: (isClosed || _isLoading) ? null : _addChamado,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              "Salvar",
                              style: TextStyle(color: Colors.black),
                            ),
                    )
                  : Row(
                      // spacing: 16,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all(
                                const Color(0x27002AFF),
                              ),
                              shape:
                                  MaterialStateProperty.all<
                                    RoundedRectangleBorder
                                  >(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                              minimumSize: MaterialStateProperty.all(
                                const Size(double.infinity, 50),
                              ),
                            ),
                            onPressed: (isClosed || _isLoading)
                                ? null
                                : _addChamado,
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.black,
                                  )
                                : const Text(
                                    "Salvar",
                                    style: TextStyle(color: Colors.black),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        if (AuthProvider.instance.hasPermission(1006))
                          Expanded(
                            child: ElevatedButton(
                              style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all(
                                  const Color(0x2700FF59),
                                ),
                                shape:
                                    MaterialStateProperty.all<
                                      RoundedRectangleBorder
                                    >(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                minimumSize: MaterialStateProperty.all(
                                  const Size(double.infinity, 50),
                                ),
                              ),
                              onPressed: (isClosed || _isLoading)
                                  ? null
                                  : _closeChamado,
                              child: _isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.black,
                                    )
                                  : const Text(
                                      "Fechar Chamado",
                                      style: TextStyle(color: Colors.black),
                                    ),
                            ),
                          ),
                      ],
                    ),
            )
          : null,
    );
  }

  Widget _buildDesktopView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0x27002AFF),
        title: Text(
          widget.id == "Novo Item"
              ? "Novo Chamado"
              : isClosed
              ? "Chamado #${nrChamado.text} Fechado"
              : "Editar Chamado #${nrChamado.text}",
        ),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(32),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _isLoading && optionsPlace.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: CustomSelectorInput(
                                  enabled: !isClosed,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(16),
                                  ),
                                  underline: SizedBox(),
                                  padding: const EdgeInsets.all(8),
                                  value: selectedPlace,
                                  hint: const Text("Selecione o local"),
                                  isExpanded: true,
                                  items: optionsPlace.map((Map option) {
                                    return DropdownMenuItem<String>(
                                      value: option["id"],
                                      child: Text(option["nome"]),
                                    );
                                  }).toList(),
                                  onChanged: (String? value) {
                                    setState(() {
                                      selectedPlace = value!;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 32),
                              Expanded(
                                child: CustomSelectorInput(
                                  enabled: !isClosed,
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(16),
                                  ),
                                  underline: SizedBox(),
                                  padding: const EdgeInsets.all(8),
                                  value: selectedUrgency,
                                  hint: const Text("Selecione a urgência"),
                                  isExpanded: true,
                                  items: urgencyLevel.map((Map option) {
                                    return DropdownMenuItem<String>(
                                      value: option["id"],
                                      child: Text(option["nome"]),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      selectedUrgency = value!;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 2,
                                child: CustomTextInput(
                                  enabled: !isClosed,
                                  cursorColor: Colors.black,
                                  label: "Observação",
                                  minLines: 5,
                                  maxLines: 15,
                                  maxLength: 500,
                                  controller: observation,
                                ),
                              ),
                              const SizedBox(width: 32),
                              Expanded(
                                flex: 1,
                                child: Column(
                                  children: [
                                    CustomDatePicker(
                                      enabled: !isClosed,
                                      cursorColor: Colors.black,
                                      textAlign: TextAlign.left,
                                      label: "Quando aconteceu",
                                      controller: date,
                                      lastDate: DateTime.now(),
                                    ),
                                    const SizedBox(height: 24),
                                    if (!isClosed) // Only show buttons if active
                                      Column(
                                        children: [
                                          ElevatedButton(
                                            style: ButtonStyle(
                                              backgroundColor:
                                                  MaterialStateProperty.all(
                                                    const Color(0x27002AFF),
                                                  ),
                                              shape:
                                                  MaterialStateProperty.all<
                                                    RoundedRectangleBorder
                                                  >(
                                                    RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                  ),
                                              minimumSize:
                                                  MaterialStateProperty.all(
                                                    const Size(
                                                      double.infinity,
                                                      50,
                                                    ),
                                                  ),
                                            ),
                                            onPressed: (_isLoading)
                                                ? null
                                                : _addChamado,
                                            child: _isLoading
                                                ? const CircularProgressIndicator(
                                                    color: Colors.black,
                                                  )
                                                : const Text(
                                                    "Salvar",
                                                    style: TextStyle(
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                          ),
                                          const SizedBox(height: 16),
                                          if (widget.id != "Novo Item" &&
                                              AuthProvider.instance
                                                  .hasPermission(1006))
                                            ElevatedButton(
                                              style: ButtonStyle(
                                                backgroundColor:
                                                    MaterialStateProperty.all(
                                                      const Color(0x2700FF59),
                                                    ),
                                                shape:
                                                    MaterialStateProperty.all<
                                                      RoundedRectangleBorder
                                                    >(
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              16,
                                                            ),
                                                      ),
                                                    ),
                                                minimumSize:
                                                    MaterialStateProperty.all(
                                                      const Size(
                                                        double.infinity,
                                                        50,
                                                      ),
                                                    ),
                                              ),
                                              onPressed: (_isLoading)
                                                  ? null
                                                  : _closeChamado,
                                              child: _isLoading
                                                  ? const CircularProgressIndicator(
                                                      color: Colors.black,
                                                    )
                                                  : const Text(
                                                      "Fechar Chamado",
                                                      style: TextStyle(
                                                        color: Colors.black,
                                                      ),
                                                    ),
                                            ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Center(
                            child: CustomImagePicker(
                              enabled: !isClosed,
                              height: 300,
                              onImageSelected: _handleImageSelection,
                              initialValue: imagemUrl?.isEmpty ?? true
                                  ? null
                                  : imagemUrl,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
