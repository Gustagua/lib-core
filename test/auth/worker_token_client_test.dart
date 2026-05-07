// test/auth/worker_token_client_test.dart
//
// Tests del cliente HTTP para issue-worker-token y exchange-worker-token.
// Usan MockClient del package `http` para evitar red real.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:gustagua_core/gustagua_core.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('[AUTH] WorkerTokenClient.issueWorkerToken', () {
    test('manda Authorization Bearer y apikey, parsea respuesta 201', () async {
      late http.Request capturedReq;

      final mock = MockClient((req) async {
        capturedReq = req;
        return http.Response(
          jsonEncode({
            'workerToken': 'tok_plaintext_abc',
            'expiresAt': '2026-08-04T00:00:00.000Z',
            'tokenId': 'tok_uuid_1',
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = WorkerTokenClient(
        supabaseUrl: 'https://example.supabase.co',
        anonKey: 'sb_publishable_test',
        httpClient: mock,
      );

      final result = await client.issueWorkerToken(
        userJwt: 'eyJ.user.jwt',
        deviceLabel: 'GPG Mobile worker',
      );

      expect(result.workerToken, 'tok_plaintext_abc');
      expect(result.tokenId, 'tok_uuid_1');
      expect(result.expiresAt.year, 2026);

      expect(capturedReq.method, 'POST');
      expect(
        capturedReq.url.toString(),
        'https://example.supabase.co/functions/v1/issue-worker-token',
      );
      expect(capturedReq.headers['authorization'], 'Bearer eyJ.user.jwt');
      expect(capturedReq.headers['apikey'], 'sb_publishable_test');
      expect(capturedReq.headers['content-type'], contains('application/json'));

      final body = jsonDecode(capturedReq.body) as Map<String, dynamic>;
      expect(body['device_label'], 'GPG Mobile worker');
    });

    test('lanza WorkerTokenException con statusCode al recibir 401', () async {
      final mock = MockClient((req) async {
        return http.Response(
          jsonEncode({'error': 'Auth fail'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final client = WorkerTokenClient(
        supabaseUrl: 'https://example.supabase.co',
        anonKey: 'anon',
        httpClient: mock,
      );

      try {
        await client.issueWorkerToken(userJwt: 'bad');
        fail('Expected WorkerTokenException');
      } on WorkerTokenException catch (e) {
        expect(e.statusCode, 401);
        expect(e.isPermanent, isTrue);
        expect(e.message, contains('Auth fail'));
      }
    });

    test('omite device_label si no se pasa', () async {
      late http.Request capturedReq;

      final mock = MockClient((req) async {
        capturedReq = req;
        return http.Response(
          jsonEncode({
            'workerToken': 't',
            'expiresAt': '2026-08-04T00:00:00.000Z',
            'tokenId': 'id',
          }),
          201,
        );
      });

      final client = WorkerTokenClient(
        supabaseUrl: 'https://example.supabase.co',
        anonKey: 'k',
        httpClient: mock,
      );

      await client.issueWorkerToken(userJwt: 'u');

      final body = jsonDecode(capturedReq.body) as Map<String, dynamic>;
      expect(body.containsKey('device_label'), isFalse);
    });
  });

  group('[AUTH] WorkerTokenClient.exchangeWorkerToken', () {
    test('NO manda Authorization (solo apikey), parsea respuesta 200', () async {
      late http.Request capturedReq;

      final mock = MockClient((req) async {
        capturedReq = req;
        return http.Response(
          jsonEncode({
            'accessToken': 'eyJ.short.jwt',
            'expiresAt': '2026-05-04T01:00:00.000Z',
            'userId': 'user-uuid-1',
          }),
          200,
        );
      });

      final client = WorkerTokenClient(
        supabaseUrl: 'https://example.supabase.co',
        anonKey: 'sb_publishable_test',
        httpClient: mock,
      );

      final result = await client.exchangeWorkerToken(
        workerToken: 'tok_plaintext_abc',
      );

      expect(result.accessToken, 'eyJ.short.jwt');
      expect(result.userId, 'user-uuid-1');

      expect(capturedReq.headers.containsKey('authorization'), isFalse);
      expect(capturedReq.headers['apikey'], 'sb_publishable_test');

      final body = jsonDecode(capturedReq.body) as Map<String, dynamic>;
      expect(body['workerToken'], 'tok_plaintext_abc');
    });

    test('lanza WorkerTokenException con isPermanent en 401', () async {
      final mock = MockClient((req) async {
        return http.Response(
          jsonEncode({'error': 'Token revoked'}),
          401,
        );
      });

      final client = WorkerTokenClient(
        supabaseUrl: 'https://example.supabase.co',
        anonKey: 'anon',
        httpClient: mock,
      );

      try {
        await client.exchangeWorkerToken(workerToken: 'revoked');
        fail('Expected WorkerTokenException');
      } on WorkerTokenException catch (e) {
        expect(e.statusCode, 401);
        expect(e.isPermanent, isTrue);
        expect(e.message, contains('Token revoked'));
      }
    });

    test('marca isPermanent=false en errores 5xx (transitorios)', () async {
      final mock = MockClient((req) async {
        return http.Response(
          jsonEncode({'error': 'Server misconfigured'}),
          500,
        );
      });

      final client = WorkerTokenClient(
        supabaseUrl: 'https://example.supabase.co',
        anonKey: 'anon',
        httpClient: mock,
      );

      try {
        await client.exchangeWorkerToken(workerToken: 'tok');
        fail('Expected WorkerTokenException');
      } on WorkerTokenException catch (e) {
        expect(e.statusCode, 500);
        expect(e.isPermanent, isFalse);
      }
    });
  });

  group('[AUTH] AuthSession', () {
    test('isExpired considera margen de 1 minuto', () {
      final inThirtySeconds =
          DateTime.now().add(const Duration(seconds: 30));
      final session = AuthSession(
        accessToken: 'a',
        refreshToken: 'r',
        userId: 'u',
        email: 'e@x',
        expiresAt: inThirtySeconds,
      );
      expect(session.isExpired, isTrue);
    });

    test('no expirado si faltan más de 1 minuto', () {
      final inFiveMinutes = DateTime.now().add(const Duration(minutes: 5));
      final session = AuthSession(
        accessToken: 'a',
        refreshToken: 'r',
        userId: 'u',
        email: 'e@x',
        expiresAt: inFiveMinutes,
      );
      expect(session.isExpired, isFalse);
    });

    test('copyWith preserva campos no provistos', () {
      final original = AuthSession(
        accessToken: 'a1',
        refreshToken: 'r1',
        userId: 'u',
        email: 'e@x',
        expiresAt: DateTime(2026, 5, 4),
      );
      final updated = original.copyWith(accessToken: 'a2');
      expect(updated.accessToken, 'a2');
      expect(updated.refreshToken, 'r1');
      expect(updated.userId, 'u');
    });
  });
}
