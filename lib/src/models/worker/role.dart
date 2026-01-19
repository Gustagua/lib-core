import '../common/common.dart';

/// Rol interno del sistema.
///
/// Tabla: `worker.roles`
class Role with Activatable implements EntityBase {
  Role({
    required this.id,
    required this.codigo,
    required this.nombre,
    this.descripcion,
    this.permisos = const [],
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;

  /// Código único del rol (ej: 'admin', 'piletero').
  final String codigo;

  /// Nombre legible del rol.
  final String nombre;

  final String? descripcion;

  /// Lista de permisos asociados al rol.
  final List<String> permisos;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  /// Crea instancia desde JSON de Supabase.
  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'] as int,
      codigo: json['codigo'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String?,
      permisos: (json['permisos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Convierte a JSON para Supabase (solo campos editables).
  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'nombre': nombre,
      'descripcion': descripcion,
      'permisos': permisos,
      'activo': activo,
    };
  }
}
