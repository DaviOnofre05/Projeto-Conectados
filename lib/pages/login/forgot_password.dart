import 'package:app_conectados/models/forgot_password_model.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  final email = TextEditingController();
  final _supabase = Supabase.instance.client;
  final String _urlApp = "https://conectados-ad74f.web.app";

  bool _isLoading = false;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> _requestPasswordReset() async {
    FocusScope.of(context).unfocus();

    if (email.text.isEmpty) {
      CustomPopupAlert.snackBar(
        "Por favor, preencha o e-mail.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _supabase.auth.resetPasswordForEmail(
        email.text.trim(),
        redirectTo: _urlApp,
      );
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Um link de redefinição de senha foi enviado para o e-mail fornecido.",
        backgroundColor: Theme.of(context).colorScheme.primary,
        context: context,
      );
      context.go(Routes.login);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          child: ForgotPasswordModel(
            onSend: _requestPasswordReset,
            isLoading: _isLoading,
            email: email,
          ),
        ),
      ),
    );
  }
}
