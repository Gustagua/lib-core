import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/environment_config.dart';

/// Resultado del health check de Supabase.
class SupabaseHealthResult {
  const SupabaseHealthResult({
    required this.isHealthy,
    required this.apiReachable,
    required this.authReachable,
    required this.dbReachable,
    this.latencyMs,
    this.error,
  });

  /// True si todos los servicios están disponibles.
  final bool isHealthy;

  /// True si la API (Kong) responde.
  final bool apiReachable;

  /// True si el servicio de Auth responde.
  final bool authReachable;

  /// True si la DB responde (vía REST API).
  final bool dbReachable;

  /// Latencia en milisegundos.
  final int? latencyMs;

  /// Error si algo falló.
  final String? error;

  @override
  String toString() {
    return 'SupabaseHealth(healthy: $isHealthy, api: $apiReachable, '
        'auth: $authReachable, db: $dbReachable, latency: ${latencyMs}ms, '
        'error: $error)';
  }
}

/// Servicio para verificar conectividad con Supabase.
class SupabaseHealthCheck {
  SupabaseHealthCheck._();

  static final SupabaseHealthCheck instance = SupabaseHealthCheck._();

  /// Timeout para cada request.
  static const _timeout = Duration(seconds: 5);

  /// Verifica conectividad completa con Supabase.
  Future<SupabaseHealthResult> checkHealth() async {
    final baseUrl = EnvironmentConfig.supabaseUrl;
    final t0 = DateTime.now();

    if (kDebugMode) {
      debugPrint('[HealthCheck] Iniciando check a $baseUrl');
    }

    bool apiOk = false;
    bool authOk = false;
    bool dbOk = false;
    String? error;

    try {
      // 1. Check API (Kong gateway)
      apiOk = await _checkEndpoint('$baseUrl/rest/v1/', 'API');

      // 2. Check Auth service
      if (apiOk) {
        authOk = await _checkEndpoint('$baseUrl/auth/v1/health', 'Auth');
      }

      // 3. Check DB via REST (simple query)
      if (apiOk) {
        dbOk = await _checkDbAccess(baseUrl);
      }
    } on SocketException catch (e) {
      error = 'Sin conexión de red: ${e.message}';
      if (kDebugMode) {
        debugPrint('[HealthCheck] SocketException: $e');
      }
    } on TimeoutException {
      error = 'Timeout - Supabase no responde en $_timeout';
      if (kDebugMode) {
        debugPrint('[HealthCheck] Timeout');
      }
    } catch (e) {
      error = 'Error inesperado: $e';
      if (kDebugMode) {
        debugPrint('[HealthCheck] Error: $e');
      }
    }

    final latency = DateTime.now().difference(t0).inMilliseconds;
    final result = SupabaseHealthResult(
      isHealthy: apiOk && authOk && dbOk,
      apiReachable: apiOk,
      authReachable: authOk,
      dbReachable: dbOk,
      latencyMs: latency,
      error: error,
    );

    if (kDebugMode) {
      debugPrint('[HealthCheck] Resultado: $result');
    }

    return result;
  }

  /// Check rápido solo de API (para validar red).
  Future<bool> isApiReachable() async {
    final baseUrl = EnvironmentConfig.supabaseUrl;
    return _checkEndpoint('$baseUrl/rest/v1/', 'API');
  }

  Future<bool> _checkEndpoint(String url, String name) async {
    try {
      if (kDebugMode) {
        debugPrint('[HealthCheck] Checking $name: $url');
      }

      final response = await http.get(Uri.parse(url)).timeout(_timeout);

      final ok = response.statusCode >= 200 && response.statusCode < 500;
      if (kDebugMode) {
        debugPrint('[HealthCheck] $name: ${response.statusCode} (ok: $ok)');
      }
      return ok;
    } on SocketException catch (e) {
      if (kDebugMode) {
        debugPrint('[HealthCheck] $name SocketException: $e');
      }
      return false;
    } on TimeoutException {
      if (kDebugMode) {
        debugPrint('[HealthCheck] $name Timeout');
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[HealthCheck] $name Error: $e');
      }
      return false;
    }
  }

  Future<bool> _checkDbAccess(String baseUrl) async {
    try {
      // Intentar acceder a un endpoint que requiera DB
      // Usamos el schema info que no requiere auth
      final url = '$baseUrl/rest/v1/';
      final anonKey = EnvironmentConfig.supabaseAnonKey;
      final headers = <String, String>{
        'apikey': anonKey,
      };
      // Solo usar como Bearer si es JWT (eyJ...).
      // Las publishable keys (sb_*) son resueltas por el API Gateway
      // vía el header apikey; enviarlas como Bearer causa un 401.
      if (!EnvironmentConfig.isPublishableKey) {
        headers['Authorization'] = 'Bearer $anonKey';
      }
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      ).timeout(_timeout);

      // 200 = OK, 404 = no tables pero DB funciona
      final ok = response.statusCode == 200 || response.statusCode == 404;
      if (kDebugMode) {
        debugPrint('[HealthCheck] DB: ${response.statusCode} (ok: $ok)');
      }
      return ok;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[HealthCheck] DB Error: $e');
      }
      return false;
    }
  }
}
