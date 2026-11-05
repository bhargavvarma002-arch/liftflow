const _notProvided = Object();

/// Resumable fitness answers. Measurements always use centimetres/kilograms.
class OnboardingDraft {
  OnboardingDraft({
    this.goal,
    this.experience,
    this.age,
    this.heightCm,
    this.weightKg,
    this.equipment,
    List<String> customEquipment = const [],
    this.trainingDays,
    List<int> preferredDays = const [],
    this.startDate,
    List<String> preferredExercises = const [],
    List<String> excludedExercises = const [],
    this.sessionMinutes,
    this.constraints = '',
    this.units = 'metric',
    this.step = 0,
    this.consent = false,
  }) : customEquipment = List.unmodifiable(customEquipment),
       preferredDays = List.unmodifiable(preferredDays),
       preferredExercises = List.unmodifiable(preferredExercises),
       excludedExercises = List.unmodifiable(excludedExercises);

  static const goals = [
    'build_muscle',
    'strength',
    'general_fitness',
    'fat_loss_support',
    'endurance',
  ];
  static const experiences = ['beginner', 'intermediate', 'advanced'];
  static const equipmentOptions = [
    'full_gym',
    'dumbbells',
    'barbell_rack',
    'bodyweight',
    'custom',
  ];
  static const durations = [30, 45, 60, 75, 90];
  static const reviewStep = 8;

  final String? goal;
  final String? experience;
  final int? age;
  final double? heightCm;
  final double? weightKg;
  final String? equipment;
  final List<String> customEquipment;
  final int? trainingDays;
  final List<int> preferredDays;
  final String? startDate;
  final List<String> preferredExercises;
  final List<String> excludedExercises;
  final int? sessionMinutes;
  final String constraints;
  final String units;
  final int step;
  final bool consent;

  bool get isComplete => validate().isEmpty;

  OnboardingDraft copyWith({
    Object? goal = _notProvided,
    Object? experience = _notProvided,
    Object? age = _notProvided,
    Object? heightCm = _notProvided,
    Object? weightKg = _notProvided,
    Object? equipment = _notProvided,
    List<String>? customEquipment,
    Object? trainingDays = _notProvided,
    List<int>? preferredDays,
    Object? startDate = _notProvided,
    List<String>? preferredExercises,
    List<String>? excludedExercises,
    Object? sessionMinutes = _notProvided,
    String? constraints,
    String? units,
    int? step,
    bool? consent,
  }) => OnboardingDraft(
    goal: identical(goal, _notProvided) ? this.goal : goal as String?,
    experience: identical(experience, _notProvided)
        ? this.experience
        : experience as String?,
    age: identical(age, _notProvided) ? this.age : age as int?,
    heightCm: identical(heightCm, _notProvided)
        ? this.heightCm
        : (heightCm as num?)?.toDouble(),
    weightKg: identical(weightKg, _notProvided)
        ? this.weightKg
        : (weightKg as num?)?.toDouble(),
    equipment: identical(equipment, _notProvided)
        ? this.equipment
        : equipment as String?,
    customEquipment: customEquipment ?? this.customEquipment,
    trainingDays: identical(trainingDays, _notProvided)
        ? this.trainingDays
        : trainingDays as int?,
    preferredDays: preferredDays ?? this.preferredDays,
    startDate: identical(startDate, _notProvided) ? this.startDate : startDate as String?,
    preferredExercises: preferredExercises ?? this.preferredExercises,
    excludedExercises: excludedExercises ?? this.excludedExercises,
    sessionMinutes: identical(sessionMinutes, _notProvided)
        ? this.sessionMinutes
        : sessionMinutes as int?,
    constraints: constraints ?? this.constraints,
    units: units ?? this.units,
    step: step ?? this.step,
    consent: consent ?? this.consent,
  );

