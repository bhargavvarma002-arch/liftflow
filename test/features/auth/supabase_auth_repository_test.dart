import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/auth/data/supabase_auth_repository.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late SupabaseAuthRepository repository;
  late List<_Request> requests;
  late int status;
  late Map<String, Object?> response;

  setUp(() async {
    requests = [];
    status = 200;
    response = {};
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      requests.add(
        _Request(
          request.method,
          request.uri,
          body.isEmpty ? {} : jsonDecode(body) as Map<String, dynamic>,
        ),
      );
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(response));
      await request.response.close();
    });
    client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'public-test-key-not-a-credential',
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _TestPKCEStorage(),
      ),
    );
    repository = SupabaseAuthRepository(
      client: client,
      redirectUrl: 'app.liftflow.dev://login-callback/',
    );
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  test(
    'sign-in maps actual SDK session events and sign-out removes identity',
    () async {
      response = _session();
      final users = <AuthUser?>[];
      final subscription = repository.authStateChanges.listen(users.add);
      addTearDown(subscription.cancel);
      await repository.signIn(' lifter@test.dev ', ' keep spaces ');
      await Future<void>.delayed(Duration.zero);

      expect(requests.single.uri.path, '/auth/v1/token');
      expect(requests.single.body['email'], 'lifter@test.dev');
      expect(requests.single.body['password'], ' keep spaces ');
      expect(repository.currentUser?.id, _userId);
      expect(users.last?.email, 'lifter@test.dev');

      response = {};
      await repository.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(repository.currentUser, isNull);
      expect(users.last, isNull);
    },
  );

  test(
    'confirmation-required signup returns false and keeps session empty',
    () async {
      response = _user();
      expect(
        await repository.signUp('lifter@test.dev', 'strong-pass'),
        isFalse,
      );
      expect(repository.currentUser, isNull);
      expect(requests.single.uri.path, '/auth/v1/signup');
      expect(
        requests.single.uri.queryParameters['redirect_to'],
        'app.liftflow.dev://login-callback/',
      );
    },
  );

  test(
    'immediate-session signup returns true only after SDK receives session',
    () async {
      response = _session();
      expect(await repository.signUp('lifter@test.dev', 'strong-pass'), isTrue);
      expect(repository.currentUser?.id, _userId);
    },
  );

  test(
    'password reset preserves configured callback and trimmed email',
    () async {
      await repository.sendPasswordReset(' lifter@test.dev ');
      expect(requests.single.uri.path, '/auth/v1/recover');
      expect(requests.single.body['email'], 'lifter@test.dev');
      expect(
        requests.single.uri.queryParameters['redirect_to'],
        'app.liftflow.dev://login-callback/',
      );
    },
  );

  test('recovery event is distinguished until password is updated', () async {
    final subscription = repository.authStateChanges.listen((_) {});
    addTearDown(subscription.cancel);
    await repository.sendPasswordReset('lifter@test.dev');
    response = _session();
    await client.auth.exchangeCodeForSession('test-only-recovery-code');
    await Future<void>.delayed(Duration.zero);
    expect(repository.isPasswordRecovery, isTrue);

    response = _user();
    await repository.updatePassword('new-strong-pass');
    expect(repository.isPasswordRecovery, isFalse);
    expect(requests.last.method, 'PUT');
    expect(requests.last.uri.path, '/auth/v1/user');
    expect(requests.last.body['password'], 'new-strong-pass');
  });

  test(
    'provider errors produce safe messages without granting authentication',
    () async {
      status = 400;
      response = {
        'error': 'invalid_grant',
        'error_description': 'Invalid login credentials',
      };
      await expectLater(
        repository.signIn('lifter@test.dev', 'wrong-pass'),
        throwsA(
          isA<AuthFailure>().having(
            (failure) => failure.message,
            'message',
            'Check your email and password, then try again.',
          ),
        ),
      );
      expect(repository.currentUser, isNull);
    },
  );

  test(
    'missing configuration and disabled Apple never issue a request',
    () async {
      final missing = SupabaseAuthRepository(
        client: null,
        redirectUrl: 'app.liftflow.dev://login-callback/',
      );
      expect(missing.isConfigured, isFalse);
      await expectLater(
        missing.signIn('lifter@test.dev', 'strong-pass'),
        throwsA(isA<AuthFailure>()),
      );
      await expectLater(
        repository.signInWithApple(),
        throwsA(isA<AuthFailure>()),
      );
      expect(requests, isEmpty);
    },
  );
}

const _userId = '31bd1232-2301-4b74-aa28-ab5769dbdfb8';

Map<String, Object?> _user() => {
  'id': _userId,
  'email': 'lifter@test.dev',
  'aud': 'authenticated',
  'role': 'authenticated',
  'app_metadata': <String, Object?>{},
  'created_at': '2026-10-28T00:00:00Z',
};

Map<String, Object?> _session() {
  final payload = base64Url
      .encode(
        utf8.encode(
          jsonEncode({
            'sub': _userId,
            'role': 'authenticated',
            'exp': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600,
          }),
        ),
      )
      .replaceAll('=', '');
  return {
    'access_token': 'eyJhbGciOiJIUzI1NiJ9.$payload.test-signature',
    'refresh_token': 'test-only-refresh-value',
    'expires_in': 3600,
    'token_type': 'bearer',
    'user': _user(),
  };
}

class _Request {
  const _Request(this.method, this.uri, this.body);

  final String method;
  final Uri uri;
  final Map<String, dynamic> body;
}

class _TestPKCEStorage extends GotrueAsyncStorage {
  final _values = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _values[key];

  @override
  Future<void> setItem({required String key, required String value}) async {
    _values[key] = value;
  }

  @override
  Future<void> removeItem({required String key}) async => _values.remove(key);
}
