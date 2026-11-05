import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/state/app_access_controller.dart';
import 'package:liftflow/app/state/app_access_state.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';

const _accountA = AuthUser(id: 'account-a', email: 'a@example.test');
const _accountB = AuthUser(id: 'account-b', email: 'b@example.test');

OnboardingDraft _validDraft({String goal = 'strength'}) => OnboardingDraft(
  goal: goal,
  experience: 'beginner',
  age: 28,
  heightCm: 175,
  weightKg: 75,
  equipment: 'full_gym',
  trainingDays: 3,
  sessionMinutes: 60,
  step: 8,
  consent: true,
);

void main() {
  test(
    'same-account token refresh keeps the active draft without reloading it',
    () async {
      final fixture = await _Fixture.create();
      await fixture.load();
      final draft = _validDraft().copyWith(
        step: 4,
        constraints: 'Retain current draft',
      );
      await fixture.controller.save(draft, synchronize: false);
      final loadCount = fixture.remote.loadCalls;
      final emissions = <AsyncValue<OnboardingState>>[];
      final observer = fixture.container.listen(
        onboardingControllerProvider,
        (_, next) => emissions.add(next),
      );
      addTearDown(observer.close);
      final refreshed = AuthUser(id: _accountA.id, email: _accountA.email);

      fixture.auth.emit(refreshed);
      await _drain(fixture.container);

      expect(
        identical(
          fixture.container.read(authUserProvider).requireValue,
          refreshed,
        ),
        isTrue,
      );
      expect(fixture.remote.loadCalls, loadCount);
      expect(emissions.any((event) => event.isLoading), isFalse);
      expect(
        fixture.container
            .read(onboardingControllerProvider)
            .requireValue
            .record
            .draft,
        draft,
      );
    },
  );

  test('failed refresh falls back to the latest SQLite answers, not the earlier snapshot', () async {
    final fixture = await _Fixture.create();
    await fixture.load();
    final older = _validDraft().copyWith(heightCm: 175, step: 3);
    final newer = older.copyWith(heightCm: 180);
    await fixture.repository.saveLocal(_accountA.id, older);
    final entered = Completer<void>();
    final release = Completer<void>();
    fixture.remote.beforeLoad = (_) async {
      entered.complete();
      await release.future;
      throw StateError('Connection failed after a queued local save completed');
    };
    addTearDown(() {
      if (!release.isCompleted) release.complete();
    });

    fixture.container.invalidate(onboardingControllerProvider);
    final refreshed = fixture.container.read(
      onboardingControllerProvider.future,
    );
    await entered.future.timeout(const Duration(seconds: 5));
    // This is the real SQLite commit of an earlier queued edit while the
    // controller's cloud request is in flight.
    await fixture.repository.saveLocal(_accountA.id, newer);
    release.complete();
    final result = await refreshed.timeout(const Duration(seconds: 5));

    expect(result.error, isNotNull);
    expect(result.record.draft, newer);
    expect(result.record.localRevision, 2);
    expect((await fixture.repository.readLocal(_accountA.id))!.draft, newer);
  });

  test(
    'ordinary queued local edits do not disable typing while they persist',
    () async {
      final entered = Completer<void>();
      final release = Completer<void>();
      final fixture = await _Fixture.create(
        repositoryFactory: (database, remote) =>
            _DelayedSaveRepository(database, remote, () async {
              entered.complete();
              await release.future;
            }),
      );
      await fixture.load();
      final draft = OnboardingDraft(goal: 'strength');
      final operation = fixture.controller.save(draft);
      await entered.future.timeout(const Duration(seconds: 5));
      try {
        final state = fixture.container
            .read(onboardingControllerProvider)
            .requireValue;
        expect(state.record.draft, draft);
        expect(
          state.saving,
          isFalse,
          reason: 'saving is reserved for finalization/conflict actions; ordinary typing is queued by the widget',
        );
      } finally {
        release.complete();
        await operation;
        await _waitForState(
          fixture.container,
          (state) => !state.record.pending && !state.syncing,
        );
      }
      expect((await fixture.repository.readLocal(_accountA.id))!.draft, draft);
    },
  );

  test(
    'restored identity loads server-completed profile without premium access',
    () async {
      final remote = _TestRemote()
        ..records[_accountA.id] = RemoteOnboardingRecord(
          draft: _validDraft(),
          revision: 4,
          completedAt: DateTime.utc(2026, 10, 28),
        );
      final fixture = await _Fixture.create(remote: remote);
      final state = await fixture.load();

      expect(
        fixture.container.read(authUserProvider).requireValue?.id,
        _accountA.id,
      );
      expect(state.record.complete, isTrue);
      expect(state.record.remoteRevision, 4);
      expect(state.record.pending, isFalse);
      final access = fixture.container.read(appAccessProvider);
      expect(access.isAuthenticated, isTrue);
      expect(access.hasCompletedOnboarding, isTrue);
      expect(access.entitlementStatus, EntitlementStatus.unknown);
      expect(access.planStatus, PlanAccessStatus.none);
      expect(access.canAccessPremiumApp, isFalse);
    },
  );

  test(
    'offline editing is durable in SQLite and retry synchronizes it',
    () async {
      final remote = _TestRemote()..offline = true;
      final fixture = await _Fixture.create(remote: remote);
      expect((await fixture.load()).error, isNotNull);
      final draft = OnboardingDraft(goal: 'endurance', step: 1);
      await fixture.controller.save(draft);
      await _waitForState(
        fixture.container,
        (state) =>
            state.error != null && !state.syncing && state.record.pending,
      );

      final local = await fixture.repository.readLocal(_accountA.id);
      expect(local!.draft, draft);
      expect(local.pending, isTrue);
      expect(remote.records, isEmpty);

      remote.offline = false;
      await fixture.controller.retry();
      final synced = fixture.container
          .read(onboardingControllerProvider)
          .requireValue;
      expect(synced.error, isNull);
      expect(synced.record.pending, isFalse);
      expect(remote.records[_accountA.id]!.draft, draft);
      expect(
        (await fixture.repository.readLocal(_accountA.id))!.pending,
        isFalse,
      );
    },
  );

  test(
    'failed upload retains latest local answers and explicit retry recovers',
    () async {
      final fixture = await _Fixture.create();
      await fixture.load();
      fixture.remote.saveError = StateError('Temporary upload failure');
      final draft = _validDraft().copyWith(
        constraints: 'Avoid overhead pressing',
        step: 7,
      );
      await fixture.controller.save(draft);
      await _waitForState(
        fixture.container,
        (state) =>
            state.error != null && !state.syncing && state.record.pending,
      );

      expect((await fixture.repository.readLocal(_accountA.id))!.draft, draft);
      expect(
        fixture.container.read(appAccessProvider).hasCompletedOnboarding,
        isFalse,
      );
      fixture.remote.saveError = null;
      await fixture.controller.retry();

      final state = fixture.container
          .read(onboardingControllerProvider)
          .requireValue;
      expect(state.error, isNull);
      expect(state.record.draft, draft);
      expect(state.record.pending, isFalse);
      expect(state.record.complete, isFalse);
      expect(fixture.remote.records[_accountA.id]!.draft, draft);
    },
  );

  test('late account-A load never replaces account-B state', () async {
    final entered = Completer<void>();
    final release = Completer<void>();
    final remote = _TestRemote()
      ..records[_accountA.id] = RemoteOnboardingRecord(
        draft: _validDraft(goal: 'strength'),
        revision: 2,
      )
      ..records[_accountB.id] = RemoteOnboardingRecord(
        draft: _validDraft(goal: 'endurance'),
        revision: 3,
      )
      ..beforeLoad = (id) async {
        if (id == _accountA.id) {
          if (!entered.isCompleted) entered.complete();
          await release.future;
        }
      };
    final fixture = await _Fixture.create(remote: remote);
    addTearDown(() {
      if (!release.isCompleted) release.complete();
    });
    final subscription = fixture.container.listen(
      onboardingControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    await entered.future;
    await fixture.switchTo(_accountB);
    await _waitForState(
      fixture.container,
      (state) => state.record.draft.goal == 'endurance',
    );

    final publishedAfterB = <OnboardingState>[];
    final observer = fixture.container.listen(onboardingControllerProvider, (
      _,
      next,
    ) {
      if (!next.isLoading && next.asData != null) {
        publishedAfterB.add(next.requireValue);
      }
    });
    addTearDown(observer.close);
    release.complete();
    await _drain(fixture.container);

    expect(
      fixture.container.read(authUserProvider).requireValue?.id,
      _accountB.id,
    );
    expect(
      fixture.container
          .read(onboardingControllerProvider)
          .requireValue
          .record
          .draft
          .goal,
      'endurance',
    );
    expect(
      publishedAfterB.any((state) => state.record.draft.goal == 'strength'),
      isFalse,
    );
    expect(
      (await fixture.repository.readLocal(_accountB.id))!.draft.goal,
      'endurance',
    );
  });

  test('late account-A upload cannot publish into account-B state', () async {
    final fixture = await _Fixture.create();
    await fixture.load();
    fixture.remote.records[_accountB.id] = RemoteOnboardingRecord(
      draft: _validDraft(goal: 'endurance'),
      revision: 2,
    );
    final entered = Completer<void>();
    final release = Completer<void>();
    final uploadFinished = Completer<void>();
    fixture.remote.beforeSave = (id) async {
      if (id == _accountA.id) {
        entered.complete();
        await release.future;
      }
    };
    fixture.remote.afterSave = (id) async {
      if (id == _accountA.id) uploadFinished.complete();
    };
    addTearDown(() {
      if (!release.isCompleted) release.complete();
    });
    await fixture.controller.save(_validDraft(goal: 'strength'));
    await entered.future;
    await fixture.switchTo(_accountB);
    await _waitForState(
      fixture.container,
      (state) => state.record.draft.goal == 'endurance',
    );
    final publishedAfterB = <OnboardingState>[];
    final observer = fixture.container.listen(onboardingControllerProvider, (
      _,
      next,
    ) {
      if (!next.isLoading && next.asData != null) {
        publishedAfterB.add(next.requireValue);
      }
    });
    addTearDown(observer.close);

    release.complete();
    await uploadFinished.future;
    await _drain(fixture.container);

    expect(
      fixture.container
          .read(onboardingControllerProvider)
          .requireValue
          .record
          .draft
          .goal,
      'endurance',
    );
    expect(
      publishedAfterB.any((state) => state.record.draft.goal == 'strength'),
      isFalse,
    );
    expect(fixture.remote.records[_accountA.id]!.draft!.goal, 'strength');
    expect(fixture.remote.records[_accountB.id]!.draft!.goal, 'endurance');
    expect(
      fixture.container.read(appAccessProvider).canAccessPremiumApp,
      isFalse,
    );
  });

  test(
    'completion remains locked until finalization and server reload verify it',
    () async {
      final fixture = await _Fixture.create();
      await fixture.load();
      final entered = Completer<void>();
      final release = Completer<void>();
      fixture.remote.beforeFinalize = (_) async {
        entered.complete();
        await release.future;
      };
      addTearDown(() {
        if (!release.isCompleted) release.complete();
      });
      final operation = fixture.controller.complete(_validDraft());
      await entered.future;

      expect(
        fixture.container
            .read(onboardingControllerProvider)
            .requireValue
            .saving,
        isTrue,
      );
      expect(
        fixture.container
            .read(onboardingControllerProvider)
            .requireValue
            .record
            .complete,
        isFalse,
      );
      expect(
        fixture.container.read(appAccessProvider).hasCompletedOnboarding,
        isFalse,
      );
      release.complete();
      await operation;

      expect(
        fixture.container
            .read(onboardingControllerProvider)
            .requireValue
            .record
            .complete,
        isTrue,
      );
      final access = fixture.container.read(appAccessProvider);
      expect(access.hasCompletedOnboarding, isTrue);
      expect(access.canAccessPremiumApp, isFalse);
      expect(access.planStatus, PlanAccessStatus.none);
      expect(fixture.remote.finalizeCalls, [_accountA.id]);
    },
  );

  test(
    'successful finalize response alone cannot mark a profile complete',
    () async {
      final remote = _TestRemote()..withholdCompletion = true;
      final fixture = await _Fixture.create(remote: remote);
      await fixture.load();
      await fixture.controller.complete(_validDraft());

      final state = fixture.container
          .read(onboardingControllerProvider)
          .requireValue;
      expect(remote.finalizeCalls, [_accountA.id]);
      expect(state.record.complete, isFalse);
      expect(state.conflict, isTrue);
      expect(state.error, isNotNull);
      expect(
        (await fixture.repository.readLocal(_accountA.id))!.draft,
        _validDraft(),
      );
      expect(
        fixture.container.read(appAccessProvider).hasCompletedOnboarding,
        isFalse,
      );
      expect(
        fixture.container.read(appAccessProvider).canAccessPremiumApp,
        isFalse,
      );
    },
  );
}

class _Fixture {
  _Fixture(this.database, this.auth, this.remote, this.container);
  final AppDatabase database;
  final _TestAuthRepository auth;
  final _TestRemote remote;
  final ProviderContainer container;

  OnboardingController get controller =>
      container.read(onboardingControllerProvider.notifier);
  OnboardingRepository get repository =>
      container.read(onboardingRepositoryProvider);

  static Future<_Fixture> create({
    _TestRemote? remote,
    OnboardingRepository Function(AppDatabase, OnboardingRemote)?
    repositoryFactory,
  }) async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    final auth = _TestAuthRepository(_accountA);
    final connection = remote ?? _TestRemote();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        authRepositoryProvider.overrideWithValue(auth),
        onboardingRemoteProvider.overrideWithValue(connection),
        if (repositoryFactory != null)
          onboardingRepositoryProvider.overrideWithValue(
            repositoryFactory(database, connection),
          ),
        appConfigProvider.overrideWithValue(
          const AppConfig(
            environment: AppEnvironment.development,
            enableFoundationPreview: false,
          ),
        ),
      ],
    );
    final authSubscription = container.listen(authUserProvider, (_, _) {});
    ProviderSubscription<AsyncValue<OnboardingState>>? onboardingSubscription;
    addTearDown(() async {
      onboardingSubscription?.close();
      authSubscription.close();
      container.dispose();
      await auth.dispose();
      await database.close();
    });
    await container
        .read(authUserProvider.future)
        .timeout(
          const Duration(seconds: 5),
          onTimeout: () =>
              throw StateError('Restored auth identity did not emit.'),
        );
    onboardingSubscription = container.listen(
      onboardingControllerProvider,
      (_, _) {},
    );
    return _Fixture(database, auth, connection, container);
  }

  Future<OnboardingState> load() => container
      .read(onboardingControllerProvider.future)
      .timeout(
        const Duration(seconds: 5),
        onTimeout: () => throw StateError(
          'Onboarding controller did not finish its initial load.',
        ),
      );

  Future<void> switchTo(AuthUser user) async {
    auth.emit(user);
    final ready = Completer<void>();
    final subscription = container.listen(authUserProvider, (_, next) {
      if (next.asData?.value?.id == user.id && !ready.isCompleted) {
        ready.complete();
      }
    }, fireImmediately: true);
    try {
      await ready.future.timeout(const Duration(seconds: 5));
      await container.pump();
    } finally {
      subscription.close();
    }
  }
}

