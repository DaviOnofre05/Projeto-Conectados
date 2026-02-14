import 'package:app_conectados/config.dart';
import 'package:app_conectados/models/list_option_items.dart';
import 'package:app_conectados/repository/permissions_repository.dart';
import 'package:app_conectados/widgets/app_navigation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../util/auth_provider.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  bool admin = false;

  final PermissionsRepository permissionsRepository = getIt.get();

  Future<void> _logout() async {
    context.go(Routes.login);
    await AuthProvider.instance.logout(context);
  }

  Future<void> _onRefresh() async {
    await AuthProvider.instance.getListPermissions();
    setState(() {});
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'perfil':
        context.go(
          Routes.personPath(AuthProvider.instance.userId.text),
          extra: 'true',
        );
        break;
      case 'sair':
        _logout();
        break;
      case 'sobre':
        context.go(Routes.aboutPath());
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    AuthProvider.instance.getListPermissions();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        toolbarHeight: 120,
        backgroundColor: const Color(0xFF2196F3),
        elevation: 0,
        flexibleSpace: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Configurações",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24.0, top: 24.0),
            child: PopupMenuButton<String>(
              onSelected: _handleMenuSelection,
              tooltip: 'Menu de Opções',
              offset: const Offset(0, 40),
              itemBuilder: (BuildContext context) => [
                PopupMenuItem<String>(
                  value: 'perfil',
                  child: Text(AuthProvider.instance.userName.text),
                ),
                const PopupMenuItem<String>(
                  value: 'sobre',
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.black54),
                      SizedBox(width: 10),
                      Text('Sobre'),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'sair',
                  child: Row(
                    children: [
                      Icon(Icons.logout, color: Colors.black54),
                      SizedBox(width: 10),
                      Text('Sair'),
                    ],
                  ),
                ),
              ],
              child: const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Color(0xFF2196F3), size: 24),
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListenableBuilder(
              listenable: permissionsRepository,
              builder: (context, _) {
                final List<OptionItem> myOptions = [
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
                if (myOptions.isEmpty) {
                  return _onListEmpty(message: "Nenhuma ação disponível!");
                }
                return ListOptionItems(options: myOptions);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _onListEmpty({String message = "Nenhum resultado encontrado."}) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 44),
                Text(
                  message,
                  style: const TextStyle(fontSize: 20, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
