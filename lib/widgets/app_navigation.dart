import 'package:app_conectados/pages/config_page.dart';
import 'package:app_conectados/pages/forgot_password_page.dart';
import 'package:app_conectados/pages/home_page.dart';
import 'package:app_conectados/pages/item_page.dart';
import 'package:app_conectados/pages/login_page.dart';
import 'package:app_conectados/pages/place_page.dart';
import 'package:app_conectados/pages/register_page.dart';
import 'package:app_conectados/pages/splash_page.dart';
import 'package:app_conectados/pages/urgency_levels_page.dart';
import 'package:app_conectados/widgets/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const forgetPass = '/forget-password';
  static const register = '/register';

  // Rotas internas (autenticadas)
  static const home = '/home';
  static const config = '/config';
  static const places = 'places';

  static String placesPath() => '$config/$places';
  static const urgency = 'urgency-levels';

  static String urgencyPath() => '$config/$urgency';
  static const item = '/item/:id';

  static String itemPath(int id) => '$home/item/$id';
}

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: Routes.splash,
  debugLogDiagnostics: true,

  redirect: (BuildContext context, GoRouterState state) async {
    final session = Supabase.instance.client.auth.currentSession;

    final unauthenticatedRoutes = [
      Routes.login,
      Routes.splash,
      Routes.forgetPass,
      Routes.register,
    ];

    final isGoingToUnauthenticatedRoute = unauthenticatedRoutes.contains(
      state.matchedLocation,
    );

    if (session == null && !isGoingToUnauthenticatedRoute) {
      return Routes.login;
    }

    if (session != null && isGoingToUnauthenticatedRoute) {
      return Routes.home;
    }

    return null;
  },

  routes: <RouteBase>[
    GoRoute(
      path: Routes.splash,
      builder: (context, state) => const SplashPage(),
    ),
    GoRoute(path: Routes.login, builder: (context, state) => const LoginPage()),
    GoRoute(
      path: Routes.forgetPass,
      builder: (context, state) => const ForgotPasswordPage(),
    ),
    GoRoute(
      path: Routes.register,
      builder: (context, state) => const RegisterPage(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return NavBar(navigationShell: navigationShell);
      },
      branches: <StatefulShellBranch>[
        // --- Aba HOME ---
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const HomePage(),
              // Sua tela principal
              routes: <RouteBase>[
                GoRoute(
                  path: Routes.item,
                  builder: (BuildContext context, GoRouterState state) {
                    final String id = state.pathParameters['id']!;
                    return ItemPage(id: id);
                  },
                ),
              ],
            ),
          ],
        ),

        // --- Aba CONFIG ---
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: Routes.config,
              builder: (context, state) => const ConfigPage(),
              // Sua tela de configurações
              routes: [
                GoRoute(
                  path: Routes.places,
                  builder: (BuildContext context, GoRouterState state) {
                    return PlacePage();
                  },
                ),
                GoRoute(
                  path: Routes.urgency,
                  builder: (BuildContext context, GoRouterState state) {
                    return UrgencyLevelsPage();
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
