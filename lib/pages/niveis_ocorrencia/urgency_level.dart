import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/urgency_levels_repository.dart';
import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UrgencyLevel extends StatefulWidget {
  const UrgencyLevel({super.key, this.idUrgencyLevel});

  final String? idUrgencyLevel;

  @override
  State<UrgencyLevel> createState() => _UrgencyLevelState();
}

class _UrgencyLevelState extends State<UrgencyLevel> {
  bool isLoading = false;
  bool _isNew = false;

  final UrgencyLevelsRepository repository = getIt.get();

  Future<void> _add(String? name) async {
    if (name?.isEmpty ?? true) return;
    setState(() {
      isLoading = true;
    });
    if (_isNew) {
      try {
        await repository.add(name!, repository.colorSelected);
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Nível salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.urgencyPath());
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
            isLoading = false;
          });
        }
      }
    } else {
      try {
        await repository.update(
          widget.idUrgencyLevel!,
          name!,
          repository.colorSelected,
        );
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Nível salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.urgencyPath());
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
            isLoading = false;
          });
        }
      }
    }
  }

  Future<void> _select() async {
    if (_isNew) return;
    try {
      await repository.selectId(widget.idUrgencyLevel!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erro ao carregar o nível"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) {
        Color tempColor = repository.colorSelected;

        return AlertDialog(
          title: const Text('Escolher cor'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: repository.colorSelected,
              onColorChanged: (color) {
                tempColor = color;
              },
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  repository.colorSelected = tempColor;
                });
                Navigator.pop(context);
              },
              child: const Text('Selecionar'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _isNew = widget.idUrgencyLevel == "Novo Nível";
    _select();
  }

  @override
  void dispose() {
    super.dispose();
    repository.name.clear();
    repository.colorSelected = Colors.grey;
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
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = repository.name.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Adicionar nível"),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomTextInput(controller: repository.name, label: "Nome do nível"),
          Padding(
            padding: const EdgeInsets.all(32).copyWith(top: 16),
            child: ListenableBuilder(
              listenable: repository,
              builder: (context, _) {
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: repository.colorSelected,
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    title: const Text('Cor'),
                    subtitle: Text(colorToHex(repository.colorSelected)),
                    trailing: const Icon(Icons.color_lens),
                    onTap: _showColorPicker,
                  ),
                );
              },
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: buttonWidth,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _add(repository.name.text),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                backgroundColor: Colors.white.withOpacityValue(0.7),
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
              ),
              child: isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    )
                  : const Text(
                      "Gravar",
                      style: TextStyle(fontSize: 16, color: Color(0xFF2148C0)),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopView(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Adicionar nível"),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          padding: const EdgeInsets.all(32),
          child: Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min, // Wrap content height
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CustomTextInput(
                          controller: repository.name,
                          label: "Nome do nível",
                          padding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(width: 32),
                      Expanded(
                        child: ListenableBuilder(
                          listenable: repository,
                          builder: (context, _) {
                            return Card(
                              margin: EdgeInsets.zero, // Remove logic margin
                              child: ListTile(
                                leading: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: repository.colorSelected,
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                title: const Text('Cor'),
                                subtitle: Text(
                                  colorToHex(repository.colorSelected),
                                ),
                                trailing: const Icon(Icons.color_lens),
                                onTap: _showColorPicker,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 0,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 200,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isLoading
                            ? null
                            : () => _add(repository.name.text),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          backgroundColor: Colors.white.withOpacityValue(0.7),
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                ),
                              )
                            : const Text(
                                "Gravar",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF2148C0),
                                ),
                              ),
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
  }
}
