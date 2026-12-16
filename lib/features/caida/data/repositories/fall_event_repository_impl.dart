import 'dart:async';

import '../../../../core/network/network_config.dart';
import '../../../../core/network/realtime_table_data_source.dart';
import '../../domain/entities/fall_report.dart';
import '../../domain/repositories/fall_event_repository.dart';
import '../datasources/fall_event_local_data_source.dart';
import '../datasources/fall_event_remote_data_source.dart';
import '../models/fall_report_model.dart';

class FallEventRepositoryImpl implements FallEventRepository {
  FallEventRepositoryImpl(this._local, this._remote);

  final FallEventLocalDataSource _local;
  final FallEventRemoteDataSource _remote;
  final _acknowledgements = StreamController<void>.broadcast();
  Timer? _retryTimer;

  /// Reenvía los eventos pendientes mientras la app esté abierta, también los
  /// de una sesión anterior y después de salir del rol.
  void startAutoRetry() {
    _retryTimer ??= Timer.periodic(
      NetworkConfig.alertRetryInterval,
      (_) => _resendPending(),
    );
    _resendPending();
  }

  Future<void> _resendPending() async {
    try {
      for (final row in await _local.pending()) {
        await _trySend(Map<String, Object?>.of(row));
      }
    } catch (_) {
      // Se reintenta en el próximo ciclo.
    }
  }

  Future<bool> _trySend(Map<String, Object?> localRow) async {
    final report = FallReportModel.fromRow(localRow);
    try {
      await _remote.insert(FallReportModel.toRow(report));
      await _local.deletePending(report.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> send(FallReport report) async {
    // Se guarda en el teléfono antes de enviarlo.
    await _local.insertPending(FallReportModel.toRow(report));
    final row = FallReportModel.toRow(report);
    while (true) {
      try {
        await _remote.insert(row);
        await _local.deletePending(report.id);
        return;
      } catch (_) {
        await Future<void>.delayed(NetworkConfig.alertRetryInterval);
      }
    }
  }

  @override
  Stream<List<FallReport>> watchUnacknowledgedAlerts(String climberId) {
    final alerts = <String, FallReport>{};
    late final StreamController<List<FallReport>> controller;
    StreamSubscription<RealtimeTableEvent>? realtime;
    StreamSubscription<void>? acks;
    var synced = false;

    Future<void> emit() async {
      final seen = await _local.acknowledgedIds();
      final visible = alerts.values.where((a) => !seen.contains(a.id)).toList()
        ..sort((a, b) => b.detectedAt.compareTo(a.detectedAt));
      if (!controller.isClosed) controller.add(visible);
    }

    void add(FallReport report) {
      // Los eventos `dismissed` quedan como registro y no generan alerta.
      if (report.outcome == FallOutcome.alerted) alerts[report.id] = report;
    }

    Future<void> onRealtime(RealtimeTableEvent event) async {
      try {
        switch (event) {
          case RealtimeSynced():
            // Al conectar y en cada reconexión se consulta la tabla.
            for (final row in await _remote.fetchRecentAlerts(climberId)) {
              add(FallReportModel.fromRow(row));
            }
            synced = true;
            await emit();
          case RealtimeInserted(:final row):
            add(FallReportModel.fromRow(row));
            await emit();
          case RealtimeFailed():
            if (!controller.isClosed) {
              controller.addError(
                Exception('Sin conexión para recibir alertas'),
              );
            }
        }
      } catch (error) {
        if (!controller.isClosed) controller.addError(error);
      }
    }

    controller = StreamController<List<FallReport>>(
      onListen: () {
        realtime = _remote.watchInserts(climberId).listen(onRealtime);
        acks = _acknowledgements.stream.listen((_) {
          if (synced) emit();
        });
      },
      onCancel: () async {
        await realtime?.cancel();
        await acks?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> acknowledge(String alertId) async {
    await _local.acknowledge(alertId);
    _acknowledgements.add(null);
  }
}
