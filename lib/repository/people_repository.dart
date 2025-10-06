import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeopleRepository extends ChangeNotifier {
  List<Map<String, dynamic>> people = [];
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();
  bool admin = false;

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase
        .from("pessoas")
        .select("id, nome, admin, email");
    if (response.isEmpty) return;
    people.clear();
    people.addAll(response);
    notifyListeners();
  }

  Future<void> update(String id, String name, bool admin) async {
    await await _supabase
        .from("pessoas")
        .update({"nome": name, "admin": admin})
        .eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase
        .from('pessoas')
        .select()
        .eq('id',id)
        .single();
    name.text = data["nome"];
    email.text = data["email"];
    admin = data["admin"];
  }
}
