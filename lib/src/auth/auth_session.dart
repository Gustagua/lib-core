/// Modelo compartido de sesión Supabase.
///
/// Re-exportado por `gustagua_core` para que apps no necesiten redefinirlo.
library;

import 'package:equatable/equatable.dart';

class AuthSession extends Equatable {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    required this.email,
    required this.expiresAt,
  });

  /// JWT corto. Lo usa el cliente como `Authorization: Bearer`.
  final String accessToken;

  /// Refresh token (single-use con rotación). Solo presente en sesiones
  /// emitidas por `signInWithPassword`/`refreshSession` del SDK.
  /// Las sesiones derivadas de `exchange-worker-token` no traen refresh
  /// token (el cliente debe re-canjear el `workerToken` cuando expire).
  final String refreshToken;

  final String userId;
  final String email;
  final DateTime expiresAt;

  /// Considerado expirado con margen de 1 minuto.
  bool get isExpired =>
      DateTime.now().isAfter(expiresAt.subtract(const Duration(minutes: 1)));

  AuthSession copyWith({
    String? accessToken,
    String? refreshToken,
    DateTime? expiresAt,
  }) {
    return AuthSession(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      userId: userId,
      email: email,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  List<Object?> get props =>
      [accessToken, refreshToken, userId, email, expiresAt];
}
