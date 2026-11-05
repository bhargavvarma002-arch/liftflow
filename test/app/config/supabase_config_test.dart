import 'package:flutter_test/flutter_test.dart';
import 'package:liftflow/app/config/app_config.dart';

void main() {
  AppConfig config({
    String url = 'https://project.supabase.co',
    String key = 'sb_publishable_test_only',
    String redirect = 'com.liftflow.app://login-callback/',
  }) => AppConfig.resolve(
    environmentValue: 'development',
    previewRequested: true,
    isReleaseMode: false,
    supabaseUrl: url,
    supabasePublishableKey: key,
    authRedirectUrl: redirect,
  );

  test('real project configuration disables the premium fixture bypass', () {
    final settings = config();
    expect(settings.hasSupabaseConfiguration, isTrue);
    expect(settings.enableFoundationPreview, isFalse);
  });
  test('empty setup is honest and incomplete settings fail closed', () {
    expect(config(url: '', key: '').hasSupabaseConfiguration, isFalse);
    expect(config(url: '').configurationError, isNotNull);
    expect(config(key: '').configurationError, isNotNull);
  });
  test(
    'backend keys and insecure service or callback URLs cannot start auth',
    () {
      expect(
        config(key: 'sb_secret_test_only').hasSupabaseConfiguration,
        isFalse,
      );
      expect(
        config(key: 'legacy-opaque-token').hasSupabaseConfiguration,
        isFalse,
      );
      expect(
        config(url: 'http://project.supabase.co').hasSupabaseConfiguration,
        isFalse,
      );
      expect(
        config(url: 'https://user:pass@project.supabase.co')
            .hasSupabaseConfiguration,
        isFalse,
      );
      expect(
        config(redirect: 'http://untrusted.test/callback')
            .hasSupabaseConfiguration,
        isFalse,
      );
    },
  );
  test('consent requires both actual HTTPS legal document locations', () {
    expect(config().hasLegalConfiguration, isFalse);
    const settings = AppConfig(
      environment: AppEnvironment.development,
      enableFoundationPreview: false,
      privacyUrl: 'https://example.test/privacy',
      termsUrl: 'https://example.test/terms',
    );
    expect(settings.hasLegalConfiguration, isTrue);
  });
}