  Map<String, dynamic> toJson() => {
    'goal': goal,
    'experience': experience,
    'age': age,
    'height_cm': heightCm,
    'weight_kg': weightKg,
    'equipment': equipment,
    'custom_equipment': customEquipment.toList(),
    'training_days': trainingDays,
    'preferred_days': preferredDays.toList(),
    'start_date': startDate,
    'preferred_exercises': preferredExercises.toList(),
    'excluded_exercises': excludedExercises.toList(),
    'session_minutes': sessionMinutes,
    'constraints': constraints,
    'units': units,
    'step': step,
    'consent': consent,
  };

  factory OnboardingDraft.fromJson(Map<String, dynamic> json) =>
      OnboardingDraft(
        goal: json['goal'] as String?,
        experience: json['experience'] as String?,
        age: _integer(json['age']),
        heightCm: (json['height_cm'] as num?)?.toDouble(),
        weightKg: (json['weight_kg'] as num?)?.toDouble(),
        equipment: json['equipment'] as String?,
        customEquipment:
            (json['custom_equipment'] as List<dynamic>? ?? const [])
                .cast<String>(),
        trainingDays: _integer(json['training_days']),
        preferredDays: (json['preferred_days'] as List<dynamic>? ?? const []).map((value) => _integer(value) ?? 0).toList(),
        startDate: json['start_date'] as String?,
        preferredExercises: (json['preferred_exercises'] as List<dynamic>? ?? const []).cast<String>(),
        excludedExercises: (json['excluded_exercises'] as List<dynamic>? ?? const []).cast<String>(),
        sessionMinutes: _integer(json['session_minutes']),
        constraints: json['constraints'] as String? ?? '',
        units: json['units'] as String? ?? 'metric',
        step: _integer(json['step']) ?? 0,
        consent: json['consent'] as bool? ?? false,
      );

  static int? _integer(Object? value) {
    if (value is! num || !value.isFinite || value != value.roundToDouble()) {
      return null;
    }
    return value.toInt();
  }

  /// Errors are keyed by answer name, with copy suitable for inline feedback.
  Map<String, String> validateStep(int step) {
    final all = validate(requireConsent: step == reviewStep);
    final fields = switch (step) {
      0 => const ['goal'],
      1 => const ['experience'],
      2 => const ['age'],
      3 => const ['height_cm', 'weight_kg', 'units'],
      4 => const ['equipment', 'custom_equipment'],
      5 => const ['training_days', 'preferred_days', 'start_date'],
      6 => const ['session_minutes'],
      7 => const ['constraints', 'preferred_exercises', 'excluded_exercises'],
      reviewStep => all.keys.toList(),
      _ => const ['step'],
    };
    if (step < 0 || step > reviewStep) {
      return const {'step': 'Choose an available onboarding step.'};
    }
    return Map.unmodifiable({
      for (final field in fields)
        if (all.containsKey(field)) field: all[field]!,
    });
  }

