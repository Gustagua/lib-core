import '../common/common.dart';

/// Perfil de un trabajador interno de Gustagua.
///
/// Tabla: `worker.profiles`
/// PK: UUID de `auth.users`
class WorkerProfile with Activatable implements EntityBase {
  WorkerProfile({
    required this.id,
    required this.nombre,
    this.apellido,
    this.email,
    this.telefono,
    this.avatarUrl,
    required this.activo,
    this.metadata = const {},
    required this.createdAt,
    required this.updatedAt,
  });

  /// UUID del usuario en auth.users.
  final String id;

  final String nombre;
  final String? apellido;
  final String? email;
  final String? telefono;
  final String? avatarUrl;

  @override
  final bool activo;

  /// Metadata adicional en formato JSON.
  final Map<String, dynamic> metadata;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  /// Nombre completo formateado.
  String get nombreCompleto {
    if (apellido != null && apellido!.isNotEmpty) {
      return '$nombre $apellido';
    }
    return nombre;
  }

  factory WorkerProfile.fromJson(Map<String, dynamic> json) {
    return WorkerProfile(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      apellido: json['apellido'] as String?,
      email: json['email'] as String?,
      telefono: json['telefono'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      activo: json['activo'] as bool? ?? true,
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'avatar_url': avatarUrl,
      'activo': activo,
      'metadata': metadata,
    };
  }
}
