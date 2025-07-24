import 'package:app_conectados/models/login_model.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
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
  bool ocultarSenha = true;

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
    return LoginModel(
      onLogin: () => login(),
      ocultarSenha: ocultarSenha,
      usuario: usuario,
      senha: senha,
    );
  }
}
