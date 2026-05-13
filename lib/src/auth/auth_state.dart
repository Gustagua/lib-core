/// Máquina de estados de autenticación de la app.
///
/// Diseño:
///   - [synced]: sesión Supabase válida, todo OK.
///   - [unsynced]: hay sesión local válida (LUS desbloqueado, perfil
///     presente) pero el refresh remoto está fallando. La app sigue
///     funcionando offline-first; los reportes se encolan. UI debe mostrar
///     un banner persistente "Sin sincronización".
///   - [signedOut]: el servidor revocó la sesión o el usuario hizo logout
///     explícito. Único caso donde se fuerza el redirect a login.
///
/// La transición [synced] → [unsynced] ocurre cuando un refresh falla por
/// red/timeout/5xx pero el refresh token sigue siendo válido en teoría.
/// La transición a [signedOut] ocurre solo en errores 401/403 explícitos
/// del endpoint de refresh, o cuando el usuario hace signOut.
library;

enum AuthState {
  /// Sesión válida, todo OK.
  synced,

  /// Sesión local válida pero refresh remoto falla. Modo offline activo.
  unsynced,

  /// Sesión revocada o logout explícito. Forzar re-login.
  signedOut,
}

/// Razones que motivan un cambio de estado. Usadas para logs y UI.
enum AuthStateReason {
  /// Bootstrap inicial (no hay sesión guardada).
  noSession,

  /// signInWithPassword exitoso.
  signInSuccess,

  /// Refresh exitoso.
  refreshSuccess,

  /// Refresh falló por red/timeout/5xx (recuperable).
  refreshTransientFailure,

  /// Servidor rechazó refresh token (401/403).
  refreshRejected,

  /// Usuario invocó signOut.
  userSignOut,

  /// SDK emitió signedOut event (revocación remota).
  sdkSignedOut,

  /// Recovery exitoso vía worker token.
  workerTokenRecovery,

  /// Worker token fue revocado/inválido (requiere re-login del usuario).
  workerTokenRevoked,
}
