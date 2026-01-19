import '../common/common.dart';

/// Propiedad/característica de piscina (catálogo).
///
/// Tabla: `pileteria.propiedades`
/// Ejemplos: salina, climatizada, infantil, etc.
class Propiedad with Activatable implements EntityBase {
  Propiedad({
    required this.id,
    required this.codigo,
    required this.nombre,
    this.descripcion,
    this.icono,
    this.metadata = const {},
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;

  /// Código único (ej: 'POOL_SALINA').
  final String codigo;

  final String nombre;
  final String? descripcion;

  /// Nombre del icono (para UI).
  final String? icono;

  final Map<String, dynamic> metadata;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  factory Propiedad.fromJson(Map<String, dynamic> json) {
    return Propiedad(
      id: json['id'] as int,
      codigo: json['codigo'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      icono: json['icono'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'nombre': nombre,
      'descripcion': descripcion,
      'icono': icono,
      'metadata': metadata,
      'activo': activo,
    };
  }
}

/// Asignación de propiedad a piscina.
///
/// Tabla: `pileteria.propiedades_piscina`
class PropiedadPiscina {
  PropiedadPiscina({
    required this.propiedadId,
    required this.piscinaId,
    this.metadata = const {},
  });

  final int propiedadId;
  final int piscinaId;

  /// Valores específicos si la propiedad lo requiere.
  final Map<String, dynamic> metadata;

  factory PropiedadPiscina.fromJson(Map<String, dynamic> json) {
    return PropiedadPiscina(
      propiedadId: json['propiedad_id'] as int,
      piscinaId: json['piscina_id'] as int,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'propiedad_id': propiedadId,
      'piscina_id': piscinaId,
      'metadata': metadata,
    };
  }
}
