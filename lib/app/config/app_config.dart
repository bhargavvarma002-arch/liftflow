import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppEnvironment { development, staging, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.enableFoundationPreview,
    this.supabaseUrl = '',
    this.supabasePublishableKey = '',
    this.authRedirectUrl = 'com.liftflow.app://login-callback/',
    this.enableAppleSignIn = false,
    this.privacyUrl = '',
    this.termsUrl = '',
    this.privacyText = '',
    this.termsText = '',
  });

  factory AppConfig.fromEnvironment() {
    const environmentValue = String.fromEnvironment(
      'APP_ENV',
      defaultValue: '',
    );
    const previewValue = bool.fromEnvironment(
      'ENABLE_FOUNDATION_PREVIEW',
      defaultValue: false,
    );

    return AppConfig.resolve(
      environmentValue: environmentValue,
      previewRequested: previewValue,
      isReleaseMode: kReleaseMode,
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: const String.fromEnvironment(
        'SUPABASE_PUBLISHABLE_KEY',
      ),
      authRedirectUrl: const String.fromEnvironment(
        'AUTH_REDIRECT_URL',
        defaultValue: 'com.liftflow.app://login-callback/',
      ),
      enableAppleSignIn: const bool.fromEnvironment('ENABLE_APPLE_SIGN_IN'),
      privacyUrl: const String.fromEnvironment('PRIVACY_URL'),
      termsUrl: const String.fromEnvironment('TERMS_URL'),
      privacyText: _decodeLegalText(
        const String.fromEnvironment('PRIVACY_TEXT_BASE64'),
      ),
      termsText: _decodeLegalText(
        const String.fromEnvironment('TERMS_TEXT_BASE64'),
      ),
    );
  }

  factory AppConfig.resolve({
    required String environmentValue,
    required bool previewRequested,
    required bool isReleaseMode,
    String supabaseUrl = '',
    String supabasePublishableKey = '',
    String authRedirectUrl = 'com.liftflow.app://login-callback/',
    bool enableAppleSignIn = false,
    String privacyUrl = '',
    String termsUrl = '',
    String privacyText = '',
    String termsText = '',
  }) {
    final normalizedEnvironment = environmentValue.trim().toLowerCase();
    final environment = switch (normalizedEnvironment) {
      '' when isReleaseMode => AppEnvironment.production,
      '' => AppEnvironment.development,
      'production' => AppEnvironment.production,
      'staging' => AppEnvironment.staging,
      'development' => AppEnvironment.development,
      _ => throw ArgumentError.value(
        environmentValue,
        'environmentValue',
        'Expected development, staging, or production.',
      ),
    };

    return AppConfig(
      environment: environment,
      enableFoundationPreview:
          !isReleaseMode &&
          environment != AppEnvironment.production &&
          supabaseUrl.isEmpty &&
          supabasePublishableKey.isEmpty &&
          previewRequested,
      supabaseUrl: supabaseUrl.trim(),
      supabasePublishableKey: supabasePublishableKey.trim(),
      authRedirectUrl: authRedirectUrl,
      enableAppleSignIn: enableAppleSignIn,
      privacyUrl: privacyUrl,
      termsUrl: termsUrl,
      privacyText: privacyText,
      termsText: termsText,
    );
  }

  final AppEnvironment environment;
  final bool enableFoundationPreview;
  final String supabaseUrl;
  final String supabasePublishableKey;
  final String authRedirectUrl;
  final bool enableAppleSignIn;
  final String privacyUrl;
  final String termsUrl;
  final String privacyText;
  final String termsText;

  bool get hasInAppLegalDocuments =>
      privacyText.trim().isNotEmpty && termsText.trim().isNotEmpty;

  static const consentVersion = String.fromEnvironment(
    'LEGAL_CONSENT_VERSION',
    defaultValue: '2026-10-29',
  );

  bool get hasSupabaseConfiguration =>
      supabaseUrl.isNotEmpty &&
      supabasePublishableKey.isNotEmpty &&
      configurationError == null;

  bool get hasLegalConfiguration => _isHttps(privacyUrl) && _isHttps(termsUrl);

  String? get configurationError {
    if (supabaseUrl.isEmpty && supabasePublishableKey.isEmpty) return null;
    if (!_isHttps(supabaseUrl) || supabasePublishableKey.isEmpty) {
      return 'Configure an HTTPS Supabase project URL and its public client key.';
    }
    if (supabasePublishableKey.startsWith('sb_secret_')) {
      return 'A backend secret key cannot be used in the app. Use a publishable key.';
    }
    if (!supabasePublishableKey.startsWith('sb_publishable_') &&
        !_isLegacyAnonKey(supabasePublishableKey)) {
      return 'Use the project publishable key (sb_publishable_...) or public anon key, not a backend key.';
    }
    final redirect = Uri.tryParse(authRedirectUrl);
    if (redirect == null ||
        !redirect.hasScheme ||
        redirect.scheme == 'http' ||
        redirect.userInfo.isNotEmpty) {
      return 'Configure a secure, registered authentication callback URL.';
    }
    return null;
  }

  static String _decodeLegalText(String value) {
    try {
      return utf8.decode(base64.decode(value));
    } on FormatException {
      return '';
    }
  }

  static bool _isLegacyAnonKey(String key) {
    try {
      final parts = key.split('.');
      if (parts.length != 3 || parts.any((part) => part.isEmpty)) return false;
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      // This prevents accidental use of privileged JWTs; the actual token is
      // still validated by Supabase, never trusted for identity/access here.
      return payload is Map && payload['role'] == 'anon';
    } catch (_) {
      return false;
    }
  }

  static bool _isHttps(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }

  String get displayName => switch (environment) {
    AppEnvironment.development => 'Development',
    AppEnvironment.staging => 'Staging',
    AppEnvironment.production => 'Production',
  };
}

final appConfigProvider = Provider<AppConfig>(
  (ref) => const AppConfig(
    environment: AppEnvironment.development,
    enableFoundationPreview: false,
  ),
);
