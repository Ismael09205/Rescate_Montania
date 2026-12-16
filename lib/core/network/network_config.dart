/// Tiempos de red en un solo lugar. La conexión es satelital: lenta e intermitente.
abstract final class NetworkConfig {
  /// Tiempo máximo de cada operación con Supabase.
  static const supabaseTimeout = Duration(seconds: 15);

  /// Timeouts de Dio para la API de clima.
  static const httpConnectTimeout = Duration(seconds: 15);
  static const httpReceiveTimeout = Duration(seconds: 20);
  static const httpSendTimeout = Duration(seconds: 15);

  /// Cada cuánto se reintentan los envíos pendientes.
  static const retryInterval = Duration(seconds: 15);

  /// Cada cuánto se reintenta una alerta de caída pendiente.
  static const alertRetryInterval = Duration(seconds: 5);
}
