import 'package:gustagua_core/gustagua_core.dart';
import 'package:flutter_test/flutter_test.dart';

class _DevCall {
  _DevCall(this.message, this.name, this.error, this.stackTrace);
  final String message;
  final String name;
  final Object? error;
  final StackTrace? stackTrace;
}

class _Harness {
  _Harness({required bool debugMode, String? tag}) {
    logger = tag == null
        ? ConsoleLogger(
            debugMode: debugMode,
            clock: () => DateTime.utc(2026, 12, 22, 13, 4, 5, 678),
            writeLine: lines.add,
            developerLog: _dev,
          )
        : ConsoleLogger(
            tag: tag,
            debugMode: debugMode,
            clock: () => DateTime.utc(2026, 12, 22, 13, 4, 5, 678),
            writeLine: lines.add,
            developerLog: _dev,
          );
  }

  final lines = <String>[];
  final devCalls = <_DevCall>[];
  late final ConsoleLogger logger;

  void _dev(
    String message, {
    required String name,
    Object? error,
    StackTrace? stackTrace,
  }) {
    devCalls.add(_DevCall(message, name, error, stackTrace));
  }
}

void main() {
  group('ConsoleLogger en modo desarrollo', () {
    test('es un LoggerPort con tag por defecto GPG', () {
      final h = _Harness(debugMode: true);
      expect(h.logger, isA<LoggerPort>());
      expect(h.logger.tag, 'GPG');
    });

    test('imprime cada nivel con hora, tag y nivel', () {
      final h = _Harness(debugMode: true);
      h.logger
        ..debug('d')
        ..info('i')
        ..warn('w')
        ..error('e');
      expect(h.lines, [
        '[13:04:05.678] [GPG/DEBUG] d',
        '[13:04:05.678] [GPG/INFO] i',
        '[13:04:05.678] [GPG/WARN] w',
        '[13:04:05.678] [GPG/ERROR] e',
      ]);
      expect(h.devCalls, isEmpty);
    });

    test('agrega el contexto solo si no está vacío', () {
      final h = _Harness(debugMode: true, tag: 'X');
      h.logger
        ..info('con', ctx: {'a': 1})
        ..info('vacío', ctx: {})
        ..info('nulo');
      expect(h.lines, [
        '[13:04:05.678] [X/INFO] con {a: 1}',
        '[13:04:05.678] [X/INFO] vacío',
        '[13:04:05.678] [X/INFO] nulo',
      ]);
    });

    test('error con excepción la suma al contexto y registra en developer', () {
      final h = _Harness(debugMode: true);
      final st = StackTrace.current;
      final ex = StateError('boom');
      h.logger.error('falló', exception: ex, stackTrace: st, ctx: {'id': 7});
      expect(h.lines, hasLength(1));
      expect(h.lines.single, contains('[GPG/ERROR] falló'));
      expect(h.lines.single, contains('id: 7'));
      expect(h.lines.single, contains('exception: Bad state: boom'));
      expect(h.devCalls, hasLength(1));
      expect(h.devCalls.single.message, 'falló');
      expect(h.devCalls.single.name, 'GPG');
      expect(h.devCalls.single.error, same(ex));
      expect(h.devCalls.single.stackTrace, same(st));
    });

    test('error solo con traza registra en developer; sin ambos, no', () {
      final h = _Harness(debugMode: true);
      h.logger.error('a', stackTrace: StackTrace.current);
      expect(h.devCalls, hasLength(1));
      h.logger.error('b');
      expect(h.devCalls, hasLength(1));
    });

    test('no modifica el mapa de contexto recibido', () {
      final h = _Harness(debugMode: true);
      final ctx = <String, dynamic>{'a': 1};
      h.logger.error('e', exception: Exception('x'), ctx: ctx);
      expect(ctx, {'a': 1});
    });

    test('mensaje vacío y texto largo no rompen', () {
      final h = _Harness(debugMode: true);
      h.logger
        ..info('')
        ..info('x' * 5000);
      expect(h.lines, hasLength(2));
      expect(h.lines.last, endsWith('x' * 5000));
    });
  });

  group('ConsoleLogger en modo producto', () {
    test('debug no emite nada', () {
      final h = _Harness(debugMode: false);
      h.logger.debug('d', ctx: {'a': 1});
      expect(h.lines, isEmpty);
      expect(h.devCalls, isEmpty);
    });

    test('info, warn y error van a developer con tag/nivel y sin imprimir', () {
      final h = _Harness(debugMode: false);
      h.logger
        ..info('i', ctx: {'a': 1})
        ..warn('w')
        ..error('e');
      expect(h.lines, isEmpty);
      expect(h.devCalls.map((c) => c.name), [
        'GPG/INFO',
        'GPG/WARN',
        'GPG/ERROR',
      ]);
      expect(h.devCalls.first.message, 'i {a: 1}');
    });

    test('error con excepción registra la línea y la excepción con traza', () {
      final h = _Harness(debugMode: false);
      final ex = Exception('x');
      final st = StackTrace.current;
      h.logger.error('e', exception: ex, stackTrace: st);
      expect(h.devCalls, hasLength(2));
      expect(h.devCalls.first.name, 'GPG/ERROR');
      expect(h.devCalls.first.message, contains('exception: Exception: x'));
      expect(h.devCalls.last.name, 'GPG');
      expect(h.devCalls.last.error, same(ex));
      expect(h.devCalls.last.stackTrace, same(st));
    });
  });

  group('ConsoleLogger con los valores por defecto', () {
    test('no lanza con ningún nivel', () {
      final logger = ConsoleLogger();
      expect(() {
        logger.debug('d');
        logger.info('i');
        logger.warn('w');
        logger.error(
          'e',
          exception: Exception('x'),
          stackTrace: StackTrace.current,
        );
      }, returnsNormally);
    });
  });
}
