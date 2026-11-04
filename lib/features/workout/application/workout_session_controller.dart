import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:liftflow/features/workout/domain/models/workout_session_state.dart';
import 'package:liftflow/features/workout/domain/models/logged_set.dart';
import 'package:liftflow/features/workout/data/local/drift_workout_store.dart';
import 'package:liftflow/features/workout/domain/repositories/workout_session_repository.dart';

typedef NowProvider = DateTime Function();

class WorkoutSessionController extends ChangeNotifier {
  factory WorkoutSessionController({
    required WorkoutSessionState initialState,
    required WorkoutSessionRepository repository,
    NowProvider? now,
    bool enableHaptics = true,
  }) {
    return WorkoutSessionController._(
      initialState,
      repository,
      now ?? DateTime.now,
      enableHaptics,
    );
  }

  WorkoutSessionController._(
    this._state,
    this._repository,
    this._now,
    this.enableHaptics,
  ) {
    if (remainingRest > Duration.zero) {
      _startRestTicker();
    }
  }

  final WorkoutSessionRepository _repository;
  final NowProvider _now;
  final bool enableHaptics;
  WorkoutSessionState _state;
  Timer? _restTimer;
  bool _isSaving = false;
  bool _disposed = false;
  String? _errorMessage;

  WorkoutSessionState get state => _state;

  bool get canUndo => _state.completedSets.isNotEmpty;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  Duration get remainingRest => _state.remainingRest(_now());

  Future<void> adjustWeight(double deltaKg) async {
    if (_state.isCompleted || _isSaving) {
      return;
    }
    final adjusted = (_state.currentWeightKg + deltaKg).clamp(0, 999);
    await _mutate(
      () => _repository.updateDraft(
        state: _state,
        weightKg: adjusted.toDouble(),
        reps: _state.currentReps,
      ),
    );
  }

  Future<void> adjustReps(int delta) async {
    if (_state.isCompleted || _isSaving) {
      return;
    }
    final adjusted = (_state.currentReps + delta).clamp(1, 99);
    await _mutate(
      () => _repository.updateDraft(
        state: _state,
        weightKg: _state.currentWeightKg,
        reps: adjusted.toInt(),
      ),
    );
  }

  Future<bool> completeCurrentSet({
    WorkoutSetType setType = WorkoutSetType.working,
    double? rpe,
    double? rir,
  }) async {
    if (_state.isCompleted || _isSaving) {
      return false;
    }

    final persisted = await _mutate(
      () => _repository is DriftWorkoutStore
          ? _repository.logCurrentSet(
              state: _state,
              setType: setType,
              rpe: rpe,
              rir: rir,
            )
          : _repository.logCurrentSet(
              state: _state,
              setType: setType,
              rpe: rpe,
            ),
    );
    if (!persisted) {
      return false;
    }

    if (_state.isCompleted) {
      _restTimer?.cancel();
    } else if (remainingRest > Duration.zero) {
      _startRestTicker();
    }
    if (enableHaptics) {
      unawaited(HapticFeedback.lightImpact());
    }
    return true;
  }

  Future<void> undoLastSet() async {
    if (!canUndo || _isSaving) {
      return;
    }
    _restTimer?.cancel();
    final persisted = await _mutate(() => _repository.undoLastSet(_state));
    if (persisted && remainingRest > Duration.zero) {
      _startRestTicker();
    }
  }

  Future<void> skipRest() async {
    if (_state.restEndsAt == null || _isSaving) {
      return;
    }
    _restTimer?.cancel();
    await _mutate(() => _repository.clearRest(_state));
  }

  Future<void> refreshRestTimer() async {
    if (_state.restEndsAt == null) {
      return;
    }
    if (remainingRest == Duration.zero) {
      await _clearExpiredRest();
    } else {
      _startRestTicker();
      notifyListeners();
    }
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }
    _errorMessage = null;
    notifyListeners();
  }

  WorkoutSessionRepository get repository => _repository;

  Future<bool> mutate(
    Future<WorkoutSessionState> Function(WorkoutSessionState) operation,
  ) async {
    final changed = await _mutate(() => operation(_state));
    if (changed &&
        !_state.isPaused &&
        !_state.isCompleted &&
        remainingRest > Duration.zero) {
      _startRestTicker();
    } else if (_state.isPaused ||
        _state.isCompleted ||
        remainingRest == Duration.zero) {
      _restTimer?.cancel();
    }
    return changed;
  }

  Future<bool> _mutate(Future<WorkoutSessionState> Function() operation) async {
    if (_isSaving || _disposed) {
      return false;
    }
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final updated = await operation();
      if (_disposed) return false;
      _state = updated;
      return true;
    } catch (error) {
      // Never log workout notes or persistence payloads.
      debugPrint('Workout persistence failed (${error.runtimeType}).');
      if (!_disposed) {
        _errorMessage =
            'Your set was not saved. Nothing was changed—please try again.';
      }
      return false;
    } finally {
      _isSaving = false;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> _clearExpiredRest() async {
    _restTimer?.cancel();
    if (_isSaving) {
      return;
    }
    await _mutate(() => _repository.clearRest(_state));
  }

  void _startRestTicker() {
    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingRest == Duration.zero) {
        unawaited(_clearExpiredRest());
      } else {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _restTimer?.cancel();
    super.dispose();
  }
}
