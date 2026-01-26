import '../common/common.dart';

/// Usuario asociado a una cuenta de cliente.
///
/// Tabla: `clients.cuenta_usuarios`
/// Para empresas con múltiples usuarios accediendo al portal.
class CuentaUsuario with Activatable implements EntityBase {

  factory CuentaUsuario.fromJson(Map<String, dynamic> json) {
    return CuentaUsuario(
      id: json['id'] as String,
      cuentaId: json['cuenta_id'] as String,
      userId: json['user_id'] as String,
      esTitular: json['es_titular'] as bool? ?? false,
      permisos: (json['permisos'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      activo: json['activo'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
  CuentaUsuario({
    required this.id,
    required this.cuentaId,
    required this.userId,
    required this.esTitular,
    this.permisos = const [],
    required this.activo,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// UUID de la cuenta.
  final String cuentaId;

  /// UUID del usuario en auth.users.
  final String userId;

  /// Si es el titular/dueño de la cuenta.
  final bool esTitular;

  /// Permisos específicos (para cuentas empresa).
  final List<String> permisos;

  @override
  final bool activo;

  @override
  final DateTime createdAt;

  @override
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'cuenta_id': cuentaId,
      'user_id': userId,
      'es_titular': esTitular,
      'permisos': permisos,
      'activo': activo,
    };
  }
}
