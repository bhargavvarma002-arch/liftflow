import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/app/config/app_config.dart';
import 'package:liftflow/app/state/app_access_state.dart';

class AppAccessController extends Notifier<AppAccessState> {
  @override
  AppAccessState build() {
    final config = ref.watch(appConfigProvider);
    return config.enableFoundationPreview
        ? const AppAccessState.foundationPreview()
        : const AppAccessState.signedOut();
  }

  void applyVerifiedState(AppAccessState accessState) {
    state = accessState;
  }

  void clearSession() {
    state = const AppAccessState.signedOut();
  }
}

final appAccessProvider = NotifierProvider<AppAccessController, AppAccessState>(
  AppAccessController.new,
);
