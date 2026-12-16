import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/core/ids/id_generator.dart';
import 'package:rescate_montania/core/location/geo_position.dart';
import 'package:rescate_montania/core/location/last_known_position.dart';
import 'package:rescate_montania/core/messaging/system_message_sender.dart';
import 'package:rescate_montania/features/caida/domain/entities/fall_report.dart';
import 'package:rescate_montania/features/caida/domain/repositories/fall_event_repository.dart';
import 'package:rescate_montania/features/caida/domain/usecases/resolve_fall.dart';

import '../../support/fake_clock.dart';

class _FakeFalls implements FallEventRepository {
  final sent = <FallReport>[];

  @override
  Future<void> send(FallReport report) async => sent.add(report);

  @override
  Stream<List<FallReport>> watchUnacknowledgedAlerts(String climberId) =>
      const Stream.empty();

  @override
  Future<void> acknowledge(String alertId) async {}
}

class _FakeMessages implements SystemMessageSender {
  final bodies = <String>[];

  @override
  Future<void> sendSystemMessage({
    required String id,
    required String climberId,
    required String body,
    required DateTime sentAt,
  }) async => bodies.add(body);
}

class _Ids implements IdGenerator {
  int _n = 0;

  @override
  String newId() => 'id-${_n++}';
}

ResolveFall _resolve(
  _FakeFalls falls,
  _FakeMessages messages,
  LastKnownPosition last,
) => ResolveFall(
  repository: falls,
  systemMessages: messages,
  ids: _Ids(),
  clock: FakeClock(DateTime.utc(2026, 1, 1, 12)),
  lastKnownPosition: last,
  climberId: 'climber-1',
);

void main() {
  test(
    'sin respuesta: alerta con la última posición y mensaje del sistema',
    () async {
      final falls = _FakeFalls();
      final messages = _FakeMessages();
      final last = LastKnownPosition()
        ..update(
          GeoPosition(
            latitude: -0.68,
            longitude: -78.43,
            recordedAt: DateTime.utc(2026, 1, 1, 11, 59),
          ),
        );

      await _resolve(falls, messages, last).alerted(
        detectedAt: DateTime.utc(2026, 1, 1, 11, 59, 40),
        isSimulated: false,
      );

      final report = falls.sent.single;
      expect(report.outcome, FallOutcome.alerted);
      expect(report.position?.latitude, -0.68);
      expect(messages.bodies, [
        'Alerta: posible caída del andinista. No respondió en 20 segundos.',
      ]);
    },
  );

  test(
    '"Estoy bien" sin posición: evento dismissed y mensaje del sistema',
    () async {
      final falls = _FakeFalls();
      final messages = _FakeMessages();

      await _resolve(
        falls,
        messages,
        LastKnownPosition(),
      ).dismissed(detectedAt: DateTime.utc(2026), isSimulated: true);

      expect(falls.sent.single.outcome, FallOutcome.dismissed);
      expect(falls.sent.single.position, isNull);
      expect(messages.bodies, ['El andinista indicó que está bien.']);
    },
  );
}
