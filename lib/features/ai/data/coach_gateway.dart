import 'package:liftflow/features/ai/domain/coach_suggestion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CoachAccessDenied implements Exception {
  const CoachAccessDenied();
}

class CoachGateway {
  const CoachGateway(this.client);
  final SupabaseClient? client;
  Future<CoachSuggestion> request({
    required String userId,
    required String action,
    required Map<String, dynamic> context,
    required List<String> exerciseIds,
  }) async {
    final connection = client;
    final session = connection?.auth.currentSession;
    if (connection == null || session == null || session.user.id != userId) {
      throw StateError('Sign in to request guidance.');
    }
    try {
      final response = await connection.functions
          .invoke(
            'ai-coach',
            method: HttpMethod.post,
            headers: {'Authorization': 'Bearer ${session.accessToken}'},
            body: {
              'action': action,
              'context': context,
              'allowed_exercise_ids': exerciseIds,
            },
          )
          .timeout(const Duration(seconds: 15));
      if (response.status == 401 || response.status == 403) {
        throw const CoachAccessDenied();
      }
      if (connection.auth.currentUser?.id != userId ||
          response.status != 200 ||
          response.data is! Map) {
        throw StateError('Guidance is unavailable.');
      }
      return CoachSuggestion.fromJson(
        Map<String, dynamic>.from(response.data as Map),
        exerciseIds.toSet(),
      );
    } on FunctionException catch (error) {
      if (error.status == 401 || error.status == 403) {
        throw const CoachAccessDenied();
      }
      rethrow;
    }
  }
}
