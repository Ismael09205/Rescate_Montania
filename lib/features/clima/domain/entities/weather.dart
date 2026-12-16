/// Clima actual según el modelo de Open-Meteo. [observedAt] está en UTC.
class Weather {
  const Weather({
    required this.temperatureC,
    required this.windSpeedKmh,
    required this.observedAt,
  });

  final double temperatureC;
  final double windSpeedKmh;
  final DateTime observedAt;
}
