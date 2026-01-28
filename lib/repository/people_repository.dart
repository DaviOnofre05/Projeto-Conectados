import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PeopleRepository extends ChangeNotifier {
  List<Map> people = [];
  List<Map> listGroupPermissions = [];
  String? groupPermission;
  final name = TextEditingController();
  final email = TextEditingController();
  final status = TextEditingController();

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase.from("pessoas").select("id, nome, email");
    if (response.isEmpty) return;
    people.clear();
    people.addAll(response);
    notifyListeners();
  }

  Future<void> update(String id) async {
    await await _supabase
        .from("pessoas")
        .update({
          "nome": name.text,
          "id_grupo_permissao": groupPermission,
          "id_status": status.text,
        })
        .eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase.from('pessoas').select().eq('id', id).single();
    name.text = data["nome"];
    email.text = data["email"];
    status.text = data["id_status"];
    groupPermission = data["id_grupo_permissao"];
    final response = await _supabase.from("grupo_permissao").select("id, nome");
    listGroupPermissions.addAll(response);
  }
}
