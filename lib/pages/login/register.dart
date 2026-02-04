import 'package:app_conectados/models/register_model.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final TextEditingController user = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController password = TextEditingController();
  final TextEditingController passwordCopy = TextEditingController();
  final _supabase = Supabase.instance.client;

  bool hidePass = true;
  bool _isLoading = false;

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    passwordCopy.dispose();
    super.dispose();
  }

  Future<void> register() async {
    FocusScope.of(context).unfocus();

    if (user.text.isEmpty ||
        password.text.isEmpty ||
        passwordCopy.text.isEmpty) {
      CustomPopupAlert.snackBar(
        "Por favor, preencha e-mail e senha.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return;
    }

    if (password.text != passwordCopy.text) {
      CustomPopupAlert.snackBar(
        "As senhas não coincidem.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final response = await _supabase.auth.signUp(
        email: user.text.trim(),
        password: password.text.trim(),
      );

      if (mounted && response.user != null) {
        String? id = response.user?.id;
        await _supabase.from('pessoas').insert({
          'nome': name.text.trim(),
          'id_auth': id,
          'email': user.text.trim(),
        });
        if (mounted) {
          context.go(Routes.home);
          CustomPopupAlert.snackBar(
            "Usuário cadastrado com sucesso!",
            backgroundColor: Colors.green,
            context: context,
          );
        }
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        e.message,
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
    } catch (e) {
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Ocorreu um erro inesperado. Tente novamente.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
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
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          child: RegisterModel(
            onLogin: _isLoading ? null : register,
            isLoading: _isLoading,
            hidePass: hidePass,
            onTogglePassword: togglePasswordVisibility,
            user: user,
            name: name,
            password: password,
            passwordCopy: passwordCopy,
          ),
        ),
      ),
    );
  }
}
