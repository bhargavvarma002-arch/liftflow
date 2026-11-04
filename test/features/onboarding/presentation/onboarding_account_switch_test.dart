import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_page.dart';

void main() {
  testWidgets(
    'switching accounts discards visible old draft even during a save',
    (tester) async {
      final auth = _Auth();
      final changes = StreamController<AuthUser?>.broadcast();
      final pending = Completer<void>();
      addTearDown(changes.close);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(auth),
            authUserProvider.overrideWith((ref) => changes.stream),
            onboardingControllerProvider.overrideWith(() => _Profile(pending)),
          ],
          child: MaterialApp(
            theme: AppTheme.dark,
            home: const OnboardingPage(),
          ),
        ),
      );
      await tester.pump();
      changes.add(auth.user);
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('height-field'));
      expect(tester.widget<TextField>(field).controller!.text, '175');
      await tester.enterText(field, '177');
      await tester.pump();
      auth.user = const AuthUser(id: 'account-b');
      changes.add(auth.user);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, '190');
      pending.complete();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, '190');
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}

class _Auth extends UnconfiguredAuthRepository {
  AuthUser user = const AuthUser(id: 'account-a');
  @override
  AuthUser? get currentUser => user;
  @override
  bool get isConfigured => true;
}

class _Profile extends OnboardingController {
  _Profile(this.pending);
  final Completer<void> pending;
  @override
  Future<OnboardingState> build() async {
    final id = ref.watch(authUserProvider).asData?.value?.id;
    return OnboardingState(
      record: OnboardingRecord(
        draft: OnboardingDraft(
          step: 3,
          heightCm: id == 'account-a' ? 175 : 190,
          weightKg: 75,
        ),
      ),
    );
  }

  @override
  Future<void> save(OnboardingDraft draft, {bool synchronize = true}) =>
      pending.future;
}