Future<OnboardingState> _waitForState(
  ProviderContainer container,
  bool Function(OnboardingState) predicate,
) async {
  final result = Completer<OnboardingState>();
  final subscription = container.listen(onboardingControllerProvider, (
    _,
    next,
  ) {
    final data = next.asData;
    if (!next.isLoading && data != null) {
      if (!result.isCompleted && predicate(data.value)) {
        result.complete(data.value);
      }
    }
  }, fireImmediately: true);
  try {
    return await result.future.timeout(const Duration(seconds: 5));
  } finally {
    subscription.close();
  }
}

Future<void> _drain(ProviderContainer container) async {
  // Yield to SQLite replies and provider invalidations, without elapsed sleeps.
  for (var turn = 0; turn < 10; turn++) {
    await Future<void>.delayed(Duration.zero);
    await container.pump();
  }
}

class _TestAuthRepository implements AuthRepository {
  _TestAuthRepository(this.user);
  AuthUser? user;
  final _changes = StreamController<AuthUser?>.broadcast();
  @override
  bool get isConfigured => true;
  @override
  bool get isPasswordRecovery => false;
  @override
  AuthUser? get currentUser => user;
  @override
  Stream<AuthUser?> get authStateChanges => _changes.stream;

  void emit(AuthUser? value) {
    user = value;
    _changes.add(value);
  }

