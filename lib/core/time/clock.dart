/// Fuente de la hora, detrás de una interfaz para poder cambiarla en pruebas.
abstract interface class Clock {
  /// Hora actual en UTC.
  DateTime nowUtc();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}
