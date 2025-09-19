import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/widgets/custom_date_picker.dart';
import 'package:app_conectados/widgets/custom_image_picker.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_selector_input.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ItemPage extends StatefulWidget {
  const ItemPage({super.key, this.id, this.isClosed = false});

  final String? id;
  final bool isClosed;

  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  final _supabase = Supabase.instance.client;
  String? selectedPlace;
  String? selectedUrgency;
  final TextEditingController date = TextEditingController();
  final TextEditingController observation = TextEditingController();
  final TextEditingController nrChamado = TextEditingController();

  List<Map<String, dynamic>> optionsPlace = [];
  List<Map<String, dynamic>> urgencyLevel = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      await Future.wait([_loadPlaces(), _loadUrgencyLevels()]);
      if (widget.id?.isNotEmpty == true) {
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
    final response = await _supabase
        .from('chamados')
        .select('id_lugar, id_nivel, data_ocorrido, observacao, nr_chamado')
        .eq('id', id)
        .single();

    final data = response;

    selectedPlace = data['id_lugar'];
    selectedUrgency = data['id_nivel'];
    observation.text = data['observacao'] ?? '';
    date.text = formatDate(str2Date(data['data_ocorrido']), "dd/MM/yyyy");
    nrChamado.text = data['nr_chamado'].toString();
  }

  Future<void> _addChamado() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    if (widget.id?.isEmpty ?? true) {
      try {
        final id_autor = await _supabase
            .from('pessoas')
            .select('id')
            .eq('id_auth', _supabase.auth.currentUser!.id)
            .single();

        await _supabase.from('chamados').insert({
          'id_autor': id_autor['id'],
          'id_lugar': selectedPlace,
          'id_nivel': selectedUrgency,
          'observacao': observation.text,
          'data_ocorrido': formatDateToBD(date.text),
        });

        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Chamado salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        Navigator.pop(context, true);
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
        await _supabase
            .from('chamados')
            .update({
              'id_lugar': selectedPlace,
              'id_nivel': selectedUrgency,
              'observacao': observation.text,
              'data_ocorrido': formatDateToBD(date.text),
            })
            .eq("id", widget.id!);

        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Chamado salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        Navigator.pop(context, true);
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
      await _supabase
          .from('chamados')
          .update({'resolvido': true})
          .eq("id", widget.id!);

      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Chamado fechado com sucesso!",
        backgroundColor: Colors.green,
        context: context,
      );
      Navigator.pop(context, true);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0x27002AFF),
        title: Text(
          widget.id == null
              ? "Novo Chamado"
              : widget.isClosed == true
              ? "Chamado #${nrChamado.text} Fechado"
              : "Editar Chamado #${nrChamado.text}",
        ),
      ),
      body: _isLoading && optionsPlace.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  CustomSelectorInput(
                    enabled: widget.isClosed == false,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                    underline: SizedBox(),
                    padding: EdgeInsets.all(8),
                    value: selectedPlace,
                    hint: Text("Selecione o local"),
                    isExpanded: true,
                    items: optionsPlace.map((Map<String, dynamic> option) {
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
                  Divider(),
                  CustomSelectorInput(
                    enabled: widget.isClosed == false,
                    borderRadius: BorderRadius.all(Radius.circular(16)),
                    underline: SizedBox(),
                    padding: EdgeInsets.all(8),
                    value: selectedUrgency,
                    hint: Text("Selecione a urgência"),
                    isExpanded: true,
                    items: urgencyLevel.map((Map<String, dynamic> option) {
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
                  const Divider(),
                  CustomTextInput(
                    enabled: widget.isClosed == false,
                    cursorColor: Colors.black,
                    label: "Observação",
                    minLines: 3,
                    maxLines: 15,
                    maxLength: 500,
                    controller: observation,
                  ),
                  const SizedBox(height: 16), // Melhor espaçamento
                  CustomDatePicker(
                    enabled: widget.isClosed == false,
                    cursorColor: Colors.black,
                    textAlign: TextAlign.left,
                    label: "Quando aconteceu",
                    controller: date,
                  ),
                  const SizedBox(height: 16),
                  CustomImagePicker(
                    enabled: widget.isClosed == false,
                    height: 300,
                  ),
                ],
              ),
            ),
      bottomNavigationBar: widget.isClosed == false
          ? Padding(
              padding: const EdgeInsets.all(8.0),
              child: widget.id == null
                  ? ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.all(
                          const Color(0x27002AFF),
                        ),
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        minimumSize: WidgetStateProperty.all(
                          const Size(double.infinity, 50),
                        ),
                      ),
                      onPressed: (widget.isClosed == true || _isLoading)
                          ? null
                          : _addChamado,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text(
                              "Salvar",
                              style: TextStyle(color: Colors.black),
                            ),
                    )
                  : Row(
                      spacing: 16,
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(
                                const Color(0x27002AFF),
                              ),
                              shape:
                                  WidgetStateProperty.all<
                                    RoundedRectangleBorder
                                  >(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                              minimumSize: WidgetStateProperty.all(
                                const Size(double.infinity, 50),
                              ),
                            ),
                            onPressed: (widget.isClosed == true || _isLoading)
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
                        Expanded(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.all(
                                const Color(0x2700FF59),
                              ),
                              shape:
                                  WidgetStateProperty.all<
                                    RoundedRectangleBorder
                                  >(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                              minimumSize: WidgetStateProperty.all(
                                const Size(double.infinity, 50),
                              ),
                            ),
                            onPressed: (widget.isClosed == true || _isLoading)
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
}
