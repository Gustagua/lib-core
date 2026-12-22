import 'logger_port.dart';

/// Logger nulo que no hace nada: valor por defecto cuando no se provee logger.
class NullLogger implements LoggerPort {
  const NullLogger();

  @override
  void debug(String message, {Map<String, dynamic>? ctx}) {}

  @override
  void info(String message, {Map<String, dynamic>? ctx}) {}

  @override
  void warn(String message, {Map<String, dynamic>? ctx}) {}

  @override
  void error(
    String message, {
    Object? exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? ctx,
  }) {}
}
