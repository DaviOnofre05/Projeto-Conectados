import 'package:app_conectados/util/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PermissionsRepository extends ChangeNotifier {
  List<Map> permissions = [];
  List<Map> listPermissions = [];
  TextEditingController name = TextEditingController();

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase.from("grupo_permissao").select("id, nome");
    if (response.isEmpty) return;
    permissions.clear();
    permissions.addAll(response);
    await AuthProvider.instance.getListPermissions();
    notifyListeners();
  }

  Future<void> update(String id, String name) async {
    await await _supabase
        .from("grupo_permissao")
        .update({"nome": name})
        .eq("id", id);
    await select();
  }

  Future<void> delete(String id) async {
    await _supabase.from("grupo_permissao").delete().eq("id", id);
    await select();
  }

  Future<void> selectId(String id) async {
    final data = await _supabase
        .from('grupo_permissao')
        .select()
        .eq('id', id)
        .single();
    name.text = data["nome"];
    final allPermissions = await _supabase
        .from('permissoes')
        .select('id, nome');
    final selectedPermissions = await _supabase
        .from('rel_grupo_permissao')
        .select('permissoes(id, nome)')
        .eq('id_grupo_permissao', id);
    final Set<String> selectedIds = selectedPermissions
        .map((item) => item['permissoes']['id'] as String)
        .toSet();
    listPermissions.addAll(
      allPermissions.map((e) {
        final String id = e['id'] as String;
        final String nome = e['nome'] as String;
        final bool isSelected = selectedIds.contains(id);
        return {'id': id, 'nome': nome, 'selecionado': isSelected};
      }),
    );
  }

  Future<void> updatePermissions(
    String idGroup,
    List<String> selectedIds,
  ) async {
    await _supabase
        .from('rel_grupo_permissao')
        .delete()
        .eq('id_grupo_permissao', idGroup);
    final List<Map> inserts = selectedIds.map((idPermission) {
      return {'id_grupo_permissao': idGroup, 'id_permissao': idPermission};
    }).toList();
    if (inserts.isNotEmpty) {
      await _supabase.from('rel_grupo_permissao').insert(inserts);
    }
    await select();
    notifyListeners();
  }

  Future<Map> add(String name) async {
    final res = await _supabase
        .from("grupo_permissao")
        .insert({"nome": name})
        .select("id")
        .single();
    await select();
    return res;
  }

  Future<void> addPermissions(String idGroup, List<String> selectedIds) async {
    await _supabase
        .from('rel_grupo_permissao')
        .delete()
        .eq('id_grupo_permissao', idGroup);
    final List<Map> inserts = selectedIds.map((idPermission) {
      return {'id_grupo_permissao': idGroup, 'id_permissao': idPermission};
    }).toList();
    if (inserts.isNotEmpty) {
      await _supabase.from('rel_grupo_permissao').insert(inserts);
    }
    await select();
    notifyListeners();
  }

  Future<void> selectNewPermissions() async {
    listPermissions.clear();
    final allPermissions = await _supabase
        .from('permissoes')
        .select('id, nome');
    listPermissions.addAll(
      allPermissions.map((e) {
        final String id = e['id'] as String;
        final String nome = e['nome'] as String;
        return {'id': id, 'nome': nome, 'selecionado': false};
      }),
    );
  }
}
