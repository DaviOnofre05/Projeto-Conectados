import 'package:app_conectados/pages/config/settings.dart';
import 'package:app_conectados/pages/login/forgot_password.dart';
import 'package:app_conectados/pages/about/about.dart';

import 'package:app_conectados/pages/chamados/list_chamado.dart';
import 'package:app_conectados/pages/chamados/chamado.dart';
import 'package:app_conectados/pages/login/login.dart';
import 'package:app_conectados/pages/lugares/place.dart';
import 'package:app_conectados/pages/pessoas/list_person.dart';
import 'package:app_conectados/pages/perfil_permissao/permission.dart';
import 'package:app_conectados/pages/perfil_permissao/list_permission.dart';
import 'package:app_conectados/pages/pessoas/person.dart';
import 'package:app_conectados/pages/lugares/list_place.dart';
import 'package:app_conectados/pages/login/splash.dart';
import 'package:app_conectados/pages/login/update_password.dart';
import 'package:app_conectados/pages/niveis_ocorrencia/list_urgency_level.dart';
import 'package:app_conectados/pages/niveis_ocorrencia/urgency_level.dart';
import 'package:app_conectados/util/auth_provider.dart';
import 'package:app_conectados/widgets/nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class Routes {
  static const splash = '/';
  static const login = '/login';
  static const forgetPass = '/forget-password';
  static const updatePass = '/update-password';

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

  static String personPath([String? id = "Nova Pessoa"]) =>
      '$config/$people/person/$id';

  //Permission
  static const permissions = 'permissions';
  static String permissionsPath() => '$config/$permissions';
  static const permission = 'permission/:id';
  static String permissionPath([String? id = "Novo Perfil"]) =>
      '$config/$permissions/permission/$id';

  //About
  static const about = 'about';
  static String aboutPath() => '$config/$about';
}

final router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: Routes.splash,
  debugLogDiagnostics: true,
  refreshListenable: AuthProvider.instance,
  redirect: (BuildContext context, GoRouterState state) async {
    // <-- ADICIONE O ASYNC AQUI
    final authProvider = AuthProvider.instance;
    final bool isLoading = authProvider.isLoading;
    final bool isAuthenticated = authProvider.isAuthenticated;
    final String location = state.matchedLocation;

    if (isLoading) {
      return location == Routes.splash ? null : Routes.splash;
    }

    final unauthenticatedRoutes = [Routes.login, Routes.forgetPass];

    final isGoingToUnauthenticatedRoute = unauthenticatedRoutes.contains(
      location,
    );
    final isSplash = location == Routes.splash;

    if (!isAuthenticated) {
      return isGoingToUnauthenticatedRoute ? null : Routes.login;
    }

    if (isAuthenticated) {
      if (isSplash || isGoingToUnauthenticatedRoute) {
        final isFirstLogin = await authProvider.checkFirstLogin(context);

        if (isFirstLogin) {
          return Routes.updatePass;
        }
        authProvider.updateLastLogin();
        return Routes.home;
      }
    }
    return null;
  },

  routes: <RouteBase>[
    GoRoute(path: Routes.splash, builder: (context, state) => const Splash()),
    GoRoute(path: Routes.login, builder: (context, state) => const Login()),
    GoRoute(
      path: Routes.forgetPass,
      builder: (context, state) => const ForgotPassword(),
    ),
    GoRoute(
      path: Routes.updatePass,
      builder: (context, state) => const UpdatePassword(),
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
              builder: (context, state) => const ListChamado(),
              routes: <RouteBase>[
                GoRoute(
                  path: Routes.item,
                  builder: (BuildContext context, GoRouterState state) {
                    final String id = state.pathParameters['id']!;
                    return Chamado(id: id);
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
              builder: (context, state) => const Settings(),
              routes: [
                GoRoute(
                  path: Routes.places,
                  builder: (BuildContext context, GoRouterState state) {
                    return ListPlace();
                  },
                  routes: <RouteBase>[
                    GoRoute(
                      path: Routes.place,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        return Place(idPlace: id);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.urgency,
                  builder: (BuildContext context, GoRouterState state) {
                    return ListUrgencyLevel();
                  },
                  routes: [
                    GoRoute(
                      path: Routes.urgencyLevel,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        return UrgencyLevel(idUrgencyLevel: id);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.people,
                  builder: (BuildContext context, GoRouterState state) {
                    return ListPeople();
                  },
                  routes: [
                    GoRoute(
                      path: Routes.person,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        final String perfil =
                            (state.extra as String?) ?? 'false';

                        return Person(idPerson: id, perfil: perfil);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.permissions,
                  builder: (BuildContext context, GoRouterState state) {
                    return ListPermissions();
                  },
                  routes: [
                    GoRoute(
                      path: Routes.permission,
                      builder: (BuildContext context, GoRouterState state) {
                        final String id = state.pathParameters['id']!;
                        return Permission(idProfile: id);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: Routes.about,
                  builder: (BuildContext context, GoRouterState state) {
                    return const AboutPage();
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
