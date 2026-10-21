import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('defaults debug builds to development', () {
      final config = AppConfig.resolve(
        environmentValue: '',
        previewRequested: false,
        isReleaseMode: false,
      );

      expect(config.environment, AppEnvironment.development);
      expect(config.enableFoundationPreview, isFalse);
    });

    test('defaults release builds to production and disables preview', () {
      final config = AppConfig.resolve(
        environmentValue: '',
        previewRequested: true,
        isReleaseMode: true,
      );

      expect(config.environment, AppEnvironment.production);
      expect(config.enableFoundationPreview, isFalse);
    });

    test('never enables foundation preview in release mode', () {
      final config = AppConfig.resolve(
        environmentValue: 'staging',
        previewRequested: true,
        isReleaseMode: true,
      );

      expect(config.environment, AppEnvironment.staging);
      expect(config.enableFoundationPreview, isFalse);
    });

    test('rejects an unknown environment', () {
      expect(
        () => AppConfig.resolve(
          environmentValue: 'prod',
          previewRequested: false,
          isReleaseMode: true,
        ),
        throwsArgumentError,
      );
    });
  });
}
