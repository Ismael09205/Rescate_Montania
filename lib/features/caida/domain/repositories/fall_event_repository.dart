import '../entities/fall_report.dart';

abstract interface class FallEventRepository {
  /// Guarda el evento en el teléfono y lo envía, reintentando hasta que el
  /// servidor lo confirme. Termina cuando el servidor confirma.
  Future<void> send(FallReport report);

  /// Alertas (`alerted`) que el rescatista no ha marcado como vistas, la más reciente primero.
  Stream<List<FallReport>> watchUnacknowledgedAlerts(String climberId);

  /// Marca una alerta como vista en este teléfono.
  Future<void> acknowledge(String alertId);
}
