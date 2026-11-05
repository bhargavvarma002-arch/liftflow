import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/licenses/register_licenses.dart';
import 'package:liftflow/app/liftflow_app.dart';
import 'package:liftflow/core/auth/secure_session_storage.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/auth/data/supabase_auth_repository.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerThirdPartyLicenses();

  final config = AppConfig.fromEnvironment();
  SupabaseClient? client;
  var setupMessage = config.configurationError;
  if (config.hasSupabaseConfiguration) {
    try {
      final supabase = await Supabase.initialize(
        url: config.supabaseUrl,
        publishableKey: config.supabasePublishableKey,
        debug: false,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
          localStorage: SecureSessionStorage(
            projectHost: Uri.parse(config.supabaseUrl).host,
          ),
        ),
      );
      client = supabase.client;
    } catch (_) {
      // No mock login or insecure persistence fallback if secure startup fails.
      // The account screen remains unavailable and can be retried on restart.
      setupMessage = 'Account services could not start securely. Restart the app and try again.';
    }
  }
  runApp(
    ProviderScope(
      overrides: [
        appConfigProvider.overrideWithValue(config),
        supabaseClientProvider.overrideWithValue(client),
        if (setupMessage != null)
          authSetupMessageProvider.overrideWithValue(setupMessage),
        authRepositoryProvider.overrideWithValue(
          SupabaseAuthRepository(
            client: client,
            redirectUrl: config.authRedirectUrl,
            appleEnabled: config.enableAppleSignIn,
          ),
        ),
      ],
      child: const LiftFlowApp(),
    ),
  );
}
