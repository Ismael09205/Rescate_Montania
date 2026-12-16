import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/open_meteo_data_source.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  const WeatherRepositoryImpl(this._dataSource);

  final OpenMeteoDataSource _dataSource;

  @override
  Future<Weather> getCurrent({
    required double latitude,
    required double longitude,
    double? altitudeM,
  }) => _dataSource.fetchCurrent(
    latitude: latitude,
    longitude: longitude,
    altitudeM: altitudeM,
  );
}
