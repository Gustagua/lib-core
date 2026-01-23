// test/filters/reporte_query_params_test.dart
//
// Tests para ReporteQueryParams DTO.

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

void main() {
  group('[DTO] ReporteQueryParams', () {
    test('valores por defecto', () {
      const params = ReporteQueryParams();

      expect(params.piscinaIds, isNull);
      expect(params.pileteroIds, isNull);
      expect(params.estados, isNull);
      expect(params.fechaDesde, isNull);
      expect(params.fechaHasta, isNull);
      expect(params.phFilter, isNull);
      expect(params.cloroFilter, isNull);
      expect(params.salFilter, isNull);
      expect(params.soloRevisados, isNull);
      expect(params.soloConObservaciones, isNull);
      expect(params.conProductos, isNull);
      expect(params.sinProductos, isNull);
      expect(params.orderBy, 'realizado_en');
      expect(params.ascending, false);
      expect(params.offset, 0);
      expect(params.limit, 20);
    });

    test('hasFilters es false sin filtros', () {
      const params = ReporteQueryParams();
      expect(params.hasFilters, false);
    });

    test('hasFilters es true con piscinaIds', () {
      const params = ReporteQueryParams(piscinaIds: [1, 2, 3]);
      expect(params.hasFilters, true);
    });

    test('hasFilters es true con pileteroIds', () {
      const params = ReporteQueryParams(pileteroIds: ['user-1']);
      expect(params.hasFilters, true);
    });

    test('hasFilters es true con estados', () {
      const params = ReporteQueryParams(estados: ['enviado']);
      expect(params.hasFilters, true);
    });

    test('hasFilters es true con fechas', () {
      final params = ReporteQueryParams(
        fechaDesde: DateTime(2026, 1, 1),
      );
      expect(params.hasFilters, true);
    });

    test('hasFilters es true con filtro numérico', () {
      const params = ReporteQueryParams(
        phFilter: NumericFilter(
          operator: ComparisonOperator.lessThan,
          value: 7.0,
        ),
      );
      expect(params.hasFilters, true);
    });

    test('hasFilters es true con soloRevisados', () {
      const params = ReporteQueryParams(soloRevisados: true);
      expect(params.hasFilters, true);
    });

    test('copyWith actualiza campos', () {
      const original = ReporteQueryParams(
        offset: 0,
        limit: 20,
      );

      final copy = original.copyWith(
        piscinaIds: [1, 2],
        offset: 20,
      );

      expect(copy.piscinaIds, [1, 2]);
      expect(copy.offset, 20);
      expect(copy.limit, 20); // No cambió
    });

    test('copyWith preserva valores existentes', () {
      const original = ReporteQueryParams(
        pileteroIds: ['user-1'],
        estados: ['enviado'],
      );

      final copy = original.copyWith(offset: 40);

      expect(copy.pileteroIds, ['user-1']);
      expect(copy.estados, ['enviado']);
      expect(copy.offset, 40);
    });
  });

  group('[DTO] NumericFilter', () {
    test('crea filtro lessThan', () {
      const filter = NumericFilter(
        operator: ComparisonOperator.lessThan,
        value: 7.0,
      );

      expect(filter.operator, ComparisonOperator.lessThan);
      expect(filter.value, 7.0);
    });

    test('crea filtro greaterThan', () {
      const filter = NumericFilter(
        operator: ComparisonOperator.greaterThan,
        value: 3.0,
      );

      expect(filter.operator, ComparisonOperator.greaterThan);
      expect(filter.value, 3.0);
    });

    test('toString muestra información útil', () {
      const filter = NumericFilter(
        operator: ComparisonOperator.equal,
        value: 7.2,
      );

      expect(filter.toString(), contains('equal'));
      expect(filter.toString(), contains('7.2'));
    });
  });

  group('[DTO] ComparisonOperator', () {
    test('todos los operadores existen', () {
      expect(ComparisonOperator.values, hasLength(5));
      expect(ComparisonOperator.values, contains(ComparisonOperator.lessThan));
      expect(ComparisonOperator.values, contains(ComparisonOperator.lessThanOrEqual));
      expect(ComparisonOperator.values, contains(ComparisonOperator.greaterThan));
      expect(ComparisonOperator.values, contains(ComparisonOperator.greaterThanOrEqual));
      expect(ComparisonOperator.values, contains(ComparisonOperator.equal));
    });
  });
}
