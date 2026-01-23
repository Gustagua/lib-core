// lib/src/filters/reporte_filter_translator.dart
//
// Traduce FilterState del UI a ReporteQueryParams.
// Requiere datos auxiliares para resolver dependencias (ej: hotel → piscinas).

import '../models/pileteria/piscina.dart';
import 'filter_option.dart';
import 'filter_query_builder.dart';
import 'filter_types.dart';
import 'reporte_query_params.dart';

/// Traduce un [FilterState] a [ReporteQueryParams].
///
/// Esta clase resuelve las dependencias como traducir filtros de hotel
/// a IDs de piscinas concretos.
class ReporteFilterTranslator {
  const ReporteFilterTranslator._();

  /// Traduce un FilterState a ReporteQueryParams.
  ///
  /// [filterState] estado de filtros del UI.
  /// [piscinasMap] mapa de piscinas para resolver filtros de hotel.
  ///
  /// Retorna parámetros de query listos para pasar al datasource.
  static ReporteQueryParams translate({
    required FilterState filterState,
    required Map<int, Piscina> piscinasMap,
  }) {
    // Agrupar filtros por tipo
    final byType = <FilterType, List<ActiveFilter>>{};
    for (final filter in filterState.activeFilters) {
      byType.putIfAbsent(filter.option.type, () => []).add(filter);
    }

    // Resolver filtros de hotel a piscina_ids
    List<int>? piscinaIds;
    if (byType.containsKey(FilterType.hotel)) {
      final cuentaIds = byType[FilterType.hotel]!
          .map((f) => f.option.value)
          .whereType<String>()
          .toSet();

      if (cuentaIds.isNotEmpty) {
        piscinaIds = piscinasMap.entries
            .where((e) => cuentaIds.contains(e.value.cuentaId))
            .map((e) => e.key)
            .toList();

        // Si no hay piscinas para los hoteles, devolver lista vacía
        // para que la query no retorne nada
        if (piscinaIds.isEmpty) {
          piscinaIds = [-1]; // ID imposible para forzar resultado vacío
        }
      }
    }

    // Pileteros
    List<String>? pileteroIds;
    if (byType.containsKey(FilterType.piletero)) {
      pileteroIds = byType[FilterType.piletero]!
          .map((f) => f.option.value)
          .whereType<String>()
          .toList();
    }

    // Estados
    List<String>? estados;
    if (byType.containsKey(FilterType.estado)) {
      estados = byType[FilterType.estado]!
          .map((f) => _mapEstadoValue(f.option.value))
          .whereType<String>()
          .toList();
    }

    // Fechas
    DateTime? fechaDesde;
    DateTime? fechaHasta;
    if (byType.containsKey(FilterType.fecha)) {
      for (final filter in byType[FilterType.fecha]!) {
        final value = filter.option.value;
        final (desde, hasta) = _resolveFechaFilter(value, filter.option.metadata);
        fechaDesde = _minDate(fechaDesde, desde);
        fechaHasta = _maxDate(fechaHasta, hasta);
      }
    }

    // Filtros numéricos
    final phFilter = _resolveNumericFilter(byType[FilterType.ph]);
    final cloroFilter = _resolveNumericFilter(byType[FilterType.cloro]);
    final salFilter = _resolveNumericFilter(byType[FilterType.sal]);

    // Revisión
    bool? soloRevisados;
    bool? soloConObservaciones;
    if (byType.containsKey(FilterType.revision)) {
      for (final filter in byType[FilterType.revision]!) {
        final value = filter.option.value;
        if (value == true) {
          soloRevisados = true;
        } else if (value == false) {
          soloRevisados = false;
        } else if (value == 'observaciones') {
          soloConObservaciones = true;
        }
      }
    }

    // Productos
    bool? conProductos;
    bool? sinProductos;
    if (byType.containsKey(FilterType.productos)) {
      for (final filter in byType[FilterType.productos]!) {
        if (filter.option.value == true) {
          conProductos = true;
        } else if (filter.option.value == false) {
          sinProductos = true;
        }
      }
    }

    // Ordenamiento y paginación
    final sortOption = filterState.sortOption;
    final pagination = filterState.pagination;

    return ReporteQueryParams(
      piscinaIds: piscinaIds,
      pileteroIds: pileteroIds,
      estados: estados,
      fechaDesde: fechaDesde,
      fechaHasta: fechaHasta,
      phFilter: phFilter,
      cloroFilter: cloroFilter,
      salFilter: salFilter,
      soloRevisados: soloRevisados,
      soloConObservaciones: soloConObservaciones,
      conProductos: conProductos,
      sinProductos: sinProductos,
      orderBy: sortOption.orderByField,
      ascending: sortOption.isAscending,
      offset: pagination.offset,
      limit: pagination.limit,
    );
  }

