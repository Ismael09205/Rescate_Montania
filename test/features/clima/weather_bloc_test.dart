import 'package:flutter_test/flutter_test.dart';
import 'package:rescate_montania/core/location/geo_position.dart';
import 'package:rescate_montania/features/clima/domain/entities/weather.dart';
import 'package:rescate_montania/features/clima/domain/repositories/weather_repository.dart';
import 'package:rescate_montania/features/clima/domain/usecases/get_current_weather.dart';
import 'package:rescate_montania/features/clima/presentation/bloc/weather_bloc.dart';

class _FakeWeather implements WeatherRepository {
  _FakeWeather({this.fail = false});

  final bool fail;
  double? requestedAltitude;

  @override
  Future<Weather> getCurrent({
    required double latitude,
    required double longitude,
    double? altitudeM,
  }) async {
    requestedAltitude = altitudeM;
    if (fail) throw Exception('sin conexión');
    return Weather(
      temperatureC: -5,
      windSpeedKmh: 30,
      observedAt: DateTime.utc(2026),
    );
  }
}

final _position = GeoPosition(
  latitude: -0.68,
  longitude: -78.43,
  altitudeM: 5000,
  recordedAt: DateTime.utc(2026),
);

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  test(
    'con posición, muestra temperatura y viento usando la altitud',
    () async {
      final repo = _FakeWeather();
      final bloc = WeatherBloc(getCurrentWeather: GetCurrentWeather(repo))
        ..add(WeatherRequested(_position));
      await _settle();
      final state = bloc.state as WeatherLoaded;
      expect(state.weather.temperatureC, -5);
      expect(repo.requestedAltitude, 5000);
      await bloc.close();
    },
  );

  test('si la API falla, queda en error para reintentar', () async {
    final bloc = WeatherBloc(
      getCurrentWeather: GetCurrentWeather(_FakeWeather(fail: true)),
    )..add(WeatherRequested(_position));
    await _settle();
    expect(bloc.state, isA<WeatherFailure>());
    await bloc.close();
  });
}
