import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/core/ids/id_generator.dart';
import 'package:rescate_montania/core/location/geo_position.dart';
import 'package:rescate_montania/core/location/last_known_position.dart';
import 'package:rescate_montania/features/ubicacion/domain/entities/climber_position.dart';
import 'package:rescate_montania/features/ubicacion/domain/entities/location_access.dart';
import 'package:rescate_montania/features/ubicacion/domain/repositories/gps_repository.dart';
import 'package:rescate_montania/features/ubicacion/domain/repositories/position_repository.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/open_location_settings.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/request_location_access.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/retry_pending_positions.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/save_position.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/watch_gps_positions.dart';
import 'package:rescate_montania/features/ubicacion/domain/usecases/watch_gps_service.dart';
import 'package:rescate_montania/features/ubicacion/presentation/bloc/location_tracking_bloc.dart';

class _FakeGps implements GpsRepository {
  _FakeGps(this.access);

  final LocationAccess access;
  final positions = StreamController<GeoPosition>.broadcast();
  final asks = <bool>[];

  @override
  Future<LocationAccess> requestAccess({required bool ask}) async {
    asks.add(ask);
    return access;
  }

  @override
  Stream<GeoPosition> watchPositions() => positions.stream;

  @override
  Stream<bool> watchServiceEnabled() => const Stream.empty();

  @override
  Future<void> openSettings(LocationAccess access) async {}
}

class _FakePositions implements PositionRepository {
  final saved = <ClimberPosition>[];
  int retries = 0;

  @override
  Future<void> save(ClimberPosition position) async => saved.add(position);

  @override
  Future<void> retryPending() async => retries++;

  @override
  Future<void> discardPending() async {}

  @override
  Stream<ClimberPosition?> watchLatest(String climberId) =>
      const Stream.empty();
}

class _FixedIds implements IdGenerator {
  @override
  String newId() => 'id-1';
}

LocationTrackingBloc _bloc(
  _FakeGps gps,
  _FakePositions positions,
  StreamController<void> ticks,
) => LocationTrackingBloc(
  requestAccess: RequestLocationAccess(gps),
  watchPositions: WatchGpsPositions(gps, LastKnownPosition()),
  watchService: WatchGpsService(gps),
  savePosition: SavePosition(positions, _FixedIds(), climberId: 'climber-1'),
  retryPending: RetryPendingPositions(positions),
  openSettings: OpenLocationSettings(gps),
  ticker: () => ticks.stream,
);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test('permiso negado: muestra el estado negado y no guarda', () async {
    final positions = _FakePositions();
    final bloc = _bloc(
      _FakeGps(LocationAccess.denied),
      positions,
      StreamController<void>(),
    )..add(const TrackingStarted());
    await _settle();
    expect(bloc.state.status, TrackingStatus.denied);
    expect(positions.saved, isEmpty);
    await bloc.close();
  });

  test(
    'al volver a la app solo comprueba: no pide el permiso dos veces',
    () async {
      final gps = _FakeGps(LocationAccess.denied);
      final bloc = _bloc(gps, _FakePositions(), StreamController<void>())
        ..add(const TrackingStarted())
        ..add(const TrackingStarted(askPermission: false));
      await _settle();
      bloc.add(const TrackingStarted(askPermission: false));
      await _settle();
      expect(gps.asks.where((ask) => ask), hasLength(1));
      expect(bloc.state.status, TrackingStatus.denied);
      await bloc.close();
    },
  );

  test('cada ciclo guarda la posición nueva una sola vez', () async {
    final gps = _FakeGps(LocationAccess.granted);
    final positions = _FakePositions();
    final ticks = StreamController<void>();
    final bloc = _bloc(gps, positions, ticks)..add(const TrackingStarted());
    await _settle();

    gps.positions.add(
      GeoPosition(
        latitude: -0.68,
        longitude: -78.43,
        recordedAt: DateTime.utc(2026),
      ),
    );
    await _settle();
    ticks.add(null);
    await _settle();
    expect(positions.saved.single.climberId, 'climber-1');
    expect(bloc.state.lastSaved?.latitude, -0.68);

    ticks.add(null); // sin posición nueva: solo reintenta pendientes
    await _settle();
    expect(positions.saved, hasLength(1));
    expect(positions.retries, 1);
    await bloc.close();
  });
}
