import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:liftflow/app/router/app_route_paths.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/shared/design_system/liftflow_bottom_nav.dart';

class LiftFlowShell extends StatelessWidget {
  const LiftFlowShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  int get _selectedIndex => switch (location) {
    AppRoutePaths.progress => 1,
    AppRoutePaths.you => 2,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: LiftFlowBottomNav(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          final destination = switch (index) {
            1 => AppRoutePaths.progress,
            2 => AppRoutePaths.you,
            _ => AppRoutePaths.today,
          };
          context.go(destination);
        },
      ),
    );
  }
}
