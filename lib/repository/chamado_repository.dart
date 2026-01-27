import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as p;

class ChamadoRepository extends ChangeNotifier {
  List<Map<String, dynamic>> listaChamadosAbertos = [];
  List<Map<String, dynamic>> listaChamadosFechados = [];

  RealtimeChannel? _channel;
  bool get isListening => _channel != null;

  final _supabase = Supabase.instance.client;

  Future<void> select() async {
    final response = await _supabase
        .from("chamados")
        .select(
          "id"
          ", resolvido"
          ", visualizado"
          ", data_ocorrido"
          ", nr_chamado"
          ", lugares(nome)"
          ", pessoas(nome)"
          ", nivel_ocorrencia(nome, prioridade, cor)"
          ", data_cadastro",
        )
        .order("data_cadastro", ascending: false);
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

    for (var n
        in response
            .where((e) => e["visualizado"] == true && e["resolvido"] == false)
            .toList()) {
      final res = await _supabase
          .from('rel_pessoa_chamado_visualizado')
          .select('pessoas(nome)')
          .eq('id_chamado', n['id'])
          .maybeSingle();
      final newMap = Map<String, dynamic>.from(n);
      newMap['pessoa_visualizado'] = res?['pessoas']['nome'];
      listaChamadosAbertos.removeWhere((e) => e['id'] == n['id']);
      listaChamadosAbertos.add(newMap);
    }

    listaChamadosAbertos.sort(
      (a, b) => a['nivel_ocorrencia']?['prioridade'].compareTo(
        b['nivel_ocorrencia']?['prioridade'],
      ),
    );
    listaChamadosFechados.sort(
      (a, b) => a['nivel_ocorrencia']?['prioridade'].compareTo(
        b['nivel_ocorrencia']?['prioridade'],
      ),
    );
    notifyListeners();
  }

  void startRealtimeListener() {
    if (_channel != null) return;
    _channel = _supabase
        .channel('chamados_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'chamados',
          callback: (payload) => select(),
        )
        .subscribe();
  }

  void stopRealtimeListener() {
    if (_channel != null) {
      _channel!.unsubscribe();
      _channel = null;
    }
  }

  @override
  void dispose() {
    stopRealtimeListener();
    super.dispose();
  }

  Future<void> close(String id) async {
    final idPersonClose = await _supabase
        .from('pessoas')
        .select('id')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    await _supabase.from('chamados').update({'resolvido': true}).eq("id", id);
    await _supabase.from('rel_pessoa_chamado_resolvido').insert({
      'id_chamado': id,
      'id_pessoa': idPersonClose['id'],
    });
    await select();
  }

  Future<void> add(Map<String, dynamic> data) async {
    final idAutor = await _supabase
        .from('pessoas')
        .select('id')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    final res = await _supabase
        .from('chamados')
        .insert({
          'id_autor': idAutor['id'],
          'id_lugar': data["id_lugar"],
          'id_nivel': data["id_nivel"],
          'observacao': data["observacao"],
          'data_ocorrido': data["data_ocorrido"],
        })
        .select('id')
        .single();

    final novoChamadoId = res['id'];

    if (data["image_file"] != null && data["image_bytes"] != null) {
      await update(novoChamadoId, data);
    }
    await select();
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    if (data["image_file"] != null && data["image_bytes"] != null) {
      final String imageUrl = await _getImageUrl(
        data["image_file"] as XFile,
        data["image_bytes"] as Uint8List,
        id,
      );
      data["imagem_url"] = imageUrl;
    }
    await _supabase
        .from('chamados')
        .update({
          'id_lugar': data["id_lugar"],
          'id_nivel': data["id_nivel"],
          'observacao': data["observacao"],
          'data_ocorrido': data["data_ocorrido"],
          'imagem_url': data["imagem_url"],
        })
        .eq("id", id);
  }

  Future<String> _getImageUrl(
    XFile imageFile,
    Uint8List imageBytes,
    String chamadoId,
  ) async {
    final compressedImage = await _compressImageToMaxSize(imageBytes);

    final fileExtension = p.extension(imageFile.name);
    final fileName =
        '${chamadoId}_${DateTime.now().microsecondsSinceEpoch}$fileExtension';
    final storagePath = 'chamados/$chamadoId/$fileName';
    await _supabase.storage
        .from('imagens')
        .uploadBinary(
          storagePath,
          compressedImage!,
          fileOptions: FileOptions(
            cacheControl: '3600',
            contentType: imageFile.mimeType,
          ),
        );
    final imageUrl = _supabase.storage
        .from('imagens')
        .getPublicUrl(storagePath);

    return imageUrl;
  }

  Future<Uint8List?> _compressImageToMaxSize(Uint8List imageBytes) async {
    const int maxBytes = 102400;
    const int minQuality = 5;

    Uint8List? compressedImage = imageBytes;
    int currentQuality = 80;
    while (compressedImage!.lengthInBytes > maxBytes &&
        currentQuality > minQuality) {
      currentQuality -= 10;
      if (currentQuality < minQuality) {
        currentQuality = minQuality;
      }
      compressedImage = await FlutterImageCompress.compressWithList(
        imageBytes,
        quality: currentQuality,
      );
      if (currentQuality == minQuality &&
          compressedImage.lengthInBytes > maxBytes) {
        return compressedImage;
      }
    }
    return compressedImage;
  }

  Future<void> addVisualizado(String id) async {
    final res = await _supabase
        .from('chamados')
        .select('visualizado')
        .eq('id', id)
        .single();
    if (res['visualizado'] == true) return;

    final idPersonVisualizado = await _supabase
        .from('pessoas')
        .select('id')
        .eq('id_auth', _supabase.auth.currentUser!.id)
        .single();
    await _supabase.from('chamados').update({'visualizado': true}).eq("id", id);
    await _supabase.from('rel_pessoa_chamado_visualizado').insert({
      'id_chamado': id,
      'id_pessoa': idPersonVisualizado['id'],
    });
    await select();
  }
}
