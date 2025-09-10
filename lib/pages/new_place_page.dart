import 'package:app_conectados/util/color_extensions.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NewPlacePage extends StatefulWidget {
  const NewPlacePage({super.key, required this.isEdit, this.idPlace});

  final bool isEdit;
  final String? idPlace;

  @override
  State<NewPlacePage> createState() => _NewPlacePageState();
}

class _NewPlacePageState extends State<NewPlacePage> {
  TextEditingController name = TextEditingController();
  bool isLoading = false;
  final supabase = Supabase.instance.client;

  Future<bool> _buGravar() async {
    if (name.text.isEmpty) return false;
    try {
      if (!widget.isEdit) {
        final response = await supabase.from("lugares").insert([
          {"nome": name.text},
        ]);
        if (response.status != 201) return false;
        return true;
      } else {
        final response = await supabase.from("lugares").update({
          "nome": name.text,
        }).eq("id", widget.idPlace!);
        if (response.status != 201) return false;
        return true;
      }
    } catch (e) {
      return false;
    }
  }

  void onGravar() async {
    setState(() {
      isLoading = true;
    });
    bool success = await _buGravar();
    setState(() {
      isLoading = false;
    });
    Navigator.pop(context, success);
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
      body: Center(
        child: Column(
          children: [
            CustomTextInput(
              hasBorder: true,
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade400, width: 1.0),
                borderRadius: BorderRadius.circular(8.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Colors.white, width: 2.0),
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
              floatingLabelStyle: const TextStyle(color: Colors.white),
              controller: name,
              label: "Nome do local",
              icon: const Icon(Icons.email_outlined, color: Colors.white70),
              style: const TextStyle(color: Colors.white),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              width: buttonWidth,
              height: 48,
              child: ElevatedButton(
                onPressed: isLoading ? null : onGravar,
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
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF2148C0),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
