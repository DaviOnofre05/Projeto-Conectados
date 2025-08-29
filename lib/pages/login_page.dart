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
  final TextEditingController user = TextEditingController();
  final TextEditingController password = TextEditingController();
  final FirebaseAuth auth = FirebaseAuth.instance;

  bool hidePass = true;
  bool _isLoading = false;

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> login() async {
    // Esconde o teclado
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      await auth.signInWithEmailAndPassword(
        email: user.text.trim(), // Use .trim() para remover espaços
        password: password.text,
      );
      if (!mounted) return;
      context.go(AppRoutes.home);

    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      String errorMessage = "Ocorreu um erro. Tente novamente.";
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage = "Usuário ou senha inválidos.";
      } else if (e.code == 'invalid-email') {
        errorMessage = "O formato do e-mail é inválido.";
      } else if (e.code == 'too-many-requests') {
        errorMessage = "Acesso bloqueado temporariamente. Tente mais tarde.";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void togglePasswordVisibility() {
    setState(() {
      hidePass = !hidePass;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoginModel(
        // Desabilita a função de login durante o carregamento
        onLogin: _isLoading ? null : login,
        isLoading: _isLoading, // Para mostrar um CircularProgressIndicator
        hidePass: hidePass,
        onTogglePassword: togglePasswordVisibility,
        user: user,
        password: password,
      ),
    );
  }
}