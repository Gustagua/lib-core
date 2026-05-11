/// AuthService: fachada compartida sobre el GoTrueClient de Supabase.
///
/// Responsabilidades:
///   - signIn / signOut / refresh con mutex para prevenir refreshes
///     concurrentes (main app + reactivo del SDK + retry de queue).
///   - Convertir [Session] del SDK a [AuthSession] de core, validando
///     que el refreshToken no venga vacío (defensa en profundidad).
///   - Exponer un stream tipado [onAuthStateChange] sin acoplamiento al
///     SDK directamente para los consumidores.
///
/// No persiste credenciales — eso es responsabilidad de cada app
/// (gpg-mobile usa WorkerAuthStorage; otras apps usan el storage default
/// del SDK).
library;

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'auth_session.dart';

class AuthService {
  AuthService({sb.GoTrueClient? auth}) : _explicitAuth = auth;

  final sb.GoTrueClient? _explicitAuth;

  // Lazy: Supabase.instance no se accede hasta el primer uso, cuando ya
  // está inicializado por el bootstrap de la app.
  sb.GoTrueClient get _auth =>
      _explicitAuth ?? sb.Supabase.instance.client.auth;

  /// Mutex serial para refresh: si llegan N llamadas concurrentes a
  /// [refreshSilently], todas reciben el mismo Future. Esto evita el
  /// race condition donde dos consumidores intentan canjear el mismo
  /// refresh token (single-use) y uno falla.
  Future<AuthSession?>? _inflightRefresh;

  /// Inicia sesión con email + password.
  ///
  /// Lanza [sb.AuthException] si el servidor rechaza credenciales.
  /// Lanza [StateError] si la sesión devuelta no tiene refresh token
  /// (defensa contra el bug de `refreshToken: ?? ''`).
  Future<AuthSession> signInWithPassword({
    required String email,
    required String password,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final response = await _auth
        .signInWithPassword(email: email, password: password)
        .timeout(timeout);

    final session = response.session;
    if (session == null) {
      throw StateError('signInWithPassword devolvió response sin sesión');
    }
    return _toAuthSession(session, fallbackEmail: email);
  }

  /// Cierra la sesión en Supabase y limpia el storage local del SDK.
  Future<void> signOut() => _auth.signOut();

  /// Sesión actualmente cargada en el SDK (puede estar expirada).
  AuthSession? get currentSession {
    final s = _auth.currentSession;
    if (s == null) return null;
    try {
      return _toAuthSession(s);
    } on StateError {
      // Sesión cargada pero sin refresh token → tratamos como ausente.
      return null;
    }
  }

  /// User id actualmente autenticado en el SDK.
  String? get currentUserId => _auth.currentUser?.id;

  /// Refresca silenciosamente con mutex. Si dos llamadas ocurren
  /// concurrentemente, ambas reciben el mismo Future. Retorna null si
  /// el refresh falla (caller decide si transicionar a unsynced o
  /// signedOut según el tipo de error).
  Future<AuthSession?> refreshSilently() {
    final inflight = _inflightRefresh;
    if (inflight != null) return inflight;

    final future = _doRefresh();
    _inflightRefresh = future;
    // Limpiar la referencia cuando termine, sin bloquear al caller.
    future.whenComplete(() {
      if (identical(_inflightRefresh, future)) {
        _inflightRefresh = null;
      }
    });
    return future;
  }

  Future<AuthSession?> _doRefresh() async {
    try {
      final response = await _auth.refreshSession();
      final session = response.session;
      if (session == null) return null;
      return _toAuthSession(session);
    } on sb.AuthException {
      rethrow;
    } catch (_) {
      // Errores transitorios (red, timeout): retornamos null para que el
      // caller decida si reintentar.
      return null;
    }
  }

  /// Setea una sesión (típicamente después de un recovery vía worker
  /// token). Retorna la sesión efectivamente seteada.
  Future<AuthSession?> setSessionFromRefreshToken(String refreshToken) async {
    if (refreshToken.isEmpty) {
      throw ArgumentError('refreshToken no puede estar vacío');
    }
    final response = await _auth.setSession(refreshToken);
    final session = response.session;
    if (session == null) return null;
    return _toAuthSession(session);
  }

  /// Stream de eventos del SDK (signedIn, signedOut, tokenRefreshed, etc).
  /// Mapea cada evento a un [AuthSession?] (null si la sesión es inválida).
  Stream<AuthSession?> onAuthStateChange() {
    return _auth.onAuthStateChange.map((event) {
      final session = event.session;
      if (session == null) return null;
      try {
        return _toAuthSession(session);
      } on StateError {
        return null;
      }
    });
  }

  /// Stream raw del SDK (para que los consumidores que necesitan saber
  /// el [AuthChangeEvent] específico puedan escuchar).
  Stream<sb.AuthState> get rawAuthChanges => _auth.onAuthStateChange;

  /// Convierte una [sb.Session] del SDK a [AuthSession]. Lanza si el
  /// refreshToken viene null/empty (defensa contra sesiones corruptas).
  AuthSession _toAuthSession(sb.Session session, {String? fallbackEmail}) {
    final refreshToken = session.refreshToken;
    if (refreshToken == null || refreshToken.isEmpty) {
      throw StateError('Session sin refreshToken (no usable)');
    }
    return AuthSession(
      accessToken: session.accessToken,
      refreshToken: refreshToken,
      userId: session.user.id,
      email: session.user.email ?? fallbackEmail ?? '',
      expiresAt: DateTime.fromMillisecondsSinceEpoch(
        (session.expiresAt ?? 0) * 1000,
      ),
    );
  }
}
