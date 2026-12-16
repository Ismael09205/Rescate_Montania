import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/location/geo_position.dart';
import '../../domain/entities/location_access.dart';
import '../../domain/location_constants.dart';
import '../../domain/usecases/open_location_settings.dart';
import '../../domain/usecases/request_location_access.dart';
import '../../domain/usecases/retry_pending_positions.dart';
import '../../domain/usecases/save_position.dart';
import '../../domain/usecases/watch_gps_positions.dart';
import '../../domain/usecases/watch_gps_service.dart';

enum TrackingStatus {
  checking,
  tracking,
  denied,
  deniedForever,
  serviceDisabled,
  error,
}

class LocationTrackingState {
  const LocationTrackingState({
    required this.status,
    this.lastFix,
    this.lastSaved,
  });

  final TrackingStatus status;

  /// Última lectura del GPS, todavía sin guardar.
  final GeoPosition? lastFix;

  /// Última posición guardada para el rescatista (cada 15 segundos).
  final GeoPosition? lastSaved;

  LocationTrackingState copyWith({
    TrackingStatus? status,
    GeoPosition? lastFix,
    GeoPosition? lastSaved,
  }) => LocationTrackingState(
    status: status ?? this.status,
    lastFix: lastFix ?? this.lastFix,
    lastSaved: lastSaved ?? this.lastSaved,
  );
}

sealed class LocationTrackingEvent {
  const LocationTrackingEvent();
}

/// Al abrir la pantalla o al pulsar "Conceder permiso" (pide el permiso), y al
/// volver a la app (solo comprueba, con [askPermission] en false).
final class TrackingStarted extends LocationTrackingEvent {
  const TrackingStarted({this.askPermission = true});

  final bool askPermission;
}

final class TrackingSettingsRequested extends LocationTrackingEvent {
  const TrackingSettingsRequested();
}

final class _FixReceived extends LocationTrackingEvent {
  const _FixReceived(this.fix);
  final GeoPosition fix;
}

final class _AccessLost extends LocationTrackingEvent {
  const _AccessLost(this.access);
  final LocationAccess access;
}

final class _GpsFailed extends LocationTrackingEvent {
  const _GpsFailed();
}

final class _ServiceChanged extends LocationTrackingEvent {
  const _ServiceChanged(this.enabled);
  final bool enabled;
}

final class _SaveTick extends LocationTrackingEvent {
  const _SaveTick();
}

