import 'package:app_conectados/util/format_things.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UrgencyLevelsRepository extends ChangeNotifier {
  List<Map<String, dynamic>> urgencyLevels = [];
  List<Map<String, dynamic>> orderUrgencyLevels = [];
  TextEditingController name = TextEditingController();
  Color colorSelected = Colors.grey;

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase
        .from("nivel_ocorrencia")
        .select("id, nome, status, prioridade")
        .isFilter("status", true);
    if (response.isEmpty) return;
    urgencyLevels.clear();
    urgencyLevels.addAll(response);
    orderUrgencyLevels.clear();
    orderUrgencyLevels.addAll(response);
    orderUrgencyLevels.sort(
      (a, b) => a["prioridade"].compareTo(b["prioridade"]),
    );
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await _supabase.from("nivel_ocorrencia").delete().eq("id", id);
    await select();
  }

  Future<void> add(String name, Color color) async {
    await _supabase.from("nivel_ocorrencia").insert([
      {"nome": name, "cor": colorToHex(color)},
    ]);
    await select();
  }

  Future<void> update(String id, String name, Color color) async {
    await _supabase
        .from("nivel_ocorrencia")
        .update({"nome": name, "cor": colorToHex(color)})
        .eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase
        .from('nivel_ocorrencia')
        .select()
        .eq('id', id)
        .single();
    name.text = data["nome"];
    colorSelected = data["cor"]?.isNotEmpty == true
        ? hexToColor(data["cor"])
        : Colors.grey;
    notifyListeners();
  }

  Future<void> updateOrder(List<Map<String, dynamic>> list) async {
    final List<Map<String, dynamic>> updates = [];

    for (final i in list) {
      updates.add({'id': i['id'], 'prioridade': i['prioridade']});
    }

    await _supabase.from("nivel_ocorrencia").upsert(updates, onConflict: 'id');
    notifyListeners();
  }
}
