import 'package:app_conectados/pages/config_page.dart';
import 'package:app_conectados/pages/forgot_password_page.dart';
import 'package:app_conectados/pages/home_page.dart';
import 'package:app_conectados/pages/item_page.dart';
import 'package:app_conectados/pages/login_page.dart';
import 'package:app_conectados/pages/new_place_page.dart';
import 'package:app_conectados/pages/new_urgency_level_page.dart';
import 'package:app_conectados/pages/people_page.dart';
import 'package:app_conectados/pages/permission_page.dart';
import 'package:app_conectados/pages/permissions_page.dart';
import 'package:app_conectados/pages/person_page.dart';
import 'package:app_conectados/pages/places_page.dart';
import 'package:app_conectados/pages/register_page.dart';
import 'package:app_conectados/pages/splash_page.dart';
import 'package:app_conectados/pages/update_password_page.dart';
import 'package:app_conectados/pages/urgency_levels_page.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/util/user_preferences.dart';
import 'package:app_conectados/widgets/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const forgetPass = '/forget-password';
  static const updatePass = '/update-password';
  static const register = '/register';

  static const home = '/home';
  static const item = 'item/:id';

  static String itemPath([String? id = "Novo Item"]) => '$home/item/$id';

  static const config = '/config';

  //Places
  static const places = 'places';
  static String placesPath() => '$config/$places';
  static const place = 'place/:id';
  static String placePath([String? id = "Novo Lugar"]) =>
      '$config/$places/place/$id';

  //Urgency
  static const urgency = 'urgency-levels';
  static String urgencyPath() => '$config/$urgency';
  static const urgencyLevel = 'level/:id';
  static String urgencyLevelPath([String? id = "Novo Nível"]) =>
      '$config/$urgency/level/$id';

  //People
  static const people = 'people';
  static String peoplePath() => '$config/$people';
  static const person = 'person/:id';

  static String personPath([String? id]) => '$config/$people/person/$id';

  //Permission
  static const permissions = 'permissions';
  static String permissionsPath() => '$config/$permissions';
  static const permission = 'permission/:id';
  static String permissionPath([String? id = "Novo Perfil"]) =>
      '$config/$permissions/permission/$id';
}

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: Routes.splash,
  debugLogDiagnostics: true,
  refreshListenable: AuthProvider.instance,
  redirect: (BuildContext context, GoRouterState state) {
    final authProvider = AuthProvider.instance;
    final bool isLoading = authProvider.isLoading;
    final bool isAuthenticated = authProvider.isAuthenticated;
    final String location = state.matchedLocation;

    if (isLoading) {
      return location == Routes.splash ? null : Routes.splash;
    }

    final unauthenticatedRoutes = [
      Routes.login,
      Routes.forgetPass,
      Routes.register,
    ];

    final isGoingToUnauthenticatedRoute = unauthenticatedRoutes.contains(
      location,
    );
    final isSplash = location == Routes.splash;

    if (!isAuthenticated) {
      return isGoingToUnauthenticatedRoute ? null : Routes.login;
    }

    if (isAuthenticated) {
      if (isSplash || isGoingToUnauthenticatedRoute) {
        return Routes.home;
      }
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
      path: Routes.updatePass,
      builder: (context, state) => const UpdatePasswordPage(),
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
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const HomePage(),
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
        StatefulShellBranch(
          routes: <RouteBase>[
            GoRoute(
              path: Routes.config,
              builder: (context, state) => const ConfigPage(),
              routes: [
                GoRoute(
                  path: Routes.places,
                  builder: (BuildContext context, GoRouterState state) {
                    return PlacePage();
                  },
                  routes: <RouteBase>[
                    GoRoute(
                      path: Routes.place,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        return NewPlacePage(idPlace: id);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.urgency,
                  builder: (BuildContext context, GoRouterState state) {
                    return UrgencyLevelsPage();
                  },
                  routes: [
                    GoRoute(
                      path: Routes.urgencyLevel,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        return NewUrgencyLevels(idUrgencyLevel: id);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.people,
                  builder: (BuildContext context, GoRouterState state) {
                    return PeoplePage();
                  },
                  routes: [
                    GoRoute(
                      path: Routes.person,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        final String perfil =
                            (state.extra as String?) ?? 'false';

                        return PersonPage(idPerson: id, perfil: perfil);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.permissions,
                  builder: (BuildContext context, GoRouterState state) {
                    return PermissionsPage();
                  },
                  routes: [
                    GoRoute(
                      path: Routes.permission,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        return PermissionPage(idProfile: id);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