/// Comparte la posición del andinista cada [positionSaveInterval].
/// Al cerrarse (al salir del rol) deja de leer el GPS y de guardar posiciones.
class LocationTrackingBloc
    extends Bloc<LocationTrackingEvent, LocationTrackingState> {
  LocationTrackingBloc({
    required this._requestAccess,
    required this._watchPositions,
    required this._watchService,
    required this._savePosition,
    required this._retryPending,
    required this._openSettings,
    Stream<void> Function()? ticker,
  }) : _ticker = ticker ?? (() => Stream<void>.periodic(positionSaveInterval)),
       super(const LocationTrackingState(status: TrackingStatus.checking)) {
    on<TrackingStarted>(_onStarted);
    on<TrackingSettingsRequested>(_onSettingsRequested);
    on<_FixReceived>(_onFix);
    on<_AccessLost>(_onAccessLost);
    on<_GpsFailed>(
      (_, emit) => emit(state.copyWith(status: TrackingStatus.error)),
    );
    on<_ServiceChanged>(_onServiceChanged);
    on<_SaveTick>(_onTick);
  }

  final RequestLocationAccess _requestAccess;
  final WatchGpsPositions _watchPositions;
  final WatchGpsService _watchService;
  final SavePosition _savePosition;
  final RetryPendingPositions _retryPending;
  final OpenLocationSettings _openSettings;
  final Stream<void> Function() _ticker;

  StreamSubscription<GeoPosition>? _positions;
  StreamSubscription<bool>? _service;
  StreamSubscription<void>? _ticks;
  GeoPosition? _lastSaved;

  /// Hay una comprobación en curso. El cuadro del permiso pausa la app y, al
  /// cerrarlo, la app vuelve: esa vuelta no debe pedir el permiso otra vez.
  bool _starting = false;

  Future<void> _onStarted(
    TrackingStarted event,
    Emitter<LocationTrackingState> emit,
  ) async {
    if (_starting || state.status == TrackingStatus.tracking) return;
    _starting = true;
    // Una comprobación silenciosa no cambia el mensaje mientras dura: así no
    // parpadea al volver a la app.
    if (event.askPermission) {
      emit(state.copyWith(status: TrackingStatus.checking));
    }
    _service ??= _watchService().listen(
      (enabled) => add(_ServiceChanged(enabled)),
      onError: (_) {},
    );
    try {
      final access = await _requestAccess(ask: event.askPermission);
      if (access != LocationAccess.granted) {
        final status = _statusFor(access);
        if (status != state.status) emit(state.copyWith(status: status));
        return;
      }
      _startGps();
      emit(state.copyWith(status: TrackingStatus.tracking));
    } catch (_) {
      emit(state.copyWith(status: TrackingStatus.error));
    } finally {
      _starting = false;
    }
  }

  void _startGps() {
    _positions?.cancel();
    _positions = _watchPositions().listen(
      (fix) => add(_FixReceived(fix)),
      onError: (Object error) => add(
        error is LocationAccessException
            ? _AccessLost(error.access)
            : const _GpsFailed(),
      ),
    );
    _ticks ??= _ticker().listen((_) => add(const _SaveTick()));
  }

  void _stopGps() {
    _positions?.cancel();
    _positions = null;
  }

  Future<void> _onSettingsRequested(
    TrackingSettingsRequested event,
    Emitter<LocationTrackingState> emit,
  ) async {
    final access = switch (state.status) {
      TrackingStatus.serviceDisabled => LocationAccess.serviceDisabled,
      _ => LocationAccess.deniedForever,
    };
    try {
      await _openSettings(access);
    } catch (_) {
      // Si no se pueden abrir los ajustes, el mensaje sigue visible.
    }
  }

  void _onFix(_FixReceived event, Emitter<LocationTrackingState> emit) {
    emit(state.copyWith(status: TrackingStatus.tracking, lastFix: event.fix));
  }

  void _onAccessLost(_AccessLost event, Emitter<LocationTrackingState> emit) {
    _stopGps();
    emit(state.copyWith(status: _statusFor(event.access)));
  }

  void _onServiceChanged(
    _ServiceChanged event,
    Emitter<LocationTrackingState> emit,
  ) {
    if (!event.enabled) {
      _stopGps();
      emit(state.copyWith(status: TrackingStatus.serviceDisabled));
    } else if (state.status == TrackingStatus.serviceDisabled) {
      add(const TrackingStarted(askPermission: false));
    }
  }

  Future<void> _onTick(
    _SaveTick event,
    Emitter<LocationTrackingState> emit,
  ) async {
    final fix = state.lastFix;
    final hasNewFix =
        state.status == TrackingStatus.tracking &&
        fix != null &&
        !identical(fix, _lastSaved);
    try {
      if (hasNewFix) {
        _lastSaved = fix;
        emit(state.copyWith(lastSaved: fix));
        await _savePosition(fix);
      } else {
        await _retryPending();
      }
    } catch (_) {
      // La posición queda en la cola local y se reintenta en el próximo ciclo.
    }
  }

  TrackingStatus _statusFor(LocationAccess access) => switch (access) {
    LocationAccess.granted => TrackingStatus.tracking,
    LocationAccess.denied => TrackingStatus.denied,
    LocationAccess.deniedForever => TrackingStatus.deniedForever,
    LocationAccess.serviceDisabled => TrackingStatus.serviceDisabled,
  };

  @override
  Future<void> close() async {
    await _positions?.cancel();
    await _service?.cancel();
    await _ticks?.cancel();
    return super.close();
  }
}