  @override
  Future<void> signOut() async => emit(null);
  @override
  Future<void> signIn(String email, String password) async {}
  @override
  Future<bool> signUp(String email, String password) async => false;
  @override
  Future<void> sendPasswordReset(String email) async {}
  @override
  Future<void> updatePassword(String password) async {}
  @override
  Future<void> signInWithApple() async {}
  Future<void> dispose() => _changes.close();
}

class _TestRemote implements OnboardingRemote {
  int loadCalls = 0;
  final records = <String, RemoteOnboardingRecord>{};
  final finalizeCalls = <String>[];
  Future<void> Function(String)? beforeLoad;
  Future<void> Function(String)? beforeSave;
  Future<void> Function(String)? afterSave;
  Future<void> Function(String)? beforeFinalize;
  bool offline = false;
  bool withholdCompletion = false;
  Object? saveError;
  @override
  bool get isConfigured => true;

  void _requireConnection() {
    if (offline) throw StateError('Offline test connection');
  }

  @override
  Future<RemoteOnboardingRecord> load(String userId) async {
    loadCalls++;
    _requireConnection();
    await beforeLoad?.call(userId);
    return records[userId] ?? const RemoteOnboardingRecord();
  }

  @override
  Future<int> save(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
  ) async {
    _requireConnection();
    if (saveError case final error?) throw error;
    await beforeSave?.call(userId);
    final current = records[userId] ?? const RemoteOnboardingRecord();
    if (current.revision != expectedRevision) throw const DraftConflict();
    final revision = current.revision + 1;
    records[userId] = RemoteOnboardingRecord(draft: draft, revision: revision);
    await afterSave?.call(userId);
    return revision;
  }

  @override
  Future<int> finalize(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
    String consentVersion,
  ) async {
    _requireConnection();
    await beforeFinalize?.call(userId);
    final current = records[userId] ?? const RemoteOnboardingRecord();
    if (current.revision != expectedRevision) throw const DraftConflict();
    finalizeCalls.add(userId);
    final revision = current.revision + 1;
    records[userId] = RemoteOnboardingRecord(
      draft: draft,
      revision: revision,
      completedAt: withholdCompletion ? null : DateTime.utc(2026, 10, 28),
    );
    return revision;
  }
}

class _DelayedSaveRepository extends OnboardingRepository {
  _DelayedSaveRepository(super.database, super.remote, this.beforeSave);
  final Future<void> Function() beforeSave;

  @override
  Future<OnboardingRecord> saveLocal(
    String userId,
    OnboardingDraft draft,
  ) async {
    await beforeSave();
    return super.saveLocal(userId, draft);
  }
}
