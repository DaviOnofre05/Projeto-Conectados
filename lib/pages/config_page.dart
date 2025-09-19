import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  final _supabase = Supabase.instance.client;

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
      if (!mounted) return;
      context.go(Routes.login);
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  Future<void> lugar() async {
    context.go(Routes.placesPath());
  }

  Future<void> nivelOcorrencia() async {
    context.go(Routes.urgencyPath());
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        children: [
          Text("Config"),
          TextButton(child: Text("Logout"), onPressed: () => logout()),
          TextButton(child: Text("lugar"), onPressed: () => lugar()),
          TextButton(child: Text("Nivel de urgencia"), onPressed: () => nivelOcorrencia()),
        ],
      ),
    );
  }
}
