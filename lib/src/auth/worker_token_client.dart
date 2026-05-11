/// Cliente HTTP para las edge functions `issue-worker-token` y
/// `exchange-worker-token`.
///
/// Estas funciones permiten que un worker de background (Workmanager en
/// gpg-mobile) se autentique de forma independiente del refresh token de
/// la sesión Supabase del main app.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/environment_config.dart';

/// Token long-lived emitido por `issue-worker-token`.
///
/// El plaintext solo se devuelve UNA vez en la respuesta del issue y no
/// se puede recuperar después: el cliente lo guarda en su storage
/// cifrado (WorkerAuthStorage en gpg-mobile).
class WorkerTokenIssued {
  const WorkerTokenIssued({
    required this.workerToken,
    required this.expiresAt,
    required this.tokenId,
  });

  factory WorkerTokenIssued.fromJson(Map<String, dynamic> json) {
    return WorkerTokenIssued(
      workerToken: json['workerToken'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      tokenId: json['tokenId'] as String,
    );
  }

  final String workerToken;
  final DateTime expiresAt;
  final String tokenId;
}

/// Access token corto canjeado desde un worker_token.
///
/// Cuando se solicita con `requestSession: true`, también incluye el
/// `refreshToken` real de la sesión creada por `admin.createSession`. Eso
/// permite al main app llamar `client.auth.setSession(refreshToken)` y
/// obtener una sesión SDK completa con auto-refresh — evitando depender
/// solo de inyección manual del header `Authorization`.
class WorkerAccessToken {
  const WorkerAccessToken({
    required this.accessToken,
    required this.expiresAt,
    required this.userId,
    this.refreshToken,
  });

  factory WorkerAccessToken.fromJson(Map<String, dynamic> json) {
    final rt = json['refreshToken'];
    return WorkerAccessToken(
      accessToken: json['accessToken'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      userId: json['userId'] as String,
      refreshToken: rt is String && rt.isNotEmpty ? rt : null,
    );
  }

  final String accessToken;
  final DateTime expiresAt;
  final String userId;

  /// Sólo presente si el caller pasó `requestSession: true` en
  /// `exchangeWorkerToken`. Habilita `setSession()` en el SDK.
  final String? refreshToken;
}

/// Excepción específica para fallos del worker token (revocado, expirado,
/// inválido, no encontrado). Permite al caller decidir si fallback o no.
class WorkerTokenException implements Exception {
  WorkerTokenException(this.message, {required this.statusCode});
  final String message;
  final int statusCode;

  /// True si el token está revocado/expirado/inválido (estado permanente:
  /// no tiene sentido reintentar con el mismo token).
  bool get isPermanent => statusCode == 401;

  @override
  String toString() => 'WorkerTokenException($statusCode): $message';
}

class WorkerTokenClient {
  WorkerTokenClient({
    String? supabaseUrl,
    String? anonKey,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  })  : _supabaseUrl = supabaseUrl ?? EnvironmentConfig.supabaseUrl,
        _anonKey = anonKey ?? EnvironmentConfig.supabaseAnonKey,
        _http = httpClient ?? http.Client();

  final String _supabaseUrl;
  final String _anonKey;
  final http.Client _http;
  final Duration timeout;

  /// Emite un nuevo worker token. Requiere un user JWT válido.
  ///
  /// Llamar después de un signInWithPassword exitoso del usuario.
  /// El plaintext devuelto debe guardarse en storage cifrado y nunca se
  /// puede recuperar nuevamente desde el servidor.
  Future<WorkerTokenIssued> issueWorkerToken({
    required String userJwt,
    String? deviceLabel,
  }) async {
    final url = '$_supabaseUrl/functions/v1/issue-worker-token';
    final headers = {
      'apikey': _anonKey,
      'Authorization': 'Bearer $userJwt',
      'Content-Type': 'application/json',
    };
    final body = jsonEncode({
      if (deviceLabel != null) 'device_label': deviceLabel,
    });

    final response = await _http
        .post(Uri.parse(url), headers: headers, body: body)
        .timeout(timeout);

    if (response.statusCode == 201 || response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WorkerTokenIssued.fromJson(json);
    }

    throw WorkerTokenException(
      _extractError(response),
      statusCode: response.statusCode,
    );
  }

  /// Canjea un worker token por un access token corto (1h).
  ///
  /// Esta llamada NO requiere user JWT — solo el `apikey` header
  /// (publishable o anon). El worker la usa para obtener su access token
  /// al iniciar.
  ///
  /// Si [requestSession] es true, el servidor también devuelve el
  /// `refreshToken` de la sesión recién creada. Usado por el main app para
  /// llamar `setSession()` y tener una sesión SDK completa (con
  /// auto-refresh). El worker isolate debe pasar `false` (default).
  Future<WorkerAccessToken> exchangeWorkerToken({
    required String workerToken,
    bool requestSession = false,
  }) async {
    final url = '$_supabaseUrl/functions/v1/exchange-worker-token';
    final headers = {
      'apikey': _anonKey,
      'Content-Type': 'application/json',
    };
    final body = jsonEncode({
      'workerToken': workerToken,
      if (requestSession) 'requestSession': true,
    });

    final response = await _http
        .post(Uri.parse(url), headers: headers, body: body)
        .timeout(timeout);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WorkerAccessToken.fromJson(json);
    }

    throw WorkerTokenException(
      _extractError(response),
      statusCode: response.statusCode,
    );
  }

  String _extractError(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final err = json['error'];
      if (err is String && err.isNotEmpty) return err;
    } catch (_) {}
    return response.body.isEmpty
        ? 'HTTP ${response.statusCode}'
        : response.body;
  }

  void dispose() {
    _http.close();
  }
}
