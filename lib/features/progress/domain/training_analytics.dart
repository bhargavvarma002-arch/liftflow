import 'package:liftflow/features/records/domain/personal_record.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';

class TrainingPoint {
  const TrainingPoint({required this.date, required this.sessionId,
    required this.weightKg, required this.reps, required this.volumeKg,
    this.estimatedOneRepMax});
  final DateTime date;
  final String sessionId;
  final double weightKg;
  final int reps;
  final double volumeKg;
  final double? estimatedOneRepMax;
}

class TrainingAnalytics {
  TrainingAnalytics(Iterable<WorkoutSessionState> input)
      : sessions = input.where((s) => s.isCompleted).toList()
          ..sort((a,b) => a.startedAt.compareTo(b.startedAt));
  final List<WorkoutSessionState> sessions;

  static bool isRecordSet(LoggedSet set) =>
      (set.setType.name == 'working' || set.setType.name == 'failure') &&
      set.reps > 0 && set.reps <= 100 && set.weightKg.isFinite && set.weightKg >= 0;
  static double? estimateOneRepMax(double kg, int reps) =>
      kg > 0 && kg.isFinite && reps >= 1 && reps <= 10
        ? (reps == 1 ? kg : kg * (1 + reps / 30)) : null;

  Map<String,String> get exerciseNames => {
    for(final s in sessions) for(final e in s.plan.exercises) e.id:e.name,
  };
  int get completedSets => sessions.fold(0,(sum,s) => sum + s.completedSets.length);
  int get workoutMinutes => sessions.fold(0,(sum,s) => sum + (s.completedDuration?.inMinutes ?? 0));
  double get volumeKg => sessions.fold(0,(sum,s) => sum + sessionVolume(s));
  static double sessionVolume(WorkoutSessionState s) {
    final loaded = {for(final e in s.plan.exercises) if(e.isExternalLoad) e.id};
    return s.completedSets.where((set) => loaded.contains(set.exerciseId) &&
      set.weightKg.isFinite && set.weightKg >= 0 && set.reps > 0)
      .fold(0.0,(sum,set) => sum + set.volumeKg);
  }
  TrainingAnalytics since(DateTime? cutoff) => TrainingAnalytics(
    cutoff == null ? sessions : sessions.where((s) => !s.startedAt.isBefore(cutoff)));

  /// Consecutive weeks with completed sessions. A quiet current week does not
  /// erase a run ending last week, and duplicate sessions never add weeks.
  int weeklyStreak(DateTime now) {
    DateTime monday(DateTime d) {
      final local = d.toLocal();
      return DateTime(local.year,local.month,local.day).subtract(Duration(days:local.weekday-1));
    }
    final weeks = sessions.map((s) => monday(s.startedAt)).toSet();
    var cursor=monday(now);
    if(!weeks.contains(cursor)) cursor=cursor.subtract(const Duration(days:7));
    var count=0;
    while(weeks.contains(cursor)){count++;cursor=cursor.subtract(const Duration(days:7));}
    return count;
  }

  List<TrainingPoint> exerciseHistory(String id) {
    final result=<TrainingPoint>[];
    for(final session in sessions) {
      final matches = session.plan.exercises.where((e) => e.id == id);
      if(matches.isEmpty) continue;
      final loaded=matches.first.isExternalLoad;
      final sets=session.completedSets.where((s) => s.exerciseId == id && isRecordSet(s)).toList();
      if(sets.isEmpty) continue;
      final best=sets.reduce((a,b) => b.weightKg>a.weightKg ||
        (b.weightKg==a.weightKg&&b.reps>a.reps) ? b:a);
      double? estimate;
      if(loaded) {
        for(final set in sets) {
          final value=estimateOneRepMax(set.weightKg,set.reps);
          if(value != null && (estimate==null || value>estimate)) estimate=value;
        }
      }
      result.add(TrainingPoint(date:session.startedAt,sessionId:session.sessionId,
        weightKg:best.weightKg,reps:best.reps,
        volumeKg:loaded ? sets.fold(0.0,(sum,s)=>sum+s.volumeKg):0,
        estimatedOneRepMax:estimate));
    }
    return result;
  }

  List<PersonalRecord> get records {
    final best=<String,double>{};
    final result=<PersonalRecord>[];
    for(final session in sessions) {
      final definitions={for(final e in session.plan.exercises)e.id:e};
      final sets=session.completedSets.where(isRecordSet).toList()
        ..sort((a,b)=>a.completedAt.compareTo(b.completedAt));
      for(final set in sets) {
        final exercise=definitions[set.exerciseId];
        if(exercise==null) continue;
        void record(RecordType type,double value,String suffix) {
          final key='${set.exerciseId}:$suffix';
          final previous=best[key];
          if(previous != null && value <= previous+0.000001) return;
          best[key]=value;
          result.add(PersonalRecord(exerciseId:set.exerciseId,exerciseName:exercise.name,
            type:type,value:value,previousValue:previous,weightKg:set.weightKg,
            date:set.completedAt,sessionId:session.sessionId));
        }
        // Bodyweight and assisted movements do not pretend added weight is a
        // comparable strength estimate; rep records remain useful.
        record(RecordType.repetitions,set.reps.toDouble(),'reps:${set.weightKg.toStringAsFixed(3)}');
        if(exercise.isExternalLoad && set.weightKg>0) {
          record(RecordType.weight,set.weightKg,'weight');
          final estimate=estimateOneRepMax(set.weightKg,set.reps);
          if(estimate!=null) record(RecordType.estimatedOneRepMax,estimate,'estimate');
        }
      }
    }
    return result;
  }

  List<PersonalRecord> get currentRecords {
    final latest=<String,PersonalRecord>{};
    for(final record in records) {
      final key='${record.exerciseId}:${record.type.name}:${record.type==RecordType.repetitions?record.weightKg:''}';
      latest[key]=record;
    }
    return latest.values.toList()..sort((a,b)=>b.date.compareTo(a.date));
  }
}
