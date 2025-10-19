import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/list_option_items.dart';
import 'package:app_conectados/repository/permissions_repository.dart';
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

  final PermissionsRepository permissionsRepository = getIt.get();

  Future<void> _logout() async {
    context.go(Routes.login);
    await AuthProvider.instance.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
        backgroundColor: const Color(0x27002AFF),
      ),
      body: ListenableBuilder(
        listenable: permissionsRepository,
        builder: (context, _) {
          AuthProvider.instance.getListPermissions();
          final List<OptionItem> _myOptions = [
            OptionItem(
              icon: Icons.logout_outlined,
              title: 'Sair da conta',
              onTap: _logout,
            ),
            if (AuthProvider.instance.hasPermission(1002))
              OptionItem(
                icon: Icons.warning_amber_rounded,
                title: 'Nível de Ocorrência',
                onTap: () => context.go(Routes.urgencyPath()),
              ),
            if (AuthProvider.instance.hasPermission(1001))
              OptionItem(
                icon: Icons.place_outlined,
                title: 'Lugares',
                onTap: () => context.go(Routes.placesPath()),
              ),
            if (AuthProvider.instance.hasPermission(1003))
              OptionItem(
                icon: Icons.person_2_outlined,
                title: 'Pessoas',
                onTap: () => context.go(Routes.peoplePath()),
              ),
            if (AuthProvider.instance.hasPermission(1004))
              OptionItem(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Perfil de Permissões',
                onTap: () => context.go(Routes.permissionsPath()),
              ),
          ];
          return ListOptionItems(options: _myOptions);
        },
      ),
    );
  }
}
