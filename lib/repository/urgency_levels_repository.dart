import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UrgencyLevelsRepository extends ChangeNotifier {
  List<Map<String, dynamic>> urgencyLevels = [];
  TextEditingController name = TextEditingController();

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase
        .from("nivel_ocorrencia")
        .select("id, nome, status")
        .isFilter("status", true);
    if (response.isEmpty) return;
    urgencyLevels.clear();
    urgencyLevels.addAll(response);
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await _supabase.from("nivel_ocorrencia").delete().eq("id", id);
    await select();
  }

  Future<void> add(String name) async {
    await _supabase.from("nivel_ocorrencia").insert([
      {"nome": name},
    ]);
    await select();
  }

  Future<void> update(String id, String name) async {
    await _supabase
        .from("nivel_ocorrencia")
        .update({"nome": name})
        .eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase
        .from('nivel_ocorrencia')
        .select()
        .eq('id',id)
        .single();
    name.text = data["nome"];
  }
}
