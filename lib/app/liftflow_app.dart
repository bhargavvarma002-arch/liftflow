import 'package:liftflow/features/sync/application/sync_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/router/app_router.dart';
import 'package:liftflow/app/theme/app_theme.dart';
import 'package:liftflow/features/settings/application/settings_providers.dart';

class LiftFlowApp extends ConsumerWidget {
  const LiftFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(reminderStateProvider);
    ref.watch(syncControllerProvider);
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'LiftFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      routerConfig: router,
    );
  }
}
