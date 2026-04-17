import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/login_model.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/user_preferences.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController user = TextEditingController();
  final TextEditingController password = TextEditingController();

  bool hidePass = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getUser.then((value) => user.text = value);
    password.text = DefaultSettings.defaultPassword;
  }

  @override
  void dispose() {
    user.dispose();
    password.dispose();
    super.dispose();
  }

  Future<String> get _getUser async {
    final emailSalvo = await UserPreferences.getEmail;
    if (emailSalvo?.isEmpty ?? true) {
      return DefaultSettings.defaultUser;
    }
    return emailSalvo!;
  }

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    if (user.text.isEmpty || password.text.isEmpty) {
      CustomPopupAlert.snackBar(
        "Por favor, preencha e-mail e senha.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return;
    }
    setState(() {
      _isLoading = true;
    });
    final route = await AuthProvider.instance.login(
      context,
      user.text,
      password.text,
    );
    if (!mounted || route == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }
    context.go(route);
    setState(() {
      _isLoading = false;
    });
    return;
  }

  void forgotPassword() {
    context.go(Routes.forgetPass);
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
      ),
    );
  }
}
