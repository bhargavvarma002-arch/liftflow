import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/features/welcome/presentation/welcome_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final robotoLoader = FontLoader('Roboto')
      ..addFont(rootBundle.load('assets/fonts/Roboto-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Medium.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Roboto-Black.ttf'));
    final materialIconsLoader = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await Future.wait([robotoLoader.load(), materialIconsLoader.load()]);
  });

  testWidgets('welcome screen matches iOS portrait baseline', (tester) async {
    await _pumpWelcome(tester, const Size(390, 844));

    await expectLater(
      find.byType(WelcomeScreen),
      matchesGoldenFile('baselines/welcome_ios_390x844.png'),
    );
  });

  testWidgets('welcome screen matches Android portrait baseline', (
    tester,
  ) async {
    await _pumpWelcome(tester, const Size(412, 915));

    await expectLater(
      find.byType(WelcomeScreen),
      matchesGoldenFile('baselines/welcome_android_412x915.png'),
    );
  });
}

Future<void> _pumpWelcome(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const ProviderScope(child: LiftFlowApp()));
  await tester.pumpAndSettle();
}
