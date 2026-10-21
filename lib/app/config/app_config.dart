import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppEnvironment { development, staging, production }

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.enableFoundationPreview,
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
    );
  }

  factory AppConfig.resolve({
    required String environmentValue,
    required bool previewRequested,
    required bool isReleaseMode,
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
          previewRequested,
    );
  }

  final AppEnvironment environment;
  final bool enableFoundationPreview;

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
