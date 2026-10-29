import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/app/theme/app_colors.dart';

void main() {
  testWidgets('shows the approved welcome hierarchy', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: LiftFlowApp()));
    await tester.pumpAndSettle();

    expect(find.text('LIFTFLOW'), findsOneWidget);
    expect(find.textContaining('LOG FASTER.'), findsOneWidget);
    expect(find.text('One-tap set logging'), findsOneWidget);
    expect(find.text('GET STARTED'), findsOneWidget);
    expect(find.textContaining('Sign In'), findsOneWidget);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
    expect(
      Theme.of(tester.element(find.byType(FilledButton))).colorScheme.primary,
      AppColors.neonLime,
    );
  });

  testWidgets('keeps the primary action visible on compact screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: LiftFlowApp()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('GET STARTED'), findsOneWidget);
    expect(
      tester.getSize(find.byType(FilledButton)).height,
      greaterThanOrEqualTo(54),
    );
  });

  testWidgets('opens real account form with an honest missing-setup state', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: LiftFlowApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('GET STARTED'));
    await tester.pumpAndSettle();

    expect(find.text('YOUR STRONGER STARTS HERE'), findsOneWidget);
    expect(find.textContaining('Account setup needed'), findsOneWidget);
  });
}
