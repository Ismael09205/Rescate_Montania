import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/network_config.dart';
import '../../../../core/network/realtime_table_data_source.dart';

/// Tabla `fall_events` de Supabase.
class FallEventRemoteDataSource {
  FallEventRemoteDataSource(this._client, this._realtime);

  static const _table = 'fall_events';
  static const _alertsLimit = 50;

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

  Future<List<Map<String, dynamic>>> fetchRecentAlerts(String climberId) =>
      _client
          .from(_table)
          .select()
          .eq('climber_id', climberId)
          .eq('outcome', 'alerted')
          .order('detected_at', ascending: false)
          .limit(_alertsLimit)
          .timeout(NetworkConfig.supabaseTimeout);

  Stream<RealtimeTableEvent> watchInserts(String climberId) =>
      _realtime.watchInserts(table: _table, climberId: climberId);
}
