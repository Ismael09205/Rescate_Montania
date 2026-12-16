import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Evento de una tabla escuchada con Realtime.
sealed class RealtimeTableEvent {
  const RealtimeTableEvent();
}

/// El canal se conectó o se reconectó: hay que volver a consultar la tabla,
/// porque Realtime no reenvía lo ocurrido durante la desconexión.
final class RealtimeSynced extends RealtimeTableEvent {
  const RealtimeSynced();
}

/// Llegó una fila nueva.
final class RealtimeInserted extends RealtimeTableEvent {
  const RealtimeInserted(this.row);

  final Map<String, dynamic> row;
}

/// El canal falló.
final class RealtimeFailed extends RealtimeTableEvent {
  const RealtimeFailed();
}

/// Escucha los `INSERT` de una tabla, filtrados por `climber_id`.
class RealtimeTableDataSource {
  RealtimeTableDataSource(this._client);

  final SupabaseClient _client;

  Stream<RealtimeTableEvent> watchInserts({
    required String table,
    required String climberId,
  }) {
    late StreamController<RealtimeTableEvent> controller;
    RealtimeChannel? channel;

    controller = StreamController<RealtimeTableEvent>(
      onListen: () {
        channel = _client
            .channel(
              '$table:$climberId:${DateTime.now().microsecondsSinceEpoch}',
            )
            .onPostgresChanges(
              event: PostgresChangeEvent.insert,
              schema: 'public',
              table: table,
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'climber_id',
                value: climberId,
              ),
              callback: (payload) {
                if (!controller.isClosed) {
                  controller.add(RealtimeInserted(payload.newRecord));
                }
              },
            )
            .subscribe((status, _) {
              if (controller.isClosed) return;
              switch (status) {
                case RealtimeSubscribeStatus.subscribed:
                  controller.add(const RealtimeSynced());
                case RealtimeSubscribeStatus.channelError:
                case RealtimeSubscribeStatus.timedOut:
                  controller.add(const RealtimeFailed());
                case RealtimeSubscribeStatus.closed:
                  break;
              }
            });
      },
      onCancel: () async {
        final current = channel;
        if (current != null) await _client.removeChannel(current);
      },
    );
    return controller.stream;
  }
}
