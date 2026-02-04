// lib/src/filters/filter_option.dart
//
// Modelo para opciones de filtro.

import 'package:flutter/widgets.dart';

import 'filter_types.dart';

/// Operadores de comparación para filtros numéricos.
enum FilterOperator {
  equals,
  lessThan,
  greaterThan,
  between,
}

/// Modelo que representa una opción de filtro seleccionable.
class FilterOption {
  const FilterOption({
    required this.id,
    required this.label,
    required this.type,
    required this.value,
    this.icon,
    this.metadata,
  });

  /// ID único de la opción (ej: 'ph_menor_7').
  final String id;

  /// Etiqueta visible al usuario.
  final String label;

  /// Tipo de filtro.
  final FilterType type;

  /// Ícono opcional para UI.
  final IconData? icon;

  /// Valor del filtro (puede ser cualquier tipo).
  final dynamic value;

  /// Metadatos adicionales (threshold, operator, etc).
  final Map<String, dynamic>? metadata;

  /// Obtiene el operador de comparación si existe en metadata.
  FilterOperator? get operator {
    final op = metadata?['operator'];
    if (op == null) return null;
    return switch (op) {
      '<' => FilterOperator.lessThan,
      '>' => FilterOperator.greaterThan,
      '=' => FilterOperator.equals,
      'between' => FilterOperator.between,
      _ => null,
    };
  }

  /// Obtiene el threshold si existe en metadata.
  double? get threshold => metadata?['threshold'] as double?;

  /// Obtiene el rango si existe en metadata (para 'between').
  (double, double)? get range {
    final min = metadata?['min'] as double?;
    final max = metadata?['max'] as double?;
    if (min != null && max != null) {
      return (min, max);
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FilterOption && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  /// Crea una copia con campos actualizados.
  FilterOption copyWith({
    String? id,
    String? label,
    FilterType? type,
    dynamic value,
    Map<String, dynamic>? metadata,
  }) {
    return FilterOption(
      id: id ?? this.id,
      label: label ?? this.label,
      type: type ?? this.type,
      value: value ?? this.value,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Filtro activo aplicado.
class ActiveFilter {
  ActiveFilter({
    required this.option,
    DateTime? appliedAt,
  }) : appliedAt = appliedAt ?? DateTime.now();

  final FilterOption option;
  final DateTime appliedAt;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActiveFilter && runtimeType == other.runtimeType && option.id == other.option.id;

  @override
  int get hashCode => option.id.hashCode;
}

/// Clase con opciones de filtro predefinidas.
class FilterOptions {
  FilterOptions._();

  static const List<FilterOption> estado = [
    FilterOption(
      id: 'estado_excelente',
      label: 'Excelente',
      type: FilterType.estado,
      value: 4,
    ),
    FilterOption(
      id: 'estado_bueno',
      label: 'Bueno',
      type: FilterType.estado,
      value: 3,
    ),
    FilterOption(
      id: 'estado_regular',
      label: 'Regular',
      type: FilterType.estado,
      value: 2,
    ),
    FilterOption(
      id: 'estado_malo',
      label: 'Malo',
      type: FilterType.estado,
      value: 1,
    ),
    FilterOption(
      id: 'estado_muy_malo',
      label: 'Muy malo',
      type: FilterType.estado,
      value: 0,
    ),
  ];

  static const List<FilterOption> ph = [
    FilterOption(
      id: 'ph_personalizado',
      label: 'Valor personalizado',
      type: FilterType.ph,
      value: 'personalizado',
    ),
    FilterOption(
      id: 'ph_menor_7',
      label: 'pH menor a 7.0',
      type: FilterType.ph,
      value: 'menor_7',
      metadata: {'threshold': 7.0, 'operator': '<'},
    ),
    FilterOption(
      id: 'ph_mayor_8',
      label: 'pH mayor a 8.0',
      type: FilterType.ph,
      value: 'mayor_8',
      metadata: {'threshold': 8.0, 'operator': '>'},
    ),
  ];

  static const List<FilterOption> cloro = [
    FilterOption(
      id: 'cloro_personalizado',
      label: 'Valor personalizado',
      type: FilterType.cloro,
      value: 'personalizado',
    ),
    FilterOption(
      id: 'cloro_menor_1',
      label: 'Cloro menor a 1.0 ppm',
      type: FilterType.cloro,
      value: 'menor_1',
      metadata: {'threshold': 1.0, 'operator': '<'},
    ),
    FilterOption(
      id: 'cloro_mayor_3',
      label: 'Cloro mayor a 3.0 ppm',
      type: FilterType.cloro,
      value: 'mayor_3',
      metadata: {'threshold': 3.0, 'operator': '>'},
    ),
  ];

  static const List<FilterOption> sal = [
    FilterOption(
      id: 'sal_personalizado',
      label: 'Valor personalizado',
      type: FilterType.sal,
      value: 'personalizado',
    ),
    FilterOption(
      id: 'sal_menor_3000',
      label: 'Sal menor a 3000 ppm',
      type: FilterType.sal,
      value: 'menor_3000',
      metadata: {'threshold': 3000.0, 'operator': '<'},
    ),
    FilterOption(
      id: 'sal_mayor_4000',
      label: 'Sal mayor a 4000 ppm',
      type: FilterType.sal,
      value: 'mayor_4000',
      metadata: {'threshold': 4000.0, 'operator': '>'},
    ),
  ];

  static const List<FilterOption> productos = [
    FilterOption(
      id: 'productos_usado',
      label: 'Se usaron productos',
      type: FilterType.productos,
      value: true,
    ),
    FilterOption(
      id: 'productos_no_usado',
      label: 'No se usaron productos',
      type: FilterType.productos,
      value: false,
    ),
  ];

  static const List<FilterOption> fecha = [
    FilterOption(
      id: 'fecha_rango_personalizado',
      label: 'Rango personalizado',
      type: FilterType.fecha,
      value: 'rango',
    ),
    FilterOption(
      id: 'fecha_hoy',
      label: 'Hoy',
      type: FilterType.fecha,
      value: 'hoy',
    ),
    FilterOption(
      id: 'fecha_ayer',
      label: 'Ayer',
      type: FilterType.fecha,
      value: 'ayer',
    ),
    FilterOption(
      id: 'fecha_semana',
      label: 'Últimos 7 días',
      type: FilterType.fecha,
      value: 'semana',
    ),
    FilterOption(
      id: 'fecha_mes',
      label: 'Este mes',
      type: FilterType.fecha,
      value: 'mes',
    ),
  ];

  static const List<FilterOption> revision = [
    FilterOption(
      id: 'revision_revisado',
      label: 'Revisado',
      type: FilterType.revision,
      value: true,
    ),
    FilterOption(
      id: 'revision_pendiente',
      label: 'Pendiente de revisión',
      type: FilterType.revision,
      value: false,
    ),
    FilterOption(
      id: 'revision_con_observaciones',
      label: 'Con observaciones',
      type: FilterType.revision,
      value: 'observaciones',
    ),
  ];

  /// Obtiene todas las opciones predefinidas por tipo.
  static Map<FilterType, List<FilterOption>> get allFilters => {
        FilterType.estado: estado,
        FilterType.ph: ph,
        FilterType.cloro: cloro,
        FilterType.sal: sal,
        FilterType.productos: productos,
        FilterType.fecha: fecha,
        FilterType.revision: revision,
        // Hotel y piletero se llenarán dinámicamente
      };

  /// Obtiene las opciones para un tipo de filtro.
  static List<FilterOption> getOptionsForType(FilterType type) {
    return allFilters[type] ?? [];
  }
}
