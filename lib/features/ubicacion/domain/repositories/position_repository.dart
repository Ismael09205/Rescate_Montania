import '../entities/climber_position.dart';

/// Posiciones del andinista en el servidor, con cola local de pendientes.
abstract interface class PositionRepository {
  /// Guarda la posición en el teléfono y trata de enviarla.
  Future<void> save(ClimberPosition position);

  /// Reintenta enviar las posiciones pendientes.
  Future<void> retryPending();

  /// Descarta las posiciones que no se alcanzaron a enviar.
  Future<void> discardPending();

  /// Última posición del andinista en el servidor, en tiempo real.
  /// Emite null si todavía no hay posiciones.
  Stream<ClimberPosition?> watchLatest(String climberId);
}
