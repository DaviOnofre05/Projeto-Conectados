import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';

class tetse extends StatefulWidget {
  const tetse({super.key});

  @override
  State<tetse> createState() => _tetseState();
}

class _tetseState extends State<tetse> {
  TextEditingController usuario = TextEditingController();
  TextEditingController senha = TextEditingController();
  bool mostraSenha = false;
  late double widthButton = MediaQuery.of(context).size.width * 0.3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomTextInput(controller: usuario, label: "Usuario"),
          CustomTextInput(
            label: "Senha",
            controller: senha,
            obscureText: mostraSenha,
            onChanged: (_) {
              setState(() {
                widthButton = senha.text.isEmpty ? MediaQuery.of(context).size.width * 0.3 : MediaQuery.of(context).size.width * 0.7;
              });
            },
            icon: IconButton(
              icon: Icon(mostraSenha ? Icons.visibility : Icons.visibility_off),
              onPressed: () {
                setState(() {
                  mostraSenha = !mostraSenha;
                });
              },
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: widthButton,
            child: ElevatedButton(
              onPressed: senha.text.isEmpty ? null : () {},
              style: ButtonStyle(
                shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),
              child: Text("Login"),
            ),
          ),
        ],
      ),
    );
  }
}
