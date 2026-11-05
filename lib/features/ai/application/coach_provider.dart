import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/features/ai/data/coach_gateway.dart';
import 'package:liftflow/features/onboarding/application/onboarding_controller.dart';

final coachGatewayProvider = Provider<CoachGateway>(
  (ref) => CoachGateway(ref.watch(supabaseClientProvider)),
);
