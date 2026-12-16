import '../../../../core/location/geo_position.dart';
import '../entities/weather.dart';
import '../repositories/weather_repository.dart';

/// Clima en la posición del andinista, con su altitud si se conoce.
class GetCurrentWeather {
  const GetCurrentWeather(this._repository);

  final WeatherRepository _repository;

  Future<Weather> call(GeoPosition position) => _repository.getCurrent(
    latitude: position.latitude,
    longitude: position.longitude,
    altitudeM: position.altitudeM,
  );
}
