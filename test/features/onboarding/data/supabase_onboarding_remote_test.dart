import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  late HttpServer server;
  late SupabaseClient client;
  late SupabaseOnboardingRemote remote;
  late List<_RecordedRequest> requests;
  late Future<void> Function(HttpRequest request) respond;

  setUp(() async {
    requests = [];
    respond = (request) => _json(request, <Object?>[]);
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final text = await utf8.decoder.bind(request).join();
      requests.add(
        _RecordedRequest(
          request.method,
          request.uri,
          request.headers.value(HttpHeaders.authorizationHeader),
          text.isEmpty ? {} : jsonDecode(text) as Map<String, dynamic>,
        ),
      );
      await respond(request);
    });
    client = SupabaseClient(
      'http://127.0.0.1:${server.port}',
      'public-loopback-test-key-not-a-credential',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    await client.auth.setInitialSession(jsonEncode(_session(_userA)));
    remote = SupabaseOnboardingRemote(client);
  });

  tearDown(() async {
    await client.dispose();
    await server.close(force: true);
  });

  test(
    'missing configuration and a mismatched identity issue no request',
    () async {
      final unavailable = SupabaseOnboardingRemote(null);
      expect(unavailable.isConfigured, isFalse);
      await expectLater(unavailable.load(_userA), throwsStateError);
      await expectLater(remote.load(_userB), throwsStateError);
      await expectLater(
        remote.save(_userB, OnboardingDraft(), 0),
        throwsStateError,
      );
      await expectLater(
        remote.finalize(_userB, OnboardingDraft(), 0, '2026-10-29'),
        throwsStateError,
      );
      expect(requests, isEmpty);
    },
  );

  test(
    'load pins the same JWT across an account switch between its queries',
    () async {
      final originalToken = client.auth.currentSession!.accessToken;
      respond = (request) async {
        if (request.uri.path == '/rest/v1/onboarding_drafts') {
          // Switch the actual SDK session while the first HTTP response is in
          // flight. The second query must retain the originally captured JWT.
          await client.auth.setInitialSession(jsonEncode(_session(_userB)));
          await _json(request, [
            {
              'payload': _validDraft().toJson(),
              'current_step': 8,
              'revision': 7,
            },
          ]);
        } else {
          await _json(request, [
            {'completed_at': '2026-10-29T10:00:00Z', 'onboarding_revision': 7},
          ]);
        }
      };

      final result = await remote.load(_userA);

      expect(client.auth.currentUser!.id, _userB);
      expect(requests.map((request) => request.uri.path), [
        '/rest/v1/onboarding_drafts',
        '/rest/v1/profiles',
      ]);
      expect(
        requests.map((request) => request.authorization),
        everyElement('Bearer $originalToken'),
      );
      expect(
        requests.map((request) => request.uri.queryParameters['user_id']),
        everyElement('eq.$_userA'),
      );
      expect(result.revision, 7);
      expect(result.draft!.goal, 'strength');
      expect(result.draft!.step, 8);
      expect(result.completedAt, DateTime.utc(2026, 10, 29, 10));
    },
  );

  test('an older profile completion does not complete a newer draft', () async {
    respond = (request) async {
      if (request.uri.path == '/rest/v1/onboarding_drafts') {
        await _json(request, [
          {'payload': _validDraft().toJson(), 'current_step': 8, 'revision': 8},
        ]);
      } else {
        await _json(request, [
          {'completed_at': '2026-10-29T10:00:00Z', 'onboarding_revision': 7},
        ]);
      }
    };

    final result = await remote.load(_userA);

    expect(result.draft!.isComplete, isTrue);
    expect(result.revision, 8);
    expect(result.completedAt, isNull);
  });

  test(
    'save and finalize send exact CAS parameters with the caller JWT',
    () async {
      final token = client.auth.currentSession!.accessToken;
      respond = (request) => _json(request, 4);
      final draft = OnboardingDraft(goal: 'strength', step: 3);

      expect(await remote.save(_userA, draft, 3), 4);
      final save = requests.single;
      expect(save.method, 'POST');
      expect(save.uri.path, '/rest/v1/rpc/save_onboarding_draft');
      expect(save.authorization, 'Bearer $token');
      expect(save.body, {
        'p_payload': draft.toJson(),
        'p_step': 3,
        'p_expected_revision': 3,
      });
      expect(save.body.containsKey('user_id'), isFalse);

      expect(await remote.finalize(_userA, draft, 3, '2026-10-29'), 4);
      final finalized = requests.last;
      expect(finalized.uri.path, '/rest/v1/rpc/finalize_onboarding');
      expect(finalized.authorization, 'Bearer $token');
      expect(finalized.body, {
        'p_payload': draft.toJson(),
        'p_expected_revision': 3,
        'p_consent_version': '2026-10-29',
      });
      expect(finalized.body.containsKey('completed_at'), isFalse);
    },
  );

  test(
    'SQLSTATE 40001 becomes an explicit conflict for save and finalize',
    () async {
      respond = (request) => _json(request, {
        'code': '40001',
        'message': 'onboarding_conflict',
        'details': null,
        'hint': null,
      }, status: 409);

      await expectLater(
        remote.save(_userA, OnboardingDraft(), 8),
        throwsA(isA<DraftConflict>()),
      );
      await expectLater(
        remote.finalize(_userA, OnboardingDraft(), 8, '2026-10-29'),
        throwsA(isA<DraftConflict>()),
      );
      expect(requests, hasLength(2));
    },
  );
}

const _userA = '00000000-0000-0000-0000-0000000000a1';
const _userB = '00000000-0000-0000-0000-0000000000b2';

OnboardingDraft _validDraft() => OnboardingDraft(
  goal: 'strength',
  experience: 'beginner',
  age: 30,
  heightCm: 175,
  weightKg: 75,
  equipment: 'full_gym',
  trainingDays: 3,
  sessionMinutes: 45,
  step: 8,
  consent: true,
);

Map<String, Object?> _session(String userId) {
  final expiresAt = DateTime.now().millisecondsSinceEpoch ~/ 1000 + 3600;
  final payload = base64Url
      .encode(
        utf8.encode(
          jsonEncode({
            'sub': userId,
            'role': 'authenticated',
            'exp': expiresAt,
          }),
        ),
      )
      .replaceAll('=', '');
  return {
    'access_token': 'eyJhbGciOiJIUzI1NiJ9.$payload.loopback-test-signature',
    'refresh_token': 'loopback-only-refresh-$userId',
    'expires_in': 3600,
    'token_type': 'bearer',
    'user': {
      'id': userId,
      'email': 'loopback-$userId@example.invalid',
      'aud': 'authenticated',
      'role': 'authenticated',
      'app_metadata': <String, Object?>{},
      'created_at': '2026-10-29T00:00:00Z',
    },
  };
}

Future<void> _json(
  HttpRequest request,
  Object? body, {
  int status = 200,
}) async {
  request.response
    ..statusCode = status
    ..headers.contentType = ContentType.json
    ..write(jsonEncode(body));
  await request.response.close();
}

class _RecordedRequest {
  const _RecordedRequest(this.method, this.uri, this.authorization, this.body);

  final String method;
  final Uri uri;
  final String? authorization;
  final Map<String, dynamic> body;
}
