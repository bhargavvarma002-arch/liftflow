import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/features/onboarding/presentation/onboarding_screen.dart';

OnboardingDraft _reviewDraft({bool consent = false}) => OnboardingDraft(
  goal: 'strength',
  experience: 'beginner',
  age: 30,
  heightCm: 180,
  weightKg: 80,
  equipment: 'full_gym',
  trainingDays: 3,
  sessionMinutes: 60,
  step: 8,
  consent: consent,
);

class _Harness extends StatefulWidget {
  const _Harness({
    super.key,
    required this.initial,
    this.remoteConfigured = true,
    this.legalConfigured = true,
    this.termsText = 'Example terms.',
    this.onComplete,
    this.onSave,
    this.saveGate,
    this.saving = false,
  });

  final OnboardingDraft initial;
  final bool remoteConfigured;
  final bool legalConfigured;
  final String termsText;
  final Future<void> Function(OnboardingDraft)? onComplete;
  final Future<void> Function(OnboardingDraft)? onSave;
  final Future<void>? saveGate;
  final bool saving;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late OnboardingDraft draft = widget.initial;
  final changes = <OnboardingDraft>[];

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.dark,
    home: OnboardingScreen(
      draft: draft,
      saving: widget.saving,
      remoteConfigured: widget.remoteConfigured,
      legalConfigured: widget.legalConfigured,
      termsText: widget.legalConfigured ? widget.termsText : null,
      privacyText: widget.legalConfigured ? 'Example privacy policy.' : null,
      onChanged: (next) async {
        if (widget.saveGate != null) await widget.saveGate;
        await widget.onSave?.call(next);
        changes.add(next);
        if (mounted) setState(() => draft = next);
      },
      onComplete: widget.onComplete ?? (_) async {},
      onRetrySync: () async {},
      onSignOut: () async {},
    ),
  );
}

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _reviewDocuments(WidgetTester tester) async {
  for (final title in ['Terms of Use', 'Privacy Policy']) {
    await _tapText(tester, title);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('documents must be scrolled and reviewed before consent', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        initial: _reviewDraft(),
        termsText: List.filled(100, 'A line of the terms.').join('\n'),
      ),
    );
    await tester.ensureVisible(find.byType(CheckboxListTile));
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNull,
    );
    await _tapText(tester, 'Terms of Use');
    expect(
      tester
          .widget<TextButton>(find.widgetWithText(TextButton, 'Done'))
          .onPressed,
      isNull,
    );
    await tester.drag(
      find.byKey(const ValueKey('legal-document-scroll')),
      const Offset(0, -100000),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNull,
    );
    await _tapText(tester, 'Privacy Policy');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).onChanged,
      isNotNull,
    );
  });

  testWidgets('editable fields are disabled while finalization is saving', (
    tester,
  ) async {
    for (final step in [2, 3, 4, 7]) {
      await tester.pumpWidget(
        _Harness(
          key: ValueKey(step),
          initial: OnboardingDraft(step: step, equipment: 'custom'),
          saving: true,
        ),
      );
      await tester.pump();
      final fields = tester.widgetList<TextField>(find.byType(TextField));
      expect(fields, isNotEmpty);
      expect(fields.every((field) => field.enabled == false), isTrue);
    }
  });

  testWidgets('all eight questions lead to a validated consented profile', (
    tester,
  ) async {
    OnboardingDraft? completed;
    await tester.pumpWidget(
      _Harness(
        initial: OnboardingDraft(),
        onComplete: (draft) async {
          completed = draft;
        },
      ),
    );
    await _tapText(tester, 'Build muscle');
    await _tapText(tester, 'CONTINUE');
    await _tapText(tester, 'Beginner');
    await _tapText(tester, 'CONTINUE');
    await tester.enterText(find.byKey(const ValueKey('age-field')), '26');
    await tester.pumpAndSettle();
    await _tapText(tester, 'CONTINUE');
    await tester.enterText(find.byKey(const ValueKey('height-field')), '178');
    await tester.enterText(find.byKey(const ValueKey('weight-field')), '78');
    await tester.pumpAndSettle();
    await _tapText(tester, 'CONTINUE');
    await _tapText(tester, 'Full gym');
    await _tapText(tester, 'CONTINUE');
    await _tapText(tester, '4 days per week');
    await _tapText(tester, 'CONTINUE');
    await _tapText(tester, '60 minutes');
    await _tapText(tester, 'CONTINUE');
    await _tapText(tester, 'Skip for now');
    await _reviewDocuments(tester);
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await _tapText(tester, 'SAVE MY PROFILE');

    expect(completed, isNotNull);
    expect(completed!.validate(), isEmpty);
    expect(completed!.goal, 'build_muscle');
    expect(completed!.trainingDays, 4);
    expect(completed!.weightKg, 78);
    expect(completed!.step, 8);
  });

  testWidgets(
    'required selection cannot advance and selected answers survive Back',
    (tester) async {
      await tester.pumpWidget(_Harness(initial: OnboardingDraft()));
      await _tapText(tester, 'CONTINUE');
      expect(find.text('Choose your primary training goal.'), findsOneWidget);

      await _tapText(tester, 'Get stronger');
      await _tapText(tester, 'CONTINUE');
      expect(find.text('HOW LONG HAVE YOU BEEN LIFTING?'), findsOneWidget);
      await tester.tap(find.byTooltip('Previous step'));
      await tester.pumpAndSettle();

      final state = tester.state<_HarnessState>(find.byType(_Harness));
      expect(state.draft.goal, 'strength');
      expect(state.draft.step, 0);
    },
  );

  testWidgets(
    'invalid numeric text is retained through save-triggered rebuilds',
    (tester) async {
      await tester.pumpWidget(_Harness(initial: OnboardingDraft(step: 2)));
      await tester.enterText(find.byKey(const ValueKey('age-field')), '17');
      await tester.pumpAndSettle();
      await _tapText(tester, 'CONTINUE');

      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('age-field')))
            .controller!
            .text,
        '17',
      );
      expect(tester.state<_HarnessState>(find.byType(_Harness)).draft.age, 17);
      expect(find.textContaining('LiftFlow is for adults.'), findsWidgets);

      await tester.enterText(find.byKey(const ValueKey('age-field')), 'abc');
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('age-field')))
            .controller!
            .text,
        'abc',
      );
      expect(
        tester.state<_HarnessState>(find.byType(_Harness)).draft.age,
        isNull,
      );
    },
  );

  testWidgets('switching units retains the exact canonical measurements', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        initial: OnboardingDraft(step: 3, heightCm: 182.88, weightKg: 83.75),
      ),
    );
    await _tapText(tester, 'Imperial');

    var draft = tester.state<_HarnessState>(find.byType(_Harness)).draft;
    expect(draft.units, 'imperial');
    expect(draft.heightCm, 182.88);
    expect(draft.weightKg, 83.75);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('height-field')))
          .controller!
          .text,
      '0',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('height-feet-field')))
          .controller!
          .text,
      '6',
    );

    await _tapText(tester, 'Metric');
    draft = tester.state<_HarnessState>(find.byType(_Harness)).draft;
    expect(draft.heightCm, 182.88);
    expect(draft.weightKg, 83.75);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('weight-field')))
          .controller!
          .text,
      '83.75',
    );
    for (var i = 0; i < 3; i++) {
      await _tapText(tester, 'Imperial');
      await _tapText(tester, 'Metric');
    }
    draft = tester.state<_HarnessState>(find.byType(_Harness)).draft;
    expect(draft.heightCm, 182.88);
    expect(draft.weightKg, 83.75);
  });

  testWidgets('feet and inches edits persist canonical centimetres', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(initial: OnboardingDraft(step: 3, units: 'imperial')),
    );
    await tester.enterText(
      find.byKey(const ValueKey('height-feet-field')),
      '6',
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('height-field')), '2');
    await tester.pumpAndSettle();

    var draft = tester.state<_HarnessState>(find.byType(_Harness)).draft;
    expect(draft.heightCm, closeTo(187.96, 0.000001));
    expect(draft.validateStep(3).containsKey('height_cm'), isFalse);
    await _tapText(tester, 'Metric');
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('height-field')))
          .controller!
          .text,
      '187.96',
    );
    await _tapText(tester, 'Imperial');
    draft = tester.state<_HarnessState>(find.byType(_Harness)).draft;
    expect(draft.heightCm, closeTo(187.96, 0.000001));
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('height-feet-field')))
          .controller!
          .text,
      '6',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('height-field')))
          .controller!
          .text,
      '2',
    );
  });

  testWidgets(
    'invalid inches stay visible and cannot advance or change units',
    (tester) async {
      await tester.pumpWidget(
        _Harness(
          initial: OnboardingDraft(step: 3, units: 'imperial', weightKg: 80),
        ),
      );
      await tester.enterText(
        find.byKey(const ValueKey('height-feet-field')),
        '6',
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('height-field')), '12');
      await tester.pumpAndSettle();
      await _tapText(tester, 'CONTINUE');
      var state = tester.state<_HarnessState>(find.byType(_Harness));
      expect(state.draft.step, 3);
      expect(state.draft.heightCm, isNull);
      expect(find.textContaining('Enter inches from 0'), findsWidgets);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('height-field')))
            .controller!
            .text,
        '12',
      );

      await tester.enterText(find.byKey(const ValueKey('height-field')), 'abc');
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _Harness(
          initial: OnboardingDraft(step: 3, units: 'imperial', weightKg: 80),
        ),
      );
      await tester.pumpAndSettle();
      state = tester.state<_HarnessState>(find.byType(_Harness));
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('height-field')))
            .controller!
            .text,
        'abc',
      );
      await _tapText(tester, 'Metric');
      expect(state.draft.units, 'imperial');
      expect(
        find.text('Enter valid numbers before switching units.'),
        findsOneWidget,
      );
      await tester.enterText(
        find.byKey(const ValueKey('height-feet-field')),
        '-1',
      );
      await tester.pumpAndSettle();
      await _tapText(tester, 'CONTINUE');
      expect(find.textContaining('Enter a whole number of feet'), findsWidgets);
      expect(state.draft.heightCm, isNull);
    },
  );

  testWidgets('review describes imperial height in feet and inches', (
    tester,
  ) async {
    await tester.pumpWidget(
      _Harness(
        initial: _reviewDraft().copyWith(units: 'imperial', heightCm: 187.96),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('6 ft 2 in'), findsOneWidget);
  });

  testWidgets(
    'imperial entry keeps the action reachable on compact keyboard views',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        _Harness(initial: OnboardingDraft(step: 3, units: 'imperial')),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('CONTINUE').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('height-field')));
      expect(
        find.byKey(const ValueKey('height-field')).hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets('custom equipment is required and persisted before advancing', (
    tester,
  ) async {
    await tester.pumpWidget(_Harness(initial: OnboardingDraft(step: 4)));
    await _tapText(tester, 'Custom equipment');
    await _tapText(tester, 'CONTINUE');
    expect(find.text('Add at least one piece of equipment.'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('custom-equipment-field')),
      'Bench, Dumbbells',
    );
    await tester.pumpAndSettle();
    await _tapText(tester, 'CONTINUE');
    final draft = tester.state<_HarnessState>(find.byType(_Harness)).draft;
    expect(draft.customEquipment, ['Bench', 'Dumbbells']);
    expect(draft.step, 5);
  });

  testWidgets(
    'optional constraints can be skipped and review remains editable',
    (tester) async {
      await tester.pumpWidget(
        _Harness(initial: _reviewDraft().copyWith(step: 7)),
      );
      await _tapText(tester, 'Skip for now');
      expect(find.text('READY TO BUILD YOUR PROFILE?'), findsOneWidget);
      await _tapText(tester, 'Edit Goal');
      expect(find.text('WHAT ARE YOU TRAINING FOR?'), findsOneWidget);
      expect(
        tester.state<_HarnessState>(find.byType(_Harness)).draft.constraints,
        isEmpty,
      );
    },
  );

  testWidgets(
    'completion is disabled when account or legal configuration is absent',
    (tester) async {
      for (final config in [(false, true), (true, false)]) {
        var completed = false;
        await tester.pumpWidget(
          _Harness(
            key: ValueKey(config),
            initial: _reviewDraft(consent: true),
            remoteConfigured: config.$1,
            legalConfigured: config.$2,
            onComplete: (_) async => completed = true,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull,
        );
        expect(completed, isFalse);
      }
    },
  );

  testWidgets(
    'complete profile requires consent and duplicate completion is blocked',
    (tester) async {
      final gate = Completer<void>();
      var completions = 0;
      OnboardingDraft? completed;
      await tester.pumpWidget(
        _Harness(
          initial: _reviewDraft(),
          onComplete: (draft) async {
            completions++;
            completed = draft;
            await gate.future;
          },
        ),
      );

      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await _reviewDocuments(tester);
      final consent = find.byType(CheckboxListTile);
      await tester.ensureVisible(consent);
      await tester.tap(consent);
      await tester.pumpAndSettle();
      await tester.tap(find.text('SAVE MY PROFILE'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();

      expect(completions, 1);
      expect(completed!.isComplete, isTrue);
      gate.complete();
      await tester.pumpAndSettle();
    },
  );

  testWidgets('latest typing wins while durable saves are queued', (
    tester,
  ) async {
    final gate = Completer<void>();
    await tester.pumpWidget(
      _Harness(initial: OnboardingDraft(step: 2), saveGate: gate.future),
    );
    await tester.enterText(find.byKey(const ValueKey('age-field')), '2');
    await tester.pump();
    await tester.enterText(find.byKey(const ValueKey('age-field')), '29');
    await tester.pump();
    gate.complete();
    await tester.pumpAndSettle();

    final state = tester.state<_HarnessState>(find.byType(_Harness));
    expect(state.changes.map((draft) => draft.age), [2, 29]);
    expect(state.draft.age, 29);
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('age-field')))
          .controller!
          .text,
      '29',
    );
  });

  testWidgets('failed local save keeps answers and retries before advancing', (
    tester,
  ) async {
    var fail = true;
    await tester.pumpWidget(
      _Harness(
        initial: OnboardingDraft(),
        onSave: (_) async {
          if (fail) throw StateError('Device storage unavailable');
        },
      ),
    );
    await _tapText(tester, 'Get stronger');
    await _tapText(tester, 'CONTINUE');
    expect(find.text('WHAT ARE YOU TRAINING FOR?'), findsOneWidget);
    expect(find.textContaining('could not be saved'), findsOneWidget);
    fail = false;
    await _tapText(tester, 'CONTINUE');
    expect(find.text('HOW LONG HAVE YOU BEEN LIFTING?'), findsOneWidget);
    expect(
      tester.state<_HarnessState>(find.byType(_Harness)).draft.goal,
      'strength',
    );
  });

  testWidgets(
    'primary action remains reachable on compact screens with keyboard',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 180);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);

      await tester.pumpWidget(_Harness(initial: OnboardingDraft(step: 3)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('CONTINUE').hitTestable(), findsOneWidget);
    },
  );
}
