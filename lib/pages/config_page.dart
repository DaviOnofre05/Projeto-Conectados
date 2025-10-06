import 'package:app_conectados/models/list_option_items.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../util/auth_provider.dart';

class ConfigPage extends StatefulWidget {
  const ConfigPage({super.key});

  @override
  State<ConfigPage> createState() => _ConfigPageState();
}

class _ConfigPageState extends State<ConfigPage> {
  bool admin = false;

  Future<void> _logout() async {
    context.go(Routes.login);
    await AuthProvider.instance.logout();
  }

  @override
  void initState() {
    super.initState();
    AuthProvider.instance.adminPerson.then(
      (value) => setState(() {
        admin = value;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<OptionItem> _myOptions = [
      OptionItem(
        icon: Icons.logout_outlined,
        title: 'Sair da conta',
        onTap: _logout,
      ),
      if (admin) ...[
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
        OptionItem(
          icon: Icons.place_outlined,
          title: 'Pessoas Admins',
          onTap: () => context.go(Routes.peoplePath()),
        ),
      ],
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
