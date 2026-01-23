// lib/src/filters/filter_types.dart
//
// Tipos y modelos para el sistema de filtros reutilizable.

/// Tipos de filtro disponibles para reportes.
enum FilterType {
  estado,
  ph,
  cloro,
  sal,
  fecha,
  revision,
  piletero,
  hotel,
  productos,
}

/// Extensión con etiquetas y metadatos para FilterType.
extension FilterTypeExtension on FilterType {
  String get label {
    return switch (this) {
      FilterType.estado => 'Estado de la pileta',
      FilterType.ph => 'Nivel de pH',
      FilterType.cloro => 'Nivel de cloro',
      FilterType.sal => 'Nivel de sal',
      FilterType.fecha => 'Fecha',
      FilterType.revision => 'Estado de revisión',
      FilterType.piletero => 'Piletero',
      FilterType.hotel => 'Hotel',
      FilterType.productos => 'Uso de productos',
    };
  }

  String get shortLabel {
    return switch (this) {
      FilterType.estado => 'Estado',
      FilterType.ph => 'pH',
      FilterType.cloro => 'Cloro',
      FilterType.sal => 'Sal',
      FilterType.fecha => 'Fecha',
      FilterType.revision => 'Revisión',
      FilterType.piletero => 'Piletero',
      FilterType.hotel => 'Hotel',
      FilterType.productos => 'Productos',
    };
  }

  /// Si este tipo de filtro acepta valores personalizados (rango, etc).
  bool get supportsCustomValue {
    return switch (this) {
      FilterType.ph => true,
      FilterType.cloro => true,
      FilterType.sal => true,
      FilterType.fecha => true,
      _ => false,
    };
  }
}

/// Opciones de ordenamiento para listados.
enum SortOption {
  idAsc,
  idDesc,
  fechaAsc,
  fechaDesc,
}

/// Extensión con etiquetas y metadatos para SortOption.
extension SortOptionExtension on SortOption {
  String get label {
    return switch (this) {
      SortOption.idAsc => 'ID reporte (menor a mayor)',
      SortOption.idDesc => 'ID reporte (mayor a menor)',
      SortOption.fechaAsc => 'Fecha (más antigua)',
      SortOption.fechaDesc => 'Fecha (más reciente)',
    };
  }

  String get shortLabel {
    return switch (this) {
      SortOption.idAsc => 'ID reporte',
      SortOption.idDesc => 'ID reporte',
      SortOption.fechaAsc => 'Fecha',
      SortOption.fechaDesc => 'Fecha',
    };
  }

  bool get isAscending {
    return switch (this) {
      SortOption.idAsc => true,
      SortOption.idDesc => false,
      SortOption.fechaAsc => true,
      SortOption.fechaDesc => false,
    };
  }

  bool get isByDate {
    return switch (this) {
      SortOption.fechaAsc => true,
      SortOption.fechaDesc => true,
      SortOption.idAsc => false,
      SortOption.idDesc => false,
    };
  }

  /// Campo de ordenamiento para la query.
  String get orderByField {
    return switch (this) {
      SortOption.idAsc => 'idreporte',
      SortOption.idDesc => 'idreporte',
      SortOption.fechaAsc => 'fecha_creado',
      SortOption.fechaDesc => 'fecha_creado',
    };
  }
}
