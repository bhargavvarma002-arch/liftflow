import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/features/help/presentation/help_screen.dart';

void main() {
  testWidgets('help explains offline recovery and unconfigured legal links', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: HelpScreen())),
    );
    await tester.tap(find.text('Can I train offline?'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Changes wait for cloud synchronization'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('Privacy policy and terms are unavailable'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.textContaining('Privacy policy and terms are unavailable'),
      findsOneWidget,
    );
  });
}
