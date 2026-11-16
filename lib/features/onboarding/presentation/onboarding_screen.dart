import 'dart:async';

import 'package:flutter/material.dart';
import 'package:liftflow/app/theme/app_colors.dart';
import 'package:liftflow/features/onboarding/domain/onboarding_draft.dart';
import 'package:liftflow/shared/design_system/primary_lime_button.dart';

/// Controlled onboarding UI. Persistence and authentication belong to its host.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.draft,
    this.saving = false,
    this.syncing = false,
    this.error,
    required this.remoteConfigured,
    required this.legalConfigured,
    this.privacyText,
    this.termsText,
    required this.onChanged,
    required this.onRetrySync,
    required this.onComplete,
    required this.onSignOut,
    this.exerciseOptions = const {},
    this.editing = false,
    this.onClose,
  });

  final OnboardingDraft draft;
  final bool saving;
  final bool syncing;
  final String? error;
  final bool remoteConfigured;
  final bool legalConfigured;
  final String? privacyText;
  final String? termsText;
  final Future<void> Function(OnboardingDraft) onChanged;
  final Future<void> Function() onRetrySync;
  final Future<void> Function(OnboardingDraft) onComplete;
  final Future<void> Function() onSignOut;
  final Map<String, String> exerciseOptions;
  final bool editing;
  final Future<void> Function()? onClose;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late OnboardingDraft _draft;
  late final TextEditingController _age;
  late final TextEditingController _height;
  late final TextEditingController _heightFeet;
  late final TextEditingController _weight;
  late final TextEditingController _equipment;
  late final TextEditingController _constraints;
  final _scrollController = ScrollController();
  Future<bool>? _saveFuture;
  bool _unsaved = false;
  bool _actionPending = false;
  bool _attempted = false;
  String? _localError;
  bool _termsReviewed = false;
  bool _privacyReviewed = false;

  bool get _busy => _actionPending || widget.saving;
  int get _step => _draft.step.clamp(0, OnboardingDraft.reviewStep);
  bool get _review => _step == OnboardingDraft.reviewStep;
  bool get _imperial => _draft.units == 'imperial';
  bool get _legalReady =>
      widget.legalConfigured &&
      (widget.privacyText?.trim().isNotEmpty ?? false) &&
      (widget.termsText?.trim().isNotEmpty ?? false);
  bool get _documentsReviewed => _termsReviewed && _privacyReviewed;

  @override
  void initState() {
    super.initState();
    _draft = widget.draft;
    _age = TextEditingController();
    _height = TextEditingController();
    _heightFeet = TextEditingController();
    _weight = TextEditingController();
    _equipment = TextEditingController();
    _constraints = TextEditingController();
    _updateFields();
  }

  @override
  void didUpdateWidget(covariant OnboardingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.draft != widget.draft &&
        widget.draft != _draft &&
        !_unsaved &&
        _saveFuture == null &&
        !_actionPending) {
      _draft = widget.draft;
      _updateFields();
    }
  }

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _heightFeet.dispose();
    _weight.dispose();
    _equipment.dispose();
    _constraints.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _updateFields() {
    _age.text = _draft.age?.toString() ?? '';
    _updateMeasurements();
    _equipment.text = _draft.customEquipment.join(', ');
    _constraints.text = _draft.constraints;
  }

  void _updateMeasurements() {
    if (_imperial && _draft.heightCm != null && _draft.heightCm!.isFinite) {
      // Round the presentation once before splitting, so a floating point
      // value just below a whole foot cannot appear as 5 ft / 12 in.
      final total = (centimetersToInches(_draft.heightCm!) * 100).round() / 100;
      final feet = (total / 12).floor();
      _heightFeet.text = feet.toString();
      _height.text = _number(total - feet * 12);
    } else {
      _height.text = _imperial ? '' : _number(_draft.heightCm);
      _heightFeet.text = '';
    }
    _weight.text = _number(
      _imperial && _draft.weightKg != null
          ? kilogramsToPounds(_draft.weightKg!)
          : _draft.weightKg,
    );
  }

  static String _number(double? value) {
    if (value == null) return '';
    if (!value.isFinite) return value.toString();
    if (value == value.roundToDouble()) return value.toInt().toString();
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
  }

  static double? _parse(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    return value != null && value.isFinite ? value : null;
  }

  String? get _imperialHeightError {
    if (_heightFeet.text.trim().isEmpty && _height.text.trim().isEmpty) {
      return null;
    }
    final feet = int.tryParse(_heightFeet.text.trim());
    if (feet == null || feet < 0) {
      return 'Enter a whole number of feet, zero or more.';
    }
    final inches = _height.text.trim().isEmpty ? 0.0 : _parse(_height.text);
    if (inches == null || inches < 0 || inches >= 12) {
      return 'Enter inches from 0 up to, but not including, 12.';
    }
    return null;
  }

  void _changeImperialHeight(String _) {
    final feet = int.tryParse(_heightFeet.text.trim());
    final inches = _height.text.trim().isEmpty ? 0.0 : _parse(_height.text);
    final valid = _imperialHeightError == null && feet != null;
    _change(
      _draft.copyWith(
        heightCm: valid ? inchesToCentimeters(feet * 12 + inches!) : null,
      ),
    );
  }

  static String _feetAndInches(double? heightCm) {
    if (heightCm == null || !heightCm.isFinite) return 'Not provided';
    final total = (centimetersToInches(heightCm) * 100).round() / 100;
    final feet = (total / 12).floor();
    return '$feet ft ${_number(total - feet * 12)} in';
  }

  void _change(OnboardingDraft draft) {
    setState(() {
      _draft = draft;
      _unsaved = true;
      _localError = null;
    });
    unawaited(_save());
  }

  Future<bool> _save() {
    final pending = _saveFuture;
    if (pending != null) return pending;
    final future = _saveLoop();
    _saveFuture = future;
    return future.whenComplete(() {
      _saveFuture = null;
      if (mounted) setState(() {});
    });
  }

  /// Coalesce typing while retaining ordered durable writes from the host.
  Future<bool> _saveLoop() async {
    while (_unsaved) {
      final snapshot = _draft;
      _unsaved = false;
      try {
        await widget.onChanged(snapshot);
      } catch (_) {
        _unsaved = true;
        if (mounted) {
          setState(() {
            _localError = 'Your latest answers could not be saved. Try again.';
          });
        }
        return false;
      }
      if (!mounted) return true;
    }
    return true;
  }

  Future<void> _action(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _actionPending = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        setState(() {
          _localError = 'We could not finish that action. Please try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _actionPending = false);
    }
  }

  Future<void> _goTo(int step) async {
    FocusScope.of(context).unfocus();
    _change(_draft.copyWith(step: step));
    await _save();
    if (!mounted) return;
    setState(() => _attempted = false);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  Future<void> _continue() => _action(() async {
    setState(() => _attempted = true);
    if (_draft.validateStep(_step).isNotEmpty) return;
    if (!await _save() || !mounted) return;
    if (_review) {
      if (!widget.remoteConfigured || !_legalReady || !_documentsReviewed) {
        return;
      }
      await widget.onComplete(_draft);
    } else {
      await _goTo(_step + 1);
    }
  });

  Future<void> _openLegal({required bool terms}) async {
    final reviewed = await showDialog<bool>(
      context: context,
      builder: (context) => _LegalDocumentDialog(
        title: terms ? 'Terms of Use' : 'Privacy Policy',
        text: terms ? widget.termsText! : widget.privacyText!,
      ),
    );
    if (reviewed == true && mounted) {
      setState(() {
        if (terms) {
          _termsReviewed = true;
        } else {
          _privacyReviewed = true;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final errors = _attempted ? _draft.validateStep(_step) : <String, String>{};
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('YOUR FITNESS PROFILE'),
        leading: IconButton(
          tooltip: 'Previous step',
          onPressed: _busy || (_step == 0 && widget.onClose == null)
              ? null
              : () => _action(() async {
                  if (_step == 0) {
                    if (await _save()) await widget.onClose?.call();
                  } else {
                    await _goTo(_step - 1);
                  }
                }),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          if (widget.onClose != null)
            IconButton(
              tooltip: 'Close profile editor',
              icon: const Icon(Icons.close),
              onPressed: _busy
                  ? null
                  : () => _action(() async {
                      if (await _save()) await widget.onClose?.call();
                    }),
            ),
          IconButton(
            tooltip: 'Save answers',
            onPressed: _busy
                ? null
                : () => _action(() async {
                    _unsaved = true;
                    if (await _save() && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Answers saved on this device.'),
                        ),
                      );
                    }
                  }),
            icon: const Icon(Icons.save_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _busy
                ? null
                : () => _action(() async {
                    if (await _save()) await widget.onSignOut();
                  }),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(
                        value: (_step + 1) / 9,
                        semanticsLabel: _review
                            ? 'Review your answers'
                            : 'Step ${_step + 1} of 8',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _saveFuture != null || _unsaved
                            ? 'Saving answers…'
                            : widget.syncing
                            ? 'Saved on this device · syncing…'
                            : widget.remoteConfigured
                            ? 'Answers saved on this device'
                            : 'You can save answers on this device. Cloud setup is unavailable.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _review
                              ? 'YOUR STARTING POINT'
                              : 'STEP ${_step + 1} OF 8',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: AppColors.neonLime,
                                letterSpacing: 1.3,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _titles[_step],
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 12),
                        Text(_subtitles[_step]),
                        const SizedBox(height: 24),
                        ..._stepContent(errors),
                        if (errors.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              errors.values.join('\n'),
                              style: const TextStyle(color: AppColors.danger),
                            ),
                          ),
                        ],
                        if (_localError ?? widget.error case final error?) ...[
                          const SizedBox(height: 16),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              error,
                              style: const TextStyle(color: AppColors.danger),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _busy
                                ? null
                                : () => _action(() async {
                                    if (await _save()) {
                                      await widget.onRetrySync();
                                    }
                                  }),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Retry saving and sync'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_step == 7)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => _action(() => _goTo(8)),
                          child: const Text('Skip for now'),
                        ),
                      PrimaryLimeButton(
                        label: _review ? 'SAVE MY PROFILE' : 'CONTINUE',
                        icon: _review
                            ? Icons.check_rounded
                            : Icons.arrow_forward_rounded,
                        isLoading: _busy,
                        onPressed:
                            _busy ||
                                (_review &&
                                    (!widget.remoteConfigured ||
                                        !_legalReady ||
                                        !_documentsReviewed ||
                                        !_draft.consent))
                            ? null
                            : _continue,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _stepContent(Map<String, String> errors) => switch (_step) {
    0 => _choices(
      const {
        'build_muscle': 'Build muscle',
        'strength': 'Get stronger',
        'general_fitness': 'General fitness',
        'fat_loss_support': 'Strength training to support fat loss',
        'endurance': 'Improve muscular endurance',
      },
      _draft.goal,
      (value) => _change(_draft.copyWith(goal: value)),
    ),
    1 => _choices(
      const {
        'beginner': 'Beginner',
        'intermediate': 'Intermediate',
        'advanced': 'Advanced',
      },
      _draft.experience,
      (value) => _change(_draft.copyWith(experience: value)),
    ),
    2 => [
      _numericField(
        controller: _age,
        label: 'Age in years',
        fieldKey: 'age',
        error: errors['age'],
        decimals: false,
        onChanged: (value) =>
            _change(_draft.copyWith(age: int.tryParse(value.trim()))),
      ),
    ],
    3 => [
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'metric', label: Text('Metric')),
          ButtonSegment(value: 'imperial', label: Text('Imperial')),
        ],
        selected: {_imperial ? 'imperial' : 'metric'},
        onSelectionChanged: _busy
            ? null
            : (selection) {
                if ((_imperial && _imperialHeightError != null) ||
                    (!_imperial &&
                        _height.text.isNotEmpty &&
                        _parse(_height.text) == null) ||
                    (_weight.text.isNotEmpty && _parse(_weight.text) == null)) {
                  setState(
                    () => _localError =
                        'Enter valid numbers before switching units.',
                  );
                  return;
                }
                _change(_draft.copyWith(units: selection.single));
                _updateMeasurements();
              },
      ),
      const SizedBox(height: 20),
      if (_imperial) ...[
        _numericField(
          controller: _heightFeet,
          label: 'Height in feet',
          fieldKey: 'height-feet',
          decimals: false,
          error: _attempted ? _imperialHeightError : null,
          onChanged: _changeImperialHeight,
        ),
        const SizedBox(height: 20),
        _numericField(
          controller: _height,
          label: 'Remaining inches',
          fieldKey: 'height',
          error: _attempted
              ? _imperialHeightError ?? errors['height_cm']
              : null,
          onChanged: _changeImperialHeight,
        ),
      ] else
        _numericField(
          controller: _height,
          label: 'Height in centimetres',
          fieldKey: 'height',
          error: errors['height_cm'],
          onChanged: (value) =>
              _change(_draft.copyWith(heightCm: _parse(value))),
        ),
      const SizedBox(height: 20),
      _numericField(
        controller: _weight,
        label: _imperial ? 'Weight in pounds' : 'Weight in kilograms',
        fieldKey: 'weight',
        error: errors['weight_kg'],
        onChanged: (value) {
          final number = _parse(value);
          _change(
            _draft.copyWith(
              weightKg: number == null || !_imperial
                  ? number
                  : poundsToKilograms(number),
            ),
          );
        },
      ),
    ],
    4 => [
      ..._choices(
        const {
          'full_gym': 'Full gym',
          'dumbbells': 'Home dumbbells',
          'barbell_rack': 'Barbell and rack',
          'bodyweight': 'Bodyweight',
          'custom': 'Custom equipment',
        },
        _draft.equipment,
        (value) => _change(_draft.copyWith(equipment: value)),
      ),
      if (_draft.equipment == 'custom') ...[
        const SizedBox(height: 16),
        TextField(
          key: const ValueKey('custom-equipment-field'),
          enabled: !_busy,
          controller: _equipment,
          decoration: InputDecoration(
            labelText: 'Available equipment, separated by commas',
            errorText: errors['custom_equipment'],
          ),
          minLines: 2,
          maxLines: 4,
          onChanged: (value) => _change(
            _draft.copyWith(
              customEquipment: value
                  .split(',')
                  .map((item) => item.trim())
                  .where((item) => item.isNotEmpty)
                  .toList(),
            ),
          ),
        ),
      ],
    ],
    5 => [
      ..._choices(
        {for (var day = 2; day <= 6; day++) '$day': '$day days per week'},
        _draft.trainingDays?.toString(),
        (value) => _change(
          _draft.copyWith(
            trainingDays: int.parse(value),
            preferredDays: const [],
          ),
        ),
      ),
      const SizedBox(height: 12),
      const Text('Preferred days (optional)'),
      const Text(
        'Choose your training days, or leave all unselected for a flexible schedule.',
      ),
      Wrap(
        spacing: 8,
        children: [
          for (var day = 1; day <= 7; day++)
            FilterChip(
              key: ValueKey('preferred-day-$day'),
              label: Text(_dayNames[day - 1]),
              selected: _draft.preferredDays.contains(day),
              onSelected: _busy
                  ? null
                  : (selected) {
                      final days = [..._draft.preferredDays];
                      selected ? days.add(day) : days.remove(day);
                      days.sort();
                      _change(_draft.copyWith(preferredDays: days));
                    },
            ),
        ],
      ),
      const SizedBox(height: 16),
      OutlinedButton.icon(
        key: const ValueKey('training-start-date'),
        onPressed: _busy ? null : _selectStartDate,
        icon: const Icon(Icons.calendar_month),
        label: Text(
          _draft.startDate == null
              ? 'Choose a start date (optional)'
              : 'Start date: ${_draft.startDate}',
        ),
      ),
      if (_draft.startDate != null)
        TextButton(
          onPressed: _busy
              ? null
              : () => _change(_draft.copyWith(startDate: null)),
          child: const Text('Use next available day'),
        ),
    ],
    6 => _choices(
      {
        for (final minutes in OnboardingDraft.durations)
          '$minutes': '$minutes minutes',
      },
      _draft.sessionMinutes?.toString(),
      (value) => _change(_draft.copyWith(sessionMinutes: int.parse(value))),
    ),
    7 => [
      OutlinedButton.icon(
        onPressed: _busy || widget.exerciseOptions.isEmpty
            ? null
            : () => _selectExercises(excluded: false),
        icon: const Icon(Icons.favorite_border),
        label: Text('Favorite exercises (${_draft.preferredExercises.length})'),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: _busy || widget.exerciseOptions.isEmpty
            ? null
            : () => _selectExercises(excluded: true),
        icon: const Icon(Icons.block),
        label: Text(
          'Exercises to exclude (${_draft.excludedExercises.length})',
        ),
      ),
      if (widget.exerciseOptions.isEmpty)
        const Text(
          'Exercise choices will be available when the library loads.',
        ),
      const SizedBox(height: 16),
      TextField(
        key: const ValueKey('constraints-field'),
        enabled: !_busy,
        controller: _constraints,
        decoration: InputDecoration(
          labelText: 'Movement preferences or areas to avoid (optional)',
          helperText:
              'Up to 500 characters. Avoid unnecessary medical details.',
          helperMaxLines: 3,
          errorText: errors['constraints'],
        ),
        minLines: 4,
        maxLines: 8,
        onChanged: (value) => _change(_draft.copyWith(constraints: value)),
      ),
      const SizedBox(height: 12),
      const Text(
        'For an injury or medical concern, consult a qualified professional. Exercise preferences are not a medical prescription.',
      ),
    ],
    _ => _reviewContent(),
  };

  Widget _numericField({
    required TextEditingController controller,
    required String label,
    required String fieldKey,
    required ValueChanged<String> onChanged,
    String? error,
    bool decimals = true,
  }) => TextField(
    key: ValueKey('$fieldKey-field'),
    enabled: !_busy,
    controller: controller,
    decoration: InputDecoration(
      labelText: label,
      errorText: error,
      errorMaxLines: 3,
    ),
    keyboardType: TextInputType.numberWithOptions(decimal: decimals),
    textInputAction: TextInputAction.done,
    onChanged: onChanged,
  );

  List<Widget> _choices(
    Map<String, String> choices,
    String? selected,
    ValueChanged<String> onSelected,
  ) => [
    for (final choice in choices.entries) ...[
      Semantics(
        selected: selected == choice.key,
        button: true,
        child: OutlinedButton(
          style: OutlinedButton.styleFrom(
            alignment: Alignment.centerLeft,
            minimumSize: const Size.fromHeight(64),
            padding: const EdgeInsets.all(18),
            foregroundColor: AppColors.textPrimary,
            backgroundColor: selected == choice.key
                ? AppColors.limeContainer
                : AppColors.surface,
            side: BorderSide(
              color: selected == choice.key
                  ? AppColors.neonLime
                  : AppColors.divider,
            ),
          ),
          onPressed: _busy ? null : () => onSelected(choice.key),
          child: Row(
            children: [
              Expanded(child: Text(choice.value)),
              if (selected == choice.key)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.neonLime,
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
    ],
  ];

  List<Widget> _reviewContent() => [
    _reviewRow('Goal', _label(_draft.goal), 0),
    _reviewRow('Experience', _label(_draft.experience), 1),
    _reviewRow(
      'Age',
      _draft.age == null ? 'Not provided' : '${_draft.age} years',
      2,
    ),
    _reviewRow(
      'Measurements',
      _imperial
          ? '${_feetAndInches(_draft.heightCm)} · ${_number(_draft.weightKg == null ? null : kilogramsToPounds(_draft.weightKg!))} lb'
          : '${_number(_draft.heightCm)} cm · ${_number(_draft.weightKg)} kg',
      3,
    ),
    _reviewRow(
      'Equipment',
      _draft.equipment == 'custom'
          ? _draft.customEquipment.join(', ')
          : _label(_draft.equipment),
      4,
    ),
    _reviewRow(
      'Training days',
      _draft.trainingDays == null
          ? 'Not provided'
          : '${_draft.trainingDays} days per week',
      5,
    ),
    _reviewRow(
      'Session length',
      _draft.sessionMinutes == null
          ? 'Not provided'
          : '${_draft.sessionMinutes} minutes',
      6,
    ),
    if (_draft.preferredDays.isNotEmpty)
      _reviewRow(
        'Preferred days',
        _draft.preferredDays
            .map((day) => day >= 1 && day <= 7 ? _dayNames[day - 1] : '?')
            .join(', '),
        5,
      ),
    if (_draft.startDate != null)
      _reviewRow('Start date', _draft.startDate!, 5),
    if (_draft.preferredExercises.isNotEmpty)
      _reviewRow(
        'Favorite exercises',
        _exerciseNames(_draft.preferredExercises),
        7,
      ),
    if (_draft.excludedExercises.isNotEmpty)
      _reviewRow(
        'Excluded exercises',
        _exerciseNames(_draft.excludedExercises),
        7,
      ),
    _reviewRow(
      'Preferences',
      _draft.constraints.trim().isEmpty ? 'None added' : _draft.constraints,
      7,
    ),
    const SizedBox(height: 16),
    if (widget.editing)
      const Text(
        'Changes apply to future training suggestions. Existing plans and completed workouts keep their original details; review your plan after changing goals, equipment or schedule.',
      ),
    const Text(
      'Training suggestions are general fitness information, not medical advice. You can edit these answers later.',
    ),
    const SizedBox(height: 16),
    Wrap(
      spacing: 12,
      children: [
        TextButton(
          onPressed: _legalReady ? () => _openLegal(terms: true) : null,
          child: const Text('Terms of Use'),
        ),
        TextButton(
          onPressed: _legalReady ? () => _openLegal(terms: false) : null,
          child: const Text('Privacy Policy'),
        ),
      ],
    ),
    CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      value: _draft.consent,
      onChanged:
          _busy ||
              !_legalReady ||
              !_documentsReviewed ||
              !widget.remoteConfigured
          ? null
          : (value) => _change(_draft.copyWith(consent: value ?? false)),
      title: const Text(
        'I agree to the Terms of Use and acknowledge the Privacy Policy.',
      ),
    ),
    if (_legalReady && !_documentsReviewed)
      const Text('Open both documents and scroll to the end to continue.'),
    if (!_legalReady)
      const Text(
        'The Terms and Privacy Policy must be available before you can finish.',
        style: TextStyle(color: AppColors.warning),
      ),
    if (!widget.remoteConfigured)
      const Text(
        'Your answers can stay on this device. Finishing requires a configured account connection.',
        style: TextStyle(color: AppColors.warning),
      ),
  ];

  Widget _reviewRow(String label, String value, int step) => Card(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(value.isEmpty ? 'Not provided' : value),
              ],
            ),
          ),
          TextButton(
            onPressed: _busy ? null : () => _action(() => _goTo(step)),
            child: Text('Edit $label', semanticsLabel: 'Edit $label'),
          ),
        ],
      ),
    ),
  );

  static String _label(String? value) {
    if (value == null || value.isEmpty) return 'Not provided';
    final words = value.replaceAll('_', ' ');
    return '${words[0].toUpperCase()}${words.substring(1)}';
  }

  static const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  String _exerciseNames(List<String> ids) => ids
      .map((id) => widget.exerciseOptions[id] ?? 'Previously selected exercise')
      .join(', ');

  Future<void> _selectStartDate() async {
    final now = DateTime.now();
    final stored = DateTime.tryParse(_draft.startDate ?? '');
    final date = await showDatePicker(
      context: context,
      initialDate: stored ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 10, 12, 31),
    );
    if (date != null && mounted) {
      _change(
        _draft.copyWith(startDate: date.toIso8601String().substring(0, 10)),
      );
    }
  }

  Future<void> _selectExercises({required bool excluded}) async {
    final selected =
        (excluded ? _draft.excludedExercises : _draft.preferredExercises)
            .toSet();
    var search = '';
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final options = widget.exerciseOptions.entries
              .where(
                (entry) =>
                    entry.value.toLowerCase().contains(search.toLowerCase()),
              )
              .toList();
          return AlertDialog(
            title: Text(excluded ? 'Exclude exercises' : 'Favorite exercises'),
            content: SizedBox(
              width: 440,
              height: 420,
              child: Column(
                children: [
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search exercises',
                    ),
                    onChanged: (value) => update(() => search = value),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: options.length,
                      itemBuilder: (context, index) {
                        final option = options[index];
                        return CheckboxListTile(
                          title: Text(option.value),
                          value: selected.contains(option.key),
                          onChanged: (value) => update(() {
                            value == true
                                ? selected.add(option.key)
                                : selected.remove(option.key);
                          }),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.pop(context, selected.toList()..sort()),
                child: const Text('Use selection'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || result == null) return;
    _change(
      excluded
          ? _draft.copyWith(
              excludedExercises: result,
              preferredExercises: _draft.preferredExercises
                  .where((id) => !result.contains(id))
                  .toList(),
            )
          : _draft.copyWith(
              preferredExercises: result,
              excludedExercises: _draft.excludedExercises
                  .where((id) => !result.contains(id))
                  .toList(),
            ),
    );
  }

  static const _titles = [
    'WHAT ARE YOU TRAINING FOR?',
    'HOW LONG HAVE YOU BEEN LIFTING?',
    'LET’S MAKE THIS YOURS.',
    'YOUR STARTING POINT.',
    'WHERE DO YOU TRAIN?',
    'HOW OFTEN CAN YOU TRAIN?',
    'HOW MUCH TIME DO YOU HAVE?',
    'ANYTHING WE SHOULD WORK AROUND?',
    'READY TO BUILD YOUR PROFILE?',
  ];
  static const _subtitles = [
    'Choose the goal that matters most to you.',
    'Your experience helps us start at a suitable level.',
    'LiftFlow is for adults aged 18 and over.',
    'Use your preferred units. These measurements are reference points, not judgments.',
    'Choose what you can actually use for your workouts.',
    'A realistic schedule is easier to keep.',
    'Choose a session length that fits your day.',
    'This step is optional. Tell us about movements to avoid or exercise preferences.',
    'Check your answers and edit anything before saving.',
  ];
}

class _LegalDocumentDialog extends StatefulWidget {
  const _LegalDocumentDialog({required this.title, required this.text});
  final String title;
  final String text;

  @override
  State<_LegalDocumentDialog> createState() => _LegalDocumentDialogState();
}

class _LegalDocumentDialogState extends State<_LegalDocumentDialog> {
  final _controller = ScrollController();
  bool _reachedEnd = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_checkEnd);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkEnd());
  }

  void _checkEnd() {
    if (mounted &&
        _controller.hasClients &&
        !_reachedEnd &&
        _controller.position.maxScrollExtent - _controller.position.pixels <=
            2) {
      setState(() => _reachedEnd = true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: double.maxFinite,
      child: Scrollbar(
        controller: _controller,
        thumbVisibility: true,
        child: SingleChildScrollView(
          key: const ValueKey('legal-document-scroll'),
          controller: _controller,
          child: SelectableText(widget.text),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
      TextButton(
        onPressed: _reachedEnd ? () => Navigator.pop(context, true) : null,
        child: const Text('Done'),
      ),
    ],
  );
}
