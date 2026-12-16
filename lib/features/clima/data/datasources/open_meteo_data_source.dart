import 'package:dio/dio.dart';

import '../../domain/entities/weather.dart';

/// API de Open-Meteo (docs/STACK.md, sección 6).
class OpenMeteoDataSource {
  OpenMeteoDataSource(this._dio);

  static const _endpoint = 'https://api.open-meteo.com/v1/forecast';

  final Dio _dio;

  Future<Weather> fetchCurrent({
    required double latitude,
    required double longitude,
    double? altitudeM,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      _endpoint,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'elevation': ?altitudeM,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );
    final current = response.data!['current'] as Map<String, dynamic>;
    // Las horas llegan en GMT, sin zona: se interpretan como UTC.
    return Weather(
      temperatureC: (current['temperature_2m'] as num).toDouble(),
      windSpeedKmh: (current['wind_speed_10m'] as num).toDouble(),
      observedAt: DateTime.parse('${current['time']}Z'),
    );
  }
}
