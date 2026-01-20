/// Configuración de entorno centralizada para todas las apps Gustagua.
///
/// Define las URLs y keys de Supabase según el entorno de ejecución.
/// Compartida entre GPG Mobile, VPG Web, GSG Web, GWG Web, Clientes Web.
library;

/// Entornos disponibles.
enum GustaguaEnvironment {
  /// Desarrollo local con Supabase CLI
  local,

  /// Staging para pruebas
  staging,

  /// Producción
  production,
}

/// Configuración de Supabase por entorno.
///
/// Uso:
/// ```dart
/// // En main.dart de cada app:
/// EnvironmentConfig.setEnvironment(GustaguaEnvironment.local);
///
/// await Supabase.initialize(
///   url: EnvironmentConfig.supabaseUrl,
///   anonKey: EnvironmentConfig.supabaseAnonKey,
/// );
/// ```
class EnvironmentConfig {
  EnvironmentConfig._();

  static GustaguaEnvironment _current = GustaguaEnvironment.local;

  /// Establece el entorno actual.
  /// Llamar antes de inicializar Supabase.
  static void setEnvironment(GustaguaEnvironment env) {
    _current = env;
  }

  /// Entorno actual.
  static GustaguaEnvironment get current => _current;

  /// URL de la API de Supabase.
  ///
  /// Para Android emulator: 10.0.2.2 mapea a localhost del host.
  /// Para dispositivo físico: usar [localUrlDevice] con tu IP.
  static String get supabaseUrl {
    return switch (_current) {
      GustaguaEnvironment.local => 'http://10.0.2.2:54321',
      GustaguaEnvironment.staging => 'https://staging.supabase.gustagua.com',
      GustaguaEnvironment.production => 'https://api.supabase.gustagua.com',
    };
  }

  /// URL para Flutter Web en desarrollo local.
  static String get supabaseUrlWeb {
    return switch (_current) {
      GustaguaEnvironment.local => 'http://127.0.0.1:54321',
      GustaguaEnvironment.staging => 'https://staging.supabase.gustagua.com',
      GustaguaEnvironment.production => 'https://api.supabase.gustagua.com',
    };
  }

  /// URL para dispositivo físico en red local.
  /// Reemplazar X con el último octeto de tu IP.
  static String localUrlDevice(String hostIp) => 'http://$hostIp:54321';

  /// Anon Key de Supabase (pública, segura para incluir en código).
  static String get supabaseAnonKey {
    return switch (_current) {
      // Key generada por Supabase CLI local
      GustaguaEnvironment.local =>
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0',
      GustaguaEnvironment.staging => const String.fromEnvironment(
        'SUPABASE_ANON_KEY_STAGING',
        defaultValue: '',
      ),
      GustaguaEnvironment.production => const String.fromEnvironment(
        'SUPABASE_ANON_KEY_PROD',
        defaultValue: '',
      ),
    };
  }

  /// Service Role Key (SOLO para desarrollo local).
  /// NUNCA usar en producción.
  static String get serviceRoleKey {
    if (_current != GustaguaEnvironment.local) {
      throw StateError('Service role key solo disponible en entorno local');
    }
    return 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU';
  }

  /// Si estamos en modo debug/desarrollo.
  static bool get isDebug => _current == GustaguaEnvironment.local;

  /// Si estamos en producción.
  static bool get isProduction => _current == GustaguaEnvironment.production;

  /// URL de Inbucket (email testing) - solo local.
  static String get inbucketUrl {
    if (_current != GustaguaEnvironment.local) {
      throw StateError('Inbucket solo disponible en entorno local');
    }
    return 'http://127.0.0.1:54324';
  }

  /// Database URL directa - solo para debugging local.
  static String get databaseUrl {
    if (_current != GustaguaEnvironment.local) {
      throw StateError('Database URL directa solo en entorno local');
    }
    return 'postgresql://postgres:postgres@127.0.0.1:54322/postgres';
  }
}
