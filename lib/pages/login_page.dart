import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_text_input.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController usuario = TextEditingController();
  TextEditingController senha = TextEditingController();
  final auth = FirebaseAuth.instance;
  bool mostraSenha = false;
  late double widthButton = MediaQuery.of(context).size.width * 0.3;

  void login() async {
    try {
      await auth.signInWithEmailAndPassword(
        email: usuario.text,
        password: senha.text,
      );
      if (!mounted) return;
      context.go(AppRoutes.home);
    } catch (_) {
      //
    }
  }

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
              onPressed: senha.text.isEmpty ? null : () => login(),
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
