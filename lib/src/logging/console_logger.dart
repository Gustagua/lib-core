import 'dart:developer' as dev;

import 'logger_port.dart';

/// Escribe una línea ya formateada (por defecto, a la salida estándar).
typedef LogLineWriter = void Function(String line);

/// Registra un mensaje en `dart:developer` (por defecto, `developer.log`).
typedef DeveloperLogWriter =
    void Function(
      String message, {
      required String name,
      Object? error,
      StackTrace? stackTrace,
    });

/// Logger a consola en Dart puro (sin Flutter).
///
/// - En modo desarrollo imprime líneas `[hh:mm:ss.mmm] [tag/NIVEL] mensaje ctx`
///   y emite `debug`.
/// - En modo producto no imprime ni emite `debug`; `info`, `warn` y `error`
///   van a `dart:developer`.
/// - Un `error` con excepción o traza se registra además en `dart:developer`
///   con ambas.
///
/// `debugMode`, `clock`, `writeLine` y `developerLog` se inyectan para poder
/// probarlo; los valores por defecto son los de producción.
class ConsoleLogger implements LoggerPort {
  ConsoleLogger({
    this.tag = 'GPG',
    bool? debugMode,
    DateTime Function()? clock,
    LogLineWriter? writeLine,
    DeveloperLogWriter? developerLog,
  }) : _debugMode = debugMode ?? !const bool.fromEnvironment('dart.vm.product'),
       _clock = clock ?? DateTime.now,
       _writeLine = writeLine ?? _printLine,
       _developerLog = developerLog ?? _defaultDeveloperLog;

  /// Prefijo que identifica el origen de las líneas (típicamente la app).
  final String tag;

  final bool _debugMode;
  final DateTime Function() _clock;
  final LogLineWriter _writeLine;
  final DeveloperLogWriter _developerLog;

  @override
  void debug(String message, {Map<String, dynamic>? ctx}) {
    if (_debugMode) {
      _log('DEBUG', message, ctx);
    }
  }

  @override
  void info(String message, {Map<String, dynamic>? ctx}) {
    _log('INFO', message, ctx);
  }

  @override
  void warn(String message, {Map<String, dynamic>? ctx}) {
    _log('WARN', message, ctx);
  }

  @override
  void error(
    String message, {
    Object? exception,
    StackTrace? stackTrace,
    Map<String, dynamic>? ctx,
  }) {
    final fullCtx = <String, dynamic>{...?ctx};
    if (exception != null) {
      fullCtx['exception'] = exception.toString();
    }

    _log('ERROR', message, fullCtx);

    if (exception != null || stackTrace != null) {
      _developerLog(
        message,
        name: tag,
        error: exception,
        stackTrace: stackTrace,
      );
    }
  }

  void _log(String level, String message, Map<String, dynamic>? ctx) {
    final ctxStr = ctx != null && ctx.isNotEmpty ? ' $ctx' : '';

    if (_debugMode) {
      final timestamp = _clock().toIso8601String().substring(11, 23);
      _writeLine('[$timestamp] [$tag/$level] $message$ctxStr');
    } else {
      _developerLog('$message$ctxStr', name: '$tag/$level');
    }
  }

  // ignore: avoid_print
  static void _printLine(String line) => print(line);

  static void _defaultDeveloperLog(
    String message, {
    required String name,
    Object? error,
    StackTrace? stackTrace,
  }) {
    dev.log(message, name: name, error: error, stackTrace: stackTrace);
  }
}
