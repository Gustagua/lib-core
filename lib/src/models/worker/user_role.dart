/// Asignación de rol a un trabajador.
///
/// Tabla: `worker.user_roles`
class UserRole {

  factory UserRole.fromJson(Map<String, dynamic> json) {
    return UserRole(
      userId: json['user_id'] as String,
      roleId: json['role_id'] as int,
      grantedAt: DateTime.parse(json['granted_at'] as String),
      grantedBy: json['granted_by'] as String?,
    );
  }
  UserRole({
    required this.userId,
    required this.roleId,
    required this.grantedAt,
    this.grantedBy,
  });

  /// UUID del trabajador.
  final String userId;

  /// ID del rol asignado.
  final int roleId;

  /// Fecha de asignación del rol.
  final DateTime grantedAt;

  /// UUID del admin que otorgó el rol (puede ser null).
  final String? grantedBy;

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'role_id': roleId,
      'granted_by': grantedBy,
    };
  }
}
