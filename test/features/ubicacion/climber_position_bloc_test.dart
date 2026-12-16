import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/core/location/geo_position.dart';
import 'package:rescate_montania/features/ubicacion/domain/entities/climber_position.dart';
import 'package:rescate_montania/features/ubicacion/domain/repositories/position_repository.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/watch_climber_position.dart';
import 'package:rescate_montania/features/ubicacion/presentation/bloc/climber_position_bloc.dart';

class _FakePositions implements PositionRepository {
  final latest = StreamController<ClimberPosition?>();

  @override
  Stream<ClimberPosition?> watchLatest(String climberId) => latest.stream;

  @override
  Future<void> save(ClimberPosition position) async {}

  @override
  Future<void> retryPending() async {}

  @override
  Future<void> discardPending() async {}
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'sin posiciones, vacío; con una nueva, el marcador se actualiza',
    () async {
      final repo = _FakePositions();
      final bloc = ClimberPositionBloc(
        watchPosition: WatchClimberPosition(repo, climberId: 'climber-1'),
      )..add(const ClimberPositionWatchRequested());
      await _settle();

      repo.latest.add(null);
      await _settle();
      expect(bloc.state, isA<ClimberPositionEmpty>());

      repo.latest.add(
        ClimberPosition(
          id: 'p1',
          climberId: 'climber-1',
          position: GeoPosition(
            latitude: -0.68,
            longitude: -78.43,
            recordedAt: DateTime.utc(2026),
          ),
        ),
      );
      await _settle();
      expect((bloc.state as ClimberPositionLoaded).position.id, 'p1');
      await bloc.close();
    },
  );

  test('si falla sin datos, muestra error', () async {
    final repo = _FakePositions();
    final bloc = ClimberPositionBloc(
      watchPosition: WatchClimberPosition(repo, climberId: 'climber-1'),
    )..add(const ClimberPositionWatchRequested());
    await _settle();
    repo.latest.addError(Exception());
    await _settle();
    expect(bloc.state, isA<ClimberPositionFailure>());
    await bloc.close();
  });
}
