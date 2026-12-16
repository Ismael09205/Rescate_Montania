import 'dart:async';

import '../../../../core/network/network_config.dart';
import '../../../../core/network/realtime_table_data_source.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/message_local_data_source.dart';
import '../datasources/message_remote_data_source.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._local, this._remote);

  final MessageLocalDataSource _local;
  final MessageRemoteDataSource _remote;

  /// Mensajes que el servidor confirmó, combinados por `id`.
  final Map<String, ChatMessage> _confirmed = {};
  final _changes = StreamController<void>.broadcast();
  Timer? _retryTimer;
  bool _retrying = false;

  /// Reintenta los envíos pendientes mientras la app esté abierta,
  /// también después de salir del rol.
  void startAutoRetry() {
    _retryTimer ??= Timer.periodic(
      NetworkConfig.retryInterval,
      (_) => retryPending(),
    );
    retryPending();
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String climberId) {
    late final StreamController<List<ChatMessage>> controller;
    StreamSubscription<RealtimeTableEvent>? realtime;
    StreamSubscription<void>? changes;
    var synced = false;

    Future<void> emitMerged() async {
      final pending = (await _local.pending())
          .map(MessageModel.fromLocalRow)
          .where(
            (m) => m.climberId == climberId && !_confirmed.containsKey(m.id),
          );
      final all = [
        ..._confirmed.values.where((m) => m.climberId == climberId),
        ...pending,
      ]..sort((a, b) => a.sentAt.compareTo(b.sentAt));
      if (!controller.isClosed) controller.add(all);
    }

    Future<void> onRealtime(RealtimeTableEvent event) async {
      try {
        switch (event) {
          case RealtimeSynced():
            // Al conectar y en cada reconexión se consulta la tabla.
            for (final row in await _remote.fetchRecent(climberId)) {
              final message = MessageModel.fromRemoteRow(row);
              _confirmed[message.id] = message;
            }
            synced = true;
            await emitMerged();
            unawaited(retryPending());
          case RealtimeInserted(:final row):
            final message = MessageModel.fromRemoteRow(row);
            _confirmed[message.id] = message;
            await emitMerged();
          case RealtimeFailed():
            if (!synced && !controller.isClosed) {
              controller.addError(Exception('Sin conexión con el chat'));
            }
        }
      } catch (error) {
        if (!synced && !controller.isClosed) controller.addError(error);
      }
    }

    controller = StreamController<List<ChatMessage>>(
      onListen: () {
        realtime = _remote.watchInserts(climberId).listen(onRealtime);
        changes = _changes.stream.listen((_) {
          if (synced) emitMerged();
        });
      },
      onCancel: () async {
        await realtime?.cancel();
        await changes?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> send(ChatMessage message) async {
    await _local.insert(MessageModel.toLocalRow(message));
    _changes.add(null);
    await _trySend(message);
  }

  @override
  Future<void> retryPending() async {
    if (_retrying) return;
    _retrying = true;
    try {
      for (final row in await _local.pending()) {
        if (!await _trySend(MessageModel.fromLocalRow(row))) break;
      }
    } catch (_) {
      // Se reintenta en el próximo ciclo.
    } finally {
      _retrying = false;
    }
  }

  Future<bool> _trySend(ChatMessage message) async {
    try {
      await _remote.insert(MessageModel.toRemoteRow(message));
      _confirmed[message.id] = ChatMessage(
        id: message.id,
        climberId: message.climberId,
        senderRole: message.senderRole,
        body: message.body,
        sentAt: message.sentAt,
        status: DeliveryStatus.sent,
      );
      await _local.delete(message.id);
      _changes.add(null);
      return true;
    } catch (_) {
      await _local.updateStatus(message.id, DeliveryStatus.failed.name);
      _changes.add(null);
      return false;
    }
  }
}
