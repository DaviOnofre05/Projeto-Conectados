import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PersonPage extends StatefulWidget {
  const PersonPage({super.key, this.idPerson});

  final String? idPerson;

  @override
  State<PersonPage> createState() => _Persontate();
}

class _Persontate extends State<PersonPage> {
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  bool isLoading = false;
  final _supabase = Supabase.instance.client;

  Future<void> _selectPlace() async {
    if (widget.idPerson?.isEmpty ?? true) return;
    try {
      final response = await _supabase
          .from('pessoas')
          .select('email, nome')
          .eq('id', widget.idPerson!)
          .single();
      if (response.isEmpty) return;
      final data = response;
      setState(() {
        name.text = data['nome'];
        email.text = data['email'];
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Erro ao carregar o pessoa"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _selectPlace();
  }

  Future<void> _buGravar(String? name) async {
    if (name?.isEmpty ?? true) return;
    setState(() {
      isLoading = true;
    });
    try {
        final response = await _supabase
            .from("pessoas")
            .update({"nome": name})
            .eq("id", widget.idPerson!);
        setState(() {
          isLoading = false;
        });
        if (response.status != 201 && mounted) return context.go(Routes.peoplesPath());
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      return Navigator.pop(context, true);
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
        title: Text("Adicionar local"),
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
            label: "Nome",
            icon: const Icon(Icons.email_outlined, color: Colors.white70),
            style: const TextStyle(color: Colors.black),
          ),
          CustomTextInput(
            readOnly: true,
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
            controller: email,
            label: "Email",
            icon: const Icon(Icons.email_outlined, color: Colors.white70),
            style: const TextStyle(color: Colors.black),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            width: buttonWidth,
            height: 48,
            child: ElevatedButton(
              onPressed: isLoading ? null : () => _buGravar(name.text),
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
