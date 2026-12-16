import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/restartable.dart';
import '../../domain/entities/climber_position.dart';
import '../../domain/usecases/watch_climber_position.dart';

sealed class ClimberPositionState {
  const ClimberPositionState();
}

final class ClimberPositionLoading extends ClimberPositionState {
  const ClimberPositionLoading();
}

final class ClimberPositionEmpty extends ClimberPositionState {
  const ClimberPositionEmpty();
}

final class ClimberPositionLoaded extends ClimberPositionState {
  const ClimberPositionLoaded(this.position);
  final ClimberPosition position;
}

final class ClimberPositionFailure extends ClimberPositionState {
  const ClimberPositionFailure();
}

sealed class ClimberPositionEvent {
  const ClimberPositionEvent();
}

/// Al abrir la pantalla o al pulsar "Reintentar".
final class ClimberPositionWatchRequested extends ClimberPositionEvent {
  const ClimberPositionWatchRequested();
}

/// Posición del andinista en el mapa del rescatista, en tiempo real.
class ClimberPositionBloc
    extends Bloc<ClimberPositionEvent, ClimberPositionState> {
  ClimberPositionBloc({required this._watchPosition})
    : super(const ClimberPositionLoading()) {
    on<ClimberPositionWatchRequested>(_onWatch, transformer: restartable());
  }

  final WatchClimberPosition _watchPosition;

  Future<void> _onWatch(
    ClimberPositionWatchRequested event,
    Emitter<ClimberPositionState> emit,
  ) async {
    if (state is! ClimberPositionLoaded) emit(const ClimberPositionLoading());
    await emit.forEach<ClimberPosition?>(
      _watchPosition(),
      onData: (position) => position == null
          ? const ClimberPositionEmpty()
          : ClimberPositionLoaded(position),
      // Si ya hay una posición se sigue mostrando, con su antigüedad.
      onError: (_, _) => state is ClimberPositionLoaded
          ? state
          : const ClimberPositionFailure(),
    );
  }
}
