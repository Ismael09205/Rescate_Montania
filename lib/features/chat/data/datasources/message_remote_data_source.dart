import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/network_config.dart';
import '../../../../core/network/realtime_table_data_source.dart';

/// Tabla `messages` de Supabase.
class MessageRemoteDataSource {
  MessageRemoteDataSource(this._client, this._realtime);

  static const _table = 'messages';
  static const _historyLimit = 200;

  final SupabaseClient _client;
  final RealtimeTableDataSource _realtime;

  /// Inserta la fila. Un duplicado (reintento con el mismo ID) cuenta como enviado.
  Future<void> insert(Map<String, Object?> row) async {
    try {
      await _client
          .from(_table)
          .insert(row)
          .timeout(NetworkConfig.supabaseTimeout);
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;
    }
  }

  /// Los mensajes más recientes.
  Future<List<Map<String, dynamic>>> fetchRecent(String climberId) async {
    final rows = await _client
        .from(_table)
        .select()
        .eq('climber_id', climberId)
        .order('sent_at', ascending: false)
        .limit(_historyLimit)
        .timeout(NetworkConfig.supabaseTimeout);
    return rows;
  }

  Stream<RealtimeTableEvent> watchInserts(String climberId) =>
      _realtime.watchInserts(table: _table, climberId: climberId);
}
