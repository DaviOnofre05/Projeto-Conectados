import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<dynamic> _listPermissions = [];

  AuthProvider._() {
    _supabase.auth.onAuthStateChange.listen((data) {
      notifyListeners();
    });
  }

  static final AuthProvider instance = AuthProvider._();

  bool get isAuthenticated {
    final session = _supabase.auth.currentSession;
    return session != null;
  }

  bool hasPermission(dynamic idPermission) {
    return _listPermissions.contains(idPermission);
  }

  Future<void> getListPermissions() async {
    final idGrupoPermissao = await _supabase
        .from('pessoas')
        .select('id_grupo_permissao')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    final permission = await _supabase
        .from('rel_grupo_permissao')
        .select('permissoes(id_permissao)')
        .eq('id_grupo_permissao', idGrupoPermissao["id_grupo_permissao"]);
    _listPermissions = permission
        .map((e) => e["permissoes"]["id_permissao"])
        .toList();
  }

  Future<bool> login(
    BuildContext context,
    String email,
    String password,
  ) async {
    try {
      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      getListPermissions();
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      if (!context.mounted) return false;
      CustomPopupAlert.snackBar(
        e.message,
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return false;
    } catch (e) {
      if (!context.mounted) return false;
      CustomPopupAlert.snackBar(
        "Ocorreu um erro inesperado. Tente novamente.",
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      _listPermissions = [];
      await _supabase.auth.signOut();
      notifyListeners();
    } on AuthException catch (e) {}
  }
}
