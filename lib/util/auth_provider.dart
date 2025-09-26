import 'package:app_conectados/widgets/custom_popup_alert.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final _supabase = Supabase.instance.client;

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

  Future<bool> get adminPerson async {
    final admin = await _supabase
        .from('pessoas')
        .select('admin')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    return admin["admin"];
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
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      CustomPopupAlert.snackBar(
        e.message,
        backgroundColor: Theme.of(context).colorScheme.error,
        context: context,
      );
      return false;
    } catch (e) {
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
      await _supabase.auth.signOut();
      notifyListeners();
    } on AuthException catch (e) {
      // Handle logout error if necessary
      debugPrint('Logout error: ${e.message}');
    }
  }
}
