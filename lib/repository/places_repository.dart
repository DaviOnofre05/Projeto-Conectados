import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PlacesRepository extends ChangeNotifier {
  List<Map<String, dynamic>> places = [];
  TextEditingController name = TextEditingController();

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase
        .from("lugares")
        .select("id, nome, status")
        .isFilter("status", true);
    if (response.isEmpty) return;
    places.clear();
    places.addAll(response);
    notifyListeners();
  }

  Future<void> delete(String id) async {
    await _supabase.from("lugares").delete().eq("id", id);
    await select();
  }

  Future<void> add(String name) async {
    await _supabase.from("lugares").insert([
      {"nome": name},
    ]);
    await select();
  }

  Future<void> update(String id, String name) async {
    await await _supabase
        .from("lugares")
        .update({"nome": name})
        .eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase
        .from('lugares')
        .select()
        .eq('id',id)
        .single();
    name.text = data["nome"];
  }
}
