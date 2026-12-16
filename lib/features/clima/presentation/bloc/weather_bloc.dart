import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/bloc/restartable.dart';
import '../../../../core/location/geo_position.dart';
import '../../domain/entities/weather.dart';
import '../../domain/usecases/get_current_weather.dart';

sealed class WeatherState {
  const WeatherState();
}

/// Todavía no hay posición del andinista.
final class WeatherNoPosition extends WeatherState {
  const WeatherNoPosition();
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

final class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.weather);
  final Weather weather;
}

final class WeatherFailure extends WeatherState {
  const WeatherFailure();
}

/// Al abrir la pantalla, al pulsar "Actualizar" o "Reintentar".
final class WeatherRequested {
  const WeatherRequested(this.position);

  /// Posición del andinista; null si todavía no hay.
  final GeoPosition? position;
}

class WeatherBloc extends Bloc<WeatherRequested, WeatherState> {
  WeatherBloc({required this._getCurrentWeather})
    : super(const WeatherNoPosition()) {
    on<WeatherRequested>(_onRequested, transformer: restartable());
  }

  final GetCurrentWeather _getCurrentWeather;

  Future<void> _onRequested(
    WeatherRequested event,
    Emitter<WeatherState> emit,
  ) async {
    final position = event.position;
    if (position == null) {
      emit(const WeatherNoPosition());
      return;
    }
    emit(const WeatherLoading());
    try {
      emit(WeatherLoaded(await _getCurrentWeather(position)));
    } catch (_) {
      emit(const WeatherFailure());
    }
  }
}