  Map<String, String> validate({bool requireConsent = true}) {
    final errors = <String, String>{};
    if (!goals.contains(goal)) {
      errors['goal'] = 'Choose your primary training goal.';
    }
    if (!experiences.contains(experience)) {
      errors['experience'] = 'Choose your lifting experience.';
    }
    if (age == null || age! < 18 || age! > 120) {
      errors['age'] = 'Enter an age from 18 to 120. LiftFlow is for adults.';
    }
    if (heightCm == null ||
        !heightCm!.isFinite ||
        heightCm! < 80 ||
        heightCm! > 250) {
      errors['height_cm'] = 'Enter a height from 80 to 250 cm (31.5–98.4 in).';
    }
    if (weightKg == null ||
        !weightKg!.isFinite ||
        weightKg! < 20 ||
        weightKg! > 400) {
      errors['weight_kg'] = 'Enter a weight from 20 to 400 kg (44.1–881.8 lb).';
    }
    if (!equipmentOptions.contains(equipment)) {
      errors['equipment'] = 'Choose the equipment available to you.';
    }
    if (equipment == 'custom' && customEquipment.isEmpty) {
      errors['custom_equipment'] = 'Add at least one piece of equipment.';
    } else if (equipment == 'custom' && customEquipment.length > 30) {
      errors['custom_equipment'] = 'Add no more than 30 pieces of equipment.';
    } else if (equipment == 'custom' &&
        customEquipment.any(
          (item) => item.trim().isEmpty || item.trim().length > 80,
        )) {
      errors['custom_equipment'] =
          'Each piece of equipment must use from 1 to 80 characters.';
    } else if (equipment == 'custom' &&
        customEquipment.join(', ').length > 500) {
      errors['custom_equipment'] =
          'Keep your equipment list within 500 characters.';
    }
    if (trainingDays == null || trainingDays! < 2 || trainingDays! > 6) {
      errors['training_days'] = 'Choose from 2 to 6 training days per week.';
    }
    if (preferredDays.isNotEmpty && (preferredDays.length != trainingDays ||
        preferredDays.toSet().length != preferredDays.length ||
        preferredDays.any((day) => day < 1 || day > 7))) {
      errors['preferred_days'] = 'Choose exactly ${trainingDays ?? "your"} different training days, or leave all days unselected.';
    }
    if (startDate != null && !isCalendarDate(startDate!)) {
      errors['start_date'] = 'Choose a valid training start date.';
    }
    for (final entry in {'preferred_exercises': preferredExercises, 'excluded_exercises': excludedExercises}.entries) {
      if (entry.value.length > 120 || entry.value.toSet().length != entry.value.length || entry.value.any((id) => !_uuid.hasMatch(id))) {
        errors[entry.key] = 'Choose up to 120 different exercises from the library.';
      }
    }
    if (preferredExercises.any(excludedExercises.contains)) {
      errors['excluded_exercises'] = 'An exercise cannot be both a favorite and excluded.';
    }
    if (!durations.contains(sessionMinutes)) {
      errors['session_minutes'] = 'Choose an available session length.';
    }
    if (constraints.length > 500) {
      errors['constraints'] = 'Keep preferences within 500 characters.';
    }
    if (units != 'metric' && units != 'imperial') {
      errors['units'] = 'Choose metric or imperial units.';
    }
    if (step < 0 || step > reviewStep) {
      errors['step'] = 'Choose an available onboarding step.';
    }
    if (requireConsent && !consent) {
      errors['consent'] = 'Read and agree to the Terms and Privacy Policy.';
    }
    return Map.unmodifiable(errors);
  }

  @override
  bool operator ==(Object other) =>
      other is OnboardingDraft &&
      goal == other.goal &&
      experience == other.experience &&
      age == other.age &&
      heightCm == other.heightCm &&
      weightKg == other.weightKg &&
      equipment == other.equipment &&
      customEquipment.length == other.customEquipment.length &&
      List.generate(customEquipment.length, (index) => index).every(
        (index) => customEquipment[index] == other.customEquipment[index],
      ) &&
      trainingDays == other.trainingDays &&
      _listEqual(preferredDays, other.preferredDays) &&
      startDate == other.startDate &&
      _listEqual(preferredExercises, other.preferredExercises) &&
      _listEqual(excludedExercises, other.excludedExercises) &&
      sessionMinutes == other.sessionMinutes &&
      constraints == other.constraints &&
      units == other.units &&
      step == other.step &&
      consent == other.consent;

  @override
  int get hashCode => Object.hash(
    goal,
    experience,
    age,
    heightCm,
    weightKg,
    equipment,
    Object.hashAll(customEquipment),
    trainingDays,
    Object.hashAll(preferredDays),
    startDate,
    Object.hashAll(preferredExercises),
    Object.hashAll(excludedExercises),
    sessionMinutes,
    constraints,
    units,
    step,
    consent,
  );

  static final _uuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$');
  static bool _listEqual<T>(List<T> a, List<T> b) => a.length == b.length && List.generate(a.length, (i) => i).every((i) => a[i] == b[i]);
  static bool isCalendarDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
    final date = DateTime.tryParse(value);
    return date != null && date.toIso8601String().substring(0, 10) == value;
  }
}

double centimetersToInches(double centimeters) => centimeters / 2.54;
double inchesToCentimeters(double inches) => inches * 2.54;
double kilogramsToPounds(double kilograms) => kilograms * 2.2046226218;
double poundsToKilograms(double pounds) => pounds / 2.2046226218;
