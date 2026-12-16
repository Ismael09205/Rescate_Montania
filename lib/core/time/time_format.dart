/// Las fechas se guardan en UTC y se muestran en hora de Ecuador continental (UTC-5).
abstract final class TimeFormat {
  static const _ecuadorOffset = Duration(hours: -5);

  static String _two(int value) => value.toString().padLeft(2, '0');

  /// "14:05", en hora de Ecuador.
  static String ecuadorTime(DateTime utc) {
    final local = utc.toUtc().add(_ecuadorOffset);
    return '${_two(local.hour)}:${_two(local.minute)}';
  }

  /// "14:05:32", en hora de Ecuador.
  static String ecuadorTimeWithSeconds(DateTime utc) {
    final local = utc.toUtc().add(_ecuadorOffset);
    return '${ecuadorTime(utc)}:${_two(local.second)}';
  }

  /// Antigüedad: "hace 12 s", "hace 4 min", "hace 2 h".
  static String age(DateTime utc, DateTime nowUtc) {
    final elapsed = nowUtc.difference(utc);
    if (elapsed.inSeconds < 60) {
      return 'hace ${elapsed.inSeconds < 0 ? 0 : elapsed.inSeconds} s';
    }
    if (elapsed.inMinutes < 60) return 'hace ${elapsed.inMinutes} min';
    if (elapsed.inHours < 24) return 'hace ${elapsed.inHours} h';
    return 'hace ${elapsed.inDays} d';
  }
}
