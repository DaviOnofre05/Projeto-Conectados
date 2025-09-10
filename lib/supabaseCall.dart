import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

abstract class SupabaseCall {
  static Future<List<Map<String, dynamic>>> select({
    String? table,
    List<String>? columns,
  }) async {
    try {
      final String columnsToSelect = (columns?.isNotEmpty ?? false)
          ? columns!.join(',')
          : '*';
      final data = await supabase.from(table!).select(columnsToSelect);
      return data;
    } catch (e) {
      print('Erro na chamada ao Supabase: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> selectMultiTables({
    String? mainTable,
    List<Map<String, dynamic>>? tables,
    List<String>? mainColumns,
  }) async {
    try {
      final joinStrings = tables!.map((item) {
        final String tableName = item['table'] as String;
        final String tableColumns = item['columns'] as String;
        return '$tableName($tableColumns)';
      }).toList();
      final mainColumnsToSelect = (mainColumns?.isNotEmpty ?? false)
          ? mainColumns!.join(',')
          : '*';
      final joins = joinStrings.join(',');
      final String finalQuery = tables.isNotEmpty
          ? '$mainColumnsToSelect,$joins'
          : '*';
      final data = await supabase.from(mainTable!).select(finalQuery);
      return data;
    } catch (e) {
      print('Erro ao buscar com múltiplos joins: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> insert({
    String? table,
    Map<String, dynamic>? values,
  }) async {
    try {
      final data = await supabase.from(table!).insert({values});
      return data;
    } catch (e) {
      print('Erro na chamada ao Supabase: $e');
      rethrow;
    }
  }
}
