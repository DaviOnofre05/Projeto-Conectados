import 'package:app_conectados/util/format_things.dart';
import 'package:app_conectados/util/user_preferences.dart';
import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;
  List<dynamic> _listPermissions = [];
  TextEditingController userName = TextEditingController();
  TextEditingController userId = TextEditingController();
  bool isLoading = true;

  AuthProvider._() {
    _supabase.auth.onAuthStateChange.listen((data) async {
      
      final String? userId = await UserPreferences.getUserId;
      if (data.event == AuthChangeEvent.signedIn && !userId.isNullOrEmpty()) {
        loadUserData();
      }
      if (data.event == AuthChangeEvent.signedOut) {
        _clearLocalData();
      }
      if (data.event == AuthChangeEvent.tokenRefreshed) {
        checkSessionIntegrity();
      }
      Future.microtask(() {
        notifyListeners();
      });
      init();
    });
  }

  static final AuthProvider instance = AuthProvider._();

  bool get isAuthenticated => _supabase.auth.currentSession != null;

  bool hasPermission(dynamic idPermission) {
    return _listPermissions.contains(idPermission);
  }

  Future<void> _getUser() async {
    final _user = await _supabase.from('pessoas').select('*').eq('id_auth', _supabase.auth.currentUser!.id).single();
    userName.text = _user['nome'];
    userId.text = _user['id'];
  }

  Future<void> _verificaEmail(String email) async {
    final emailSalvo = await UserPreferences.getEmail;
    if (email == emailSalvo) {
      return;
    }
    await UserPreferences.saveEmail(email);
  }

   Future<void> _verificaUserId(String id) async {
    final saveId = await UserPreferences.getUserId;
    if (id == saveId) {
      return;
    }
    await UserPreferences.saveUserId(id);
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
    _listPermissions = permission.map((e) => e["permissoes"]["id_permissao"]).toList();
  }

  Future<bool> login(BuildContext context, String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(email: email.trim(), password: password);
      await loadUserData();
      getListPermissions();
      notifyListeners();
      _getUser();
      _verificaEmail(email);
      _verificaUserId(AuthProvider.instance.userId.text);
      return true;
    } on AuthException catch (e) {
      if (!context.mounted) return false;
      CustomPopupAlert.snackBar(e.message, backgroundColor: Theme.of(context).colorScheme.error, context: context);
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

  Future<void> logout([BuildContext? context]) async {
    try {
      _listPermissions = [];
      userName.clear();
      await _supabase.auth.signOut();
      notifyListeners();
    } on AuthException catch (e) {
      if (context == null) return;
      if (!context.mounted) return;
      CustomPopupAlert.snackBar(e.message, backgroundColor: Colors.red, context: context);
    }
  }

  Future<void> init() async {
    isLoading = true;
    notifyListeners();

    await checkSessionIntegrity();
    await Future.delayed(const Duration(milliseconds: 50));

    isLoading = false;
    Future.microtask(() {
      isLoading = false;
      notifyListeners();
    });
  }

  void _clearLocalData() {
    _listPermissions = [];
    userName.clear();
    userId.clear();
  }

  Future<void> loadUserData() async {
    if (!isAuthenticated) return;
    try {
      await Future.wait([getListPermissions(), _getUser()]);
      Future.microtask(() => notifyListeners());
    } catch (e) {
      await logout();
    }
  }

  Future<void> checkSessionIntegrity() async {
    if (isAuthenticated && (userName.text.isEmpty || _listPermissions.isEmpty)) {
      await loadUserData();
    }
  }
}
