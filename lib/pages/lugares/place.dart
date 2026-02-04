import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/places_repository.dart';
import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Place extends StatefulWidget {
  const Place({super.key, this.idPlace});

  final String? idPlace;

  @override
  State<Place> createState() => _PlaceState();
}

class _PlaceState extends State<Place> {
  bool isLoading = false;
  bool _isNew = false;

  final PlacesRepository repository = getIt.get();

  Future<void> _add(String? name) async {
    if (name?.isEmpty ?? true) return;
    setState(() {
      isLoading = true;
    });
    if (_isNew) {
      try {
        await repository.add(name!);
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Lugar salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.placesPath());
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
        await repository.update(widget.idPlace!, name!);
        if (!mounted) return;
        CustomPopupAlert.snackBar(
          "Lugar salvo com sucesso!",
          backgroundColor: Colors.green,
          context: context,
        );
        context.go(Routes.placesPath());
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
      await repository.selectId(widget.idPlace!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erro ao carregar o local"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _isNew = widget.idPlace == "Novo Lugar";
    _select();
  }

  @override
  void dispose() {
    super.dispose();
    repository.name.clear();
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
        title: const Text("Adicionar local"),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomTextInput(controller: repository.name, label: "Nome do local"),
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
        title: const Text("Adicionar local"),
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
                  CustomTextInput(
                    controller: repository.name,
                    label: "Nome do local",
                    padding: EdgeInsets
                        .zero, // Remove logic padding if possible, or adjust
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
