import 'package:app_conectados/pages/config_page.dart';
import 'package:app_conectados/pages/home_page.dart';
import 'package:app_conectados/widgets/nav_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

class AppNavigation {
  AppNavigation._();

  static String initRoute = '/pages/home_page';
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _rootNavigatorHome = GlobalKey<NavigatorState>(debugLabel: "ShellHome");
  static final _rootNavigatorConfig = GlobalKey<NavigatorState>(debugLabel: "ShellConfig");

  static final GoRouter router = GoRouter(
    initialLocation: initRoute,
    navigatorKey: _rootNavigatorKey,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NavBar(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            navigatorKey: _rootNavigatorHome,
            routes: [
              GoRoute(
                path: '/pages/home_page',
                name: "Home",
                builder: (context, state) {
                  return HomePage(key: state.pageKey);
                },
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _rootNavigatorConfig,
            routes: [
              GoRoute(
                path: '/pages/config_page',
                name: "Configs",
                builder: (context, state) {
                  return ConfigPage(key: state.pageKey);
                },
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
