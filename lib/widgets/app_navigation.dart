import 'package:app_conectados/pages/forgot_password_page.dart';
import 'package:app_conectados/pages/place_page.dart';
import 'package:app_conectados/pages/register_page.dart';
import 'package:app_conectados/pages/config_page.dart';
import 'package:app_conectados/pages/home_page.dart';
import 'package:app_conectados/pages/login_page.dart';
import 'package:app_conectados/pages/splash_page.dart';
import 'package:app_conectados/pages/update_password_page.dart';
import 'package:app_conectados/widgets/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AppRoutes {
  static const login = "/login";
  static const splash = "/";
  static const home = "/home";
  static const config = "/config";
  static const register = "/login/register";
  static const forgotPass = "/login/forgot_pass";
  static const updatePass = "/login/forgot_pass/update_pass";
  static const places = "/places";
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
      final supabase = Supabase.instance.client;
      final session = supabase.auth.currentSession;
      final unauthenticatedRoutes = [
        AppRoutes.login,
        AppRoutes.register,
        AppRoutes.splash,
        AppRoutes.forgotPass,
      ];

      final isGoingToUnauthenticatedRoute = unauthenticatedRoutes.contains(
        redirect.matchedLocation,
      );
      if (session == null && !isGoingToUnauthenticatedRoute) {
        return AppRoutes.login;
      }
      if (session != null &&
          (redirect.matchedLocation == AppRoutes.login ||
              redirect.matchedLocation == AppRoutes.register)) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) {
          return const SplashPage();
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) {
          return const LoginPage();
        },
        routes: [
          GoRoute(
            path: AppRoutes.forgotPass,
            builder: (context, state) {
              return const ForgotPasswordPage();
            },
            routes: [
              GoRoute(
                path: AppRoutes.updatePass,
                builder: (context, state) {
                  return const UpdatePasswordPage();
                },
              ),
            ],
          ),
          GoRoute(
            path: AppRoutes.register,
            builder: (context, state) {
              return const RegisterPage();
            },
          ),
        ],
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
                routes: [

                ],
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
                routes: [
                  GoRoute(
                    path: AppRoutes.places,
                    builder: (context, state) {
                      return const PlacePage();
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
