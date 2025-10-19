import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeopleRepository extends ChangeNotifier {
  List<Map<String, dynamic>> people = [];
  List<Map<String, dynamic>> listGroupPermissions = [];
  String? groupPermission;
  TextEditingController name = TextEditingController();
  TextEditingController email = TextEditingController();

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase.from("pessoas").select("id, nome, email");
    if (response.isEmpty) return;
    people.clear();
    people.addAll(response);
    notifyListeners();
  }

  Future<void> update(String id, String name) async {
    await await _supabase
        .from("pessoas")
        .update({"nome": name, "id_grupo_permissao": groupPermission})
        .eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase.from('pessoas').select().eq('id', id).single();
    name.text = data["nome"];
    email.text = data["email"];
    groupPermission = data["id_grupo_permissao"];
    final response = await _supabase.from("grupo_permissao").select("id, nome");
    listGroupPermissions.addAll(response);
  }
}
