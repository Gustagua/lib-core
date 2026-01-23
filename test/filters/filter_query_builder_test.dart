// test/filters/filter_query_builder_test.dart
//
// Tests para el constructor de queries con filtros.

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';

void main() {
  group('[FILTER] PaginationParams', () {
    test('valores por defecto', () {
      const params = PaginationParams();
      
      expect(params.offset, 0);
      expect(params.limit, 20);
    });

    test('nextPage incrementa offset', () {
      const params = PaginationParams(offset: 0, limit: 20);
      final next = params.nextPage();
      
      expect(next.offset, 20);
      expect(next.limit, 20);
    });

    test('reset vuelve a offset 0', () {
      const params = PaginationParams(offset: 40, limit: 20);
      final reset = params.reset();
      
      expect(reset.offset, 0);
      expect(reset.limit, 20);
    });

    test('copyWith actualiza campos', () {
      const params = PaginationParams(offset: 10, limit: 15);
      final copy = params.copyWith(offset: 20);
      
      expect(copy.offset, 20);
      expect(copy.limit, 15);
    });
  });

  group('[FILTER] FilterState', () {
    test('estado inicial sin filtros', () {
      const state = FilterState();
      
      expect(state.hasActiveFilters, false);
      expect(state.activeFilters, isEmpty);
      expect(state.sortOption, SortOption.fechaDesc);
      expect(state.pagination.offset, 0);
    });

    test('addFilter agrega filtro y resetea paginación', () {
      const state = FilterState(
        pagination: PaginationParams(offset: 40),
      );
      
      const option = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );
      
      final newState = state.addFilter(option);
      
      expect(newState.hasActiveFilters, true);
      expect(newState.activeFilters.length, 1);
      expect(newState.pagination.offset, 0); // Reset
    });

    test('addFilter reemplaza filtros del mismo tipo', () {
      const option1 = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );
      
      const option2 = FilterOption(
        id: 'estado_malo',
        label: 'Malo',
        type: FilterType.estado,
        value: 1,
      );

      var state = const FilterState();
      state = state.addFilter(option1);
      expect(state.activeFilters.length, 1);
      
      state = state.addFilter(option2);
      expect(state.activeFilters.length, 1); // Reemplazó, no agregó
      expect(state.activeFilters.first.option.id, 'estado_malo');
    });

    test('removeFilter quita filtro y resetea paginación', () {
      const option = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      state = state.copyWith(pagination: const PaginationParams(offset: 20));
      
      final filter = state.activeFilters.first;
      final newState = state.removeFilter(filter);
      
      expect(newState.hasActiveFilters, false);
      expect(newState.pagination.offset, 0);
    });

    test('clearFilters limpia todos los filtros', () {
      const option1 = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );
      
      const option2 = FilterOption(
        id: 'fecha_hoy',
        label: 'Hoy',
        type: FilterType.fecha,
        value: 'hoy',
      );

      var state = const FilterState();
      state = state.addFilter(option1);
      state = state.addFilter(option2);
      expect(state.activeFilters.length, 2);
      
      final cleared = state.clearFilters();
      expect(cleared.hasActiveFilters, false);
    });

    test('changeSort cambia ordenamiento y resetea paginación', () {
      var state = const FilterState(
        pagination: PaginationParams(offset: 40),
      );
      
      state = state.changeSort(SortOption.idAsc);
      
      expect(state.sortOption, SortOption.idAsc);
      expect(state.pagination.offset, 0);
    });

    test('nextPage incrementa paginación', () {
      const state = FilterState();
      final next = state.nextPage();
      
      expect(next.pagination.offset, 20);
    });

    test('getFiltersOfType retorna solo filtros del tipo', () {
      const estadoOption = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );
      
      const fechaOption = FilterOption(
        id: 'fecha_hoy',
        label: 'Hoy',
        type: FilterType.fecha,
        value: 'hoy',
      );

      var state = const FilterState();
      state = state.addFilter(estadoOption);
      state = state.addFilter(fechaOption);
      
      final estadoFilters = state.getFiltersOfType(FilterType.estado);
      expect(estadoFilters.length, 1);
      expect(estadoFilters.first.option.id, 'estado_bueno');
    });
  });

  group('[FILTER] FilterQueryBuilder', () {
    test('build con estado vacío retorna parámetros por defecto', () {
      const state = FilterState();
      final params = FilterQueryBuilder.build(state);
      
      expect(params['filters'], isEmpty);
      expect(params['order'], ('fecha_creado', false));
      expect(params['range'], (0, 19));
    });

    test('build con filtro de estado genera filtro correcto', () {
      const option = FilterOption(
        id: 'estado_bueno',
        label: 'Bueno',
        type: FilterType.estado,
        value: 3,
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      
      final params = FilterQueryBuilder.build(state);
      final filters = params['filters'] as Map<String, dynamic>;
      
      expect(filters['estado_piscina'], {'eq': 3});
    });

    test('build con filtro numérico < genera lt', () {
      const option = FilterOption(
        id: 'ph_menor_7',
        label: 'pH < 7',
        type: FilterType.ph,
        value: 'menor_7',
        metadata: {'threshold': 7.0, 'operator': '<'},
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      
      final params = FilterQueryBuilder.build(state);
      final filters = params['filters'] as Map<String, dynamic>;
      
      expect(filters['ph'], {'lt': 7.0});
    });

    test('build con filtro numérico > genera gt', () {
      const option = FilterOption(
        id: 'cloro_mayor_3',
        label: 'Cloro > 3',
        type: FilterType.cloro,
        value: 'mayor_3',
        metadata: {'threshold': 3.0, 'operator': '>'},
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      
      final params = FilterQueryBuilder.build(state);
      final filters = params['filters'] as Map<String, dynamic>;
      
      expect(filters['cloro_libre'], {'gt': 3.0});
    });

    test('build con filtro fecha hoy genera rango correcto', () {
      const option = FilterOption(
        id: 'fecha_hoy',
        label: 'Hoy',
        type: FilterType.fecha,
        value: 'hoy',
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      
      final params = FilterQueryBuilder.build(state);
      final filters = params['filters'] as Map<String, dynamic>;
      
      expect(filters.containsKey('fecha_creado'), true);
      expect(filters['fecha_creado']['gte'], isNotNull);
      expect(filters['fecha_creado']['lt'], isNotNull);
    });

    test('build con ordenamiento distinto', () {
      var state = const FilterState();
      state = state.changeSort(SortOption.idAsc);
      
      final params = FilterQueryBuilder.build(state);
      
      expect(params['order'], ('idreporte', true));
    });

    test('build con paginación avanzada', () {
      var state = const FilterState(
        pagination: PaginationParams(offset: 40, limit: 10),
      );
      
      final params = FilterQueryBuilder.build(state);
      
      expect(params['range'], (40, 49));
    });

    test('build con filtro revisión revisado', () {
      const option = FilterOption(
        id: 'revision_revisado',
        label: 'Revisado',
        type: FilterType.revision,
        value: true,
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      
      final params = FilterQueryBuilder.build(state);
      final filters = params['filters'] as Map<String, dynamic>;
      
      expect(filters['revisor_id'], {'not.is': null});
    });

    test('build con filtro revisión pendiente', () {
      const option = FilterOption(
        id: 'revision_pendiente',
        label: 'Pendiente',
        type: FilterType.revision,
        value: false,
      );
      
      var state = const FilterState();
      state = state.addFilter(option);
      
      final params = FilterQueryBuilder.build(state);
      final filters = params['filters'] as Map<String, dynamic>;
      
      expect(filters['revisor_id'], {'is': null});
    });
  });
}
