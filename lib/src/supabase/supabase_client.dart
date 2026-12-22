import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/environment_config.dart';

/// Wrapper sobre `Supabase.initialize()` que defaultea al
/// [EnvironmentConfig] (single source of truth).
///
/// Uso recomendado en main.dart:
///
/// ```dart
/// EnvironmentConfig.initializeFromBuild();
/// await SupabaseClientConfig.initialize();
/// ```
///
/// `configure()` queda como API legacy: si se llama, sobrescribe los
/// valores de [EnvironmentConfig]. La razón histórica era poder pasar
/// credenciales custom; con la migración a publishable keys ya no se usa
/// — el flag `_useEnvironment` mantiene compatibilidad con consumidores
/// antiguos sin sorprenderlos.
class SupabaseClientConfig {
  static String? _url;
  static String? _anonKey;
  static bool _useEnvironment = true;

  /// Sobrescribe los valores que se usarán al inicializar Supabase.
  /// Si nunca se llama, [initialize] usa [EnvironmentConfig].
  static void configure({
    required String url,
    required String anonKey,
  }) {
    _url = url;
    _anonKey = anonKey;
    _useEnvironment = false;
  }

  /// Inicializa el SDK de Supabase. Si nunca se llamó a [configure],
  /// usa los valores de [EnvironmentConfig].
  static Future<void> initialize() async {
    final url = _useEnvironment
        ? EnvironmentConfig.supabaseUrl
        : (_url ?? EnvironmentConfig.supabaseUrl);
    final key = _useEnvironment
        ? EnvironmentConfig.supabaseAnonKey
        : (_anonKey ?? EnvironmentConfig.supabaseAnonKey);

    if (url.isEmpty || key.isEmpty) {
      throw StateError(
        'Supabase config missing url o anonKey. Llamá a '
        'EnvironmentConfig.initializeFromBuild() o '
        'SupabaseClientConfig.configure() antes de initialize().',
      );
    }

    await Supabase.initialize(url: url, publishableKey: key);
  }

  static SupabaseClient get client => Supabase.instance.client;

  static GoTrueClient get auth => client.auth;
}
