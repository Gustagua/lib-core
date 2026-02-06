/// Versión de un catálogo para delta sync.
///
/// Tabla: `pileteria.catalog_versions`
class CatalogVersion {

  factory CatalogVersion.fromJson(Map<String, dynamic> json) {
    return CatalogVersion(
      id: json['id'] as int,
      catalog: json['catalog'] as String,
      version: json['version'] as int,
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  CatalogVersion({
    required this.id,
    required this.catalog,
    required this.version,
    required this.updatedAt,
  });

  final int id;

  /// Nombre del catálogo (ej: 'piscinas', 'tareas').
  final String catalog;

  /// Versión actual.
  final int version;

  final DateTime updatedAt;
}

/// Cambio registrado para sincronización incremental.
///
/// Tabla: `pileteria.sync_changes`
class SyncChange {

  factory SyncChange.fromJson(Map<String, dynamic> json) {
    return SyncChange(
      id: json['id'] as int,
      tipoEntidad: json['tipo_entidad'] as String,
      entidadId: json['entidad_id']?.toString(),
      accion: json['accion'] as String,
      datos: json['datos'] as Map<String, dynamic>?,
      cuentaId: json['cuenta_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  SyncChange({
    required this.id,
    required this.tipoEntidad,
    this.entidadId,
    required this.accion,
    this.datos,
    this.cuentaId,
    required this.createdAt,
  });

  final int id;

  /// Tipo de entidad afectada (nombre de tabla).
  final String tipoEntidad;

  /// ID de la entidad afectada.
  ///
  /// Puede ser un ID simple (ej: '42') o compuesto (ej: '9:7').
  final String? entidadId;

  /// Acción: 'I' (insert), 'U' (update), 'D' (delete).
  final String accion;

  /// Datos de la entidad en el momento del cambio.
  final Map<String, dynamic>? datos;

  /// UUID de cuenta (null = cambio global).
  final String? cuentaId;

  final DateTime createdAt;
}
