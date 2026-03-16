import '../common/common.dart';
import '../../mediciones/medicion_estado.dart';

/// Propiedad/característica de piscina (catálogo).
///
/// Tabla: `pileteria.propiedades`
/// Ejemplos: salina, climatizada, infantil, etc.
class Propiedad with Activatable implements EntityBase {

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

  /// Código único (ej: 'cloracion_salina').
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

  factory PropiedadPiscina.fromJson(Map<String, dynamic> json) {
    return PropiedadPiscina(
      propiedadId: json['propiedad_id'] as int,
      piscinaId: json['piscina_id'] as int,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }
  PropiedadPiscina({
    required this.propiedadId,
    required this.piscinaId,
    this.metadata = const {},
  });

  final int propiedadId;
  final int piscinaId;

  /// Valores específicos si la propiedad lo requiere.
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toJson() {
    return {
      'propiedad_id': propiedadId,
      'piscina_id': piscinaId,
      'metadata': metadata,
    };
  }
}

/// Relación entre propiedad y tipo de medición.
///
/// Tabla: `pileteria.propiedad_mediciones`
/// Define qué mediciones habilita cada propiedad de piscina.
class PropiedadMedicion {
  PropiedadMedicion({
    required this.propiedadId,
    required this.medicionTipoId,
    this.obligatoria = false,
    this.orden = 0,
    this.rangosOverride,
  });

  factory PropiedadMedicion.fromJson(Map<String, dynamic> json) {
    return PropiedadMedicion(
      propiedadId: json['propiedad_id'] as int,
      medicionTipoId: json['medicion_tipo_id'] as int,
      obligatoria: (json['obligatoria'] as bool?) ?? false,
      orden: (json['orden'] as int?) ?? 0,
      rangosOverride: json['rangos_override'] != null
          ? MedicionRangos.fromJson(json['rangos_override'] as Map<String, dynamic>)
          : null,
    );
  }

  final int propiedadId;
  final int medicionTipoId;
  
  /// Si es obligatorio completar esta medición en reportes.
  final bool obligatoria;
  
  /// Orden de display.
  final int orden;
  
  /// Override de rangos para esta combinación específica.
  final MedicionRangos? rangosOverride;

  Map<String, dynamic> toJson() {
    return {
      'propiedad_id': propiedadId,
      'medicion_tipo_id': medicionTipoId,
      'obligatoria': obligatoria,
      'orden': orden,
      if (rangosOverride != null) 'rangos_override': rangosOverride!.toJson(),
    };
  }
}
