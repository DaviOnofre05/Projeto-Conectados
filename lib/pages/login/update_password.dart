import 'package:app_conectados/models/update_password_model.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UpdatePassword extends StatefulWidget {
  const UpdatePassword({super.key});

  @override
  State<UpdatePassword> createState() => _UpdatePasswordState();
}

class _UpdatePasswordState extends State<UpdatePassword> {
  final password = TextEditingController();
  final passwordCopy = TextEditingController();
  final _supabase = Supabase.instance.client;
  bool hidePass = true;

  bool _isLoading = false;

  @override
  void dispose() {
    password.dispose();
    passwordCopy.dispose();
    super.dispose();
  }

  Future<void> _requestPasswordReset() async {
    FocusScope.of(context).unfocus();

    if (password.text.isEmpty || passwordCopy.text.isEmpty) {
      CustomPopupAlert.snackBar(
        "Por favor, preencha a senha e a confirmação de senha.",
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
      await _supabase.auth.updateUser(UserAttributes(password: password.text));
      if (!mounted) return;
      CustomPopupAlert.snackBar(
        "Senha atualizada com sucesso!",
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
          constraints: const BoxConstraints(maxWidth: 400),
          child: UpdatePasswordModel(
            onUpdate: _requestPasswordReset,
            isLoading: _isLoading,
            hidePass: true,
            onTogglePassword: () {},
            password: password,
            passwordCopy: passwordCopy,
          ),
        ),
      ),
    );
  }
}
