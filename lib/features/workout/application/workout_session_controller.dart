import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/domain/models/workout_plan.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';

typedef NowProvider = DateTime Function();

class WorkoutSessionController extends ChangeNotifier {
  WorkoutSessionController({
    required WorkoutPlan plan,
    NowProvider? now,
    this.enableHaptics = true,
  }) : _now = now ?? DateTime.now,
       _state = WorkoutSessionState.initial(plan, (now ?? DateTime.now)());

  final NowProvider _now;
  final bool enableHaptics;
  WorkoutSessionState _state;
  WorkoutSessionState? _stateBeforeLastCompletion;
  Timer? _restTimer;

  WorkoutSessionState get state => _state;

  bool get canUndo => _stateBeforeLastCompletion != null;

  Duration get remainingRest => _state.remainingRest(_now());

  void adjustWeight(double deltaKg) {
    if (_state.isCompleted) {
      return;
    }
    final adjusted = (_state.currentWeightKg + deltaKg).clamp(0, 999);
    _state = _copyState(currentWeightKg: adjusted.toDouble());
    notifyListeners();
  }

  void adjustReps(int delta) {
    if (_state.isCompleted) {
      return;
    }
    final adjusted = (_state.currentReps + delta).clamp(1, 99);
    _state = _copyState(currentReps: adjusted.toInt());
    notifyListeners();
  }

  void completeCurrentSet() {
    if (_state.isCompleted) {
      return;
    }

    _stateBeforeLastCompletion = _state;
    final completedAt = _now();
    final activeExercise = _state.activeExercise;
    final loggedSet = LoggedSet(
      exerciseId: activeExercise.id,
      setNumber: _state.activeSetIndex + 1,
      reps: _state.currentReps,
      weightKg: _state.currentWeightKg,
      completedAt: completedAt,
    );
    final completedSets = [..._state.completedSets, loggedSet];
    final isLastSet = completedSets.length == _state.plan.totalSets;

    if (isLastSet) {
      _restTimer?.cancel();
      _state = WorkoutSessionState(
        plan: _state.plan,
        startedAt: _state.startedAt,
        activeExerciseIndex: _state.activeExerciseIndex,
        activeSetIndex: _state.activeSetIndex,
        currentWeightKg: _state.currentWeightKg,
        currentReps: _state.currentReps,
        completedSets: List.unmodifiable(completedSets),
        status: WorkoutSessionStatus.completed,
        completedDuration: completedAt.difference(_state.startedAt),
      );
    } else {
      var nextExerciseIndex = _state.activeExerciseIndex;
      var nextSetIndex = _state.activeSetIndex + 1;
      if (nextSetIndex >= activeExercise.targetSets) {
        nextExerciseIndex += 1;
        nextSetIndex = 0;
      }
      final nextExercise = _state.plan.exercises[nextExerciseIndex];
      _state = WorkoutSessionState(
        plan: _state.plan,
        startedAt: _state.startedAt,
        activeExerciseIndex: nextExerciseIndex,
        activeSetIndex: nextSetIndex,
        currentWeightKg: nextExercise.targetWeightKg,
        currentReps: nextExercise.targetReps,
        completedSets: List.unmodifiable(completedSets),
        status: WorkoutSessionStatus.active,
        restEndsAt: completedAt.add(activeExercise.restDuration),
      );
      _startRestTicker();
    }

    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }
    notifyListeners();
  }

  void undoLastSet() {
    final previousState = _stateBeforeLastCompletion;
    if (previousState == null) {
      return;
    }
    _restTimer?.cancel();
    _state = previousState;
    _stateBeforeLastCompletion = null;
    notifyListeners();
  }

  void skipRest() {
    if (_state.restEndsAt == null) {
      return;
    }
    _restTimer?.cancel();
    _state = _copyState(clearRest: true);
    notifyListeners();
  }

  void refreshRestTimer() {
    if (_state.restEndsAt == null) {
      return;
    }
    if (remainingRest == Duration.zero) {
      _restTimer?.cancel();
      _state = _copyState(clearRest: true);
    } else {
      _startRestTicker();
    }
    notifyListeners();
  }

  void _startRestTicker() {
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingRest == Duration.zero) {
        _restTimer?.cancel();
        _state = _copyState(clearRest: true);
      }
      notifyListeners();
    });
  }

  WorkoutSessionState _copyState({
    double? currentWeightKg,
    int? currentReps,
    bool clearRest = false,
  }) {
    return WorkoutSessionState(
      plan: _state.plan,
      startedAt: _state.startedAt,
      activeExerciseIndex: _state.activeExerciseIndex,
      activeSetIndex: _state.activeSetIndex,
      currentWeightKg: currentWeightKg ?? _state.currentWeightKg,
      currentReps: currentReps ?? _state.currentReps,
      completedSets: _state.completedSets,
      status: _state.status,
      restEndsAt: clearRest ? null : _state.restEndsAt,
      completedDuration: _state.completedDuration,
    );
  }

  @override
  void dispose() {
    _restTimer?.cancel();
    super.dispose();
  }
}
