import '../common/common.dart';

/// Tarea de mantenimiento (catálogo).
///
/// Tabla: `pileteria.tareas`
class Tarea with Activatable implements EntityBase {

  factory Tarea.fromJson(Map<String, dynamic> json) {
    return Tarea(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      instrucciones: json['instrucciones'] as String?,
      orden: json['orden'] as int? ?? 0,
      requiereFoto: json['requiere_foto'] as bool? ?? false,
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  Tarea({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.instrucciones,
    required this.orden,
    required this.requiereFoto,
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String nombre;
  final String? descripcion;

  /// Instrucciones detalladas para el piletero.
  final String? instrucciones;

  /// Orden de visualización.
  final int orden;

  /// Si la tarea requiere adjuntar foto.
  final bool requiereFoto;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'descripcion': descripcion,
      'instrucciones': instrucciones,
      'orden': orden,
      'requiere_foto': requiereFoto,
      'activo': activo,
    };
  }
}

/// Asignación de tarea a piscina.
///
/// Tabla: `pileteria.tareas_piscina`
class TareaPiscina {

  factory TareaPiscina.fromJson(Map<String, dynamic> json) {
    return TareaPiscina(
      tareaId: json['tarea_id'] as int,
      piscinaId: json['piscina_id'] as int,
      obligatorio: json['obligatorio'] as bool? ?? false,
    );
  }
  TareaPiscina({
    required this.tareaId,
    required this.piscinaId,
    required this.obligatorio,
  });

  final int tareaId;
  final int piscinaId;

  /// Si es obligatoria en cada visita.
  final bool obligatorio;

  Map<String, dynamic> toJson() {
    return {
      'tarea_id': tareaId,
      'piscina_id': piscinaId,
      'obligatorio': obligatorio,
    };
  }
}