  /// Convierte valor de estado a string para la DB.
  static String? _mapEstadoValue(dynamic value) {
    if (value is int) {
      return switch (value) {
        0 => 'borrador',
        1 => 'enviado',
        2 => 'observado',
        3 => 'aprobado',
        _ => null,
      };
    }
    if (value is String) return value;
    return null;
  }

  /// Resuelve un filtro de fecha a rango (desde, hasta).
  static (DateTime?, DateTime?) _resolveFechaFilter(
    dynamic value,
    Map<String, dynamic>? metadata,
  ) {
    final now = DateTime.now();

    return switch (value) {
      'hoy' => (
          DateTime(now.year, now.month, now.day),
          DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
        ),
      'ayer' => () {
          final yesterday = now.subtract(const Duration(days: 1));
          return (
            DateTime(yesterday.year, yesterday.month, yesterday.day),
            DateTime(yesterday.year, yesterday.month, yesterday.day, 23, 59, 59, 999),
          );
        }(),
      'semana' => () {
          final weekAgo = now.subtract(const Duration(days: 6));
          return (
            DateTime(weekAgo.year, weekAgo.month, weekAgo.day),
            DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
          );
        }(),
      'mes' => (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month, now.day, 23, 59, 59, 999),
        ),
      'rango_personalizado' => () {
          DateTime? desde;
          DateTime? hasta;
          if (metadata != null) {
            final dStr = metadata['fechaDesde'] as String?;
            final hStr = metadata['fechaHasta'] as String?;
            if (dStr != null) desde = DateTime.tryParse(dStr);
            if (hStr != null) hasta = DateTime.tryParse(hStr);
          }
          return (desde, hasta);
        }(),
      _ => (null, null),
    };
  }

  /// Resuelve filtro numérico a NumericFilter.
  static NumericFilter? _resolveNumericFilter(List<ActiveFilter>? filters) {
    if (filters == null || filters.isEmpty) return null;

    final filter = filters.last;
    final value = filter.option.value;
    final metadata = filter.option.metadata ?? {};

    ComparisonOperator? op;
    double? threshold;

    if (value == 'personalizado') {
      final opStr = metadata['operator'] as String?;
      threshold = (metadata['value'] as num?)?.toDouble();
      op = _parseOperator(opStr);
    } else if (metadata.containsKey('threshold')) {
      threshold = (metadata['threshold'] as num?)?.toDouble();
      op = _parseOperator(metadata['operator'] as String?);
    }

    if (op != null && threshold != null) {
      return NumericFilter(operator: op, value: threshold);
    }
    return null;
  }

  /// Parsea string de operador a enum.
  static ComparisonOperator? _parseOperator(String? op) {
    return switch (op) {
      '<' => ComparisonOperator.lessThan,
      '<=' => ComparisonOperator.lessThanOrEqual,
      '>' => ComparisonOperator.greaterThan,
      '>=' => ComparisonOperator.greaterThanOrEqual,
      '=' => ComparisonOperator.equal,
      _ => null,
    };
  }

  /// Retorna la fecha menor entre dos (o la no-null).
  static DateTime? _minDate(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a.isBefore(b) ? a : b;
  }

  /// Retorna la fecha mayor entre dos (o la no-null).
  static DateTime? _maxDate(DateTime? a, DateTime? b) {
    if (a == null) return b;
    if (b == null) return a;
    return a.isAfter(b) ? a : b;
  }
}
