import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChamadoRepository extends ChangeNotifier {
  final List<Map<String, dynamic>> listaChamadosAbertos = [];
  final List<Map<String, dynamic>> listaChamadosFechados = [];

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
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
    for (var i in response.where((e) => e["resolvido"] == true).toList()) {
      final res = await _supabase
          .from('rel_pessoa_chamado_resolvido')
          .select('pessoas(nome)')
          .eq('id_chamado', i['id'])
          .maybeSingle();
      final newMap = Map<String, dynamic>.from(i);
      newMap['pessoa_fechado'] = res?['pessoas']['nome'];
      listaChamadosFechados.add(newMap);
    }
    notifyListeners();
  }

  Future<void> close(String id) async {
    final id_person_close = await _supabase
        .from('pessoas')
        .select('id')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    await _supabase.from('chamados').update({'resolvido': true}).eq("id", id);
    await _supabase.from('rel_pessoa_chamado_resolvido').insert({
      'id_chamado': id,
      'id_pessoa': id_person_close['id'],
    });
    await select();
  }

  Future<void> add(Map<String, dynamic> data) async {
    final id_autor = await _supabase
        .from('pessoas')
        .select('id')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    print("autor:$id_autor");
    print(" data $data");
    await _supabase.from('chamados').insert({
      'id_autor': id_autor['id'],
      'id_lugar': data["id_lugar"],
      'id_nivel': data["id_nivel"],
      'observacao': data["observacao"],
      'data_ocorrido': data["data_ocorrido"],
    });
    await select();
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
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
