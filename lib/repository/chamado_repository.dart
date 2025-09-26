import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChamadoRepository extends ChangeNotifier {
  final List<Map<String, dynamic>> listaChamadosAbertos = [];
  final List<Map<String, dynamic>> listaChamadosFechados = [];

  final _supabase = Supabase.instance.client;

  Future<void> loadChamados() async {
    final response = await _supabase
        .from("chamados")
        .select(
          "id"
          ", resolvido"
          ", data_ocorrido"
          ", nr_chamado"
          ", lugares(nome)"
          ", pessoas(nome)"
          ", nivel_ocorrencia(nome)",
        );
    if (response.isEmpty) return;
    listaChamadosAbertos.clear();
    listaChamadosFechados.clear();
    listaChamadosAbertos.addAll(
      response.where((e) => e["resolvido"] == false).toList(),
    );
    listaChamadosFechados.addAll(
      response.where((e) => e["resolvido"] == true).toList(),
    );
    notifyListeners();
  }

  Future<void> closeChamado(String id) async {
    await _supabase.from('chamados').update({'resolvido': true}).eq("id", id);
    await loadChamados();
  }

  Future<void> addChamado(Map<String, dynamic> data) async {
    final id_autor = await _supabase
        .from('pessoas')
        .select('id')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();

    await _supabase.from('chamados').insert({
      'id_autor': id_autor['id'],
      'id_lugar': data["id_lugar"],
      'id_nivel': data["id_nivel"],
      'observacao': data["observacao"],
      'data_ocorrido': data["data_ocorrido"],
    });
  }

  Future<void> updateChamado(String id, Map<String, dynamic> data) async {
    await _supabase
        .from('chamados')
        .update({
          'id_lugar': data["id_lugar"],
          'id_nivel': data["id_nivel"],
          'observacao': data["observacao"],
          'data_ocorrido': data["data_ocorrido"],
        })
        .eq("id", id);
  }
}
