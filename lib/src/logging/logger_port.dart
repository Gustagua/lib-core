/// Puerto de logging: desacopla el código de negocio de la implementación
/// concreta (consola, archivo, reporte de errores).
///
/// Dart puro: no depende de Flutter, Sentry ni Hive. Las implementaciones
/// concretas (persistente, de crash reporting) viven en cada app.
abstract interface class LoggerPort {
  /// Log de depuración (solo en desarrollo).
  void debug(String message, {Map<String, dynamic>? ctx});

  /// Log informativo.
  void info(String message, {Map<String, dynamic>? ctx});

  /// Log de advertencia.
  void warn(String message, {Map<String, dynamic>? ctx});

  /// Log de error, con la excepción y la traza si las hay.
  void error(
    String message, {
    Object? exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? ctx,
  });
}
