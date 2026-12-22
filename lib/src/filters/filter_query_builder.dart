// lib/src/filters/filter_query_builder.dart
//
// Constructor de queries con filtros para Supabase.

import 'filter_option.dart';
import 'filter_types.dart';

/// Parámetros de paginación.
class PaginationParams {
  const PaginationParams({
    this.offset = 0,
    this.limit = 20,
  });

  final int offset;
  final int limit;

  PaginationParams copyWith({int? offset, int? limit}) {
    return PaginationParams(
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }

  /// Crea params para la siguiente página.
  PaginationParams nextPage() => copyWith(offset: offset + limit);

  /// Resetea a la primera página.
  PaginationParams reset() => copyWith(offset: 0);
}

/// Representa el estado completo de filtros, orden y paginación.
class FilterState {
  const FilterState({
    this.activeFilters = const [],
    this.sortOption = SortOption.fechaDesc,
    this.pagination = const PaginationParams(),
    this.customDateRange,
    this.customNumericValues = const {},
  });

  final List<ActiveFilter> activeFilters;
  final SortOption sortOption;
  final PaginationParams pagination;
  
  /// Rango de fechas personalizado (si se usa filtro 'fecha_rango_personalizado').
  final (DateTime, DateTime)? customDateRange;
  
  /// Valores numéricos personalizados por tipo de filtro.
  final Map<FilterType, (double, double)> customNumericValues;

  /// Verifica si hay filtros activos.
  bool get hasActiveFilters => activeFilters.isNotEmpty;

  /// Obtiene filtros activos de un tipo específico.
  List<ActiveFilter> getFiltersOfType(FilterType type) {
    return activeFilters.where((f) => f.option.type == type).toList();
  }

  /// Verifica si un tipo de filtro está activo.
  bool hasFilterOfType(FilterType type) {
    return activeFilters.any((f) => f.option.type == type);
  }

  /// Crea una copia con filtro agregado.
  FilterState addFilter(FilterOption option) {
    // Remover filtros existentes del mismo tipo si no permite múltiples
    final newFilters = activeFilters
        .where((f) => f.option.type != option.type)
        .toList()
      ..add(ActiveFilter(option: option));
    
    return copyWith(
      activeFilters: newFilters,
      pagination: pagination.reset(),
    );
  }

  /// Crea una copia con filtro removido.
  FilterState removeFilter(ActiveFilter filter) {
    return copyWith(
      activeFilters: activeFilters.where((f) => f != filter).toList(),
      pagination: pagination.reset(),
    );
  }

  /// Crea una copia sin filtros.
  FilterState clearFilters() {
    return copyWith(
      activeFilters: [],
      pagination: pagination.reset(),
    );
  }

  /// Crea una copia con nuevo orden.
  FilterState changeSort(SortOption newSort) {
    return copyWith(
      sortOption: newSort,
      pagination: pagination.reset(),
    );
  }

  /// Crea una copia para la siguiente página.
  FilterState nextPage() {
    return copyWith(pagination: pagination.nextPage());
  }

  /// Crea una copia reseteando paginación.
  FilterState resetPagination() {
    return copyWith(pagination: pagination.reset());
  }

  FilterState copyWith({
    List<ActiveFilter>? activeFilters,
    SortOption? sortOption,
    PaginationParams? pagination,
    (DateTime, DateTime)? customDateRange,
    Map<FilterType, (double, double)>? customNumericValues,
  }) {
    return FilterState(
      activeFilters: activeFilters ?? this.activeFilters,
      sortOption: sortOption ?? this.sortOption,
      pagination: pagination ?? this.pagination,
      customDateRange: customDateRange ?? this.customDateRange,
      customNumericValues: customNumericValues ?? this.customNumericValues,
    );
  }
}

/// Constructor de parámetros de query para Supabase.
///
/// Convierte un FilterState en parámetros que se pueden usar
/// con el cliente de Supabase.
class FilterQueryBuilder {
  FilterQueryBuilder._();

