import 'dart:typed_data';

import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/chamado_repository.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/custom_date_picker.dart';
import 'package:app_conectados/widgets/custom_image_picker.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_text_area.dart';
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
  String? authorName;
  final TextEditingController date = TextEditingController();
  final TextEditingController observation = TextEditingController();
  final TextEditingController nrChamado = TextEditingController();

  List<Map<String, dynamic>> optionsPlace = [];
  List<Map<String, dynamic>> urgencyLevel = [];

  bool _isLoading = true;
  final ChamadoRepository repository = getIt.get();
  bool _hasChanges = false;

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
      _hasChanges = true;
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
    optionsPlace = List<Map<String, dynamic>>.from(response);
  }

  Future<void> _loadUrgencyLevels() async {
    final response = await _supabase
        .from('nivel_ocorrencia')
        .select("id, nome, cor");
    urgencyLevel = List<Map<String, dynamic>>.from(response);
  }

  Future<void> _selectItem(String id) async {
    if (_isNew) return;

    final response = await _supabase
        .from('chamados')
        .select(
          'id_lugar, id_nivel, data_ocorrido, observacao, nr_chamado, resolvido, imagem_url, pessoas(nome)',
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
      authorName = data['pessoas']?['nome'];
    });
  }

  Future<void> _addChamado() async {
    if (_isLoading) return;

    if (selectedUrgency == null || selectedPlace == null || date.text.isEmpty) {
      CustomPopupAlert.snackBar(
        "Por favor, preencha todos os campos obrigatórios (Nível, Lugar e Data).",
        backgroundColor: Colors.red,
        context: context,
      );
      return;
    }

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

  Future<bool> _showExitConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text(
          'Você fez alterações que não foram salvas. Deseja realmente sair?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sair sem salvar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleBackNavigation() async {
    if (_hasChanges) {
      final confirm = await _showExitConfirmationDialog();
      if (!confirm) return;
    }
    if (mounted) {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackNavigation();
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return _buildDesktopView(context);
          } else {
            return _buildMobileView(context);
          }
        },
      ),
    );
  }

  Widget _buildMobileView(BuildContext context) {
    final urgency = urgencyLevel.firstWhere(
      (element) => element['id'] == selectedUrgency,
      orElse: () => <String, dynamic>{'nome': 'Desconhecido', 'cor': '#000000'},
    );

    Color urgencyColor = Colors.grey;
    try {
      if (urgency['cor'] != null) {
        urgencyColor = Color(
          int.parse(urgency['cor'].toString().replaceAll('#', '0xFF')),
        );
      }
    } catch (_) {}

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        title: const Text(
          "Detalhes do Chamado",
          style: TextStyle(color: Colors.white, fontWeight: .bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _handleBackNavigation,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const .all(24),
              child: Column(
                crossAxisAlignment: .start,
                mainAxisSize: .min,
                children: [
                  Text(
                    "Chamado #${_isNew ? "Novo" : nrChamado.text}",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: .bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Nível de Ocorrência",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: .bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const .symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: urgencyColor.withValues(alpha: 0.2),
                      borderRadius: .circular(20),
                      border: Border.all(
                        color: urgencyColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                        hoverColor: Colors.transparent,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedUrgency,
                          isDense: true,
                          focusColor: Colors.transparent,
                          icon: Icon(
                            Icons.keyboard_arrow_down,
                            color: urgencyColor,
                          ),
                          hint: const Text("Selecione a urgência"),
                          borderRadius: .circular(16),
                          items: urgencyLevel.map((
                            Map<String, dynamic> option,
                          ) {
                            Color itemColor = hexToColor(
                              option['cor']?.toString() ?? "",
                            ).darken(0.35);
                            return DropdownMenuItem<String>(
                              value: option["id"],
                              child: Text(
                                option["nome"],
                                style: TextStyle(
                                  color: itemColor,
                                  fontWeight: .bold,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (String? value) {
                            setState(() {
                              selectedUrgency = value;
                              _hasChanges = true;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Descrição",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: .bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomTextArea(
                    controller: observation,
                    enabled: !isClosed,
                    hint: "Insira a descrição...",
                    onChanged: (value) {
                      setState(() {
                        observation.text = value;
                        _hasChanges = true;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Quando aconteceu",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: .bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  CustomDatePicker(
                    padding: .zero,
                    enabled: !isClosed,
                    cursorColor: Colors.black,
                    textAlign: TextAlign.left,
                    hint: "Selecione a data",
                    controller: date,
                    lastDate: DateTime.now(),
                    onChanged: (value) {
                      setState(() {
                        _hasChanges = true;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Lugar",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: .bold,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 50,
                    padding: const .symmetric(horizontal: 16, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: .circular(12),
                      border: Border.all(color: const Color(0xFFBBDEFB)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: Colors.blue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedPlace,
                              isDense: true,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.blue,
                              ),
                              hint: const Text("Selecione o local"),
                              borderRadius: .circular(16),
                              items: optionsPlace.map((
                                Map<String, dynamic> option,
                              ) {
                                return DropdownMenuItem<String>(
                                  value: option["id"],
                                  child: Text(
                                    option["nome"],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.black87,
                                      fontWeight: .w500,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? value) {
                                setState(() {
                                  selectedPlace = value;
                                  _hasChanges = true;
                                });
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  CustomImagePicker(
                    padding: .zero,
                    enabled: !isClosed,
                    height: 200,
                    onImageSelected: _handleImageSelection,
                    initialValue: imagemUrl?.isEmpty ?? true ? null : imagemUrl,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isClosed ? null : _addChamado,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              _isNew
                                  ? "Adicionar Chamado"
                                  : "Salvar Alterações",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: .bold,
                              ),
                            ),
                    ),
                  ),
                  if (!_isNew) ...[
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton(
                        onPressed:
                            (!isClosed &&
                                AuthProvider.instance.hasPermission(1006))
                            ? _closeChamado
                            : null,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Colors.grey,
                            width: 0.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: .circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.black,
                              )
                            : Text(
                                "Fechar Chamado",
                                style: TextStyle(
                                  color: Colors.black87,
                                  fontSize: 16,
                                  fontWeight: .bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildDesktopView(BuildContext context) {
    final urgency = urgencyLevel.firstWhere(
      (element) => element['id'] == selectedUrgency,
      orElse: () => <String, dynamic>{'nome': 'Desconhecido', 'cor': '#000000'},
    );

    Color urgencyColor = Colors.grey;
    try {
      if (urgency['cor'] != null) {
        urgencyColor = Color(
          int.parse(urgency['cor'].toString().replaceAll('#', '0xFF')),
        );
      }
    } catch (_) {}

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2196F3),
        title: const Text(
          "Detalhes do Chamado",
          style: TextStyle(color: Colors.white, fontWeight: .bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: _handleBackNavigation,
          ),
        ],
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const .all(32),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: .circular(16)),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const .all(32),
                    child: Column(
                      crossAxisAlignment: .start,
                      mainAxisSize: .min,
                      children: [
                        Text(
                          "Chamado #${_isNew ? "Novo" : nrChamado.text}",
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: .bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Nível de Ocorrência",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: .bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const .symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: urgencyColor.withValues(alpha: 0.2),
                            borderRadius: .circular(20),
                            border: Border.all(
                              color: urgencyColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              hoverColor: Colors.transparent,
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                value: selectedUrgency,
                                isDense: true,
                                focusColor: Colors.transparent,
                                icon: Icon(
                                  Icons.keyboard_arrow_down,
                                  color: urgencyColor,
                                ),
                                hint: const Text("Selecione a urgência"),
                                borderRadius: .circular(16),
                                items: urgencyLevel.map((
                                  Map<String, dynamic> option,
                                ) {
                                  Color itemColor = hexToColor(
                                    option['cor']?.toString() ?? "",
                                  ).darken(0.35);
                                  return DropdownMenuItem<String>(
                                    value: option["id"],
                                    child: Text(
                                      option["nome"],
                                      style: TextStyle(
                                        color: itemColor,
                                        fontWeight: .bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (String? value) {
                                  setState(() {
                                    selectedUrgency = value;
                                    _hasChanges = true;
                                  });
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Descrição",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: .bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        CustomTextArea(
                          controller: observation,
                          enabled: !isClosed,
                          hint: "Insira a descrição...",
                          onChanged: (value) {
                            setState(() {
                              observation.text = value;
                              _hasChanges = true;
                            });
                          },
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Quando aconteceu",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: .bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        CustomDatePicker(
                          padding: const .all(8),
                          enabled: !isClosed,
                          cursorColor: Colors.black,
                          textAlign: TextAlign.left,
                          hint: "Selecione a data",
                          controller: date,
                          lastDate: DateTime.now(),
                          onChanged: (value) {
                            setState(() {
                              _hasChanges = true;
                            });
                          },
                        ),
                        const SizedBox(height: 32),
                        const Text(
                          "Lugar",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: .bold,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          height: 50,
                          padding: const .symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3F2FD),
                            borderRadius: .circular(12),
                            border: Border.all(color: const Color(0xFFBBDEFB)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedPlace,
                                    isDense: true,
                                    icon: const Icon(
                                      Icons.keyboard_arrow_down,
                                      color: Colors.blue,
                                    ),
                                    hint: const Text("Selecione o local"),
                                    borderRadius: .circular(16),
                                    items: optionsPlace.map((
                                      Map<String, dynamic> option,
                                    ) {
                                      return DropdownMenuItem<String>(
                                        value: option["id"],
                                        child: Text(
                                          option["nome"],
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: Colors.black87,
                                            fontWeight: .w500,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (String? value) {
                                      setState(() {
                                        selectedPlace = value;
                                        _hasChanges = true;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                        Center(
                          child: CustomImagePicker(
                            padding: const .all(8),
                            enabled: !isClosed,
                            height: 300,
                            onImageSelected: _handleImageSelection,
                            initialValue: imagemUrl?.isEmpty ?? true
                                ? null
                                : imagemUrl,
                          ),
                        ),
                        const SizedBox(height: 48),
                        Row(
                          children: [
                            Expanded(
                              child: SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: isClosed ? null : _addChamado,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2196F3),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: .circular(12),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: _isLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                      : Text(
                                          _isNew
                                              ? "Adicionar Chamado"
                                              : "Salvar Alterações",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: .bold,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                            if (!_isNew) ...[
                              const SizedBox(width: 24),
                              Expanded(
                                child: SizedBox(
                                  height: 50,
                                  child: OutlinedButton(
                                    onPressed:
                                        (!isClosed &&
                                            AuthProvider.instance.hasPermission(
                                              1006,
                                            ))
                                        ? _closeChamado
                                        : null,
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Colors.grey,
                                        width: 0.5,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: .circular(12),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? const CircularProgressIndicator(
                                            color: Colors.black,
                                          )
                                        : const Text(
                                            "Fechar Chamado",
                                            style: TextStyle(
                                              color: Colors.black87,
                                              fontSize: 16,
                                              fontWeight: .bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
