import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {

  void goHome() async {
    Future.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      context.go(AppRoutes.home);
    });
  }

  @override
  void initState() {
    super.initState();
    goHome();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
