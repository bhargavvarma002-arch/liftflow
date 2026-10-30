import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/core/database/app_database.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';

void main() {
  late AppDatabase database;
  late _TestOnboardingRemote remote;
  late OnboardingRepository repository;
  late bool closeFixtureDatabase;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    remote = _TestOnboardingRemote();
    repository = OnboardingRepository(database, remote);
    closeFixtureDatabase = true;
  });

  tearDown(() async {
    if (closeFixtureDatabase) await database.close();
  });

  test(
    'drafts and remote synchronization remain scoped to each account',
    () async {
      final first = await repository.saveLocal(
        'account-a',
        _draft(goal: 'strength'),
      );
      final second = await repository.saveLocal(
        'account-b',
        _draft(goal: 'endurance'),
      );
      expect((await repository.readLocal('account-a'))!.draft.goal, 'strength');
      expect(
        (await repository.readLocal('account-b'))!.draft.goal,
        'endurance',
      );
      expect(await repository.readLocal('account-c'), isNull);

      await repository.sync('account-a', first);
      expect(remote.records['account-a']!.draft!.goal, 'strength');
      expect(remote.records.containsKey('account-b'), isFalse);
      expect((await repository.readLocal('account-b'))!.pending, isTrue);

      await repository.sync('account-b', second);
      expect(remote.records['account-b']!.draft!.goal, 'endurance');
      expect((await repository.readLocal('account-a'))!.draft.goal, 'strength');
    },
  );

  test(
    'SQLite reopen preserves answers, step and dirty revision metadata',
    () async {
      await database.close();
      closeFixtureDatabase = false;
      final directory = await Directory.systemTemp.createTemp(
        'liftflow-draft-reopen-',
      );
      final file = File(
        '${directory.path}${Platform.pathSeparator}draft.sqlite',
      );
      final firstDatabase = AppDatabase.forTesting(NativeDatabase(file));
      final draft = _draft().copyWith(
        step: 5,
        constraints: 'Prefer a quiet area',
      );
      try {
        final firstRepository = OnboardingRepository(firstDatabase, remote);
        final saved = await firstRepository.saveLocal('account-a', draft);
        await firstRepository.sync('account-a', saved);
        await firstRepository.saveLocal('account-a', draft.copyWith(step: 6));
      } finally {
        await firstDatabase.close();
      }

      final reopened = AppDatabase.forTesting(NativeDatabase(file));
      try {
        final record = await OnboardingRepository(
          reopened,
          remote,
        ).readLocal('account-a');
        expect(record!.draft, draft.copyWith(step: 6));
        expect(record.localRevision, 2);
        expect(record.syncedLocalRevision, 1);
        expect(record.remoteRevision, 1);
        expect(record.pending, isTrue);
        expect(record.complete, isFalse);
      } finally {
        await reopened.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test(
    'local revisions advance and only an acknowledged snapshot becomes clean',
    () async {
      final first = await repository.saveLocal('account-a', _draft());
      expect(first.localRevision, 1);
      expect(first.syncedLocalRevision, 0);
      expect(first.remoteRevision, 0);
      expect(first.pending, isTrue);

      final acknowledged = await repository.sync('account-a', first);
      expect(acknowledged.localRevision, 1);
      expect(acknowledged.syncedLocalRevision, 1);
      expect(acknowledged.remoteRevision, 1);
      expect(acknowledged.pending, isFalse);
      expect(acknowledged.complete, isFalse);

      final edited = await repository.saveLocal(
        'account-a',
        _draft(goal: 'endurance'),
      );
      expect(edited.localRevision, 2);
      expect(edited.syncedLocalRevision, 1);
      expect(edited.remoteRevision, 1);
      expect(edited.pending, isTrue);
    },
  );

  test(
    'acknowledgement arriving after an edit preserves the newer dirty draft',
    () async {
      final first = await repository.saveLocal('account-a', _draft());
      final accepted = Completer<void>();
      final releaseAcknowledgement = Completer<void>();
      remote.afterSave = () async {
        accepted.complete();
        await releaseAcknowledgement.future;
      };
      final syncing = repository.sync('account-a', first);
      await accepted.future;

      final newer = _draft(goal: 'endurance').copyWith(step: 7);
      await repository.saveLocal('account-a', newer);
      releaseAcknowledgement.complete();
      final result = await syncing;
      expect(result.draft, newer);
      expect(result.localRevision, 2);
      expect(result.syncedLocalRevision, 1);
      expect(result.remoteRevision, 1);
      expect(result.pending, isTrue);

      remote.afterSave = null;
      final clean = await repository.sync('account-a', result);
      expect(clean.pending, isFalse);
      expect(clean.syncedLocalRevision, 2);
      expect(remote.records['account-a']!.draft, newer);
    },
  );

  test(
    'older acknowledgement cannot regress a newer resolved revision',
    () async {
      final first = await repository.saveLocal('account-a', _draft());
      final accepted = Completer<void>();
      final releaseOldAcknowledgement = Completer<void>();
      remote.afterSave = () async {
        accepted.complete();
        await releaseOldAcknowledgement.future;
      };
      final oldSync = repository.sync('account-a', first);
      await accepted.future;
      final newest = _draft(goal: 'endurance');
      await repository.saveLocal('account-a', newest);
      remote.afterSave = null;
      final newer = await repository.resolveConflict(
        'account-a',
        keepLocal: true,
      );
      expect(newer.remoteRevision, 2);
      expect(newer.pending, isFalse);

      releaseOldAcknowledgement.complete();
      final oldResponse = await oldSync;
      expect(oldResponse.draft, newest);
      expect(oldResponse.remoteRevision, 2);
      expect(oldResponse.syncedLocalRevision, 2);
      expect(oldResponse.pending, isFalse);
      final stored = await repository.readLocal('account-a');
      expect(stored!.remoteRevision, 2);
      expect(stored.draft, newest);
    },
  );

  test(
    'remote revision conflict retains local draft and dirty marker',
    () async {
      final local = await repository.saveLocal(
        'account-a',
        _draft(goal: 'strength'),
      );
      remote.records['account-a'] = RemoteOnboardingRecord(
        draft: _draft(goal: 'endurance'),
        revision: 4,
      );

      await expectLater(
        repository.sync('account-a', local),
        throwsA(isA<DraftConflict>()),
      );
      await expectLater(
        repository.refresh('account-a'),
        throwsA(isA<DraftConflict>()),
      );
      final retained = await repository.readLocal('account-a');
      expect(retained!.draft, local.draft);
      expect(retained.pending, isTrue);
      expect(retained.remoteRevision, 0);
      expect(remote.records['account-a']!.revision, 4);
    },
  );

  test(
    'explicit keep-cloud replaces only the conflicted account draft',
    () async {
      await repository.saveLocal('account-a', _draft(goal: 'strength'));
      await repository.saveLocal('account-b', _draft(goal: 'general_fitness'));
      final cloud = _draft(goal: 'endurance').copyWith(step: 4);
      remote.records['account-a'] = RemoteOnboardingRecord(
        draft: cloud,
        revision: 7,
      );

      final selected = await repository.resolveConflict(
        'account-a',
        keepLocal: false,
      );
      expect(selected.draft, cloud);
      expect(selected.localRevision, 2);
      expect(selected.syncedLocalRevision, 2);
      expect(selected.remoteRevision, 7);
      expect(selected.pending, isFalse);
      expect(remote.saveCalls, isEmpty);
      expect(
        (await repository.readLocal('account-b'))!.draft.goal,
        'general_fitness',
      );
    },
  );

  test(
    'explicit keep-local rebases and conditionally saves the retained answers',
    () async {
      final local = await repository.saveLocal(
        'account-a',
        _draft(goal: 'strength'),
      );
      remote.records['account-a'] = RemoteOnboardingRecord(
        draft: _draft(goal: 'endurance'),
        revision: 7,
      );

      final selected = await repository.resolveConflict(
        'account-a',
        keepLocal: true,
      );
      expect(selected.draft, local.draft);
      expect(selected.remoteRevision, 8);
      expect(selected.pending, isFalse);
      expect(remote.saveCalls.single.expectedRevision, 7);
      expect(remote.records['account-a']!.draft, local.draft);
    },
  );

  test('keep-local conflict resolution cannot overwrite edits made while loading cloud', () async {
    await repository.saveLocal('account-a', _draft(goal: 'strength'));
    remote.records['account-a'] = RemoteOnboardingRecord(
      draft: _draft(goal: 'endurance'),
      revision: 7,
    );
    final loading = Completer<void>();
    final releaseLoad = Completer<void>();
    remote.beforeLoad = () async {
      loading.complete();
      await releaseLoad.future;
    };
    final resolving = repository.resolveConflict('account-a', keepLocal: true);
    final expectedConflict = expectLater(
      resolving,
      throwsA(isA<DraftConflict>()),
    );
    await loading.future;
    final newest = _draft(goal: 'general_fitness').copyWith(step: 7);
    await repository.saveLocal('account-a', newest);
    releaseLoad.complete();
    await expectedConflict;

    final retained = await repository.readLocal('account-a');
    expect(retained!.draft, newest);
    expect(retained.localRevision, 2);
    expect(retained.pending, isTrue);
    expect(remote.saveCalls, isEmpty);
  });

  test('keep-cloud conflict resolution cannot discard an edit made after selection', () async {
    await repository.saveLocal('account-a', _draft());
    remote.records['account-a'] = RemoteOnboardingRecord(
      draft: _draft(goal: 'endurance'),
      revision: 7,
    );
    final loading = Completer<void>();
    final releaseLoad = Completer<void>();
    remote.beforeLoad = () async {
      loading.complete();
      await releaseLoad.future;
    };
    final resolving = repository.resolveConflict('account-a', keepLocal: false);
    final expectedConflict = expectLater(
      resolving,
      throwsA(isA<DraftConflict>()),
    );
    await loading.future;
    final newest = _draft(goal: 'general_fitness');
    await repository.saveLocal('account-a', newest);
    releaseLoad.complete();
    await expectedConflict;
    expect((await repository.readLocal('account-a'))!.draft, newest);
  });

  test(
    'only verified server finalization marks a valid profile complete',
    () async {
      final local = await repository.saveLocal('account-a', _draft());
      final synced = await repository.sync('account-a', local);
      expect(synced.complete, isFalse);

      final completed = await repository.complete(
        'account-a',
        'test-consent-v1',
      );
      expect(completed.complete, isTrue);
      expect(completed.pending, isFalse);
      expect(completed.completedAt, _serverCompletionTime);
      expect(remote.finalizeCalls.single.consentVersion, 'test-consent-v1');
      expect(remote.finalizeCalls.single.expectedRevision, 1);

      final edited = await repository.saveLocal(
        'account-a',
        _draft(goal: 'endurance'),
      );
      expect(edited.completedAt?.toUtc(), _serverCompletionTime);
      expect(edited.hasCompletedBefore, isTrue);
      expect(edited.complete, isFalse);
      expect(edited.pending, isTrue);
    },
  );

  test('an invalid local profile never calls server finalization', () async {
    await repository.saveLocal('account-a', OnboardingDraft(goal: 'strength'));
    await expectLater(repository.complete('account-a', 'v1'), throwsStateError);
    expect(remote.finalizeCalls, isEmpty);
    expect((await repository.readLocal('account-a'))!.complete, isFalse);
  });

  test(
    'failed remote completion retains exact local answers without marking done',
    () async {
      final local = await repository.saveLocal('account-a', _draft());
      remote.finalizeError = StateError('Test-only remote unavailable');
      await expectLater(
        repository.complete('account-a', 'v1'),
        throwsStateError,
      );

      final retained = await repository.readLocal('account-a');
      expect(retained!.draft, local.draft);
      expect(retained.localRevision, local.localRevision);
      expect(retained.syncedLocalRevision, local.syncedLocalRevision);
      expect(retained.completedAt, isNull);
      expect(retained.pending, isTrue);
      expect(retained.complete, isFalse);
    },
  );

  test(
    'successful finalize RPC without a server completion record is not enough',
    () async {
      final local = await repository.saveLocal('account-a', _draft());
      remote.withholdCompletion = true;
      await expectLater(
        repository.complete('account-a', 'v1'),
        throwsA(isA<DraftConflict>()),
      );
      final retained = await repository.readLocal('account-a');
      expect(retained!.draft, local.draft);
      expect(retained.completedAt, isNull);
      expect(retained.complete, isFalse);
    },
  );

  test(
    'edits made during finalization stay local and require another review',
    () async {
      await repository.saveLocal('account-a', _draft());
      final finalized = Completer<void>();
      final releaseFinalize = Completer<void>();
      remote.afterFinalize = () async {
        finalized.complete();
        await releaseFinalize.future;
      };
      final completing = repository.complete('account-a', 'v1');
      final expectedConflict = expectLater(
        completing,
        throwsA(isA<DraftConflict>()),
      );
      await finalized.future;
      final newest = _draft(goal: 'endurance');
      await repository.saveLocal('account-a', newest);
      releaseFinalize.complete();
      await expectedConflict;

      final retained = await repository.readLocal('account-a');
      expect(retained!.draft, newest);
      expect(retained.pending, isTrue);
      expect(retained.complete, isFalse);
    },
  );

  test(
    'onboarding writes never change Phase 2 workouts, set logs or outbox',
    () async {
      final store = DriftWorkoutStore(
        database: database,
        seedDevelopmentFixture: true,
        clock: () => DateTime.utc(2026, 10, 28, 8),
      );
      final plan = await store.getTodayWorkout();
      final session = await store.startSession(plan);
      await store.logCurrentSet(state: session);
      final before = await _workoutRows(database);
      expect(before['sync_outbox_entries'], isNotEmpty);

      final first = await repository.saveLocal('account-a', _draft());
      await repository.sync('account-a', first);
      await repository.complete('account-a', 'v1');
      await repository.saveLocal('account-b', _draft(goal: 'endurance'));
      await repository.refresh('account-a');
      expect(await _workoutRows(database), before);
    },
  );
}

OnboardingDraft _draft({String goal = 'build_muscle'}) => OnboardingDraft(
  goal: goal,
  experience: 'beginner',
  age: 28,
  heightCm: 178,
  weightKg: 78,
  equipment: 'full_gym',
  trainingDays: 4,
  sessionMinutes: 60,
  units: 'metric',
  step: OnboardingDraft.reviewStep,
  consent: true,
);

Future<Map<String, List<Map<String, dynamic>>>> _workoutRows(
  AppDatabase database,
) async {
  final result = <String, List<Map<String, dynamic>>>{};
  for (final table in [
    'workout_sessions',
    'session_exercises',
    'workout_set_logs',
    'sync_outbox_entries',
  ]) {
    result[table] =
        (await database.customSelect('SELECT * FROM $table ORDER BY 1').get())
            .map((row) => row.data)
            .toList();
  }
  return result;
}

final _serverCompletionTime = DateTime.utc(2026, 10, 28, 9);

class _TestOnboardingRemote implements OnboardingRemote {
  final records = <String, RemoteOnboardingRecord>{};
  final saveCalls = <_SaveCall>[];
  final finalizeCalls = <_FinalizeCall>[];
  Future<void> Function()? beforeLoad;
  Future<void> Function()? afterSave;
  Future<void> Function()? afterFinalize;
  Object? finalizeError;
  bool withholdCompletion = false;

  @override
  bool get isConfigured => true;

  @override
  Future<RemoteOnboardingRecord> load(String userId) async {
    await beforeLoad?.call();
    return records[userId] ?? const RemoteOnboardingRecord();
  }

  @override
  Future<int> save(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
  ) async {
    saveCalls.add(_SaveCall(userId, draft, expectedRevision));
    final current = records[userId] ?? const RemoteOnboardingRecord();
    if (current.revision != expectedRevision) throw const DraftConflict();
    final revision = current.revision + 1;
    records[userId] = RemoteOnboardingRecord(draft: draft, revision: revision);
    await afterSave?.call();
    return revision;
  }

  @override
  Future<int> finalize(
    String userId,
    OnboardingDraft draft,
    int expectedRevision,
    String consentVersion,
  ) async {
    finalizeCalls.add(
      _FinalizeCall(userId, draft, expectedRevision, consentVersion),
    );
    if (finalizeError case final error?) throw error;
    final current = records[userId] ?? const RemoteOnboardingRecord();
    if (current.revision != expectedRevision) throw const DraftConflict();
    final revision = current.revision + 1;
    records[userId] = RemoteOnboardingRecord(
      draft: draft,
      revision: revision,
      completedAt: withholdCompletion ? null : _serverCompletionTime,
    );
    await afterFinalize?.call();
    return revision;
  }
}

class _SaveCall {
  const _SaveCall(this.userId, this.draft, this.expectedRevision);
  final String userId;
  final OnboardingDraft draft;
  final int expectedRevision;
}

class _FinalizeCall extends _SaveCall {
  const _FinalizeCall(
    super.userId,
    super.draft,
    super.expectedRevision,
    this.consentVersion,
  );
  final String consentVersion;
}
