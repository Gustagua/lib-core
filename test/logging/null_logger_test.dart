import 'package:gustagua_core/gustagua_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NullLogger', () {
    test('es un LoggerPort y se puede usar como const', () {
      const LoggerPort logger = NullLogger();
      expect(logger, isA<LoggerPort>());
    });

    test('no lanza con ningún nivel ni con argumentos límite', () {
      const logger = NullLogger();
      expect(() {
        logger.debug('');
        logger.info('x' * 10000, ctx: {'a': null, 'b': 1});
        logger.warn('w', ctx: const {});
        logger.error(
          'e',
          exception: Exception('boom'),
          stackTrace: StackTrace.current,
          ctx: {'k': 'v'},
        );
        logger.error('sin detalle');
      }, returnsNormally);
    });
  });
}
