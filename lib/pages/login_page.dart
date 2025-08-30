import 'package:app_conectados/models/login_model.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController user = TextEditingController();
  final TextEditingController password = TextEditingController();
  final supabase = Supabase.instance.client;

  // Gerenciador de gestos para o botão de registro
  late TapGestureRecognizer _registerRecognizer;

  bool hidePass = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Inicializa o gerenciador e define sua ação de toque
    _registerRecognizer = TapGestureRecognizer()..onTap = register;
  }

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    // Descarta o gerenciador para evitar vazamentos de memória
    _registerRecognizer.dispose();
    super.dispose();
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    if (user.text.isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Por favor, preencha e-mail e senha."),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await supabase.auth.signInWithPassword(
        email: user.text.trim(),
        password: password.text.trim(),
      );

      if (mounted && response.user != null) {
        context.go(AppRoutes.home);
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Ocorreu um erro inesperado. Tente novamente."),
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

  void forgotPassword() {
    context.go(AppRoutes.forgotPass);
  }

  void register() {
    context.go(AppRoutes.register);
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
        onLogin: _isLoading ? null : login,
        isLoading: _isLoading,
        hidePass: hidePass,
        onTogglePassword: togglePasswordVisibility,
        user: user,
        password: password,
        onForgotPassword: forgotPassword,
        registerRecognizer: _registerRecognizer,
      ),
    );
  }
}

