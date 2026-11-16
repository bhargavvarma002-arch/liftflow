import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/auth/presentation/account_access_screen.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_screen.dart';

void main() {
  testWidgets(
    'capture actual Phase 3 widgets with explicitly supplied review fixtures',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fonts = FontLoader('Roboto')
        ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Roboto-Black.ttf'));
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await Future.wait([fonts.load(), icons.load()]);
      Future<void> capture(String name, Widget screen) async {
        await tester.pumpWidget(
          ProviderScope(
            child: RepaintBoundary(
              key: const Key('capture'),
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: AppTheme.dark,
                home: screen,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('capture')),
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('docs/screenshots/phase_3/$name.png')
              .writeAsBytes(bytes!.buffer.asUint8List());
          image.dispose();
        });
        await tester.pumpWidget(const SizedBox());
      }

      await capture(
        '00_account_setup_required',
        const AccountAccessScreen(createAccount: true),
      );
      final draft = OnboardingDraft(
        goal: 'strength',
        experience: 'beginner',
        age: 30,
        heightCm: 175,
        weightKg: 75,
        equipment: 'full_gym',
        trainingDays: 3,
        sessionMinutes: 45,
      );
      const names = [
        '01_goal',
        '02_experience',
        '03_age',
        '04_measurements',
        '05_equipment',
        '06_training_days',
        '07_duration',
        '08_optional_constraints',
        '09_review',
      ];
      for (var step = 0; step <= 8; step++) {
        await capture(
          '${names[step]}_widget_fixture',
          OnboardingScreen(
            draft: draft.copyWith(step: step),
            remoteConfigured: true,
            legalConfigured: true,
            privacyText: 'Example privacy policy for screenshots.',
            termsText: 'Example terms for screenshots.',
            onChanged: (_) async {},
            onRetrySync: () async {},
            onComplete: (_) async {},
            onSignOut: () async {},
          ),
        );
      }
    },
  );
}
