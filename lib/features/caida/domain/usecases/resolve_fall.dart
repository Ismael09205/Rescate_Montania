import 'dart:async';

import '../../../../core/ids/id_generator.dart';
import '../../../../core/location/last_known_position.dart';
import '../../../../core/messaging/system_message_sender.dart';
import '../../../../core/time/clock.dart';
import '../entities/fall_report.dart';
import '../fall_constants.dart';
import '../repositories/fall_event_repository.dart';

/// Textos de los mensajes del sistema (docs/STACK.md, sección 5).
const climberOkMessage = 'El andinista indicó que está bien.';
final noResponseMessage =
    'Alerta: posible caída del andinista. No respondió en '
    '${fallCountdownDuration.inSeconds} segundos.';

/// Cierra la cuenta regresiva: guarda el evento y publica el mensaje del sistema.
class ResolveFall {
  const ResolveFall({
    required this._repository,
    required this._systemMessages,
    required this._ids,
    required this._clock,
    required this._lastKnownPosition,
    required this.climberId,
  });

  final FallEventRepository _repository;
  final SystemMessageSender _systemMessages;
  final IdGenerator _ids;
  final Clock _clock;
  final LastKnownPosition _lastKnownPosition;
  final String climberId;

  /// "Estoy bien": no se avisa al rescatista. Se guarda el evento `dismissed`.
  Future<void> dismissed({
    required DateTime detectedAt,
    required bool isSimulated,
  }) async {
    final now = _clock.nowUtc();
    unawaited(_publish(climberOkMessage, now));
    await _repository.send(
      FallReport(
        id: _ids.newId(),
        climberId: climberId,
        outcome: FallOutcome.dismissed,
        isSimulated: isSimulated,
        detectedAt: detectedAt,
        resolvedAt: now,
        position: _lastKnownPosition.value,
      ),
    );
  }

  /// Sin respuesta: se envía la alerta con la última posición conocida.
  /// Termina cuando el servidor confirma la alerta.
  Future<void> alerted({
    required DateTime detectedAt,
    required bool isSimulated,
  }) async {
    final now = _clock.nowUtc();
    final report = FallReport(
      id: _ids.newId(),
      climberId: climberId,
      outcome: FallOutcome.alerted,
      isSimulated: isSimulated,
      detectedAt: detectedAt,
      resolvedAt: now,
      position: _lastKnownPosition.value,
    );
    unawaited(_publish(noResponseMessage, now));
    await _repository.send(report);
  }

  Future<void> _publish(String body, DateTime sentAt) async {
    try {
      await _systemMessages.sendSystemMessage(
        id: _ids.newId(),
        climberId: climberId,
        body: body,
        sentAt: sentAt,
      );
    } catch (_) {
      // El chat lo deja en su cola local y lo reintenta.
    }
  }
}
