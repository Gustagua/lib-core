// test/filters/reporte_filter_translator_test.dart
//
// Tests para ReporteFilterTranslator.

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

void main() {
  // Datos de prueba
  late Map<int, Piscina> piscinasMap;

  setUp(() {
    // Crear piscinas de prueba:
    // - Hotel A (cuenta-a): piscinas 1, 2
    // - Hotel B (cuenta-b): piscinas 3, 4, 5
    final now = DateTime.now();
    piscinasMap = {
      1: Piscina(
        id: 1,
        cuentaId: 'cuenta-a',
        nombre: 'Piscina Principal',
        activo: true,
        createdAt: now,
        updatedAt: now,
      ),
      2: Piscina(
        id: 2,
        cuentaId: 'cuenta-a',
        nombre: 'Piscina Infantil',
        activo: true,
        createdAt: now,
        updatedAt: now,
      ),
      3: Piscina(
        id: 3,
        cuentaId: 'cuenta-b',
        nombre: 'Piscina Olimpica',
        activo: true,
        createdAt: now,
        updatedAt: now,
      ),
      4: Piscina(
        id: 4,
        cuentaId: 'cuenta-b',
        nombre: 'Jacuzzi',
        activo: true,
        createdAt: now,
        updatedAt: now,
      ),
      5: Piscina(
        id: 5,
        cuentaId: 'cuenta-b',
        nombre: 'Spa',
        activo: true,
        createdAt: now,
        updatedAt: now,
      ),
    };
  });

  group('[TRANSLATOR] ReporteFilterTranslator - Sin filtros', () {
    test('FilterState vacío genera QueryParams vacío', () {
      const filterState = FilterState();

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.piscinaIds, isNull);
      expect(params.pileteroIds, isNull);
      expect(params.estados, isNull);
      expect(params.hasFilters, false);
    });

    test('paginación se propaga correctamente', () {
      const filterState = FilterState(
        pagination: PaginationParams(offset: 20, limit: 10),
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.offset, 20);
      expect(params.limit, 10);
    });

    test('ordenamiento se propaga correctamente', () {
      const filterState = FilterState(
        sortOption: SortOption.idAsc,
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.orderBy, 'idreporte');
      expect(params.ascending, true);
    });
  });

  group('[TRANSLATOR] ReporteFilterTranslator - Filtro Hotel', () {
    test('hotel se traduce a piscina_ids correctamente', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'hotel_a',
              label: 'Hotel A',
              type: FilterType.hotel,
              value: 'cuenta-a',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      // Hotel A tiene piscinas 1 y 2
      expect(params.piscinaIds, containsAll([1, 2]));
      expect(params.piscinaIds, hasLength(2));
      expect(params.hasFilters, true);
    });

    test('múltiples hoteles combinan sus piscinas', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'hotel_a',
              label: 'Hotel A',
              type: FilterType.hotel,
              value: 'cuenta-a',
            ),
          ),
          ActiveFilter(
            option: const FilterOption(
              id: 'hotel_b',
              label: 'Hotel B',
              type: FilterType.hotel,
              value: 'cuenta-b',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      // Hotel A (1, 2) + Hotel B (3, 4, 5)
      expect(params.piscinaIds, containsAll([1, 2, 3, 4, 5]));
      expect(params.piscinaIds, hasLength(5));
    });

    test('hotel inexistente genera piscina_id imposible', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'hotel_inexistente',
              label: 'Hotel X',
              type: FilterType.hotel,
              value: 'cuenta-inexistente',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      // Debe generar ID imposible para forzar resultado vacío
      expect(params.piscinaIds, [-1]);
    });
  });

  group('[TRANSLATOR] ReporteFilterTranslator - Filtro Estado', () {
    test('estado enviado se mapea correctamente', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'estado_enviado',
              label: 'Enviado',
              type: FilterType.estado,
              value: 1,
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.estados, ['enviado']);
    });

    test('estado borrador se mapea correctamente', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'estado_borrador',
              label: 'Borrador',
              type: FilterType.estado,
              value: 0,
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.estados, ['borrador']);
    });

    test('múltiples estados se combinan', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'estado_enviado',
              label: 'Enviado',
              type: FilterType.estado,
              value: 1,
            ),
          ),
          ActiveFilter(
            option: const FilterOption(
              id: 'estado_aprobado',
              label: 'Aprobado',
              type: FilterType.estado,
              value: 3,
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.estados, containsAll(['enviado', 'aprobado']));
    });
  });

  group('[TRANSLATOR] ReporteFilterTranslator - Filtro Piletero', () {
    test('piletero se propaga correctamente', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'piletero_user1',
              label: 'Juan Pérez',
              type: FilterType.piletero,
              value: 'user-uuid-1',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.pileteroIds, ['user-uuid-1']);
    });
  });

  group('[TRANSLATOR] ReporteFilterTranslator - Filtro Fecha', () {
    test('filtro hoy genera rango del día', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'fecha_hoy',
              label: 'Hoy',
              type: FilterType.fecha,
              value: 'hoy',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      final now = DateTime.now();
      final expectedDesde = DateTime(now.year, now.month, now.day);
      final expectedHasta = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);

      expect(params.fechaDesde, expectedDesde);
      expect(params.fechaHasta, expectedHasta);
    });

    test('filtro semana genera rango de 7 días', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'fecha_semana',
              label: 'Última semana',
              type: FilterType.fecha,
              value: 'semana',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.fechaDesde, isNotNull);
      expect(params.fechaHasta, isNotNull);

      // La diferencia debe ser de ~6 días
      final diff = params.fechaHasta!.difference(params.fechaDesde!);
      expect(diff.inDays, greaterThanOrEqualTo(6));
    });
  });

  group('[TRANSLATOR] ReporteFilterTranslator - Filtros Combinados', () {
    test('hotel + estado + fecha se combinan correctamente', () {
      final filterState = FilterState(
        activeFilters: [
          ActiveFilter(
            option: const FilterOption(
              id: 'hotel_a',
              label: 'Hotel A',
              type: FilterType.hotel,
              value: 'cuenta-a',
            ),
          ),
          ActiveFilter(
            option: const FilterOption(
              id: 'estado_enviado',
              label: 'Enviado',
              type: FilterType.estado,
              value: 1,
            ),
          ),
          ActiveFilter(
            option: const FilterOption(
              id: 'fecha_hoy',
              label: 'Hoy',
              type: FilterType.fecha,
              value: 'hoy',
            ),
          ),
        ],
      );

      final params = ReporteFilterTranslator.translate(
        filterState: filterState,
        piscinasMap: piscinasMap,
      );

      expect(params.piscinaIds, containsAll([1, 2]));
      expect(params.estados, ['enviado']);
      expect(params.fechaDesde, isNotNull);
      expect(params.fechaHasta, isNotNull);
      expect(params.hasFilters, true);
    });
  });
}
