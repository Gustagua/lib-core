// lib/src/filters/reporte_query_params.dart
//
// DTO para parámetros de query de reportes.
// Desacoplado de cualquier implementación de base de datos.

/// Operador de comparación para filtros numéricos.
enum ComparisonOperator {
  lessThan,
  lessThanOrEqual,
  greaterThan,
  greaterThanOrEqual,
  equal,
}

/// Filtro numérico con operador y valor.
class NumericFilter {
  const NumericFilter({
    required this.operator,
    required this.value,
  });

  final ComparisonOperator operator;
  final double value;

  @override
  String toString() => 'NumericFilter($operator, $value)';
}

/// Parámetros de query para reportes.
///
/// DTO inmutable que representa todos los filtros y opciones de query.
/// Desacoplado de cualquier implementación específica (Supabase, SQL, etc).
///
/// El repositorio o servicio que usa esto es responsable de:
/// 1. Construir este objeto desde un FilterState del UI
/// 2. Resolver dependencias (ej: hotel → piscina_ids)
/// 3. Pasarlo al datasource que lo traduce a queries específicas
class ReporteQueryParams {
  const ReporteQueryParams({
    this.piscinaIds,
    this.pileteroIds,
    this.estados,
    this.fechaDesde,
    this.fechaHasta,
    this.phFilter,
    this.cloroFilter,
    this.salFilter,
    this.soloRevisados,
    this.soloConObservaciones,
    this.conProductos,
    this.sinProductos,
    this.orderBy = 'realizado_en',
    this.ascending = false,
    this.offset = 0,
    this.limit = 20,
  });

  /// IDs de piscinas a filtrar (ya resueltos desde hotel/cuenta).
  final List<int>? piscinaIds;

  /// IDs de pileteros a filtrar.
  final List<String>? pileteroIds;

  /// Estados a filtrar (como strings: 'borrador', 'enviado', etc).
  final List<String>? estados;

  /// Fecha desde (inclusive).
  final DateTime? fechaDesde;

  /// Fecha hasta (inclusive).
  final DateTime? fechaHasta;

  /// Filtro de pH.
  final NumericFilter? phFilter;

  /// Filtro de cloro.
  final NumericFilter? cloroFilter;

  /// Filtro de sal.
  final NumericFilter? salFilter;

  /// Solo reportes revisados (revisor != null).
  final bool? soloRevisados;

  /// Solo reportes con observaciones no vacías.
  final bool? soloConObservaciones;

  /// Solo reportes con productos usados.
  final bool? conProductos;

  /// Solo reportes sin productos usados.
  final bool? sinProductos;

  /// Campo por el cual ordenar.
  final String orderBy;

  /// Orden ascendente (true) o descendente (false).
  final bool ascending;

  /// Offset para paginación.
  final int offset;

  /// Límite de registros.
  final int limit;

  /// Crea una copia con los valores especificados.
  ReporteQueryParams copyWith({
    List<int>? piscinaIds,
    List<String>? pileteroIds,
    List<String>? estados,
    DateTime? fechaDesde,
    DateTime? fechaHasta,
    NumericFilter? phFilter,
    NumericFilter? cloroFilter,
    NumericFilter? salFilter,
    bool? soloRevisados,
    bool? soloConObservaciones,
    bool? conProductos,
    bool? sinProductos,
    String? orderBy,
    bool? ascending,
    int? offset,
    int? limit,
  }) {
    return ReporteQueryParams(
      piscinaIds: piscinaIds ?? this.piscinaIds,
      pileteroIds: pileteroIds ?? this.pileteroIds,
      estados: estados ?? this.estados,
      fechaDesde: fechaDesde ?? this.fechaDesde,
      fechaHasta: fechaHasta ?? this.fechaHasta,
      phFilter: phFilter ?? this.phFilter,
      cloroFilter: cloroFilter ?? this.cloroFilter,
      salFilter: salFilter ?? this.salFilter,
      soloRevisados: soloRevisados ?? this.soloRevisados,
      soloConObservaciones: soloConObservaciones ?? this.soloConObservaciones,
      conProductos: conProductos ?? this.conProductos,
      sinProductos: sinProductos ?? this.sinProductos,
      orderBy: orderBy ?? this.orderBy,
      ascending: ascending ?? this.ascending,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }

  /// Si tiene algún filtro activo (excluye paginación y orden).
  bool get hasFilters =>
      piscinaIds != null ||
      pileteroIds != null ||
      estados != null ||
      fechaDesde != null ||
      fechaHasta != null ||
      phFilter != null ||
      cloroFilter != null ||
      salFilter != null ||
      soloRevisados != null ||
      soloConObservaciones != null ||
      conProductos != null ||
      sinProductos != null;

  @override
  String toString() => 'ReporteQueryParams('
      'piscinaIds: $piscinaIds, '
      'pileteroIds: $pileteroIds, '
      'estados: $estados, '
      'fechaDesde: $fechaDesde, '
      'fechaHasta: $fechaHasta, '
      'phFilter: $phFilter, '
      'cloroFilter: $cloroFilter, '
      'salFilter: $salFilter, '
      'soloRevisados: $soloRevisados, '
      'conProductos: $conProductos, '
      'offset: $offset, '
      'limit: $limit)';
}
