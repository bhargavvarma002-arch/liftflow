import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liftflow/core/data/user_document_store.dart';
import 'package:liftflow/core/database/database_providers.dart';
import 'package:liftflow/features/auth/application/auth_providers.dart';
import 'package:liftflow/features/exercises/data/curated_exercises.dart';
import 'package:liftflow/features/exercises/domain/exercise_definition.dart';

final exerciseCatalogProvider = StreamProvider<List<ExerciseDefinition>>((
  ref,
) async* {
  final userId = ref.watch(
    authUserProvider.select((identity) => identity.asData?.value?.id),
  );
  if (userId == null) {
    yield curatedExercises;
    return;
  }
  final store = UserDocumentStore(
    database: ref.watch(appDatabaseProvider),
    userId: userId,
  );
  await for (final documents in store.watchAll('custom_exercise')) {
    yield [
      ...curatedExercises,
      for (final document in documents)
        ExerciseDefinition.fromJson(document.payload, isCustom: true),
    ];
  }
});
