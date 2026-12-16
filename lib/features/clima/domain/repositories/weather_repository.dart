import '../entities/weather.dart';

abstract interface class WeatherRepository {
  /// Clima actual en el punto. Si [altitudeM] es null, la API usa su modelo del terreno.
  Future<Weather> getCurrent({
    required double latitude,
    required double longitude,
    double? altitudeM,
  });
}