  /// Construye los parámetros de filtrado para una query.
  ///
  /// Retorna un mapa con:
  /// - 'filters': `Map<String, dynamic>` con filtros (para .eq, .lt, .gt, etc)
  /// - 'order': (String field, bool ascending)
  /// - 'range': (int from, int to)
  static Map<String, dynamic> build(FilterState state) {
    final filters = <String, dynamic>{};
    
    for (final activeFilter in state.activeFilters) {
      final option = activeFilter.option;
      
      switch (option.type) {
        case FilterType.estado:
          filters['estado_piscina'] = {'eq': option.value};
          break;
          
        case FilterType.ph:
          _addNumericFilter(filters, 'ph', option, state);
          break;
          
        case FilterType.cloro:
          _addNumericFilter(filters, 'cloro_libre', option, state);
          break;
          
        case FilterType.sal:
          _addNumericFilter(filters, 'sal_ppm', option, state);
          break;
          
        case FilterType.fecha:
          _addDateFilter(filters, option, state);
          break;
          
        case FilterType.revision:
          if (option.value == true) {
            filters['revisor_id'] = {'not.is': null};
          } else if (option.value == false) {
            filters['revisor_id'] = {'is': null};
          } else if (option.value == 'observaciones') {
            filters['observaciones_revisor'] = {'not.is': null};
          }
          break;
          
        case FilterType.piletero:
          filters['piletero_id'] = {'eq': option.value};
          break;
          
        case FilterType.hotel:
          filters['cuenta_id'] = {'eq': option.value};
          break;
          
        case FilterType.productos:
          // Este filtro requiere un join o subquery
          filters['has_productos'] = {'eq': option.value};
          break;
      }
    }

    return {
      'filters': filters,
      'order': (state.sortOption.orderByField, state.sortOption.isAscending),
      'range': (state.pagination.offset, state.pagination.offset + state.pagination.limit - 1),
    };
  }

  static void _addNumericFilter(
    Map<String, dynamic> filters,
    String field,
    FilterOption option,
    FilterState state,
  ) {
    if (option.value == 'personalizado') {
      final customRange = state.customNumericValues[option.type];
      if (customRange != null) {
        filters[field] = {
          'gte': customRange.$1,
          'lte': customRange.$2,
        };
      }
    } else {
      final op = option.operator;
      final threshold = option.threshold;
      if (op != null && threshold != null) {
        filters[field] = switch (op) {
          FilterOperator.lessThan => {'lt': threshold},
          FilterOperator.greaterThan => {'gt': threshold},
          FilterOperator.equals => {'eq': threshold},
          FilterOperator.between => {
            'gte': option.range?.$1,
            'lte': option.range?.$2,
          },
        };
      }
    }
  }

  static void _addDateFilter(
    Map<String, dynamic> filters,
    FilterOption option,
    FilterState state,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    switch (option.value) {
      case 'hoy':
        filters['fecha_creado'] = {
          'gte': today.toIso8601String(),
          'lt': today.add(const Duration(days: 1)).toIso8601String(),
        };
        break;
        
      case 'ayer':
        final yesterday = today.subtract(const Duration(days: 1));
        filters['fecha_creado'] = {
          'gte': yesterday.toIso8601String(),
          'lt': today.toIso8601String(),
        };
        break;
        
      case 'semana':
        final weekAgo = today.subtract(const Duration(days: 7));
        filters['fecha_creado'] = {
          'gte': weekAgo.toIso8601String(),
        };
        break;
        
      case 'mes':
        final monthStart = DateTime(now.year, now.month, 1);
        filters['fecha_creado'] = {
          'gte': monthStart.toIso8601String(),
        };
        break;
        
      case 'rango':
        if (state.customDateRange != null) {
          final (start, end) = state.customDateRange!;
          filters['fecha_creado'] = {
            'gte': start.toIso8601String(),
            'lt': end.add(const Duration(days: 1)).toIso8601String(),
          };
        }
        break;
    }
  }
}
