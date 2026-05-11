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

  static GustaguaEnvironment _current = _resolveEnvironment();

  static GustaguaEnvironment _resolveEnvironment() {
    const envFromDefine = String.fromEnvironment(
      'GUSTAGUA_ENV',
      defaultValue: '',
    );

    switch (envFromDefine.toLowerCase()) {
      case 'local':
        return GustaguaEnvironment.local;
      case 'staging':
        return GustaguaEnvironment.staging;
      case 'production':
        return GustaguaEnvironment.production;
      default:
        break;
    }

    const isProductMode = bool.fromEnvironment('dart.vm.product');
    if (isProductMode) {
      return GustaguaEnvironment.production;
    }

    return GustaguaEnvironment.local;
  }

  /// Inicializa entorno desde dart-define y modo de build.
  ///
  /// Prioridad:
  /// 1) `GUSTAGUA_ENV` (`local|staging|production`)
  /// 2) `dart.vm.product == true` -> production
  /// 3) fallback -> local
  static void initializeFromBuild() {
    _current = _resolveEnvironment();
  }

  static String _requiredDefine(String name) {
    // String.fromEnvironment requiere clave literal y uso const.
    // Este switch permite resolver defines dinamicos sin errores en runtime.
    final value = switch (name) {
      'SUPABASE_URL_STAGING' =>
        const String.fromEnvironment('SUPABASE_URL_STAGING', defaultValue: ''),
      'SUPABASE_URL_PROD' =>
        const String.fromEnvironment('SUPABASE_URL_PROD', defaultValue: ''),
      'SUPABASE_ANON_KEY_STAGING' => const String.fromEnvironment(
          'SUPABASE_ANON_KEY_STAGING',
          defaultValue: ''),
      'SUPABASE_ANON_KEY_PROD' => const String.fromEnvironment(
          'SUPABASE_ANON_KEY_PROD',
          defaultValue: ''),
      'SUPABASE_PUBLISHABLE_KEY_STAGING' => const String.fromEnvironment(
          'SUPABASE_PUBLISHABLE_KEY_STAGING',
          defaultValue: ''),
      'SUPABASE_PUBLISHABLE_KEY_PROD' => const String.fromEnvironment(
          'SUPABASE_PUBLISHABLE_KEY_PROD',
          defaultValue: ''),
      _ => '',
    };
    if (value.isEmpty) {
      throw StateError(
        'Falta dart-define obligatorio: $name para entorno $_current',
      );
    }
    return value;
  }

  /// Establece el entorno actual.
  /// Llamar antes de inicializar Supabase.
  static void setEnvironment(GustaguaEnvironment env) {
    _current = env;
  }

  /// Entorno actual.
  static GustaguaEnvironment get current => _current;

  /// URL de la API de Supabase.
  ///
  /// En local se usa `localhost:54321` vía tunnel ADB (`adb reverse tcp:54321
  /// tcp:54321`). Esto funciona en emulador y dispositivo físico conectado por
  /// USB y evita que el firewall de Windows bloquee conexiones a 10.0.2.2.
  static String get supabaseUrl {
    return switch (_current) {
      // Android e iOS usan localhost porque el tunnel ADB (adb reverse) ya
      // mapea localhost:54321 del dispositivo → localhost:54321 del host.
      GustaguaEnvironment.local => 'http://localhost:54321',
      GustaguaEnvironment.staging => _requiredDefine('SUPABASE_URL_STAGING'),
      GustaguaEnvironment.production => _requiredDefine('SUPABASE_URL_PROD'),
    };
  }

  /// URL para Flutter Web en desarrollo local.
  static String get supabaseUrlWeb {
    return switch (_current) {
      GustaguaEnvironment.local => 'http://127.0.0.1:54321',
      GustaguaEnvironment.staging => _requiredDefine('SUPABASE_URL_STAGING'),
      GustaguaEnvironment.production => _requiredDefine('SUPABASE_URL_PROD'),
    };
  }

  /// URL para dispositivo físico en red local.
  /// Reemplazar X con el último octeto de tu IP.
  static String localUrlDevice(String hostIp) => 'http://$hostIp:54321';

  /// Anon Key de Supabase (pública, segura para incluir en código).
  ///
  /// Nota: Para entornos cloud se prioriza publishable key y se mantiene
  /// fallback a anon key para compatibilidad.
  static String get supabaseAnonKey {
    return switch (_current) {
      // Key generada por Supabase CLI local
      GustaguaEnvironment.local =>
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0',
      GustaguaEnvironment.staging => (() {
          const publishable = String.fromEnvironment(
            'SUPABASE_PUBLISHABLE_KEY_STAGING',
            defaultValue: '',
          );
          if (publishable.isNotEmpty) return publishable;
          return _requiredDefine('SUPABASE_ANON_KEY_STAGING');
        })(),
      GustaguaEnvironment.production => (() {
          const publishable = String.fromEnvironment(
            'SUPABASE_PUBLISHABLE_KEY_PROD',
            defaultValue: '',
          );
          if (publishable.isNotEmpty) return publishable;
          return _requiredDefine('SUPABASE_ANON_KEY_PROD');
        })(),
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

  /// True si el anonKey actual es una publishable key (formato `sb_publishable_*`)
  /// en vez del JWT clásico (`eyJ...`).
  ///
  /// Útil para código que necesita saber si puede usar el key como Bearer token
  /// (solo posible con JWT, no con publishable keys).
  static bool get isPublishableKey =>
      supabaseAnonKey.startsWith('sb_publishable_');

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
