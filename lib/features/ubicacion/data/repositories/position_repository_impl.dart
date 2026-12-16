import 'dart:async';

import '../../../../core/network/realtime_table_data_source.dart';
import '../../domain/entities/climber_position.dart';
import '../../domain/repositories/position_repository.dart';
import '../datasources/position_local_data_source.dart';
import '../datasources/position_remote_data_source.dart';
import '../models/position_model.dart';

class PositionRepositoryImpl implements PositionRepository {
  PositionRepositoryImpl(this._local, this._remote);

  final PositionLocalDataSource _local;
  final PositionRemoteDataSource _remote;
  bool _sending = false;

  @override
  Future<void> save(ClimberPosition position) async {
    await _local.insert(PositionModel.toRow(position));
    await retryPending();
  }

  @override
  Future<void> retryPending() async {
    if (_sending) return;
    _sending = true;
    try {
      for (final row in await _local.pending()) {
        await _remote.insert(row);
        await _local.delete(row['id'] as String);
      }
    } catch (_) {
      // Sin conexión: quedan en la cola para el próximo intento.
    } finally {
      _sending = false;
    }
  }

  @override
  Future<void> discardPending() => _local.deleteAll();

  @override
  Stream<ClimberPosition?> watchLatest(String climberId) {
    ClimberPosition? latest;
    var hasEmitted = false;

    bool isNewer(ClimberPosition candidate) =>
        latest == null ||
        candidate.position.recordedAt.isAfter(latest!.position.recordedAt);

    return _remote.watchInserts(climberId).asyncExpand((event) async* {
      switch (event) {
        case RealtimeSynced():
          // Al conectar y en cada reconexión se consulta la tabla.
          final row = await _remote.fetchLatest(climberId);
          final fetched = row == null ? null : PositionModel.fromRow(row);
          if (fetched != null && isNewer(fetched)) latest = fetched;
          hasEmitted = true;
          yield latest;
        case RealtimeInserted(:final row):
          final inserted = PositionModel.fromRow(row);
          if (isNewer(inserted)) {
            latest = inserted;
            hasEmitted = true;
            yield latest;
          }
        case RealtimeFailed():
          if (!hasEmitted) {
            throw Exception('No se pudo conectar con el servidor');
          }
      }
    });
  }
}
