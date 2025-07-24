import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:flutter/material.dart';

class LoginModel extends StatefulWidget {
  final Function() onLogin;
  bool ocultarSenha;
  final TextEditingController usuario;
  final TextEditingController senha;

  LoginModel({
    super.key,
    required this.onLogin,
    required this.ocultarSenha,
    required this.usuario,
    required this.senha,
  });

  @override
  State<LoginModel> createState() => _LoginModelState();
}

class _LoginModelState extends State<LoginModel> {
  late double widthButton = MediaQuery.of(context).size.width * 0.3;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomTextInput(controller: widget.usuario, label: "Usuario"),
          CustomTextInput(
            label: "Senha",
            controller: widget.senha,
            obscureText: widget.ocultarSenha,
            onChanged: (_) {
              setState(() {
                widthButton = widget.senha.text.isEmpty
                    ? MediaQuery.of(context).size.width * 0.3
                    : MediaQuery.of(context).size.width * 0.7;
              });
            },
            icon: IconButton(
              icon: Icon(
                widget.ocultarSenha ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  widget.ocultarSenha = !widget.ocultarSenha;
                });
              },
            ),
          ),
          SizedBox(height: 20),
          SizedBox(
            width: widthButton,
            child: ElevatedButton(
              onPressed: widget.senha.text.isEmpty ? null : widget.onLogin,
              style: ButtonStyle(
                shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                    ),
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
