/// Asignación de trabajador a cuenta de cliente.
///
/// Tabla: `worker.user_cuentas`
/// Determina qué cuentas (y por ende piscinas) puede ver un trabajador.
class UserCuenta {

  factory UserCuenta.fromJson(Map<String, dynamic> json) {
    return UserCuenta(
      userId: json['user_id'] as String,
      cuentaId: json['cuenta_id'] as String,
      esPrincipal: json['es_principal'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
  UserCuenta({
    required this.userId,
    required this.cuentaId,
    required this.esPrincipal,
    required this.createdAt,
  });

  /// UUID del trabajador.
  final String userId;

  /// UUID de la cuenta de cliente.
  final String cuentaId;

  /// Si es la cuenta principal del trabajador.
  final bool esPrincipal;

  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'cuenta_id': cuentaId,
      'es_principal': esPrincipal,
    };
  }
}
