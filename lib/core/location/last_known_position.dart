import 'geo_position.dart';

/// Última posición conocida del andinista en este teléfono.
/// La escribe `ubicacion` y la lee `caida` para la alerta.
class LastKnownPosition {
  GeoPosition? _value;

  GeoPosition? get value => _value;

  void update(GeoPosition position) => _value = position;
}
