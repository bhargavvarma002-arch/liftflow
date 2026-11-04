import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/ai/application/coach_provider.dart';
import 'package:liftflow/features/ai/data/coach_gateway.dart';
import 'package:liftflow/features/ai/domain/coach_suggestion.dart';
import 'package:liftflow/features/ai/presentation/ai_coach_screen.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/domain/auth_repository.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:liftflow/features/onboarding/data/onboarding_repository.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/premium/application/premium_controller.dart';

void main() {
  testWidgets(
    'late AI guidance from a previous account is never shown to the new account',
    (tester) async {
      final auth = _Auth();
      final changes = StreamController<AuthUser?>.broadcast();
      addTearDown(changes.close);
      final gateway = _Gateway();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(auth),
            authUserProvider.overrideWith((ref) => changes.stream),
            onboardingControllerProvider.overrideWith(_Profile.new),
            premiumAccessProvider.overrideWithValue(true),
            coachGatewayProvider.overrideWithValue(gateway),
          ],
          child: MaterialApp(theme: AppTheme.dark, home: const AiCoachScreen()),
        ),
      );
      await tester.pump();
      changes.add(auth.user);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get guidance'));
      await tester.pump();
      expect(gateway.requestedUser, 'account-a');
      auth.user = const AuthUser(id: 'account-b');
      changes.add(auth.user);
      await tester.pump();
      gateway.first.complete(
        const CoachSuggestion(
          source: 'ai',
          explanation: 'Private advice from account A.',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Private advice from account A.'), findsNothing);
      expect(find.text('Get guidance'), findsOneWidget);
      await tester.tap(find.text('Get guidance'));
      await tester.pumpAndSettle();
      expect(find.text('Guidance for account B.'), findsOneWidget);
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
  @override
  Future<OnboardingState> build() async => OnboardingState(
    record: OnboardingRecord(draft: OnboardingDraft(goal: 'strength')),
  );
}

class _Gateway extends CoachGateway {
  _Gateway() : super(null);
  final first = Completer<CoachSuggestion>();
  String? requestedUser;
  @override
  Future<CoachSuggestion> request({
    required String userId,
    required String action,
    required Map<String, dynamic> context,
    required List<String> exerciseIds,
  }) {
    requestedUser = userId;
    if (userId == 'account-a') return first.future;
    return Future.value(
      const CoachSuggestion(
        source: 'rules',
        explanation: 'Guidance for account B.',
      ),
    );
  }
}
