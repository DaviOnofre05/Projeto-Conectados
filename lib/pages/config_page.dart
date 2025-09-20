import 'package:app_conectados/models/list_option_items.dart';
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
  Future<void> _logout() async {
    final _supabase = Supabase.instance.client;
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

  @override
  Widget build(BuildContext context) {
    final List<OptionItem> _myOptions = [
      OptionItem(
        icon: Icons.logout_outlined,
        title: 'Sair da conta',
        onTap: _logout,
      ),
      OptionItem(
        icon: Icons.warning_amber_rounded,
        title: 'Nível de Ocorrência',
        onTap: () => context.go(Routes.urgencyPath()),
      ),
      OptionItem(
        icon: Icons.place_outlined,
        title: 'Lugares',
        onTap: () => context.go(Routes.placesPath()),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: ListOptionItems(options: _myOptions),
    );
  }
}
