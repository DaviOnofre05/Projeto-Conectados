import 'package:app_conectados/pages/config_page.dart';
import 'package:app_conectados/pages/home_page.dart';
import 'package:app_conectados/pages/login_page.dart';
import 'package:app_conectados/pages/splash_page.dart';
import 'package:app_conectados/widgets/nav_bar.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';

abstract class AppRoutes {
  static const login = "/pages/login_page";
  static const splash = "/pages/splash_page";
  static const home = "/pages/home_page";
  static const config = "/pages/config_page";
}

class AppNavigation {
  AppNavigation._();
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _rootNavigatorHome = GlobalKey<NavigatorState>(
    debugLabel: "ShellHome",
  );
  static final _rootNavigatorConfig = GlobalKey<NavigatorState>(
    debugLabel: "ShellConfig",
  );

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    navigatorKey: _rootNavigatorKey,
    redirect: (context, redirect) async {
      if (redirect.matchedLocation == AppRoutes.login) return null;
      final auth = FirebaseAuth.instance;
      if (auth.currentUser == null) {
        return AppRoutes.login;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) {
          return SplashPage();
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) {
          return LoginPage();
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return NavBar(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            navigatorKey: _rootNavigatorHome,
            routes: [
              GoRoute(
                path: AppRoutes.home,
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
                path: AppRoutes.config,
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
