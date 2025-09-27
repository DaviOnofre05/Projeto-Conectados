import 'package:app_conectados/config.dart';
import 'package:app_conectados/repository/urgency_levels_repository.dart';
import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NewUrgencyLevels extends StatefulWidget {
  const NewUrgencyLevels({super.key, this.idUrgencyLevel});

  final String? idUrgencyLevel;

  @override
  State<NewUrgencyLevels> createState() => _NewUrgencyLevelsState();
}

class _NewUrgencyLevelsState extends State<NewUrgencyLevels> {
  final _supabase = Supabase.instance.client;
  TextEditingController name = TextEditingController();
  bool isLoading = false;

  final UrgencyLevelsRepository repository = getIt.get();

  Future<void> _add(String? name) async {
    if (name?.isEmpty ?? true) return;
    setState(() {
      isLoading = true;
    });
    if (widget.idUrgencyLevel?.isEmpty ??
        true && widget.idUrgencyLevel == "Novo Nível") {
      try {
        await repository.add(name!);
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
        await repository.update(widget.idUrgencyLevel!, name!);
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
    if (widget.idUrgencyLevel?.isEmpty ?? true) return;
    try {
      final response = await _supabase
          .from('nivel_ocorrencia')
          .select()
          .eq('id', widget.idUrgencyLevel!)
          .single();
      if (response.isEmpty) return;
      final data = response;
      setState(() {
        name.text = data['nome'];
      });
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
    if (widget.idUrgencyLevel != "Novo Nível") {
      _select();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = name.text.isNotEmpty
        ? screenWidth * 0.7
        : screenWidth * 0.3;

    return Scaffold(
      appBar: AppBar(
        title: Text("Adicionar nível"),
        backgroundColor: Color(0x27002AFF),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CustomTextInput(
            cursorColor: Colors.black,
            hasBorder: true,
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey.shade400, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.grey, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: Colors.red, width: 2.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            labelStyle: TextStyle(
              color: Colors.white.withOpacityValue(0.7),
              fontWeight: FontWeight.w500,
            ),
            floatingLabelStyle: const TextStyle(color: Colors.black),
            controller: name,
            label: "Nome do local",
            icon: const Icon(Icons.email_outlined, color: Colors.white70),
            style: const TextStyle(color: Colors.black),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: buttonWidth,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _add(name.text),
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
}
