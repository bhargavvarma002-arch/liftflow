// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ExerciseCatalogEntriesTable extends ExerciseCatalogEntries
    with TableInfo<$ExerciseCatalogEntriesTable, ExerciseCatalogEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseCatalogEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canonicalNameMeta = const VerificationMeta(
    'canonicalName',
  );
  @override
  late final GeneratedColumn<String> canonicalName = GeneratedColumn<String>(
    'canonical_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryMuscleGroupMeta =
      const VerificationMeta('primaryMuscleGroup');
  @override
  late final GeneratedColumn<String> primaryMuscleGroup =
      GeneratedColumn<String>(
        'primary_muscle_group',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _equipmentMeta = const VerificationMeta(
    'equipment',
  );
  @override
  late final GeneratedColumn<String> equipment = GeneratedColumn<String>(
    'equipment',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usesExternalLoadMeta = const VerificationMeta(
    'usesExternalLoad',
  );
  @override
  late final GeneratedColumn<bool> usesExternalLoad = GeneratedColumn<bool>(
    'uses_external_load',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("uses_external_load" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    canonicalName,
    primaryMuscleGroup,
    equipment,
    usesExternalLoad,
    createdAt,
    updatedAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_catalog_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseCatalogEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('canonical_name')) {
      context.handle(
        _canonicalNameMeta,
        canonicalName.isAcceptableOrUnknown(
          data['canonical_name']!,
          _canonicalNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_canonicalNameMeta);
    }
    if (data.containsKey('primary_muscle_group')) {
      context.handle(
        _primaryMuscleGroupMeta,
        primaryMuscleGroup.isAcceptableOrUnknown(
          data['primary_muscle_group']!,
          _primaryMuscleGroupMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryMuscleGroupMeta);
    }
    if (data.containsKey('equipment')) {
      context.handle(
        _equipmentMeta,
        equipment.isAcceptableOrUnknown(data['equipment']!, _equipmentMeta),
      );
    } else if (isInserting) {
      context.missing(_equipmentMeta);
    }
    if (data.containsKey('uses_external_load')) {
      context.handle(
        _usesExternalLoadMeta,
        usesExternalLoad.isAcceptableOrUnknown(
          data['uses_external_load']!,
          _usesExternalLoadMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseCatalogEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseCatalogEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      canonicalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canonical_name'],
      )!,
      primaryMuscleGroup: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_muscle_group'],
      )!,
      equipment: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment'],
      )!,
      usesExternalLoad: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}uses_external_load'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $ExerciseCatalogEntriesTable createAlias(String alias) {
    return $ExerciseCatalogEntriesTable(attachedDatabase, alias);
  }
}

class ExerciseCatalogEntry extends DataClass
    implements Insertable<ExerciseCatalogEntry> {
  final String id;
  final String canonicalName;
  final String primaryMuscleGroup;
  final String equipment;
  final bool usesExternalLoad;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int revision;
  const ExerciseCatalogEntry({
    required this.id,
    required this.canonicalName,
    required this.primaryMuscleGroup,
    required this.equipment,
    required this.usesExternalLoad,
    required this.createdAt,
    required this.updatedAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['canonical_name'] = Variable<String>(canonicalName);
    map['primary_muscle_group'] = Variable<String>(primaryMuscleGroup);
    map['equipment'] = Variable<String>(equipment);
    map['uses_external_load'] = Variable<bool>(usesExternalLoad);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  ExerciseCatalogEntriesCompanion toCompanion(bool nullToAbsent) {
    return ExerciseCatalogEntriesCompanion(
      id: Value(id),
      canonicalName: Value(canonicalName),
      primaryMuscleGroup: Value(primaryMuscleGroup),
      equipment: Value(equipment),
      usesExternalLoad: Value(usesExternalLoad),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      revision: Value(revision),
    );
  }

  factory ExerciseCatalogEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseCatalogEntry(
      id: serializer.fromJson<String>(json['id']),
      canonicalName: serializer.fromJson<String>(json['canonicalName']),
      primaryMuscleGroup: serializer.fromJson<String>(
        json['primaryMuscleGroup'],
      ),
      equipment: serializer.fromJson<String>(json['equipment']),
      usesExternalLoad: serializer.fromJson<bool>(json['usesExternalLoad']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'canonicalName': serializer.toJson<String>(canonicalName),
      'primaryMuscleGroup': serializer.toJson<String>(primaryMuscleGroup),
      'equipment': serializer.toJson<String>(equipment),
      'usesExternalLoad': serializer.toJson<bool>(usesExternalLoad),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  ExerciseCatalogEntry copyWith({
    String? id,
    String? canonicalName,
    String? primaryMuscleGroup,
    String? equipment,
    bool? usesExternalLoad,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? revision,
  }) => ExerciseCatalogEntry(
    id: id ?? this.id,
    canonicalName: canonicalName ?? this.canonicalName,
    primaryMuscleGroup: primaryMuscleGroup ?? this.primaryMuscleGroup,
    equipment: equipment ?? this.equipment,
    usesExternalLoad: usesExternalLoad ?? this.usesExternalLoad,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    revision: revision ?? this.revision,
  );
  ExerciseCatalogEntry copyWithCompanion(ExerciseCatalogEntriesCompanion data) {
    return ExerciseCatalogEntry(
      id: data.id.present ? data.id.value : this.id,
      canonicalName: data.canonicalName.present
          ? data.canonicalName.value
          : this.canonicalName,
      primaryMuscleGroup: data.primaryMuscleGroup.present
          ? data.primaryMuscleGroup.value
          : this.primaryMuscleGroup,
      equipment: data.equipment.present ? data.equipment.value : this.equipment,
      usesExternalLoad: data.usesExternalLoad.present
          ? data.usesExternalLoad.value
          : this.usesExternalLoad,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseCatalogEntry(')
          ..write('id: $id, ')
          ..write('canonicalName: $canonicalName, ')
          ..write('primaryMuscleGroup: $primaryMuscleGroup, ')
          ..write('equipment: $equipment, ')
          ..write('usesExternalLoad: $usesExternalLoad, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    canonicalName,
    primaryMuscleGroup,
    equipment,
    usesExternalLoad,
    createdAt,
    updatedAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseCatalogEntry &&
          other.id == this.id &&
          other.canonicalName == this.canonicalName &&
          other.primaryMuscleGroup == this.primaryMuscleGroup &&
          other.equipment == this.equipment &&
          other.usesExternalLoad == this.usesExternalLoad &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.revision == this.revision);
}

class ExerciseCatalogEntriesCompanion
    extends UpdateCompanion<ExerciseCatalogEntry> {
  final Value<String> id;
  final Value<String> canonicalName;
  final Value<String> primaryMuscleGroup;
  final Value<String> equipment;
  final Value<bool> usesExternalLoad;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<int> rowid;
  const ExerciseCatalogEntriesCompanion({
    this.id = const Value.absent(),
    this.canonicalName = const Value.absent(),
    this.primaryMuscleGroup = const Value.absent(),
    this.equipment = const Value.absent(),
    this.usesExternalLoad = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseCatalogEntriesCompanion.insert({
    required String id,
    required String canonicalName,
    required String primaryMuscleGroup,
    required String equipment,
    this.usesExternalLoad = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       canonicalName = Value(canonicalName),
       primaryMuscleGroup = Value(primaryMuscleGroup),
       equipment = Value(equipment),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ExerciseCatalogEntry> custom({
    Expression<String>? id,
    Expression<String>? canonicalName,
    Expression<String>? primaryMuscleGroup,
    Expression<String>? equipment,
    Expression<bool>? usesExternalLoad,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (canonicalName != null) 'canonical_name': canonicalName,
      if (primaryMuscleGroup != null)
        'primary_muscle_group': primaryMuscleGroup,
      if (equipment != null) 'equipment': equipment,
      if (usesExternalLoad != null) 'uses_external_load': usesExternalLoad,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseCatalogEntriesCompanion copyWith({
    Value<String>? id,
    Value<String>? canonicalName,
    Value<String>? primaryMuscleGroup,
    Value<String>? equipment,
    Value<bool>? usesExternalLoad,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return ExerciseCatalogEntriesCompanion(
      id: id ?? this.id,
      canonicalName: canonicalName ?? this.canonicalName,
      primaryMuscleGroup: primaryMuscleGroup ?? this.primaryMuscleGroup,
      equipment: equipment ?? this.equipment,
      usesExternalLoad: usesExternalLoad ?? this.usesExternalLoad,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (canonicalName.present) {
      map['canonical_name'] = Variable<String>(canonicalName.value);
    }
    if (primaryMuscleGroup.present) {
      map['primary_muscle_group'] = Variable<String>(primaryMuscleGroup.value);
    }
    if (equipment.present) {
      map['equipment'] = Variable<String>(equipment.value);
    }
    if (usesExternalLoad.present) {
      map['uses_external_load'] = Variable<bool>(usesExternalLoad.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseCatalogEntriesCompanion(')
          ..write('id: $id, ')
          ..write('canonicalName: $canonicalName, ')
          ..write('primaryMuscleGroup: $primaryMuscleGroup, ')
          ..write('equipment: $equipment, ')
          ..write('usesExternalLoad: $usesExternalLoad, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseDefinitionsTable extends ExerciseDefinitions
    with TableInfo<$ExerciseDefinitionsTable, ExerciseDefinition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseDefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _catalogEntryIdMeta = const VerificationMeta(
    'catalogEntryId',
  );
  @override
  late final GeneratedColumn<String> catalogEntryId = GeneratedColumn<String>(
    'catalog_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES exercise_catalog_entries (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _definitionVersionMeta = const VerificationMeta(
    'definitionVersion',
  );
  @override
  late final GeneratedColumn<int> definitionVersion = GeneratedColumn<int>(
    'definition_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _instructionsMeta = const VerificationMeta(
    'instructions',
  );
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
    'instructions',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _availableIncrementsJsonMeta =
      const VerificationMeta('availableIncrementsJson');
  @override
  late final GeneratedColumn<String> availableIncrementsJson =
      GeneratedColumn<String>(
        'available_increments_json',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    catalogEntryId,
    definitionVersion,
    displayName,
    instructions,
    availableIncrementsJson,
    createdAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseDefinition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('catalog_entry_id')) {
      context.handle(
        _catalogEntryIdMeta,
        catalogEntryId.isAcceptableOrUnknown(
          data['catalog_entry_id']!,
          _catalogEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_catalogEntryIdMeta);
    }
    if (data.containsKey('definition_version')) {
      context.handle(
        _definitionVersionMeta,
        definitionVersion.isAcceptableOrUnknown(
          data['definition_version']!,
          _definitionVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_definitionVersionMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
        _instructionsMeta,
        instructions.isAcceptableOrUnknown(
          data['instructions']!,
          _instructionsMeta,
        ),
      );
    }
    if (data.containsKey('available_increments_json')) {
      context.handle(
        _availableIncrementsJsonMeta,
        availableIncrementsJson.isAcceptableOrUnknown(
          data['available_increments_json']!,
          _availableIncrementsJsonMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {catalogEntryId, definitionVersion},
  ];
  @override
  ExerciseDefinition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseDefinition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      catalogEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_entry_id'],
      )!,
      definitionVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}definition_version'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      instructions: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}instructions'],
      ),
      availableIncrementsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_increments_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $ExerciseDefinitionsTable createAlias(String alias) {
    return $ExerciseDefinitionsTable(attachedDatabase, alias);
  }
}

class ExerciseDefinition extends DataClass
    implements Insertable<ExerciseDefinition> {
  final String id;
  final String catalogEntryId;
  final int definitionVersion;
  final String displayName;
  final String? instructions;
  final String? availableIncrementsJson;
  final DateTime createdAt;
  final int revision;
  const ExerciseDefinition({
    required this.id,
    required this.catalogEntryId,
    required this.definitionVersion,
    required this.displayName,
    this.instructions,
    this.availableIncrementsJson,
    required this.createdAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['catalog_entry_id'] = Variable<String>(catalogEntryId);
    map['definition_version'] = Variable<int>(definitionVersion);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || instructions != null) {
      map['instructions'] = Variable<String>(instructions);
    }
    if (!nullToAbsent || availableIncrementsJson != null) {
      map['available_increments_json'] = Variable<String>(
        availableIncrementsJson,
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  ExerciseDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseDefinitionsCompanion(
      id: Value(id),
      catalogEntryId: Value(catalogEntryId),
      definitionVersion: Value(definitionVersion),
      displayName: Value(displayName),
      instructions: instructions == null && nullToAbsent
          ? const Value.absent()
          : Value(instructions),
      availableIncrementsJson: availableIncrementsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(availableIncrementsJson),
      createdAt: Value(createdAt),
      revision: Value(revision),
    );
  }

  factory ExerciseDefinition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseDefinition(
      id: serializer.fromJson<String>(json['id']),
      catalogEntryId: serializer.fromJson<String>(json['catalogEntryId']),
      definitionVersion: serializer.fromJson<int>(json['definitionVersion']),
      displayName: serializer.fromJson<String>(json['displayName']),
      instructions: serializer.fromJson<String?>(json['instructions']),
      availableIncrementsJson: serializer.fromJson<String?>(
        json['availableIncrementsJson'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'catalogEntryId': serializer.toJson<String>(catalogEntryId),
      'definitionVersion': serializer.toJson<int>(definitionVersion),
      'displayName': serializer.toJson<String>(displayName),
      'instructions': serializer.toJson<String?>(instructions),
      'availableIncrementsJson': serializer.toJson<String?>(
        availableIncrementsJson,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  ExerciseDefinition copyWith({
    String? id,
    String? catalogEntryId,
    int? definitionVersion,
    String? displayName,
    Value<String?> instructions = const Value.absent(),
    Value<String?> availableIncrementsJson = const Value.absent(),
    DateTime? createdAt,
    int? revision,
  }) => ExerciseDefinition(
    id: id ?? this.id,
    catalogEntryId: catalogEntryId ?? this.catalogEntryId,
    definitionVersion: definitionVersion ?? this.definitionVersion,
    displayName: displayName ?? this.displayName,
    instructions: instructions.present ? instructions.value : this.instructions,
    availableIncrementsJson: availableIncrementsJson.present
        ? availableIncrementsJson.value
        : this.availableIncrementsJson,
    createdAt: createdAt ?? this.createdAt,
    revision: revision ?? this.revision,
  );
  ExerciseDefinition copyWithCompanion(ExerciseDefinitionsCompanion data) {
    return ExerciseDefinition(
      id: data.id.present ? data.id.value : this.id,
      catalogEntryId: data.catalogEntryId.present
          ? data.catalogEntryId.value
          : this.catalogEntryId,
      definitionVersion: data.definitionVersion.present
          ? data.definitionVersion.value
          : this.definitionVersion,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      availableIncrementsJson: data.availableIncrementsJson.present
          ? data.availableIncrementsJson.value
          : this.availableIncrementsJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseDefinition(')
          ..write('id: $id, ')
          ..write('catalogEntryId: $catalogEntryId, ')
          ..write('definitionVersion: $definitionVersion, ')
          ..write('displayName: $displayName, ')
          ..write('instructions: $instructions, ')
          ..write('availableIncrementsJson: $availableIncrementsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    catalogEntryId,
    definitionVersion,
    displayName,
    instructions,
    availableIncrementsJson,
    createdAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseDefinition &&
          other.id == this.id &&
          other.catalogEntryId == this.catalogEntryId &&
          other.definitionVersion == this.definitionVersion &&
          other.displayName == this.displayName &&
          other.instructions == this.instructions &&
          other.availableIncrementsJson == this.availableIncrementsJson &&
          other.createdAt == this.createdAt &&
          other.revision == this.revision);
}

class ExerciseDefinitionsCompanion extends UpdateCompanion<ExerciseDefinition> {
  final Value<String> id;
  final Value<String> catalogEntryId;
  final Value<int> definitionVersion;
  final Value<String> displayName;
  final Value<String?> instructions;
  final Value<String?> availableIncrementsJson;
  final Value<DateTime> createdAt;
  final Value<int> revision;
  final Value<int> rowid;
  const ExerciseDefinitionsCompanion({
    this.id = const Value.absent(),
    this.catalogEntryId = const Value.absent(),
    this.definitionVersion = const Value.absent(),
    this.displayName = const Value.absent(),
    this.instructions = const Value.absent(),
    this.availableIncrementsJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseDefinitionsCompanion.insert({
    required String id,
    required String catalogEntryId,
    required int definitionVersion,
    required String displayName,
    this.instructions = const Value.absent(),
    this.availableIncrementsJson = const Value.absent(),
    required DateTime createdAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       catalogEntryId = Value(catalogEntryId),
       definitionVersion = Value(definitionVersion),
       displayName = Value(displayName),
       createdAt = Value(createdAt);
  static Insertable<ExerciseDefinition> custom({
    Expression<String>? id,
    Expression<String>? catalogEntryId,
    Expression<int>? definitionVersion,
    Expression<String>? displayName,
    Expression<String>? instructions,
    Expression<String>? availableIncrementsJson,
    Expression<DateTime>? createdAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (catalogEntryId != null) 'catalog_entry_id': catalogEntryId,
      if (definitionVersion != null) 'definition_version': definitionVersion,
      if (displayName != null) 'display_name': displayName,
      if (instructions != null) 'instructions': instructions,
      if (availableIncrementsJson != null)
        'available_increments_json': availableIncrementsJson,
      if (createdAt != null) 'created_at': createdAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<String>? catalogEntryId,
    Value<int>? definitionVersion,
    Value<String>? displayName,
    Value<String?>? instructions,
    Value<String?>? availableIncrementsJson,
    Value<DateTime>? createdAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return ExerciseDefinitionsCompanion(
      id: id ?? this.id,
      catalogEntryId: catalogEntryId ?? this.catalogEntryId,
      definitionVersion: definitionVersion ?? this.definitionVersion,
      displayName: displayName ?? this.displayName,
      instructions: instructions ?? this.instructions,
      availableIncrementsJson:
          availableIncrementsJson ?? this.availableIncrementsJson,
      createdAt: createdAt ?? this.createdAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (catalogEntryId.present) {
      map['catalog_entry_id'] = Variable<String>(catalogEntryId.value);
    }
    if (definitionVersion.present) {
      map['definition_version'] = Variable<int>(definitionVersion.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (availableIncrementsJson.present) {
      map['available_increments_json'] = Variable<String>(
        availableIncrementsJson.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('catalogEntryId: $catalogEntryId, ')
          ..write('definitionVersion: $definitionVersion, ')
          ..write('displayName: $displayName, ')
          ..write('instructions: $instructions, ')
          ..write('availableIncrementsJson: $availableIncrementsJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutPlansTable extends WorkoutPlans
    with TableInfo<$WorkoutPlansTable, WorkoutPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    id,
    createdAt,
    updatedAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutPlan(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $WorkoutPlansTable createAlias(String alias) {
    return $WorkoutPlansTable(attachedDatabase, alias);
  }
}

class WorkoutPlan extends DataClass implements Insertable<WorkoutPlan> {
  final String? userId;
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int revision;
  const WorkoutPlan({
    this.userId,
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  WorkoutPlansCompanion toCompanion(bool nullToAbsent) {
    return WorkoutPlansCompanion(
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      revision: Value(revision),
    );
  }

  factory WorkoutPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutPlan(
      userId: serializer.fromJson<String?>(json['userId']),
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String?>(userId),
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  WorkoutPlan copyWith({
    Value<String?> userId = const Value.absent(),
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? revision,
  }) => WorkoutPlan(
    userId: userId.present ? userId.value : this.userId,
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    revision: revision ?? this.revision,
  );
  WorkoutPlan copyWithCompanion(WorkoutPlansCompanion data) {
    return WorkoutPlan(
      userId: data.userId.present ? data.userId.value : this.userId,
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlan(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, id, createdAt, updatedAt, revision);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutPlan &&
          other.userId == this.userId &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.revision == this.revision);
}

class WorkoutPlansCompanion extends UpdateCompanion<WorkoutPlan> {
  final Value<String?> userId;
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> revision;
  final Value<int> rowid;
  const WorkoutPlansCompanion({
    this.userId = const Value.absent(),
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutPlansCompanion.insert({
    this.userId = const Value.absent(),
    required String id,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<WorkoutPlan> custom({
    Expression<String>? userId,
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutPlansCompanion copyWith({
    Value<String?>? userId,
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return WorkoutPlansCompanion(
      userId: userId ?? this.userId,
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlansCompanion(')
          ..write('userId: $userId, ')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutPlanVersionsTable extends WorkoutPlanVersions
    with TableInfo<$WorkoutPlanVersionsTable, WorkoutPlanVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutPlanVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_plans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _versionNumberMeta = const VerificationMeta(
    'versionNumber',
  );
  @override
  late final GeneratedColumn<int> versionNumber = GeneratedColumn<int>(
    'version_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _focusMeta = const VerificationMeta('focus');
  @override
  late final GeneratedColumn<String> focus = GeneratedColumn<String>(
    'focus',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduledDateMeta = const VerificationMeta(
    'scheduledDate',
  );
  @override
  late final GeneratedColumn<DateTime> scheduledDate =
      GeneratedColumn<DateTime>(
        'scheduled_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _estimatedDurationSecondsMeta =
      const VerificationMeta('estimatedDurationSeconds');
  @override
  late final GeneratedColumn<int> estimatedDurationSeconds =
      GeneratedColumn<int>(
        'estimated_duration_seconds',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planId,
    versionNumber,
    name,
    focus,
    scheduledDate,
    estimatedDurationSeconds,
    createdAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_plan_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutPlanVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('version_number')) {
      context.handle(
        _versionNumberMeta,
        versionNumber.isAcceptableOrUnknown(
          data['version_number']!,
          _versionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('focus')) {
      context.handle(
        _focusMeta,
        focus.isAcceptableOrUnknown(data['focus']!, _focusMeta),
      );
    } else if (isInserting) {
      context.missing(_focusMeta);
    }
    if (data.containsKey('scheduled_date')) {
      context.handle(
        _scheduledDateMeta,
        scheduledDate.isAcceptableOrUnknown(
          data['scheduled_date']!,
          _scheduledDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDateMeta);
    }
    if (data.containsKey('estimated_duration_seconds')) {
      context.handle(
        _estimatedDurationSecondsMeta,
        estimatedDurationSeconds.isAcceptableOrUnknown(
          data['estimated_duration_seconds']!,
          _estimatedDurationSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estimatedDurationSecondsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {planId, versionNumber},
  ];
  @override
  WorkoutPlanVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutPlanVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      versionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      focus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus'],
      )!,
      scheduledDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}scheduled_date'],
      )!,
      estimatedDurationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estimated_duration_seconds'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $WorkoutPlanVersionsTable createAlias(String alias) {
    return $WorkoutPlanVersionsTable(attachedDatabase, alias);
  }
}

class WorkoutPlanVersion extends DataClass
    implements Insertable<WorkoutPlanVersion> {
  final String id;
  final String planId;
  final int versionNumber;
  final String name;
  final String focus;
  final DateTime scheduledDate;
  final int estimatedDurationSeconds;
  final DateTime createdAt;
  final int revision;
  const WorkoutPlanVersion({
    required this.id,
    required this.planId,
    required this.versionNumber,
    required this.name,
    required this.focus,
    required this.scheduledDate,
    required this.estimatedDurationSeconds,
    required this.createdAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_id'] = Variable<String>(planId);
    map['version_number'] = Variable<int>(versionNumber);
    map['name'] = Variable<String>(name);
    map['focus'] = Variable<String>(focus);
    map['scheduled_date'] = Variable<DateTime>(scheduledDate);
    map['estimated_duration_seconds'] = Variable<int>(estimatedDurationSeconds);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  WorkoutPlanVersionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutPlanVersionsCompanion(
      id: Value(id),
      planId: Value(planId),
      versionNumber: Value(versionNumber),
      name: Value(name),
      focus: Value(focus),
      scheduledDate: Value(scheduledDate),
      estimatedDurationSeconds: Value(estimatedDurationSeconds),
      createdAt: Value(createdAt),
      revision: Value(revision),
    );
  }

  factory WorkoutPlanVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutPlanVersion(
      id: serializer.fromJson<String>(json['id']),
      planId: serializer.fromJson<String>(json['planId']),
      versionNumber: serializer.fromJson<int>(json['versionNumber']),
      name: serializer.fromJson<String>(json['name']),
      focus: serializer.fromJson<String>(json['focus']),
      scheduledDate: serializer.fromJson<DateTime>(json['scheduledDate']),
      estimatedDurationSeconds: serializer.fromJson<int>(
        json['estimatedDurationSeconds'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planId': serializer.toJson<String>(planId),
      'versionNumber': serializer.toJson<int>(versionNumber),
      'name': serializer.toJson<String>(name),
      'focus': serializer.toJson<String>(focus),
      'scheduledDate': serializer.toJson<DateTime>(scheduledDate),
      'estimatedDurationSeconds': serializer.toJson<int>(
        estimatedDurationSeconds,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  WorkoutPlanVersion copyWith({
    String? id,
    String? planId,
    int? versionNumber,
    String? name,
    String? focus,
    DateTime? scheduledDate,
    int? estimatedDurationSeconds,
    DateTime? createdAt,
    int? revision,
  }) => WorkoutPlanVersion(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    versionNumber: versionNumber ?? this.versionNumber,
    name: name ?? this.name,
    focus: focus ?? this.focus,
    scheduledDate: scheduledDate ?? this.scheduledDate,
    estimatedDurationSeconds:
        estimatedDurationSeconds ?? this.estimatedDurationSeconds,
    createdAt: createdAt ?? this.createdAt,
    revision: revision ?? this.revision,
  );
  WorkoutPlanVersion copyWithCompanion(WorkoutPlanVersionsCompanion data) {
    return WorkoutPlanVersion(
      id: data.id.present ? data.id.value : this.id,
      planId: data.planId.present ? data.planId.value : this.planId,
      versionNumber: data.versionNumber.present
          ? data.versionNumber.value
          : this.versionNumber,
      name: data.name.present ? data.name.value : this.name,
      focus: data.focus.present ? data.focus.value : this.focus,
      scheduledDate: data.scheduledDate.present
          ? data.scheduledDate.value
          : this.scheduledDate,
      estimatedDurationSeconds: data.estimatedDurationSeconds.present
          ? data.estimatedDurationSeconds.value
          : this.estimatedDurationSeconds,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlanVersion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('name: $name, ')
          ..write('focus: $focus, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('estimatedDurationSeconds: $estimatedDurationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planId,
    versionNumber,
    name,
    focus,
    scheduledDate,
    estimatedDurationSeconds,
    createdAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutPlanVersion &&
          other.id == this.id &&
          other.planId == this.planId &&
          other.versionNumber == this.versionNumber &&
          other.name == this.name &&
          other.focus == this.focus &&
          other.scheduledDate == this.scheduledDate &&
          other.estimatedDurationSeconds == this.estimatedDurationSeconds &&
          other.createdAt == this.createdAt &&
          other.revision == this.revision);
}

class WorkoutPlanVersionsCompanion extends UpdateCompanion<WorkoutPlanVersion> {
  final Value<String> id;
  final Value<String> planId;
  final Value<int> versionNumber;
  final Value<String> name;
  final Value<String> focus;
  final Value<DateTime> scheduledDate;
  final Value<int> estimatedDurationSeconds;
  final Value<DateTime> createdAt;
  final Value<int> revision;
  final Value<int> rowid;
  const WorkoutPlanVersionsCompanion({
    this.id = const Value.absent(),
    this.planId = const Value.absent(),
    this.versionNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.focus = const Value.absent(),
    this.scheduledDate = const Value.absent(),
    this.estimatedDurationSeconds = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutPlanVersionsCompanion.insert({
    required String id,
    required String planId,
    required int versionNumber,
    required String name,
    required String focus,
    required DateTime scheduledDate,
    required int estimatedDurationSeconds,
    required DateTime createdAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planId = Value(planId),
       versionNumber = Value(versionNumber),
       name = Value(name),
       focus = Value(focus),
       scheduledDate = Value(scheduledDate),
       estimatedDurationSeconds = Value(estimatedDurationSeconds),
       createdAt = Value(createdAt);
  static Insertable<WorkoutPlanVersion> custom({
    Expression<String>? id,
    Expression<String>? planId,
    Expression<int>? versionNumber,
    Expression<String>? name,
    Expression<String>? focus,
    Expression<DateTime>? scheduledDate,
    Expression<int>? estimatedDurationSeconds,
    Expression<DateTime>? createdAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planId != null) 'plan_id': planId,
      if (versionNumber != null) 'version_number': versionNumber,
      if (name != null) 'name': name,
      if (focus != null) 'focus': focus,
      if (scheduledDate != null) 'scheduled_date': scheduledDate,
      if (estimatedDurationSeconds != null)
        'estimated_duration_seconds': estimatedDurationSeconds,
      if (createdAt != null) 'created_at': createdAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutPlanVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? planId,
    Value<int>? versionNumber,
    Value<String>? name,
    Value<String>? focus,
    Value<DateTime>? scheduledDate,
    Value<int>? estimatedDurationSeconds,
    Value<DateTime>? createdAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return WorkoutPlanVersionsCompanion(
      id: id ?? this.id,
      planId: planId ?? this.planId,
      versionNumber: versionNumber ?? this.versionNumber,
      name: name ?? this.name,
      focus: focus ?? this.focus,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      estimatedDurationSeconds:
          estimatedDurationSeconds ?? this.estimatedDurationSeconds,
      createdAt: createdAt ?? this.createdAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (versionNumber.present) {
      map['version_number'] = Variable<int>(versionNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (focus.present) {
      map['focus'] = Variable<String>(focus.value);
    }
    if (scheduledDate.present) {
      map['scheduled_date'] = Variable<DateTime>(scheduledDate.value);
    }
    if (estimatedDurationSeconds.present) {
      map['estimated_duration_seconds'] = Variable<int>(
        estimatedDurationSeconds.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlanVersionsCompanion(')
          ..write('id: $id, ')
          ..write('planId: $planId, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('name: $name, ')
          ..write('focus: $focus, ')
          ..write('scheduledDate: $scheduledDate, ')
          ..write('estimatedDurationSeconds: $estimatedDurationSeconds, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutPlanExercisesTable extends WorkoutPlanExercises
    with TableInfo<$WorkoutPlanExercisesTable, WorkoutPlanExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutPlanExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planVersionIdMeta = const VerificationMeta(
    'planVersionId',
  );
  @override
  late final GeneratedColumn<String> planVersionId = GeneratedColumn<String>(
    'plan_version_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_plan_versions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _exerciseDefinitionIdMeta =
      const VerificationMeta('exerciseDefinitionId');
  @override
  late final GeneratedColumn<String> exerciseDefinitionId =
      GeneratedColumn<String>(
        'exercise_definition_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES exercise_definitions (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _exerciseCatalogIdMeta = const VerificationMeta(
    'exerciseCatalogId',
  );
  @override
  late final GeneratedColumn<String> exerciseCatalogId =
      GeneratedColumn<String>(
        'exercise_catalog_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES exercise_catalog_entries (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWorkingSetsMeta = const VerificationMeta(
    'targetWorkingSets',
  );
  @override
  late final GeneratedColumn<int> targetWorkingSets = GeneratedColumn<int>(
    'target_working_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressionIncrementKgMeta =
      const VerificationMeta('progressionIncrementKg');
  @override
  late final GeneratedColumn<double> progressionIncrementKg =
      GeneratedColumn<double>(
        'progression_increment_kg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    planVersionId,
    exerciseDefinitionId,
    exerciseCatalogId,
    position,
    nameSnapshot,
    targetWorkingSets,
    targetReps,
    targetWeightKg,
    restSeconds,
    progressionIncrementKg,
    createdAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_plan_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutPlanExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_version_id')) {
      context.handle(
        _planVersionIdMeta,
        planVersionId.isAcceptableOrUnknown(
          data['plan_version_id']!,
          _planVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_planVersionIdMeta);
    }
    if (data.containsKey('exercise_definition_id')) {
      context.handle(
        _exerciseDefinitionIdMeta,
        exerciseDefinitionId.isAcceptableOrUnknown(
          data['exercise_definition_id']!,
          _exerciseDefinitionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseDefinitionIdMeta);
    }
    if (data.containsKey('exercise_catalog_id')) {
      context.handle(
        _exerciseCatalogIdMeta,
        exerciseCatalogId.isAcceptableOrUnknown(
          data['exercise_catalog_id']!,
          _exerciseCatalogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseCatalogIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('target_working_sets')) {
      context.handle(
        _targetWorkingSetsMeta,
        targetWorkingSets.isAcceptableOrUnknown(
          data['target_working_sets']!,
          _targetWorkingSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWorkingSetsMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetRepsMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeightKgMeta);
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restSecondsMeta);
    }
    if (data.containsKey('progression_increment_kg')) {
      context.handle(
        _progressionIncrementKgMeta,
        progressionIncrementKg.isAcceptableOrUnknown(
          data['progression_increment_kg']!,
          _progressionIncrementKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_progressionIncrementKgMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {planVersionId, position},
  ];
  @override
  WorkoutPlanExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutPlanExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_version_id'],
      )!,
      exerciseDefinitionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_definition_id'],
      )!,
      exerciseCatalogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_catalog_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      targetWorkingSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_working_sets'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      )!,
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      progressionIncrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progression_increment_kg'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $WorkoutPlanExercisesTable createAlias(String alias) {
    return $WorkoutPlanExercisesTable(attachedDatabase, alias);
  }
}

class WorkoutPlanExercise extends DataClass
    implements Insertable<WorkoutPlanExercise> {
  final String id;
  final String planVersionId;
  final String exerciseDefinitionId;
  final String exerciseCatalogId;
  final int position;
  final String nameSnapshot;
  final int targetWorkingSets;
  final int targetReps;
  final double targetWeightKg;
  final int restSeconds;
  final double progressionIncrementKg;
  final DateTime createdAt;
  final int revision;
  const WorkoutPlanExercise({
    required this.id,
    required this.planVersionId,
    required this.exerciseDefinitionId,
    required this.exerciseCatalogId,
    required this.position,
    required this.nameSnapshot,
    required this.targetWorkingSets,
    required this.targetReps,
    required this.targetWeightKg,
    required this.restSeconds,
    required this.progressionIncrementKg,
    required this.createdAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['plan_version_id'] = Variable<String>(planVersionId);
    map['exercise_definition_id'] = Variable<String>(exerciseDefinitionId);
    map['exercise_catalog_id'] = Variable<String>(exerciseCatalogId);
    map['position'] = Variable<int>(position);
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    map['target_working_sets'] = Variable<int>(targetWorkingSets);
    map['target_reps'] = Variable<int>(targetReps);
    map['target_weight_kg'] = Variable<double>(targetWeightKg);
    map['rest_seconds'] = Variable<int>(restSeconds);
    map['progression_increment_kg'] = Variable<double>(progressionIncrementKg);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  WorkoutPlanExercisesCompanion toCompanion(bool nullToAbsent) {
    return WorkoutPlanExercisesCompanion(
      id: Value(id),
      planVersionId: Value(planVersionId),
      exerciseDefinitionId: Value(exerciseDefinitionId),
      exerciseCatalogId: Value(exerciseCatalogId),
      position: Value(position),
      nameSnapshot: Value(nameSnapshot),
      targetWorkingSets: Value(targetWorkingSets),
      targetReps: Value(targetReps),
      targetWeightKg: Value(targetWeightKg),
      restSeconds: Value(restSeconds),
      progressionIncrementKg: Value(progressionIncrementKg),
      createdAt: Value(createdAt),
      revision: Value(revision),
    );
  }

  factory WorkoutPlanExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutPlanExercise(
      id: serializer.fromJson<String>(json['id']),
      planVersionId: serializer.fromJson<String>(json['planVersionId']),
      exerciseDefinitionId: serializer.fromJson<String>(
        json['exerciseDefinitionId'],
      ),
      exerciseCatalogId: serializer.fromJson<String>(json['exerciseCatalogId']),
      position: serializer.fromJson<int>(json['position']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      targetWorkingSets: serializer.fromJson<int>(json['targetWorkingSets']),
      targetReps: serializer.fromJson<int>(json['targetReps']),
      targetWeightKg: serializer.fromJson<double>(json['targetWeightKg']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      progressionIncrementKg: serializer.fromJson<double>(
        json['progressionIncrementKg'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'planVersionId': serializer.toJson<String>(planVersionId),
      'exerciseDefinitionId': serializer.toJson<String>(exerciseDefinitionId),
      'exerciseCatalogId': serializer.toJson<String>(exerciseCatalogId),
      'position': serializer.toJson<int>(position),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'targetWorkingSets': serializer.toJson<int>(targetWorkingSets),
      'targetReps': serializer.toJson<int>(targetReps),
      'targetWeightKg': serializer.toJson<double>(targetWeightKg),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'progressionIncrementKg': serializer.toJson<double>(
        progressionIncrementKg,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  WorkoutPlanExercise copyWith({
    String? id,
    String? planVersionId,
    String? exerciseDefinitionId,
    String? exerciseCatalogId,
    int? position,
    String? nameSnapshot,
    int? targetWorkingSets,
    int? targetReps,
    double? targetWeightKg,
    int? restSeconds,
    double? progressionIncrementKg,
    DateTime? createdAt,
    int? revision,
  }) => WorkoutPlanExercise(
    id: id ?? this.id,
    planVersionId: planVersionId ?? this.planVersionId,
    exerciseDefinitionId: exerciseDefinitionId ?? this.exerciseDefinitionId,
    exerciseCatalogId: exerciseCatalogId ?? this.exerciseCatalogId,
    position: position ?? this.position,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    targetWorkingSets: targetWorkingSets ?? this.targetWorkingSets,
    targetReps: targetReps ?? this.targetReps,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    restSeconds: restSeconds ?? this.restSeconds,
    progressionIncrementKg:
        progressionIncrementKg ?? this.progressionIncrementKg,
    createdAt: createdAt ?? this.createdAt,
    revision: revision ?? this.revision,
  );
  WorkoutPlanExercise copyWithCompanion(WorkoutPlanExercisesCompanion data) {
    return WorkoutPlanExercise(
      id: data.id.present ? data.id.value : this.id,
      planVersionId: data.planVersionId.present
          ? data.planVersionId.value
          : this.planVersionId,
      exerciseDefinitionId: data.exerciseDefinitionId.present
          ? data.exerciseDefinitionId.value
          : this.exerciseDefinitionId,
      exerciseCatalogId: data.exerciseCatalogId.present
          ? data.exerciseCatalogId.value
          : this.exerciseCatalogId,
      position: data.position.present ? data.position.value : this.position,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      targetWorkingSets: data.targetWorkingSets.present
          ? data.targetWorkingSets.value
          : this.targetWorkingSets,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      progressionIncrementKg: data.progressionIncrementKg.present
          ? data.progressionIncrementKg.value
          : this.progressionIncrementKg,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlanExercise(')
          ..write('id: $id, ')
          ..write('planVersionId: $planVersionId, ')
          ..write('exerciseDefinitionId: $exerciseDefinitionId, ')
          ..write('exerciseCatalogId: $exerciseCatalogId, ')
          ..write('position: $position, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('targetWorkingSets: $targetWorkingSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('progressionIncrementKg: $progressionIncrementKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    planVersionId,
    exerciseDefinitionId,
    exerciseCatalogId,
    position,
    nameSnapshot,
    targetWorkingSets,
    targetReps,
    targetWeightKg,
    restSeconds,
    progressionIncrementKg,
    createdAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutPlanExercise &&
          other.id == this.id &&
          other.planVersionId == this.planVersionId &&
          other.exerciseDefinitionId == this.exerciseDefinitionId &&
          other.exerciseCatalogId == this.exerciseCatalogId &&
          other.position == this.position &&
          other.nameSnapshot == this.nameSnapshot &&
          other.targetWorkingSets == this.targetWorkingSets &&
          other.targetReps == this.targetReps &&
          other.targetWeightKg == this.targetWeightKg &&
          other.restSeconds == this.restSeconds &&
          other.progressionIncrementKg == this.progressionIncrementKg &&
          other.createdAt == this.createdAt &&
          other.revision == this.revision);
}

class WorkoutPlanExercisesCompanion
    extends UpdateCompanion<WorkoutPlanExercise> {
  final Value<String> id;
  final Value<String> planVersionId;
  final Value<String> exerciseDefinitionId;
  final Value<String> exerciseCatalogId;
  final Value<int> position;
  final Value<String> nameSnapshot;
  final Value<int> targetWorkingSets;
  final Value<int> targetReps;
  final Value<double> targetWeightKg;
  final Value<int> restSeconds;
  final Value<double> progressionIncrementKg;
  final Value<DateTime> createdAt;
  final Value<int> revision;
  final Value<int> rowid;
  const WorkoutPlanExercisesCompanion({
    this.id = const Value.absent(),
    this.planVersionId = const Value.absent(),
    this.exerciseDefinitionId = const Value.absent(),
    this.exerciseCatalogId = const Value.absent(),
    this.position = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.targetWorkingSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.progressionIncrementKg = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutPlanExercisesCompanion.insert({
    required String id,
    required String planVersionId,
    required String exerciseDefinitionId,
    required String exerciseCatalogId,
    required int position,
    required String nameSnapshot,
    required int targetWorkingSets,
    required int targetReps,
    required double targetWeightKg,
    required int restSeconds,
    required double progressionIncrementKg,
    required DateTime createdAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       planVersionId = Value(planVersionId),
       exerciseDefinitionId = Value(exerciseDefinitionId),
       exerciseCatalogId = Value(exerciseCatalogId),
       position = Value(position),
       nameSnapshot = Value(nameSnapshot),
       targetWorkingSets = Value(targetWorkingSets),
       targetReps = Value(targetReps),
       targetWeightKg = Value(targetWeightKg),
       restSeconds = Value(restSeconds),
       progressionIncrementKg = Value(progressionIncrementKg),
       createdAt = Value(createdAt);
  static Insertable<WorkoutPlanExercise> custom({
    Expression<String>? id,
    Expression<String>? planVersionId,
    Expression<String>? exerciseDefinitionId,
    Expression<String>? exerciseCatalogId,
    Expression<int>? position,
    Expression<String>? nameSnapshot,
    Expression<int>? targetWorkingSets,
    Expression<int>? targetReps,
    Expression<double>? targetWeightKg,
    Expression<int>? restSeconds,
    Expression<double>? progressionIncrementKg,
    Expression<DateTime>? createdAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (planVersionId != null) 'plan_version_id': planVersionId,
      if (exerciseDefinitionId != null)
        'exercise_definition_id': exerciseDefinitionId,
      if (exerciseCatalogId != null) 'exercise_catalog_id': exerciseCatalogId,
      if (position != null) 'position': position,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (targetWorkingSets != null) 'target_working_sets': targetWorkingSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (progressionIncrementKg != null)
        'progression_increment_kg': progressionIncrementKg,
      if (createdAt != null) 'created_at': createdAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutPlanExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? planVersionId,
    Value<String>? exerciseDefinitionId,
    Value<String>? exerciseCatalogId,
    Value<int>? position,
    Value<String>? nameSnapshot,
    Value<int>? targetWorkingSets,
    Value<int>? targetReps,
    Value<double>? targetWeightKg,
    Value<int>? restSeconds,
    Value<double>? progressionIncrementKg,
    Value<DateTime>? createdAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return WorkoutPlanExercisesCompanion(
      id: id ?? this.id,
      planVersionId: planVersionId ?? this.planVersionId,
      exerciseDefinitionId: exerciseDefinitionId ?? this.exerciseDefinitionId,
      exerciseCatalogId: exerciseCatalogId ?? this.exerciseCatalogId,
      position: position ?? this.position,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      targetWorkingSets: targetWorkingSets ?? this.targetWorkingSets,
      targetReps: targetReps ?? this.targetReps,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      restSeconds: restSeconds ?? this.restSeconds,
      progressionIncrementKg:
          progressionIncrementKg ?? this.progressionIncrementKg,
      createdAt: createdAt ?? this.createdAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planVersionId.present) {
      map['plan_version_id'] = Variable<String>(planVersionId.value);
    }
    if (exerciseDefinitionId.present) {
      map['exercise_definition_id'] = Variable<String>(
        exerciseDefinitionId.value,
      );
    }
    if (exerciseCatalogId.present) {
      map['exercise_catalog_id'] = Variable<String>(exerciseCatalogId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (targetWorkingSets.present) {
      map['target_working_sets'] = Variable<int>(targetWorkingSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (progressionIncrementKg.present) {
      map['progression_increment_kg'] = Variable<double>(
        progressionIncrementKg.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutPlanExercisesCompanion(')
          ..write('id: $id, ')
          ..write('planVersionId: $planVersionId, ')
          ..write('exerciseDefinitionId: $exerciseDefinitionId, ')
          ..write('exerciseCatalogId: $exerciseCatalogId, ')
          ..write('position: $position, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('targetWorkingSets: $targetWorkingSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('progressionIncrementKg: $progressionIncrementKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Workout'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _pausedAtMeta = const VerificationMeta(
    'pausedAt',
  );
  @override
  late final GeneratedColumn<DateTime> pausedAt = GeneratedColumn<DateTime>(
    'paused_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pausedSecondsMeta = const VerificationMeta(
    'pausedSeconds',
  );
  @override
  late final GeneratedColumn<int> pausedSeconds = GeneratedColumn<int>(
    'paused_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pausedRestSecondsMeta = const VerificationMeta(
    'pausedRestSeconds',
  );
  @override
  late final GeneratedColumn<int> pausedRestSeconds = GeneratedColumn<int>(
    'paused_rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planVersionIdMeta = const VerificationMeta(
    'planVersionId',
  );
  @override
  late final GeneratedColumn<String> planVersionId = GeneratedColumn<String>(
    'plan_version_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_plan_versions (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneOffsetMinutesMeta =
      const VerificationMeta('timezoneOffsetMinutes');
  @override
  late final GeneratedColumn<int> timezoneOffsetMinutes = GeneratedColumn<int>(
    'timezone_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeExerciseIndexMeta =
      const VerificationMeta('activeExerciseIndex');
  @override
  late final GeneratedColumn<int> activeExerciseIndex = GeneratedColumn<int>(
    'active_exercise_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _activeSetIndexMeta = const VerificationMeta(
    'activeSetIndex',
  );
  @override
  late final GeneratedColumn<int> activeSetIndex = GeneratedColumn<int>(
    'active_set_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currentWeightKgMeta = const VerificationMeta(
    'currentWeightKg',
  );
  @override
  late final GeneratedColumn<double> currentWeightKg = GeneratedColumn<double>(
    'current_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentRepsMeta = const VerificationMeta(
    'currentReps',
  );
  @override
  late final GeneratedColumn<int> currentReps = GeneratedColumn<int>(
    'current_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restEndsAtMeta = const VerificationMeta(
    'restEndsAt',
  );
  @override
  late final GeneratedColumn<DateTime> restEndsAt = GeneratedColumn<DateTime>(
    'rest_ends_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clientUpdatedAtMeta = const VerificationMeta(
    'clientUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdatedAt =
      GeneratedColumn<DateTime>(
        'client_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    name,
    notes,
    pausedAt,
    pausedSeconds,
    pausedRestSeconds,
    deletedAt,
    id,
    planVersionId,
    status,
    startedAt,
    completedAt,
    timezoneOffsetMinutes,
    activeExerciseIndex,
    activeSetIndex,
    currentWeightKg,
    currentReps,
    restEndsAt,
    clientUpdatedAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('paused_at')) {
      context.handle(
        _pausedAtMeta,
        pausedAt.isAcceptableOrUnknown(data['paused_at']!, _pausedAtMeta),
      );
    }
    if (data.containsKey('paused_seconds')) {
      context.handle(
        _pausedSecondsMeta,
        pausedSeconds.isAcceptableOrUnknown(
          data['paused_seconds']!,
          _pausedSecondsMeta,
        ),
      );
    }
    if (data.containsKey('paused_rest_seconds')) {
      context.handle(
        _pausedRestSecondsMeta,
        pausedRestSeconds.isAcceptableOrUnknown(
          data['paused_rest_seconds']!,
          _pausedRestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('plan_version_id')) {
      context.handle(
        _planVersionIdMeta,
        planVersionId.isAcceptableOrUnknown(
          data['plan_version_id']!,
          _planVersionIdMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('timezone_offset_minutes')) {
      context.handle(
        _timezoneOffsetMinutesMeta,
        timezoneOffsetMinutes.isAcceptableOrUnknown(
          data['timezone_offset_minutes']!,
          _timezoneOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_timezoneOffsetMinutesMeta);
    }
    if (data.containsKey('active_exercise_index')) {
      context.handle(
        _activeExerciseIndexMeta,
        activeExerciseIndex.isAcceptableOrUnknown(
          data['active_exercise_index']!,
          _activeExerciseIndexMeta,
        ),
      );
    }
    if (data.containsKey('active_set_index')) {
      context.handle(
        _activeSetIndexMeta,
        activeSetIndex.isAcceptableOrUnknown(
          data['active_set_index']!,
          _activeSetIndexMeta,
        ),
      );
    }
    if (data.containsKey('current_weight_kg')) {
      context.handle(
        _currentWeightKgMeta,
        currentWeightKg.isAcceptableOrUnknown(
          data['current_weight_kg']!,
          _currentWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentWeightKgMeta);
    }
    if (data.containsKey('current_reps')) {
      context.handle(
        _currentRepsMeta,
        currentReps.isAcceptableOrUnknown(
          data['current_reps']!,
          _currentRepsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentRepsMeta);
    }
    if (data.containsKey('rest_ends_at')) {
      context.handle(
        _restEndsAtMeta,
        restEndsAt.isAcceptableOrUnknown(
          data['rest_ends_at']!,
          _restEndsAtMeta,
        ),
      );
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
        _clientUpdatedAtMeta,
        clientUpdatedAt.isAcceptableOrUnknown(
          data['client_updated_at']!,
          _clientUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      pausedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paused_at'],
      ),
      pausedSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_seconds'],
      )!,
      pausedRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_rest_seconds'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      planVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_version_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      timezoneOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}timezone_offset_minutes'],
      )!,
      activeExerciseIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_exercise_index'],
      )!,
      activeSetIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}active_set_index'],
      )!,
      currentWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}current_weight_kg'],
      )!,
      currentReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_reps'],
      )!,
      restEndsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rest_ends_at'],
      ),
      clientUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final String? userId;
  final String name;
  final String notes;
  final DateTime? pausedAt;
  final int pausedSeconds;
  final int? pausedRestSeconds;
  final DateTime? deletedAt;
  final String id;
  final String? planVersionId;
  final String status;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int timezoneOffsetMinutes;
  final int activeExerciseIndex;
  final int activeSetIndex;
  final double currentWeightKg;
  final int currentReps;
  final DateTime? restEndsAt;
  final DateTime clientUpdatedAt;
  final int revision;
  const WorkoutSession({
    this.userId,
    required this.name,
    required this.notes,
    this.pausedAt,
    required this.pausedSeconds,
    this.pausedRestSeconds,
    this.deletedAt,
    required this.id,
    this.planVersionId,
    required this.status,
    required this.startedAt,
    this.completedAt,
    required this.timezoneOffsetMinutes,
    required this.activeExerciseIndex,
    required this.activeSetIndex,
    required this.currentWeightKg,
    required this.currentReps,
    this.restEndsAt,
    required this.clientUpdatedAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || pausedAt != null) {
      map['paused_at'] = Variable<DateTime>(pausedAt);
    }
    map['paused_seconds'] = Variable<int>(pausedSeconds);
    if (!nullToAbsent || pausedRestSeconds != null) {
      map['paused_rest_seconds'] = Variable<int>(pausedRestSeconds);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || planVersionId != null) {
      map['plan_version_id'] = Variable<String>(planVersionId);
    }
    map['status'] = Variable<String>(status);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['timezone_offset_minutes'] = Variable<int>(timezoneOffsetMinutes);
    map['active_exercise_index'] = Variable<int>(activeExerciseIndex);
    map['active_set_index'] = Variable<int>(activeSetIndex);
    map['current_weight_kg'] = Variable<double>(currentWeightKg);
    map['current_reps'] = Variable<int>(currentReps);
    if (!nullToAbsent || restEndsAt != null) {
      map['rest_ends_at'] = Variable<DateTime>(restEndsAt);
    }
    map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      notes: Value(notes),
      pausedAt: pausedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedAt),
      pausedSeconds: Value(pausedSeconds),
      pausedRestSeconds: pausedRestSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(pausedRestSeconds),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      id: Value(id),
      planVersionId: planVersionId == null && nullToAbsent
          ? const Value.absent()
          : Value(planVersionId),
      status: Value(status),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      timezoneOffsetMinutes: Value(timezoneOffsetMinutes),
      activeExerciseIndex: Value(activeExerciseIndex),
      activeSetIndex: Value(activeSetIndex),
      currentWeightKg: Value(currentWeightKg),
      currentReps: Value(currentReps),
      restEndsAt: restEndsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(restEndsAt),
      clientUpdatedAt: Value(clientUpdatedAt),
      revision: Value(revision),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      notes: serializer.fromJson<String>(json['notes']),
      pausedAt: serializer.fromJson<DateTime?>(json['pausedAt']),
      pausedSeconds: serializer.fromJson<int>(json['pausedSeconds']),
      pausedRestSeconds: serializer.fromJson<int?>(json['pausedRestSeconds']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      id: serializer.fromJson<String>(json['id']),
      planVersionId: serializer.fromJson<String?>(json['planVersionId']),
      status: serializer.fromJson<String>(json['status']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      timezoneOffsetMinutes: serializer.fromJson<int>(
        json['timezoneOffsetMinutes'],
      ),
      activeExerciseIndex: serializer.fromJson<int>(
        json['activeExerciseIndex'],
      ),
      activeSetIndex: serializer.fromJson<int>(json['activeSetIndex']),
      currentWeightKg: serializer.fromJson<double>(json['currentWeightKg']),
      currentReps: serializer.fromJson<int>(json['currentReps']),
      restEndsAt: serializer.fromJson<DateTime?>(json['restEndsAt']),
      clientUpdatedAt: serializer.fromJson<DateTime>(json['clientUpdatedAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'notes': serializer.toJson<String>(notes),
      'pausedAt': serializer.toJson<DateTime?>(pausedAt),
      'pausedSeconds': serializer.toJson<int>(pausedSeconds),
      'pausedRestSeconds': serializer.toJson<int?>(pausedRestSeconds),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'id': serializer.toJson<String>(id),
      'planVersionId': serializer.toJson<String?>(planVersionId),
      'status': serializer.toJson<String>(status),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'timezoneOffsetMinutes': serializer.toJson<int>(timezoneOffsetMinutes),
      'activeExerciseIndex': serializer.toJson<int>(activeExerciseIndex),
      'activeSetIndex': serializer.toJson<int>(activeSetIndex),
      'currentWeightKg': serializer.toJson<double>(currentWeightKg),
      'currentReps': serializer.toJson<int>(currentReps),
      'restEndsAt': serializer.toJson<DateTime?>(restEndsAt),
      'clientUpdatedAt': serializer.toJson<DateTime>(clientUpdatedAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  WorkoutSession copyWith({
    Value<String?> userId = const Value.absent(),
    String? name,
    String? notes,
    Value<DateTime?> pausedAt = const Value.absent(),
    int? pausedSeconds,
    Value<int?> pausedRestSeconds = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
    String? id,
    Value<String?> planVersionId = const Value.absent(),
    String? status,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    int? timezoneOffsetMinutes,
    int? activeExerciseIndex,
    int? activeSetIndex,
    double? currentWeightKg,
    int? currentReps,
    Value<DateTime?> restEndsAt = const Value.absent(),
    DateTime? clientUpdatedAt,
    int? revision,
  }) => WorkoutSession(
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    pausedAt: pausedAt.present ? pausedAt.value : this.pausedAt,
    pausedSeconds: pausedSeconds ?? this.pausedSeconds,
    pausedRestSeconds: pausedRestSeconds.present
        ? pausedRestSeconds.value
        : this.pausedRestSeconds,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    id: id ?? this.id,
    planVersionId: planVersionId.present
        ? planVersionId.value
        : this.planVersionId,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    timezoneOffsetMinutes: timezoneOffsetMinutes ?? this.timezoneOffsetMinutes,
    activeExerciseIndex: activeExerciseIndex ?? this.activeExerciseIndex,
    activeSetIndex: activeSetIndex ?? this.activeSetIndex,
    currentWeightKg: currentWeightKg ?? this.currentWeightKg,
    currentReps: currentReps ?? this.currentReps,
    restEndsAt: restEndsAt.present ? restEndsAt.value : this.restEndsAt,
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    revision: revision ?? this.revision,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      notes: data.notes.present ? data.notes.value : this.notes,
      pausedAt: data.pausedAt.present ? data.pausedAt.value : this.pausedAt,
      pausedSeconds: data.pausedSeconds.present
          ? data.pausedSeconds.value
          : this.pausedSeconds,
      pausedRestSeconds: data.pausedRestSeconds.present
          ? data.pausedRestSeconds.value
          : this.pausedRestSeconds,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      id: data.id.present ? data.id.value : this.id,
      planVersionId: data.planVersionId.present
          ? data.planVersionId.value
          : this.planVersionId,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      timezoneOffsetMinutes: data.timezoneOffsetMinutes.present
          ? data.timezoneOffsetMinutes.value
          : this.timezoneOffsetMinutes,
      activeExerciseIndex: data.activeExerciseIndex.present
          ? data.activeExerciseIndex.value
          : this.activeExerciseIndex,
      activeSetIndex: data.activeSetIndex.present
          ? data.activeSetIndex.value
          : this.activeSetIndex,
      currentWeightKg: data.currentWeightKg.present
          ? data.currentWeightKg.value
          : this.currentWeightKg,
      currentReps: data.currentReps.present
          ? data.currentReps.value
          : this.currentReps,
      restEndsAt: data.restEndsAt.present
          ? data.restEndsAt.value
          : this.restEndsAt,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedSeconds: $pausedSeconds, ')
          ..write('pausedRestSeconds: $pausedRestSeconds, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('planVersionId: $planVersionId, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('timezoneOffsetMinutes: $timezoneOffsetMinutes, ')
          ..write('activeExerciseIndex: $activeExerciseIndex, ')
          ..write('activeSetIndex: $activeSetIndex, ')
          ..write('currentWeightKg: $currentWeightKg, ')
          ..write('currentReps: $currentReps, ')
          ..write('restEndsAt: $restEndsAt, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    name,
    notes,
    pausedAt,
    pausedSeconds,
    pausedRestSeconds,
    deletedAt,
    id,
    planVersionId,
    status,
    startedAt,
    completedAt,
    timezoneOffsetMinutes,
    activeExerciseIndex,
    activeSetIndex,
    currentWeightKg,
    currentReps,
    restEndsAt,
    clientUpdatedAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.notes == this.notes &&
          other.pausedAt == this.pausedAt &&
          other.pausedSeconds == this.pausedSeconds &&
          other.pausedRestSeconds == this.pausedRestSeconds &&
          other.deletedAt == this.deletedAt &&
          other.id == this.id &&
          other.planVersionId == this.planVersionId &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.timezoneOffsetMinutes == this.timezoneOffsetMinutes &&
          other.activeExerciseIndex == this.activeExerciseIndex &&
          other.activeSetIndex == this.activeSetIndex &&
          other.currentWeightKg == this.currentWeightKg &&
          other.currentReps == this.currentReps &&
          other.restEndsAt == this.restEndsAt &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.revision == this.revision);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<String?> userId;
  final Value<String> name;
  final Value<String> notes;
  final Value<DateTime?> pausedAt;
  final Value<int> pausedSeconds;
  final Value<int?> pausedRestSeconds;
  final Value<DateTime?> deletedAt;
  final Value<String> id;
  final Value<String?> planVersionId;
  final Value<String> status;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int> timezoneOffsetMinutes;
  final Value<int> activeExerciseIndex;
  final Value<int> activeSetIndex;
  final Value<double> currentWeightKg;
  final Value<int> currentReps;
  final Value<DateTime?> restEndsAt;
  final Value<DateTime> clientUpdatedAt;
  final Value<int> revision;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedSeconds = const Value.absent(),
    this.pausedRestSeconds = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.planVersionId = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.timezoneOffsetMinutes = const Value.absent(),
    this.activeExerciseIndex = const Value.absent(),
    this.activeSetIndex = const Value.absent(),
    this.currentWeightKg = const Value.absent(),
    this.currentReps = const Value.absent(),
    this.restEndsAt = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.notes = const Value.absent(),
    this.pausedAt = const Value.absent(),
    this.pausedSeconds = const Value.absent(),
    this.pausedRestSeconds = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String id,
    this.planVersionId = const Value.absent(),
    required String status,
    required DateTime startedAt,
    this.completedAt = const Value.absent(),
    required int timezoneOffsetMinutes,
    this.activeExerciseIndex = const Value.absent(),
    this.activeSetIndex = const Value.absent(),
    required double currentWeightKg,
    required int currentReps,
    this.restEndsAt = const Value.absent(),
    required DateTime clientUpdatedAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       status = Value(status),
       startedAt = Value(startedAt),
       timezoneOffsetMinutes = Value(timezoneOffsetMinutes),
       currentWeightKg = Value(currentWeightKg),
       currentReps = Value(currentReps),
       clientUpdatedAt = Value(clientUpdatedAt);
  static Insertable<WorkoutSession> custom({
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? notes,
    Expression<DateTime>? pausedAt,
    Expression<int>? pausedSeconds,
    Expression<int>? pausedRestSeconds,
    Expression<DateTime>? deletedAt,
    Expression<String>? id,
    Expression<String>? planVersionId,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? timezoneOffsetMinutes,
    Expression<int>? activeExerciseIndex,
    Expression<int>? activeSetIndex,
    Expression<double>? currentWeightKg,
    Expression<int>? currentReps,
    Expression<DateTime>? restEndsAt,
    Expression<DateTime>? clientUpdatedAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (notes != null) 'notes': notes,
      if (pausedAt != null) 'paused_at': pausedAt,
      if (pausedSeconds != null) 'paused_seconds': pausedSeconds,
      if (pausedRestSeconds != null) 'paused_rest_seconds': pausedRestSeconds,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (id != null) 'id': id,
      if (planVersionId != null) 'plan_version_id': planVersionId,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (timezoneOffsetMinutes != null)
        'timezone_offset_minutes': timezoneOffsetMinutes,
      if (activeExerciseIndex != null)
        'active_exercise_index': activeExerciseIndex,
      if (activeSetIndex != null) 'active_set_index': activeSetIndex,
      if (currentWeightKg != null) 'current_weight_kg': currentWeightKg,
      if (currentReps != null) 'current_reps': currentReps,
      if (restEndsAt != null) 'rest_ends_at': restEndsAt,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<String?>? userId,
    Value<String>? name,
    Value<String>? notes,
    Value<DateTime?>? pausedAt,
    Value<int>? pausedSeconds,
    Value<int?>? pausedRestSeconds,
    Value<DateTime?>? deletedAt,
    Value<String>? id,
    Value<String?>? planVersionId,
    Value<String>? status,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int>? timezoneOffsetMinutes,
    Value<int>? activeExerciseIndex,
    Value<int>? activeSetIndex,
    Value<double>? currentWeightKg,
    Value<int>? currentReps,
    Value<DateTime?>? restEndsAt,
    Value<DateTime>? clientUpdatedAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      notes: notes ?? this.notes,
      pausedAt: pausedAt ?? this.pausedAt,
      pausedSeconds: pausedSeconds ?? this.pausedSeconds,
      pausedRestSeconds: pausedRestSeconds ?? this.pausedRestSeconds,
      deletedAt: deletedAt ?? this.deletedAt,
      id: id ?? this.id,
      planVersionId: planVersionId ?? this.planVersionId,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      timezoneOffsetMinutes:
          timezoneOffsetMinutes ?? this.timezoneOffsetMinutes,
      activeExerciseIndex: activeExerciseIndex ?? this.activeExerciseIndex,
      activeSetIndex: activeSetIndex ?? this.activeSetIndex,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      currentReps: currentReps ?? this.currentReps,
      restEndsAt: restEndsAt ?? this.restEndsAt,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (pausedAt.present) {
      map['paused_at'] = Variable<DateTime>(pausedAt.value);
    }
    if (pausedSeconds.present) {
      map['paused_seconds'] = Variable<int>(pausedSeconds.value);
    }
    if (pausedRestSeconds.present) {
      map['paused_rest_seconds'] = Variable<int>(pausedRestSeconds.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (planVersionId.present) {
      map['plan_version_id'] = Variable<String>(planVersionId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (timezoneOffsetMinutes.present) {
      map['timezone_offset_minutes'] = Variable<int>(
        timezoneOffsetMinutes.value,
      );
    }
    if (activeExerciseIndex.present) {
      map['active_exercise_index'] = Variable<int>(activeExerciseIndex.value);
    }
    if (activeSetIndex.present) {
      map['active_set_index'] = Variable<int>(activeSetIndex.value);
    }
    if (currentWeightKg.present) {
      map['current_weight_kg'] = Variable<double>(currentWeightKg.value);
    }
    if (currentReps.present) {
      map['current_reps'] = Variable<int>(currentReps.value);
    }
    if (restEndsAt.present) {
      map['rest_ends_at'] = Variable<DateTime>(restEndsAt.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('notes: $notes, ')
          ..write('pausedAt: $pausedAt, ')
          ..write('pausedSeconds: $pausedSeconds, ')
          ..write('pausedRestSeconds: $pausedRestSeconds, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('id: $id, ')
          ..write('planVersionId: $planVersionId, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('timezoneOffsetMinutes: $timezoneOffsetMinutes, ')
          ..write('activeExerciseIndex: $activeExerciseIndex, ')
          ..write('activeSetIndex: $activeSetIndex, ')
          ..write('currentWeightKg: $currentWeightKg, ')
          ..write('currentReps: $currentReps, ')
          ..write('restEndsAt: $restEndsAt, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SessionExercisesTable extends SessionExercises
    with TableInfo<$SessionExercisesTable, SessionExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<bool> skipped = GeneratedColumn<bool>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isExternalLoadMeta = const VerificationMeta(
    'isExternalLoad',
  );
  @override
  late final GeneratedColumn<bool> isExternalLoad = GeneratedColumn<bool>(
    'is_external_load',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_external_load" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _planExerciseIdMeta = const VerificationMeta(
    'planExerciseId',
  );
  @override
  late final GeneratedColumn<String> planExerciseId = GeneratedColumn<String>(
    'plan_exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_plan_exercises (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _exerciseCatalogIdMeta = const VerificationMeta(
    'exerciseCatalogId',
  );
  @override
  late final GeneratedColumn<String> exerciseCatalogId =
      GeneratedColumn<String>(
        'exercise_catalog_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES exercise_catalog_entries (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameSnapshotMeta = const VerificationMeta(
    'nameSnapshot',
  );
  @override
  late final GeneratedColumn<String> nameSnapshot = GeneratedColumn<String>(
    'name_snapshot',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWorkingSetsMeta = const VerificationMeta(
    'targetWorkingSets',
  );
  @override
  late final GeneratedColumn<int> targetWorkingSets = GeneratedColumn<int>(
    'target_working_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressionIncrementKgMeta =
      const VerificationMeta('progressionIncrementKg');
  @override
  late final GeneratedColumn<double> progressionIncrementKg =
      GeneratedColumn<double>(
        'progression_increment_kg',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    skipped,
    isExternalLoad,
    id,
    sessionId,
    planExerciseId,
    exerciseCatalogId,
    position,
    nameSnapshot,
    targetWorkingSets,
    targetReps,
    targetWeightKg,
    restSeconds,
    progressionIncrementKg,
    createdAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    if (data.containsKey('is_external_load')) {
      context.handle(
        _isExternalLoadMeta,
        isExternalLoad.isAcceptableOrUnknown(
          data['is_external_load']!,
          _isExternalLoadMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('plan_exercise_id')) {
      context.handle(
        _planExerciseIdMeta,
        planExerciseId.isAcceptableOrUnknown(
          data['plan_exercise_id']!,
          _planExerciseIdMeta,
        ),
      );
    }
    if (data.containsKey('exercise_catalog_id')) {
      context.handle(
        _exerciseCatalogIdMeta,
        exerciseCatalogId.isAcceptableOrUnknown(
          data['exercise_catalog_id']!,
          _exerciseCatalogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseCatalogIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name_snapshot')) {
      context.handle(
        _nameSnapshotMeta,
        nameSnapshot.isAcceptableOrUnknown(
          data['name_snapshot']!,
          _nameSnapshotMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameSnapshotMeta);
    }
    if (data.containsKey('target_working_sets')) {
      context.handle(
        _targetWorkingSetsMeta,
        targetWorkingSets.isAcceptableOrUnknown(
          data['target_working_sets']!,
          _targetWorkingSetsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWorkingSetsMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetRepsMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeightKgMeta);
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_restSecondsMeta);
    }
    if (data.containsKey('progression_increment_kg')) {
      context.handle(
        _progressionIncrementKgMeta,
        progressionIncrementKg.isAcceptableOrUnknown(
          data['progression_increment_kg']!,
          _progressionIncrementKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_progressionIncrementKgMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionId, position},
  ];
  @override
  SessionExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionExercise(
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped'],
      )!,
      isExternalLoad: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_external_load'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      planExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_exercise_id'],
      ),
      exerciseCatalogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_catalog_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      nameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_snapshot'],
      )!,
      targetWorkingSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_working_sets'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      )!,
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      progressionIncrementKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progression_increment_kg'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $SessionExercisesTable createAlias(String alias) {
    return $SessionExercisesTable(attachedDatabase, alias);
  }
}

class SessionExercise extends DataClass implements Insertable<SessionExercise> {
  final bool skipped;
  final bool isExternalLoad;
  final String id;
  final String sessionId;
  final String? planExerciseId;
  final String exerciseCatalogId;
  final int position;
  final String nameSnapshot;
  final int targetWorkingSets;
  final int targetReps;
  final double targetWeightKg;
  final int restSeconds;
  final double progressionIncrementKg;
  final DateTime createdAt;
  final int revision;
  const SessionExercise({
    required this.skipped,
    required this.isExternalLoad,
    required this.id,
    required this.sessionId,
    this.planExerciseId,
    required this.exerciseCatalogId,
    required this.position,
    required this.nameSnapshot,
    required this.targetWorkingSets,
    required this.targetReps,
    required this.targetWeightKg,
    required this.restSeconds,
    required this.progressionIncrementKg,
    required this.createdAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['skipped'] = Variable<bool>(skipped);
    map['is_external_load'] = Variable<bool>(isExternalLoad);
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    if (!nullToAbsent || planExerciseId != null) {
      map['plan_exercise_id'] = Variable<String>(planExerciseId);
    }
    map['exercise_catalog_id'] = Variable<String>(exerciseCatalogId);
    map['position'] = Variable<int>(position);
    map['name_snapshot'] = Variable<String>(nameSnapshot);
    map['target_working_sets'] = Variable<int>(targetWorkingSets);
    map['target_reps'] = Variable<int>(targetReps);
    map['target_weight_kg'] = Variable<double>(targetWeightKg);
    map['rest_seconds'] = Variable<int>(restSeconds);
    map['progression_increment_kg'] = Variable<double>(progressionIncrementKg);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['revision'] = Variable<int>(revision);
    return map;
  }

  SessionExercisesCompanion toCompanion(bool nullToAbsent) {
    return SessionExercisesCompanion(
      skipped: Value(skipped),
      isExternalLoad: Value(isExternalLoad),
      id: Value(id),
      sessionId: Value(sessionId),
      planExerciseId: planExerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(planExerciseId),
      exerciseCatalogId: Value(exerciseCatalogId),
      position: Value(position),
      nameSnapshot: Value(nameSnapshot),
      targetWorkingSets: Value(targetWorkingSets),
      targetReps: Value(targetReps),
      targetWeightKg: Value(targetWeightKg),
      restSeconds: Value(restSeconds),
      progressionIncrementKg: Value(progressionIncrementKg),
      createdAt: Value(createdAt),
      revision: Value(revision),
    );
  }

  factory SessionExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionExercise(
      skipped: serializer.fromJson<bool>(json['skipped']),
      isExternalLoad: serializer.fromJson<bool>(json['isExternalLoad']),
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      planExerciseId: serializer.fromJson<String?>(json['planExerciseId']),
      exerciseCatalogId: serializer.fromJson<String>(json['exerciseCatalogId']),
      position: serializer.fromJson<int>(json['position']),
      nameSnapshot: serializer.fromJson<String>(json['nameSnapshot']),
      targetWorkingSets: serializer.fromJson<int>(json['targetWorkingSets']),
      targetReps: serializer.fromJson<int>(json['targetReps']),
      targetWeightKg: serializer.fromJson<double>(json['targetWeightKg']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      progressionIncrementKg: serializer.fromJson<double>(
        json['progressionIncrementKg'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'skipped': serializer.toJson<bool>(skipped),
      'isExternalLoad': serializer.toJson<bool>(isExternalLoad),
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'planExerciseId': serializer.toJson<String?>(planExerciseId),
      'exerciseCatalogId': serializer.toJson<String>(exerciseCatalogId),
      'position': serializer.toJson<int>(position),
      'nameSnapshot': serializer.toJson<String>(nameSnapshot),
      'targetWorkingSets': serializer.toJson<int>(targetWorkingSets),
      'targetReps': serializer.toJson<int>(targetReps),
      'targetWeightKg': serializer.toJson<double>(targetWeightKg),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'progressionIncrementKg': serializer.toJson<double>(
        progressionIncrementKg,
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  SessionExercise copyWith({
    bool? skipped,
    bool? isExternalLoad,
    String? id,
    String? sessionId,
    Value<String?> planExerciseId = const Value.absent(),
    String? exerciseCatalogId,
    int? position,
    String? nameSnapshot,
    int? targetWorkingSets,
    int? targetReps,
    double? targetWeightKg,
    int? restSeconds,
    double? progressionIncrementKg,
    DateTime? createdAt,
    int? revision,
  }) => SessionExercise(
    skipped: skipped ?? this.skipped,
    isExternalLoad: isExternalLoad ?? this.isExternalLoad,
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    planExerciseId: planExerciseId.present
        ? planExerciseId.value
        : this.planExerciseId,
    exerciseCatalogId: exerciseCatalogId ?? this.exerciseCatalogId,
    position: position ?? this.position,
    nameSnapshot: nameSnapshot ?? this.nameSnapshot,
    targetWorkingSets: targetWorkingSets ?? this.targetWorkingSets,
    targetReps: targetReps ?? this.targetReps,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    restSeconds: restSeconds ?? this.restSeconds,
    progressionIncrementKg:
        progressionIncrementKg ?? this.progressionIncrementKg,
    createdAt: createdAt ?? this.createdAt,
    revision: revision ?? this.revision,
  );
  SessionExercise copyWithCompanion(SessionExercisesCompanion data) {
    return SessionExercise(
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
      isExternalLoad: data.isExternalLoad.present
          ? data.isExternalLoad.value
          : this.isExternalLoad,
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      planExerciseId: data.planExerciseId.present
          ? data.planExerciseId.value
          : this.planExerciseId,
      exerciseCatalogId: data.exerciseCatalogId.present
          ? data.exerciseCatalogId.value
          : this.exerciseCatalogId,
      position: data.position.present ? data.position.value : this.position,
      nameSnapshot: data.nameSnapshot.present
          ? data.nameSnapshot.value
          : this.nameSnapshot,
      targetWorkingSets: data.targetWorkingSets.present
          ? data.targetWorkingSets.value
          : this.targetWorkingSets,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      progressionIncrementKg: data.progressionIncrementKg.present
          ? data.progressionIncrementKg.value
          : this.progressionIncrementKg,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercise(')
          ..write('skipped: $skipped, ')
          ..write('isExternalLoad: $isExternalLoad, ')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('planExerciseId: $planExerciseId, ')
          ..write('exerciseCatalogId: $exerciseCatalogId, ')
          ..write('position: $position, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('targetWorkingSets: $targetWorkingSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('progressionIncrementKg: $progressionIncrementKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    skipped,
    isExternalLoad,
    id,
    sessionId,
    planExerciseId,
    exerciseCatalogId,
    position,
    nameSnapshot,
    targetWorkingSets,
    targetReps,
    targetWeightKg,
    restSeconds,
    progressionIncrementKg,
    createdAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionExercise &&
          other.skipped == this.skipped &&
          other.isExternalLoad == this.isExternalLoad &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.planExerciseId == this.planExerciseId &&
          other.exerciseCatalogId == this.exerciseCatalogId &&
          other.position == this.position &&
          other.nameSnapshot == this.nameSnapshot &&
          other.targetWorkingSets == this.targetWorkingSets &&
          other.targetReps == this.targetReps &&
          other.targetWeightKg == this.targetWeightKg &&
          other.restSeconds == this.restSeconds &&
          other.progressionIncrementKg == this.progressionIncrementKg &&
          other.createdAt == this.createdAt &&
          other.revision == this.revision);
}

class SessionExercisesCompanion extends UpdateCompanion<SessionExercise> {
  final Value<bool> skipped;
  final Value<bool> isExternalLoad;
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String?> planExerciseId;
  final Value<String> exerciseCatalogId;
  final Value<int> position;
  final Value<String> nameSnapshot;
  final Value<int> targetWorkingSets;
  final Value<int> targetReps;
  final Value<double> targetWeightKg;
  final Value<int> restSeconds;
  final Value<double> progressionIncrementKg;
  final Value<DateTime> createdAt;
  final Value<int> revision;
  final Value<int> rowid;
  const SessionExercisesCompanion({
    this.skipped = const Value.absent(),
    this.isExternalLoad = const Value.absent(),
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.planExerciseId = const Value.absent(),
    this.exerciseCatalogId = const Value.absent(),
    this.position = const Value.absent(),
    this.nameSnapshot = const Value.absent(),
    this.targetWorkingSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.progressionIncrementKg = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionExercisesCompanion.insert({
    this.skipped = const Value.absent(),
    this.isExternalLoad = const Value.absent(),
    required String id,
    required String sessionId,
    this.planExerciseId = const Value.absent(),
    required String exerciseCatalogId,
    required int position,
    required String nameSnapshot,
    required int targetWorkingSets,
    required int targetReps,
    required double targetWeightKg,
    required int restSeconds,
    required double progressionIncrementKg,
    required DateTime createdAt,
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       exerciseCatalogId = Value(exerciseCatalogId),
       position = Value(position),
       nameSnapshot = Value(nameSnapshot),
       targetWorkingSets = Value(targetWorkingSets),
       targetReps = Value(targetReps),
       targetWeightKg = Value(targetWeightKg),
       restSeconds = Value(restSeconds),
       progressionIncrementKg = Value(progressionIncrementKg),
       createdAt = Value(createdAt);
  static Insertable<SessionExercise> custom({
    Expression<bool>? skipped,
    Expression<bool>? isExternalLoad,
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? planExerciseId,
    Expression<String>? exerciseCatalogId,
    Expression<int>? position,
    Expression<String>? nameSnapshot,
    Expression<int>? targetWorkingSets,
    Expression<int>? targetReps,
    Expression<double>? targetWeightKg,
    Expression<int>? restSeconds,
    Expression<double>? progressionIncrementKg,
    Expression<DateTime>? createdAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (skipped != null) 'skipped': skipped,
      if (isExternalLoad != null) 'is_external_load': isExternalLoad,
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (planExerciseId != null) 'plan_exercise_id': planExerciseId,
      if (exerciseCatalogId != null) 'exercise_catalog_id': exerciseCatalogId,
      if (position != null) 'position': position,
      if (nameSnapshot != null) 'name_snapshot': nameSnapshot,
      if (targetWorkingSets != null) 'target_working_sets': targetWorkingSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (progressionIncrementKg != null)
        'progression_increment_kg': progressionIncrementKg,
      if (createdAt != null) 'created_at': createdAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionExercisesCompanion copyWith({
    Value<bool>? skipped,
    Value<bool>? isExternalLoad,
    Value<String>? id,
    Value<String>? sessionId,
    Value<String?>? planExerciseId,
    Value<String>? exerciseCatalogId,
    Value<int>? position,
    Value<String>? nameSnapshot,
    Value<int>? targetWorkingSets,
    Value<int>? targetReps,
    Value<double>? targetWeightKg,
    Value<int>? restSeconds,
    Value<double>? progressionIncrementKg,
    Value<DateTime>? createdAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return SessionExercisesCompanion(
      skipped: skipped ?? this.skipped,
      isExternalLoad: isExternalLoad ?? this.isExternalLoad,
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      planExerciseId: planExerciseId ?? this.planExerciseId,
      exerciseCatalogId: exerciseCatalogId ?? this.exerciseCatalogId,
      position: position ?? this.position,
      nameSnapshot: nameSnapshot ?? this.nameSnapshot,
      targetWorkingSets: targetWorkingSets ?? this.targetWorkingSets,
      targetReps: targetReps ?? this.targetReps,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      restSeconds: restSeconds ?? this.restSeconds,
      progressionIncrementKg:
          progressionIncrementKg ?? this.progressionIncrementKg,
      createdAt: createdAt ?? this.createdAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (skipped.present) {
      map['skipped'] = Variable<bool>(skipped.value);
    }
    if (isExternalLoad.present) {
      map['is_external_load'] = Variable<bool>(isExternalLoad.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (planExerciseId.present) {
      map['plan_exercise_id'] = Variable<String>(planExerciseId.value);
    }
    if (exerciseCatalogId.present) {
      map['exercise_catalog_id'] = Variable<String>(exerciseCatalogId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (nameSnapshot.present) {
      map['name_snapshot'] = Variable<String>(nameSnapshot.value);
    }
    if (targetWorkingSets.present) {
      map['target_working_sets'] = Variable<int>(targetWorkingSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (progressionIncrementKg.present) {
      map['progression_increment_kg'] = Variable<double>(
        progressionIncrementKg.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionExercisesCompanion(')
          ..write('skipped: $skipped, ')
          ..write('isExternalLoad: $isExternalLoad, ')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('planExerciseId: $planExerciseId, ')
          ..write('exerciseCatalogId: $exerciseCatalogId, ')
          ..write('position: $position, ')
          ..write('nameSnapshot: $nameSnapshot, ')
          ..write('targetWorkingSets: $targetWorkingSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('progressionIncrementKg: $progressionIncrementKg, ')
          ..write('createdAt: $createdAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutSetLogsTable extends WorkoutSetLogs
    with TableInfo<$WorkoutSetLogsTable, WorkoutSetLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSetLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rirMeta = const VerificationMeta('rir');
  @override
  late final GeneratedColumn<double> rir = GeneratedColumn<double>(
    'rir',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _distanceMetersMeta = const VerificationMeta(
    'distanceMeters',
  );
  @override
  late final GeneratedColumn<double> distanceMeters = GeneratedColumn<double>(
    'distance_meters',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES workout_sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sessionExerciseIdMeta = const VerificationMeta(
    'sessionExerciseId',
  );
  @override
  late final GeneratedColumn<String> sessionExerciseId =
      GeneratedColumn<String>(
        'session_exercise_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES session_exercises (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _exerciseCatalogIdMeta = const VerificationMeta(
    'exerciseCatalogId',
  );
  @override
  late final GeneratedColumn<String> exerciseCatalogId =
      GeneratedColumn<String>(
        'exercise_catalog_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES exercise_catalog_entries (id) ON DELETE RESTRICT',
        ),
      );
  static const VerificationMeta _setNumberMeta = const VerificationMeta(
    'setNumber',
  );
  @override
  late final GeneratedColumn<int> setNumber = GeneratedColumn<int>(
    'set_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setTypeMeta = const VerificationMeta(
    'setType',
  );
  @override
  late final GeneratedColumn<String> setType = GeneratedColumn<String>(
    'set_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetWeightKgMeta = const VerificationMeta(
    'targetWeightKg',
  );
  @override
  late final GeneratedColumn<double> targetWeightKg = GeneratedColumn<double>(
    'target_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualWeightKgMeta = const VerificationMeta(
    'actualWeightKg',
  );
  @override
  late final GeneratedColumn<double> actualWeightKg = GeneratedColumn<double>(
    'actual_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualRepsMeta = const VerificationMeta(
    'actualReps',
  );
  @override
  late final GeneratedColumn<int> actualReps = GeneratedColumn<int>(
    'actual_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientUpdatedAtMeta = const VerificationMeta(
    'clientUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> clientUpdatedAt =
      GeneratedColumn<DateTime>(
        'client_updated_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    rir,
    durationSeconds,
    distanceMeters,
    notes,
    id,
    sessionId,
    sessionExerciseId,
    exerciseCatalogId,
    setNumber,
    setType,
    targetWeightKg,
    targetReps,
    actualWeightKg,
    actualReps,
    rpe,
    completedAt,
    clientUpdatedAt,
    deletedAt,
    revision,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_set_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSetLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rir')) {
      context.handle(
        _rirMeta,
        rir.isAcceptableOrUnknown(data['rir']!, _rirMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_meters')) {
      context.handle(
        _distanceMetersMeta,
        distanceMeters.isAcceptableOrUnknown(
          data['distance_meters']!,
          _distanceMetersMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('session_exercise_id')) {
      context.handle(
        _sessionExerciseIdMeta,
        sessionExerciseId.isAcceptableOrUnknown(
          data['session_exercise_id']!,
          _sessionExerciseIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sessionExerciseIdMeta);
    }
    if (data.containsKey('exercise_catalog_id')) {
      context.handle(
        _exerciseCatalogIdMeta,
        exerciseCatalogId.isAcceptableOrUnknown(
          data['exercise_catalog_id']!,
          _exerciseCatalogIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_exerciseCatalogIdMeta);
    }
    if (data.containsKey('set_number')) {
      context.handle(
        _setNumberMeta,
        setNumber.isAcceptableOrUnknown(data['set_number']!, _setNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_setNumberMeta);
    }
    if (data.containsKey('set_type')) {
      context.handle(
        _setTypeMeta,
        setType.isAcceptableOrUnknown(data['set_type']!, _setTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_setTypeMeta);
    }
    if (data.containsKey('target_weight_kg')) {
      context.handle(
        _targetWeightKgMeta,
        targetWeightKg.isAcceptableOrUnknown(
          data['target_weight_kg']!,
          _targetWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetWeightKgMeta);
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    } else if (isInserting) {
      context.missing(_targetRepsMeta);
    }
    if (data.containsKey('actual_weight_kg')) {
      context.handle(
        _actualWeightKgMeta,
        actualWeightKg.isAcceptableOrUnknown(
          data['actual_weight_kg']!,
          _actualWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualWeightKgMeta);
    }
    if (data.containsKey('actual_reps')) {
      context.handle(
        _actualRepsMeta,
        actualReps.isAcceptableOrUnknown(data['actual_reps']!, _actualRepsMeta),
      );
    } else if (isInserting) {
      context.missing(_actualRepsMeta);
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    if (data.containsKey('client_updated_at')) {
      context.handle(
        _clientUpdatedAtMeta,
        clientUpdatedAt.isAcceptableOrUnknown(
          data['client_updated_at']!,
          _clientUpdatedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientUpdatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sessionExerciseId, setType, setNumber},
  ];
  @override
  WorkoutSetLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSetLog(
      rir: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rir'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      distanceMeters: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_meters'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      sessionExerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_exercise_id'],
      )!,
      exerciseCatalogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_catalog_id'],
      )!,
      setNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_number'],
      )!,
      setType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_type'],
      )!,
      targetWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_weight_kg'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      )!,
      actualWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}actual_weight_kg'],
      )!,
      actualReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actual_reps'],
      )!,
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      clientUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}client_updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
    );
  }

  @override
  $WorkoutSetLogsTable createAlias(String alias) {
    return $WorkoutSetLogsTable(attachedDatabase, alias);
  }
}

class WorkoutSetLog extends DataClass implements Insertable<WorkoutSetLog> {
  final double? rir;
  final int? durationSeconds;
  final double? distanceMeters;
  final String notes;
  final String id;
  final String sessionId;
  final String sessionExerciseId;
  final String exerciseCatalogId;
  final int setNumber;
  final String setType;
  final double targetWeightKg;
  final int targetReps;
  final double actualWeightKg;
  final int actualReps;
  final double? rpe;
  final DateTime completedAt;
  final DateTime clientUpdatedAt;
  final DateTime? deletedAt;
  final int revision;
  const WorkoutSetLog({
    this.rir,
    this.durationSeconds,
    this.distanceMeters,
    required this.notes,
    required this.id,
    required this.sessionId,
    required this.sessionExerciseId,
    required this.exerciseCatalogId,
    required this.setNumber,
    required this.setType,
    required this.targetWeightKg,
    required this.targetReps,
    required this.actualWeightKg,
    required this.actualReps,
    this.rpe,
    required this.completedAt,
    required this.clientUpdatedAt,
    this.deletedAt,
    required this.revision,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || rir != null) {
      map['rir'] = Variable<double>(rir);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    if (!nullToAbsent || distanceMeters != null) {
      map['distance_meters'] = Variable<double>(distanceMeters);
    }
    map['notes'] = Variable<String>(notes);
    map['id'] = Variable<String>(id);
    map['session_id'] = Variable<String>(sessionId);
    map['session_exercise_id'] = Variable<String>(sessionExerciseId);
    map['exercise_catalog_id'] = Variable<String>(exerciseCatalogId);
    map['set_number'] = Variable<int>(setNumber);
    map['set_type'] = Variable<String>(setType);
    map['target_weight_kg'] = Variable<double>(targetWeightKg);
    map['target_reps'] = Variable<int>(targetReps);
    map['actual_weight_kg'] = Variable<double>(actualWeightKg);
    map['actual_reps'] = Variable<int>(actualReps);
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['revision'] = Variable<int>(revision);
    return map;
  }

  WorkoutSetLogsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSetLogsCompanion(
      rir: rir == null && nullToAbsent ? const Value.absent() : Value(rir),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      distanceMeters: distanceMeters == null && nullToAbsent
          ? const Value.absent()
          : Value(distanceMeters),
      notes: Value(notes),
      id: Value(id),
      sessionId: Value(sessionId),
      sessionExerciseId: Value(sessionExerciseId),
      exerciseCatalogId: Value(exerciseCatalogId),
      setNumber: Value(setNumber),
      setType: Value(setType),
      targetWeightKg: Value(targetWeightKg),
      targetReps: Value(targetReps),
      actualWeightKg: Value(actualWeightKg),
      actualReps: Value(actualReps),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      completedAt: Value(completedAt),
      clientUpdatedAt: Value(clientUpdatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      revision: Value(revision),
    );
  }

  factory WorkoutSetLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSetLog(
      rir: serializer.fromJson<double?>(json['rir']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      distanceMeters: serializer.fromJson<double?>(json['distanceMeters']),
      notes: serializer.fromJson<String>(json['notes']),
      id: serializer.fromJson<String>(json['id']),
      sessionId: serializer.fromJson<String>(json['sessionId']),
      sessionExerciseId: serializer.fromJson<String>(json['sessionExerciseId']),
      exerciseCatalogId: serializer.fromJson<String>(json['exerciseCatalogId']),
      setNumber: serializer.fromJson<int>(json['setNumber']),
      setType: serializer.fromJson<String>(json['setType']),
      targetWeightKg: serializer.fromJson<double>(json['targetWeightKg']),
      targetReps: serializer.fromJson<int>(json['targetReps']),
      actualWeightKg: serializer.fromJson<double>(json['actualWeightKg']),
      actualReps: serializer.fromJson<int>(json['actualReps']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      clientUpdatedAt: serializer.fromJson<DateTime>(json['clientUpdatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      revision: serializer.fromJson<int>(json['revision']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rir': serializer.toJson<double?>(rir),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'distanceMeters': serializer.toJson<double?>(distanceMeters),
      'notes': serializer.toJson<String>(notes),
      'id': serializer.toJson<String>(id),
      'sessionId': serializer.toJson<String>(sessionId),
      'sessionExerciseId': serializer.toJson<String>(sessionExerciseId),
      'exerciseCatalogId': serializer.toJson<String>(exerciseCatalogId),
      'setNumber': serializer.toJson<int>(setNumber),
      'setType': serializer.toJson<String>(setType),
      'targetWeightKg': serializer.toJson<double>(targetWeightKg),
      'targetReps': serializer.toJson<int>(targetReps),
      'actualWeightKg': serializer.toJson<double>(actualWeightKg),
      'actualReps': serializer.toJson<int>(actualReps),
      'rpe': serializer.toJson<double?>(rpe),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'clientUpdatedAt': serializer.toJson<DateTime>(clientUpdatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'revision': serializer.toJson<int>(revision),
    };
  }

  WorkoutSetLog copyWith({
    Value<double?> rir = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    Value<double?> distanceMeters = const Value.absent(),
    String? notes,
    String? id,
    String? sessionId,
    String? sessionExerciseId,
    String? exerciseCatalogId,
    int? setNumber,
    String? setType,
    double? targetWeightKg,
    int? targetReps,
    double? actualWeightKg,
    int? actualReps,
    Value<double?> rpe = const Value.absent(),
    DateTime? completedAt,
    DateTime? clientUpdatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? revision,
  }) => WorkoutSetLog(
    rir: rir.present ? rir.value : this.rir,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    distanceMeters: distanceMeters.present
        ? distanceMeters.value
        : this.distanceMeters,
    notes: notes ?? this.notes,
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
    exerciseCatalogId: exerciseCatalogId ?? this.exerciseCatalogId,
    setNumber: setNumber ?? this.setNumber,
    setType: setType ?? this.setType,
    targetWeightKg: targetWeightKg ?? this.targetWeightKg,
    targetReps: targetReps ?? this.targetReps,
    actualWeightKg: actualWeightKg ?? this.actualWeightKg,
    actualReps: actualReps ?? this.actualReps,
    rpe: rpe.present ? rpe.value : this.rpe,
    completedAt: completedAt ?? this.completedAt,
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    revision: revision ?? this.revision,
  );
  WorkoutSetLog copyWithCompanion(WorkoutSetLogsCompanion data) {
    return WorkoutSetLog(
      rir: data.rir.present ? data.rir.value : this.rir,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceMeters: data.distanceMeters.present
          ? data.distanceMeters.value
          : this.distanceMeters,
      notes: data.notes.present ? data.notes.value : this.notes,
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      sessionExerciseId: data.sessionExerciseId.present
          ? data.sessionExerciseId.value
          : this.sessionExerciseId,
      exerciseCatalogId: data.exerciseCatalogId.present
          ? data.exerciseCatalogId.value
          : this.exerciseCatalogId,
      setNumber: data.setNumber.present ? data.setNumber.value : this.setNumber,
      setType: data.setType.present ? data.setType.value : this.setType,
      targetWeightKg: data.targetWeightKg.present
          ? data.targetWeightKg.value
          : this.targetWeightKg,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      actualWeightKg: data.actualWeightKg.present
          ? data.actualWeightKg.value
          : this.actualWeightKg,
      actualReps: data.actualReps.present
          ? data.actualReps.value
          : this.actualReps,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      clientUpdatedAt: data.clientUpdatedAt.present
          ? data.clientUpdatedAt.value
          : this.clientUpdatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      revision: data.revision.present ? data.revision.value : this.revision,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetLog(')
          ..write('rir: $rir, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('notes: $notes, ')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('exerciseCatalogId: $exerciseCatalogId, ')
          ..write('setNumber: $setNumber, ')
          ..write('setType: $setType, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetReps: $targetReps, ')
          ..write('actualWeightKg: $actualWeightKg, ')
          ..write('actualReps: $actualReps, ')
          ..write('rpe: $rpe, ')
          ..write('completedAt: $completedAt, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('revision: $revision')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    rir,
    durationSeconds,
    distanceMeters,
    notes,
    id,
    sessionId,
    sessionExerciseId,
    exerciseCatalogId,
    setNumber,
    setType,
    targetWeightKg,
    targetReps,
    actualWeightKg,
    actualReps,
    rpe,
    completedAt,
    clientUpdatedAt,
    deletedAt,
    revision,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSetLog &&
          other.rir == this.rir &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceMeters == this.distanceMeters &&
          other.notes == this.notes &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.sessionExerciseId == this.sessionExerciseId &&
          other.exerciseCatalogId == this.exerciseCatalogId &&
          other.setNumber == this.setNumber &&
          other.setType == this.setType &&
          other.targetWeightKg == this.targetWeightKg &&
          other.targetReps == this.targetReps &&
          other.actualWeightKg == this.actualWeightKg &&
          other.actualReps == this.actualReps &&
          other.rpe == this.rpe &&
          other.completedAt == this.completedAt &&
          other.clientUpdatedAt == this.clientUpdatedAt &&
          other.deletedAt == this.deletedAt &&
          other.revision == this.revision);
}

class WorkoutSetLogsCompanion extends UpdateCompanion<WorkoutSetLog> {
  final Value<double?> rir;
  final Value<int?> durationSeconds;
  final Value<double?> distanceMeters;
  final Value<String> notes;
  final Value<String> id;
  final Value<String> sessionId;
  final Value<String> sessionExerciseId;
  final Value<String> exerciseCatalogId;
  final Value<int> setNumber;
  final Value<String> setType;
  final Value<double> targetWeightKg;
  final Value<int> targetReps;
  final Value<double> actualWeightKg;
  final Value<int> actualReps;
  final Value<double?> rpe;
  final Value<DateTime> completedAt;
  final Value<DateTime> clientUpdatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> revision;
  final Value<int> rowid;
  const WorkoutSetLogsCompanion({
    this.rir = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.notes = const Value.absent(),
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.sessionExerciseId = const Value.absent(),
    this.exerciseCatalogId = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.setType = const Value.absent(),
    this.targetWeightKg = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.actualWeightKg = const Value.absent(),
    this.actualReps = const Value.absent(),
    this.rpe = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.clientUpdatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSetLogsCompanion.insert({
    this.rir = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceMeters = const Value.absent(),
    this.notes = const Value.absent(),
    required String id,
    required String sessionId,
    required String sessionExerciseId,
    required String exerciseCatalogId,
    required int setNumber,
    required String setType,
    required double targetWeightKg,
    required int targetReps,
    required double actualWeightKg,
    required int actualReps,
    this.rpe = const Value.absent(),
    required DateTime completedAt,
    required DateTime clientUpdatedAt,
    this.deletedAt = const Value.absent(),
    this.revision = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sessionId = Value(sessionId),
       sessionExerciseId = Value(sessionExerciseId),
       exerciseCatalogId = Value(exerciseCatalogId),
       setNumber = Value(setNumber),
       setType = Value(setType),
       targetWeightKg = Value(targetWeightKg),
       targetReps = Value(targetReps),
       actualWeightKg = Value(actualWeightKg),
       actualReps = Value(actualReps),
       completedAt = Value(completedAt),
       clientUpdatedAt = Value(clientUpdatedAt);
  static Insertable<WorkoutSetLog> custom({
    Expression<double>? rir,
    Expression<int>? durationSeconds,
    Expression<double>? distanceMeters,
    Expression<String>? notes,
    Expression<String>? id,
    Expression<String>? sessionId,
    Expression<String>? sessionExerciseId,
    Expression<String>? exerciseCatalogId,
    Expression<int>? setNumber,
    Expression<String>? setType,
    Expression<double>? targetWeightKg,
    Expression<int>? targetReps,
    Expression<double>? actualWeightKg,
    Expression<int>? actualReps,
    Expression<double>? rpe,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? clientUpdatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? revision,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (rir != null) 'rir': rir,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (notes != null) 'notes': notes,
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (sessionExerciseId != null) 'session_exercise_id': sessionExerciseId,
      if (exerciseCatalogId != null) 'exercise_catalog_id': exerciseCatalogId,
      if (setNumber != null) 'set_number': setNumber,
      if (setType != null) 'set_type': setType,
      if (targetWeightKg != null) 'target_weight_kg': targetWeightKg,
      if (targetReps != null) 'target_reps': targetReps,
      if (actualWeightKg != null) 'actual_weight_kg': actualWeightKg,
      if (actualReps != null) 'actual_reps': actualReps,
      if (rpe != null) 'rpe': rpe,
      if (completedAt != null) 'completed_at': completedAt,
      if (clientUpdatedAt != null) 'client_updated_at': clientUpdatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (revision != null) 'revision': revision,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSetLogsCompanion copyWith({
    Value<double?>? rir,
    Value<int?>? durationSeconds,
    Value<double?>? distanceMeters,
    Value<String>? notes,
    Value<String>? id,
    Value<String>? sessionId,
    Value<String>? sessionExerciseId,
    Value<String>? exerciseCatalogId,
    Value<int>? setNumber,
    Value<String>? setType,
    Value<double>? targetWeightKg,
    Value<int>? targetReps,
    Value<double>? actualWeightKg,
    Value<int>? actualReps,
    Value<double?>? rpe,
    Value<DateTime>? completedAt,
    Value<DateTime>? clientUpdatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? revision,
    Value<int>? rowid,
  }) {
    return WorkoutSetLogsCompanion(
      rir: rir ?? this.rir,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      notes: notes ?? this.notes,
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      sessionExerciseId: sessionExerciseId ?? this.sessionExerciseId,
      exerciseCatalogId: exerciseCatalogId ?? this.exerciseCatalogId,
      setNumber: setNumber ?? this.setNumber,
      setType: setType ?? this.setType,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      targetReps: targetReps ?? this.targetReps,
      actualWeightKg: actualWeightKg ?? this.actualWeightKg,
      actualReps: actualReps ?? this.actualReps,
      rpe: rpe ?? this.rpe,
      completedAt: completedAt ?? this.completedAt,
      clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      revision: revision ?? this.revision,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rir.present) {
      map['rir'] = Variable<double>(rir.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceMeters.present) {
      map['distance_meters'] = Variable<double>(distanceMeters.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (sessionExerciseId.present) {
      map['session_exercise_id'] = Variable<String>(sessionExerciseId.value);
    }
    if (exerciseCatalogId.present) {
      map['exercise_catalog_id'] = Variable<String>(exerciseCatalogId.value);
    }
    if (setNumber.present) {
      map['set_number'] = Variable<int>(setNumber.value);
    }
    if (setType.present) {
      map['set_type'] = Variable<String>(setType.value);
    }
    if (targetWeightKg.present) {
      map['target_weight_kg'] = Variable<double>(targetWeightKg.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (actualWeightKg.present) {
      map['actual_weight_kg'] = Variable<double>(actualWeightKg.value);
    }
    if (actualReps.present) {
      map['actual_reps'] = Variable<int>(actualReps.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (clientUpdatedAt.present) {
      map['client_updated_at'] = Variable<DateTime>(clientUpdatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSetLogsCompanion(')
          ..write('rir: $rir, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceMeters: $distanceMeters, ')
          ..write('notes: $notes, ')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('sessionExerciseId: $sessionExerciseId, ')
          ..write('exerciseCatalogId: $exerciseCatalogId, ')
          ..write('setNumber: $setNumber, ')
          ..write('setType: $setType, ')
          ..write('targetWeightKg: $targetWeightKg, ')
          ..write('targetReps: $targetReps, ')
          ..write('actualWeightKg: $actualWeightKg, ')
          ..write('actualReps: $actualReps, ')
          ..write('rpe: $rpe, ')
          ..write('completedAt: $completedAt, ')
          ..write('clientUpdatedAt: $clientUpdatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('revision: $revision, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxEntriesTable extends SyncOutboxEntries
    with TableInfo<$SyncOutboxEntriesTable, SyncOutboxEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _baseRemoteRevisionMeta =
      const VerificationMeta('baseRemoteRevision');
  @override
  late final GeneratedColumn<int> baseRemoteRevision = GeneratedColumn<int>(
    'base_remote_revision',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityTypeMeta = const VerificationMeta(
    'entityType',
  );
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
    'entity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityRevisionMeta = const VerificationMeta(
    'entityRevision',
  );
  @override
  late final GeneratedColumn<int> entityRevision = GeneratedColumn<int>(
    'entity_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operationKindMeta = const VerificationMeta(
    'operationKind',
  );
  @override
  late final GeneratedColumn<String> operationKind = GeneratedColumn<String>(
    'operation_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  static const VerificationMeta _retryCountMeta = const VerificationMeta(
    'retryCount',
  );
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
    'retry_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _nextAttemptAtMeta = const VerificationMeta(
    'nextAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextAttemptAt =
      GeneratedColumn<DateTime>(
        'next_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastAttemptAtMeta = const VerificationMeta(
    'lastAttemptAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastAttemptAt =
      GeneratedColumn<DateTime>(
        'last_attempt_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    baseRemoteRevision,
    userId,
    operationId,
    entityType,
    entityId,
    entityRevision,
    operationKind,
    payloadJson,
    status,
    retryCount,
    nextAttemptAt,
    lastAttemptAt,
    lastError,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncOutboxEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('base_remote_revision')) {
      context.handle(
        _baseRemoteRevisionMeta,
        baseRemoteRevision.isAcceptableOrUnknown(
          data['base_remote_revision']!,
          _baseRemoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
        _entityTypeMeta,
        entityType.isAcceptableOrUnknown(data['entity_type']!, _entityTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entityIdMeta);
    }
    if (data.containsKey('entity_revision')) {
      context.handle(
        _entityRevisionMeta,
        entityRevision.isAcceptableOrUnknown(
          data['entity_revision']!,
          _entityRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_entityRevisionMeta);
    }
    if (data.containsKey('operation_kind')) {
      context.handle(
        _operationKindMeta,
        operationKind.isAcceptableOrUnknown(
          data['operation_kind']!,
          _operationKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationKindMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('retry_count')) {
      context.handle(
        _retryCountMeta,
        retryCount.isAcceptableOrUnknown(data['retry_count']!, _retryCountMeta),
      );
    }
    if (data.containsKey('next_attempt_at')) {
      context.handle(
        _nextAttemptAtMeta,
        nextAttemptAt.isAcceptableOrUnknown(
          data['next_attempt_at']!,
          _nextAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_attempt_at')) {
      context.handle(
        _lastAttemptAtMeta,
        lastAttemptAt.isAcceptableOrUnknown(
          data['last_attempt_at']!,
          _lastAttemptAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {entityType, entityId, entityRevision, operationKind},
  ];
  @override
  SyncOutboxEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxEntry(
      baseRemoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_remote_revision'],
      ),
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      entityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_type'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      )!,
      entityRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}entity_revision'],
      )!,
      operationKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_kind'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      retryCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retry_count'],
      )!,
      nextAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_attempt_at'],
      ),
      lastAttemptAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_attempt_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SyncOutboxEntriesTable createAlias(String alias) {
    return $SyncOutboxEntriesTable(attachedDatabase, alias);
  }
}

class SyncOutboxEntry extends DataClass implements Insertable<SyncOutboxEntry> {
  final int? baseRemoteRevision;
  final String? userId;
  final String operationId;
  final String entityType;
  final String entityId;
  final int entityRevision;
  final String operationKind;
  final String payloadJson;
  final String status;
  final int retryCount;
  final DateTime? nextAttemptAt;
  final DateTime? lastAttemptAt;
  final String? lastError;
  final DateTime createdAt;
  final DateTime updatedAt;
  const SyncOutboxEntry({
    this.baseRemoteRevision,
    this.userId,
    required this.operationId,
    required this.entityType,
    required this.entityId,
    required this.entityRevision,
    required this.operationKind,
    required this.payloadJson,
    required this.status,
    required this.retryCount,
    this.nextAttemptAt,
    this.lastAttemptAt,
    this.lastError,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || baseRemoteRevision != null) {
      map['base_remote_revision'] = Variable<int>(baseRemoteRevision);
    }
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['operation_id'] = Variable<String>(operationId);
    map['entity_type'] = Variable<String>(entityType);
    map['entity_id'] = Variable<String>(entityId);
    map['entity_revision'] = Variable<int>(entityRevision);
    map['operation_kind'] = Variable<String>(operationKind);
    map['payload_json'] = Variable<String>(payloadJson);
    map['status'] = Variable<String>(status);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextAttemptAt != null) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt);
    }
    if (!nullToAbsent || lastAttemptAt != null) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SyncOutboxEntriesCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxEntriesCompanion(
      baseRemoteRevision: baseRemoteRevision == null && nullToAbsent
          ? const Value.absent()
          : Value(baseRemoteRevision),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      operationId: Value(operationId),
      entityType: Value(entityType),
      entityId: Value(entityId),
      entityRevision: Value(entityRevision),
      operationKind: Value(operationKind),
      payloadJson: Value(payloadJson),
      status: Value(status),
      retryCount: Value(retryCount),
      nextAttemptAt: nextAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextAttemptAt),
      lastAttemptAt: lastAttemptAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory SyncOutboxEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxEntry(
      baseRemoteRevision: serializer.fromJson<int?>(json['baseRemoteRevision']),
      userId: serializer.fromJson<String?>(json['userId']),
      operationId: serializer.fromJson<String>(json['operationId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      entityId: serializer.fromJson<String>(json['entityId']),
      entityRevision: serializer.fromJson<int>(json['entityRevision']),
      operationKind: serializer.fromJson<String>(json['operationKind']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      status: serializer.fromJson<String>(json['status']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      nextAttemptAt: serializer.fromJson<DateTime?>(json['nextAttemptAt']),
      lastAttemptAt: serializer.fromJson<DateTime?>(json['lastAttemptAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'baseRemoteRevision': serializer.toJson<int?>(baseRemoteRevision),
      'userId': serializer.toJson<String?>(userId),
      'operationId': serializer.toJson<String>(operationId),
      'entityType': serializer.toJson<String>(entityType),
      'entityId': serializer.toJson<String>(entityId),
      'entityRevision': serializer.toJson<int>(entityRevision),
      'operationKind': serializer.toJson<String>(operationKind),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'status': serializer.toJson<String>(status),
      'retryCount': serializer.toJson<int>(retryCount),
      'nextAttemptAt': serializer.toJson<DateTime?>(nextAttemptAt),
      'lastAttemptAt': serializer.toJson<DateTime?>(lastAttemptAt),
      'lastError': serializer.toJson<String?>(lastError),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  SyncOutboxEntry copyWith({
    Value<int?> baseRemoteRevision = const Value.absent(),
    Value<String?> userId = const Value.absent(),
    String? operationId,
    String? entityType,
    String? entityId,
    int? entityRevision,
    String? operationKind,
    String? payloadJson,
    String? status,
    int? retryCount,
    Value<DateTime?> nextAttemptAt = const Value.absent(),
    Value<DateTime?> lastAttemptAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SyncOutboxEntry(
    baseRemoteRevision: baseRemoteRevision.present
        ? baseRemoteRevision.value
        : this.baseRemoteRevision,
    userId: userId.present ? userId.value : this.userId,
    operationId: operationId ?? this.operationId,
    entityType: entityType ?? this.entityType,
    entityId: entityId ?? this.entityId,
    entityRevision: entityRevision ?? this.entityRevision,
    operationKind: operationKind ?? this.operationKind,
    payloadJson: payloadJson ?? this.payloadJson,
    status: status ?? this.status,
    retryCount: retryCount ?? this.retryCount,
    nextAttemptAt: nextAttemptAt.present
        ? nextAttemptAt.value
        : this.nextAttemptAt,
    lastAttemptAt: lastAttemptAt.present
        ? lastAttemptAt.value
        : this.lastAttemptAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  SyncOutboxEntry copyWithCompanion(SyncOutboxEntriesCompanion data) {
    return SyncOutboxEntry(
      baseRemoteRevision: data.baseRemoteRevision.present
          ? data.baseRemoteRevision.value
          : this.baseRemoteRevision,
      userId: data.userId.present ? data.userId.value : this.userId,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      entityType: data.entityType.present
          ? data.entityType.value
          : this.entityType,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      entityRevision: data.entityRevision.present
          ? data.entityRevision.value
          : this.entityRevision,
      operationKind: data.operationKind.present
          ? data.operationKind.value
          : this.operationKind,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      status: data.status.present ? data.status.value : this.status,
      retryCount: data.retryCount.present
          ? data.retryCount.value
          : this.retryCount,
      nextAttemptAt: data.nextAttemptAt.present
          ? data.nextAttemptAt.value
          : this.nextAttemptAt,
      lastAttemptAt: data.lastAttemptAt.present
          ? data.lastAttemptAt.value
          : this.lastAttemptAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxEntry(')
          ..write('baseRemoteRevision: $baseRemoteRevision, ')
          ..write('userId: $userId, ')
          ..write('operationId: $operationId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('entityRevision: $entityRevision, ')
          ..write('operationKind: $operationKind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    baseRemoteRevision,
    userId,
    operationId,
    entityType,
    entityId,
    entityRevision,
    operationKind,
    payloadJson,
    status,
    retryCount,
    nextAttemptAt,
    lastAttemptAt,
    lastError,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxEntry &&
          other.baseRemoteRevision == this.baseRemoteRevision &&
          other.userId == this.userId &&
          other.operationId == this.operationId &&
          other.entityType == this.entityType &&
          other.entityId == this.entityId &&
          other.entityRevision == this.entityRevision &&
          other.operationKind == this.operationKind &&
          other.payloadJson == this.payloadJson &&
          other.status == this.status &&
          other.retryCount == this.retryCount &&
          other.nextAttemptAt == this.nextAttemptAt &&
          other.lastAttemptAt == this.lastAttemptAt &&
          other.lastError == this.lastError &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class SyncOutboxEntriesCompanion extends UpdateCompanion<SyncOutboxEntry> {
  final Value<int?> baseRemoteRevision;
  final Value<String?> userId;
  final Value<String> operationId;
  final Value<String> entityType;
  final Value<String> entityId;
  final Value<int> entityRevision;
  final Value<String> operationKind;
  final Value<String> payloadJson;
  final Value<String> status;
  final Value<int> retryCount;
  final Value<DateTime?> nextAttemptAt;
  final Value<DateTime?> lastAttemptAt;
  final Value<String?> lastError;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SyncOutboxEntriesCompanion({
    this.baseRemoteRevision = const Value.absent(),
    this.userId = const Value.absent(),
    this.operationId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.entityId = const Value.absent(),
    this.entityRevision = const Value.absent(),
    this.operationKind = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncOutboxEntriesCompanion.insert({
    this.baseRemoteRevision = const Value.absent(),
    this.userId = const Value.absent(),
    required String operationId,
    required String entityType,
    required String entityId,
    required int entityRevision,
    required String operationKind,
    required String payloadJson,
    this.status = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextAttemptAt = const Value.absent(),
    this.lastAttemptAt = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       entityType = Value(entityType),
       entityId = Value(entityId),
       entityRevision = Value(entityRevision),
       operationKind = Value(operationKind),
       payloadJson = Value(payloadJson),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<SyncOutboxEntry> custom({
    Expression<int>? baseRemoteRevision,
    Expression<String>? userId,
    Expression<String>? operationId,
    Expression<String>? entityType,
    Expression<String>? entityId,
    Expression<int>? entityRevision,
    Expression<String>? operationKind,
    Expression<String>? payloadJson,
    Expression<String>? status,
    Expression<int>? retryCount,
    Expression<DateTime>? nextAttemptAt,
    Expression<DateTime>? lastAttemptAt,
    Expression<String>? lastError,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (baseRemoteRevision != null)
        'base_remote_revision': baseRemoteRevision,
      if (userId != null) 'user_id': userId,
      if (operationId != null) 'operation_id': operationId,
      if (entityType != null) 'entity_type': entityType,
      if (entityId != null) 'entity_id': entityId,
      if (entityRevision != null) 'entity_revision': entityRevision,
      if (operationKind != null) 'operation_kind': operationKind,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (status != null) 'status': status,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextAttemptAt != null) 'next_attempt_at': nextAttemptAt,
      if (lastAttemptAt != null) 'last_attempt_at': lastAttemptAt,
      if (lastError != null) 'last_error': lastError,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncOutboxEntriesCompanion copyWith({
    Value<int?>? baseRemoteRevision,
    Value<String?>? userId,
    Value<String>? operationId,
    Value<String>? entityType,
    Value<String>? entityId,
    Value<int>? entityRevision,
    Value<String>? operationKind,
    Value<String>? payloadJson,
    Value<String>? status,
    Value<int>? retryCount,
    Value<DateTime?>? nextAttemptAt,
    Value<DateTime?>? lastAttemptAt,
    Value<String?>? lastError,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SyncOutboxEntriesCompanion(
      baseRemoteRevision: baseRemoteRevision ?? this.baseRemoteRevision,
      userId: userId ?? this.userId,
      operationId: operationId ?? this.operationId,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      entityRevision: entityRevision ?? this.entityRevision,
      operationKind: operationKind ?? this.operationKind,
      payloadJson: payloadJson ?? this.payloadJson,
      status: status ?? this.status,
      retryCount: retryCount ?? this.retryCount,
      nextAttemptAt: nextAttemptAt ?? this.nextAttemptAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      lastError: lastError ?? this.lastError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (baseRemoteRevision.present) {
      map['base_remote_revision'] = Variable<int>(baseRemoteRevision.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (entityRevision.present) {
      map['entity_revision'] = Variable<int>(entityRevision.value);
    }
    if (operationKind.present) {
      map['operation_kind'] = Variable<String>(operationKind.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextAttemptAt.present) {
      map['next_attempt_at'] = Variable<DateTime>(nextAttemptAt.value);
    }
    if (lastAttemptAt.present) {
      map['last_attempt_at'] = Variable<DateTime>(lastAttemptAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxEntriesCompanion(')
          ..write('baseRemoteRevision: $baseRemoteRevision, ')
          ..write('userId: $userId, ')
          ..write('operationId: $operationId, ')
          ..write('entityType: $entityType, ')
          ..write('entityId: $entityId, ')
          ..write('entityRevision: $entityRevision, ')
          ..write('operationKind: $operationKind, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('status: $status, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextAttemptAt: $nextAttemptAt, ')
          ..write('lastAttemptAt: $lastAttemptAt, ')
          ..write('lastError: $lastError, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalOnboardingDraftsTable extends LocalOnboardingDrafts
    with TableInfo<$LocalOnboardingDraftsTable, LocalOnboardingDraft> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalOnboardingDraftsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stepMeta = const VerificationMeta('step');
  @override
  late final GeneratedColumn<int> step = GeneratedColumn<int>(
    'step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _localRevisionMeta = const VerificationMeta(
    'localRevision',
  );
  @override
  late final GeneratedColumn<int> localRevision = GeneratedColumn<int>(
    'local_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _syncedLocalRevisionMeta =
      const VerificationMeta('syncedLocalRevision');
  @override
  late final GeneratedColumn<int> syncedLocalRevision = GeneratedColumn<int>(
    'synced_local_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remoteRevisionMeta = const VerificationMeta(
    'remoteRevision',
  );
  @override
  late final GeneratedColumn<int> remoteRevision = GeneratedColumn<int>(
    'remote_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    payloadJson,
    step,
    localRevision,
    syncedLocalRevision,
    remoteRevision,
    completedAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_onboarding_drafts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalOnboardingDraft> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('local_revision')) {
      context.handle(
        _localRevisionMeta,
        localRevision.isAcceptableOrUnknown(
          data['local_revision']!,
          _localRevisionMeta,
        ),
      );
    }
    if (data.containsKey('synced_local_revision')) {
      context.handle(
        _syncedLocalRevisionMeta,
        syncedLocalRevision.isAcceptableOrUnknown(
          data['synced_local_revision']!,
          _syncedLocalRevisionMeta,
        ),
      );
    }
    if (data.containsKey('remote_revision')) {
      context.handle(
        _remoteRevisionMeta,
        remoteRevision.isAcceptableOrUnknown(
          data['remote_revision']!,
          _remoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LocalOnboardingDraft map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalOnboardingDraft(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      localRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_revision'],
      )!,
      syncedLocalRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_local_revision'],
      )!,
      remoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_revision'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalOnboardingDraftsTable createAlias(String alias) {
    return $LocalOnboardingDraftsTable(attachedDatabase, alias);
  }
}

class LocalOnboardingDraft extends DataClass
    implements Insertable<LocalOnboardingDraft> {
  final String userId;
  final String payloadJson;
  final int step;
  final int localRevision;
  final int syncedLocalRevision;
  final int remoteRevision;
  final DateTime? completedAt;
  final DateTime updatedAt;
  const LocalOnboardingDraft({
    required this.userId,
    required this.payloadJson,
    required this.step,
    required this.localRevision,
    required this.syncedLocalRevision,
    required this.remoteRevision,
    this.completedAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['payload_json'] = Variable<String>(payloadJson);
    map['step'] = Variable<int>(step);
    map['local_revision'] = Variable<int>(localRevision);
    map['synced_local_revision'] = Variable<int>(syncedLocalRevision);
    map['remote_revision'] = Variable<int>(remoteRevision);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalOnboardingDraftsCompanion toCompanion(bool nullToAbsent) {
    return LocalOnboardingDraftsCompanion(
      userId: Value(userId),
      payloadJson: Value(payloadJson),
      step: Value(step),
      localRevision: Value(localRevision),
      syncedLocalRevision: Value(syncedLocalRevision),
      remoteRevision: Value(remoteRevision),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalOnboardingDraft.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalOnboardingDraft(
      userId: serializer.fromJson<String>(json['userId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      step: serializer.fromJson<int>(json['step']),
      localRevision: serializer.fromJson<int>(json['localRevision']),
      syncedLocalRevision: serializer.fromJson<int>(
        json['syncedLocalRevision'],
      ),
      remoteRevision: serializer.fromJson<int>(json['remoteRevision']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'step': serializer.toJson<int>(step),
      'localRevision': serializer.toJson<int>(localRevision),
      'syncedLocalRevision': serializer.toJson<int>(syncedLocalRevision),
      'remoteRevision': serializer.toJson<int>(remoteRevision),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalOnboardingDraft copyWith({
    String? userId,
    String? payloadJson,
    int? step,
    int? localRevision,
    int? syncedLocalRevision,
    int? remoteRevision,
    Value<DateTime?> completedAt = const Value.absent(),
    DateTime? updatedAt,
  }) => LocalOnboardingDraft(
    userId: userId ?? this.userId,
    payloadJson: payloadJson ?? this.payloadJson,
    step: step ?? this.step,
    localRevision: localRevision ?? this.localRevision,
    syncedLocalRevision: syncedLocalRevision ?? this.syncedLocalRevision,
    remoteRevision: remoteRevision ?? this.remoteRevision,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LocalOnboardingDraft copyWithCompanion(LocalOnboardingDraftsCompanion data) {
    return LocalOnboardingDraft(
      userId: data.userId.present ? data.userId.value : this.userId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      step: data.step.present ? data.step.value : this.step,
      localRevision: data.localRevision.present
          ? data.localRevision.value
          : this.localRevision,
      syncedLocalRevision: data.syncedLocalRevision.present
          ? data.syncedLocalRevision.value
          : this.syncedLocalRevision,
      remoteRevision: data.remoteRevision.present
          ? data.remoteRevision.value
          : this.remoteRevision,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalOnboardingDraft(')
          ..write('userId: $userId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('step: $step, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncedLocalRevision: $syncedLocalRevision, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    payloadJson,
    step,
    localRevision,
    syncedLocalRevision,
    remoteRevision,
    completedAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalOnboardingDraft &&
          other.userId == this.userId &&
          other.payloadJson == this.payloadJson &&
          other.step == this.step &&
          other.localRevision == this.localRevision &&
          other.syncedLocalRevision == this.syncedLocalRevision &&
          other.remoteRevision == this.remoteRevision &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt);
}

class LocalOnboardingDraftsCompanion
    extends UpdateCompanion<LocalOnboardingDraft> {
  final Value<String> userId;
  final Value<String> payloadJson;
  final Value<int> step;
  final Value<int> localRevision;
  final Value<int> syncedLocalRevision;
  final Value<int> remoteRevision;
  final Value<DateTime?> completedAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalOnboardingDraftsCompanion({
    this.userId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.step = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncedLocalRevision = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalOnboardingDraftsCompanion.insert({
    required String userId,
    required String payloadJson,
    this.step = const Value.absent(),
    this.localRevision = const Value.absent(),
    this.syncedLocalRevision = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.completedAt = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<LocalOnboardingDraft> custom({
    Expression<String>? userId,
    Expression<String>? payloadJson,
    Expression<int>? step,
    Expression<int>? localRevision,
    Expression<int>? syncedLocalRevision,
    Expression<int>? remoteRevision,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (step != null) 'step': step,
      if (localRevision != null) 'local_revision': localRevision,
      if (syncedLocalRevision != null)
        'synced_local_revision': syncedLocalRevision,
      if (remoteRevision != null) 'remote_revision': remoteRevision,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalOnboardingDraftsCompanion copyWith({
    Value<String>? userId,
    Value<String>? payloadJson,
    Value<int>? step,
    Value<int>? localRevision,
    Value<int>? syncedLocalRevision,
    Value<int>? remoteRevision,
    Value<DateTime?>? completedAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalOnboardingDraftsCompanion(
      userId: userId ?? this.userId,
      payloadJson: payloadJson ?? this.payloadJson,
      step: step ?? this.step,
      localRevision: localRevision ?? this.localRevision,
      syncedLocalRevision: syncedLocalRevision ?? this.syncedLocalRevision,
      remoteRevision: remoteRevision ?? this.remoteRevision,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (localRevision.present) {
      map['local_revision'] = Variable<int>(localRevision.value);
    }
    if (syncedLocalRevision.present) {
      map['synced_local_revision'] = Variable<int>(syncedLocalRevision.value);
    }
    if (remoteRevision.present) {
      map['remote_revision'] = Variable<int>(remoteRevision.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalOnboardingDraftsCompanion(')
          ..write('userId: $userId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('step: $step, ')
          ..write('localRevision: $localRevision, ')
          ..write('syncedLocalRevision: $syncedLocalRevision, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserDocumentsTable extends UserDocuments
    with TableInfo<$UserDocumentsTable, UserDocument> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserDocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _syncedRevisionMeta = const VerificationMeta(
    'syncedRevision',
  );
  @override
  late final GeneratedColumn<int> syncedRevision = GeneratedColumn<int>(
    'synced_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remoteRevisionMeta = const VerificationMeta(
    'remoteRevision',
  );
  @override
  late final GeneratedColumn<int> remoteRevision = GeneratedColumn<int>(
    'remote_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    kind,
    id,
    payloadJson,
    revision,
    syncedRevision,
    remoteRevision,
    deleted,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserDocument> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('synced_revision')) {
      context.handle(
        _syncedRevisionMeta,
        syncedRevision.isAcceptableOrUnknown(
          data['synced_revision']!,
          _syncedRevisionMeta,
        ),
      );
    }
    if (data.containsKey('remote_revision')) {
      context.handle(
        _remoteRevisionMeta,
        remoteRevision.isAcceptableOrUnknown(
          data['remote_revision']!,
          _remoteRevisionMeta,
        ),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, kind, id};
  @override
  UserDocument map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserDocument(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      syncedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}synced_revision'],
      )!,
      remoteRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_revision'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserDocumentsTable createAlias(String alias) {
    return $UserDocumentsTable(attachedDatabase, alias);
  }
}

class UserDocument extends DataClass implements Insertable<UserDocument> {
  final String userId;
  final String kind;
  final String id;
  final String payloadJson;
  final int revision;
  final int syncedRevision;
  final int remoteRevision;
  final bool deleted;
  final DateTime updatedAt;
  const UserDocument({
    required this.userId,
    required this.kind,
    required this.id,
    required this.payloadJson,
    required this.revision,
    required this.syncedRevision,
    required this.remoteRevision,
    required this.deleted,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['kind'] = Variable<String>(kind);
    map['id'] = Variable<String>(id);
    map['payload_json'] = Variable<String>(payloadJson);
    map['revision'] = Variable<int>(revision);
    map['synced_revision'] = Variable<int>(syncedRevision);
    map['remote_revision'] = Variable<int>(remoteRevision);
    map['deleted'] = Variable<bool>(deleted);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  UserDocumentsCompanion toCompanion(bool nullToAbsent) {
    return UserDocumentsCompanion(
      userId: Value(userId),
      kind: Value(kind),
      id: Value(id),
      payloadJson: Value(payloadJson),
      revision: Value(revision),
      syncedRevision: Value(syncedRevision),
      remoteRevision: Value(remoteRevision),
      deleted: Value(deleted),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserDocument.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserDocument(
      userId: serializer.fromJson<String>(json['userId']),
      kind: serializer.fromJson<String>(json['kind']),
      id: serializer.fromJson<String>(json['id']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      revision: serializer.fromJson<int>(json['revision']),
      syncedRevision: serializer.fromJson<int>(json['syncedRevision']),
      remoteRevision: serializer.fromJson<int>(json['remoteRevision']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'kind': serializer.toJson<String>(kind),
      'id': serializer.toJson<String>(id),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'revision': serializer.toJson<int>(revision),
      'syncedRevision': serializer.toJson<int>(syncedRevision),
      'remoteRevision': serializer.toJson<int>(remoteRevision),
      'deleted': serializer.toJson<bool>(deleted),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  UserDocument copyWith({
    String? userId,
    String? kind,
    String? id,
    String? payloadJson,
    int? revision,
    int? syncedRevision,
    int? remoteRevision,
    bool? deleted,
    DateTime? updatedAt,
  }) => UserDocument(
    userId: userId ?? this.userId,
    kind: kind ?? this.kind,
    id: id ?? this.id,
    payloadJson: payloadJson ?? this.payloadJson,
    revision: revision ?? this.revision,
    syncedRevision: syncedRevision ?? this.syncedRevision,
    remoteRevision: remoteRevision ?? this.remoteRevision,
    deleted: deleted ?? this.deleted,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserDocument copyWithCompanion(UserDocumentsCompanion data) {
    return UserDocument(
      userId: data.userId.present ? data.userId.value : this.userId,
      kind: data.kind.present ? data.kind.value : this.kind,
      id: data.id.present ? data.id.value : this.id,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      revision: data.revision.present ? data.revision.value : this.revision,
      syncedRevision: data.syncedRevision.present
          ? data.syncedRevision.value
          : this.syncedRevision,
      remoteRevision: data.remoteRevision.present
          ? data.remoteRevision.value
          : this.remoteRevision,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserDocument(')
          ..write('userId: $userId, ')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('revision: $revision, ')
          ..write('syncedRevision: $syncedRevision, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    kind,
    id,
    payloadJson,
    revision,
    syncedRevision,
    remoteRevision,
    deleted,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserDocument &&
          other.userId == this.userId &&
          other.kind == this.kind &&
          other.id == this.id &&
          other.payloadJson == this.payloadJson &&
          other.revision == this.revision &&
          other.syncedRevision == this.syncedRevision &&
          other.remoteRevision == this.remoteRevision &&
          other.deleted == this.deleted &&
          other.updatedAt == this.updatedAt);
}

class UserDocumentsCompanion extends UpdateCompanion<UserDocument> {
  final Value<String> userId;
  final Value<String> kind;
  final Value<String> id;
  final Value<String> payloadJson;
  final Value<int> revision;
  final Value<int> syncedRevision;
  final Value<int> remoteRevision;
  final Value<bool> deleted;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const UserDocumentsCompanion({
    this.userId = const Value.absent(),
    this.kind = const Value.absent(),
    this.id = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.revision = const Value.absent(),
    this.syncedRevision = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.deleted = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserDocumentsCompanion.insert({
    required String userId,
    required String kind,
    required String id,
    required String payloadJson,
    this.revision = const Value.absent(),
    this.syncedRevision = const Value.absent(),
    this.remoteRevision = const Value.absent(),
    this.deleted = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       kind = Value(kind),
       id = Value(id),
       payloadJson = Value(payloadJson),
       updatedAt = Value(updatedAt);
  static Insertable<UserDocument> custom({
    Expression<String>? userId,
    Expression<String>? kind,
    Expression<String>? id,
    Expression<String>? payloadJson,
    Expression<int>? revision,
    Expression<int>? syncedRevision,
    Expression<int>? remoteRevision,
    Expression<bool>? deleted,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (kind != null) 'kind': kind,
      if (id != null) 'id': id,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (revision != null) 'revision': revision,
      if (syncedRevision != null) 'synced_revision': syncedRevision,
      if (remoteRevision != null) 'remote_revision': remoteRevision,
      if (deleted != null) 'deleted': deleted,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserDocumentsCompanion copyWith({
    Value<String>? userId,
    Value<String>? kind,
    Value<String>? id,
    Value<String>? payloadJson,
    Value<int>? revision,
    Value<int>? syncedRevision,
    Value<int>? remoteRevision,
    Value<bool>? deleted,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserDocumentsCompanion(
      userId: userId ?? this.userId,
      kind: kind ?? this.kind,
      id: id ?? this.id,
      payloadJson: payloadJson ?? this.payloadJson,
      revision: revision ?? this.revision,
      syncedRevision: syncedRevision ?? this.syncedRevision,
      remoteRevision: remoteRevision ?? this.remoteRevision,
      deleted: deleted ?? this.deleted,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (syncedRevision.present) {
      map['synced_revision'] = Variable<int>(syncedRevision.value);
    }
    if (remoteRevision.present) {
      map['remote_revision'] = Variable<int>(remoteRevision.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserDocumentsCompanion(')
          ..write('userId: $userId, ')
          ..write('kind: $kind, ')
          ..write('id: $id, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('revision: $revision, ')
          ..write('syncedRevision: $syncedRevision, ')
          ..write('remoteRevision: $remoteRevision, ')
          ..write('deleted: $deleted, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSyncStatesTable extends LocalSyncStates
    with TableInfo<$LocalSyncStatesTable, LocalSyncState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSyncStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cursorMeta = const VerificationMeta('cursor');
  @override
  late final GeneratedColumn<int> cursor = GeneratedColumn<int>(
    'cursor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _blockedMeta = const VerificationMeta(
    'blocked',
  );
  @override
  late final GeneratedColumn<bool> blocked = GeneratedColumn<bool>(
    'blocked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("blocked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [userId, cursor, blocked];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_sync_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSyncState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('cursor')) {
      context.handle(
        _cursorMeta,
        cursor.isAcceptableOrUnknown(data['cursor']!, _cursorMeta),
      );
    }
    if (data.containsKey('blocked')) {
      context.handle(
        _blockedMeta,
        blocked.isAcceptableOrUnknown(data['blocked']!, _blockedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  LocalSyncState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSyncState(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      cursor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cursor'],
      )!,
      blocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}blocked'],
      )!,
    );
  }

  @override
  $LocalSyncStatesTable createAlias(String alias) {
    return $LocalSyncStatesTable(attachedDatabase, alias);
  }
}

class LocalSyncState extends DataClass implements Insertable<LocalSyncState> {
  final String userId;
  final int cursor;
  final bool blocked;
  const LocalSyncState({
    required this.userId,
    required this.cursor,
    required this.blocked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['cursor'] = Variable<int>(cursor);
    map['blocked'] = Variable<bool>(blocked);
    return map;
  }

  LocalSyncStatesCompanion toCompanion(bool nullToAbsent) {
    return LocalSyncStatesCompanion(
      userId: Value(userId),
      cursor: Value(cursor),
      blocked: Value(blocked),
    );
  }

  factory LocalSyncState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSyncState(
      userId: serializer.fromJson<String>(json['userId']),
      cursor: serializer.fromJson<int>(json['cursor']),
      blocked: serializer.fromJson<bool>(json['blocked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'cursor': serializer.toJson<int>(cursor),
      'blocked': serializer.toJson<bool>(blocked),
    };
  }

  LocalSyncState copyWith({String? userId, int? cursor, bool? blocked}) =>
      LocalSyncState(
        userId: userId ?? this.userId,
        cursor: cursor ?? this.cursor,
        blocked: blocked ?? this.blocked,
      );
  LocalSyncState copyWithCompanion(LocalSyncStatesCompanion data) {
    return LocalSyncState(
      userId: data.userId.present ? data.userId.value : this.userId,
      cursor: data.cursor.present ? data.cursor.value : this.cursor,
      blocked: data.blocked.present ? data.blocked.value : this.blocked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSyncState(')
          ..write('userId: $userId, ')
          ..write('cursor: $cursor, ')
          ..write('blocked: $blocked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, cursor, blocked);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSyncState &&
          other.userId == this.userId &&
          other.cursor == this.cursor &&
          other.blocked == this.blocked);
}

class LocalSyncStatesCompanion extends UpdateCompanion<LocalSyncState> {
  final Value<String> userId;
  final Value<int> cursor;
  final Value<bool> blocked;
  final Value<int> rowid;
  const LocalSyncStatesCompanion({
    this.userId = const Value.absent(),
    this.cursor = const Value.absent(),
    this.blocked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSyncStatesCompanion.insert({
    required String userId,
    this.cursor = const Value.absent(),
    this.blocked = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : userId = Value(userId);
  static Insertable<LocalSyncState> custom({
    Expression<String>? userId,
    Expression<int>? cursor,
    Expression<bool>? blocked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (cursor != null) 'cursor': cursor,
      if (blocked != null) 'blocked': blocked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSyncStatesCompanion copyWith({
    Value<String>? userId,
    Value<int>? cursor,
    Value<bool>? blocked,
    Value<int>? rowid,
  }) {
    return LocalSyncStatesCompanion(
      userId: userId ?? this.userId,
      cursor: cursor ?? this.cursor,
      blocked: blocked ?? this.blocked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (cursor.present) {
      map['cursor'] = Variable<int>(cursor.value);
    }
    if (blocked.present) {
      map['blocked'] = Variable<bool>(blocked.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSyncStatesCompanion(')
          ..write('userId: $userId, ')
          ..write('cursor: $cursor, ')
          ..write('blocked: $blocked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ExerciseCatalogEntriesTable exerciseCatalogEntries =
      $ExerciseCatalogEntriesTable(this);
  late final $ExerciseDefinitionsTable exerciseDefinitions =
      $ExerciseDefinitionsTable(this);
  late final $WorkoutPlansTable workoutPlans = $WorkoutPlansTable(this);
  late final $WorkoutPlanVersionsTable workoutPlanVersions =
      $WorkoutPlanVersionsTable(this);
  late final $WorkoutPlanExercisesTable workoutPlanExercises =
      $WorkoutPlanExercisesTable(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $SessionExercisesTable sessionExercises = $SessionExercisesTable(
    this,
  );
  late final $WorkoutSetLogsTable workoutSetLogs = $WorkoutSetLogsTable(this);
  late final $SyncOutboxEntriesTable syncOutboxEntries =
      $SyncOutboxEntriesTable(this);
  late final $LocalOnboardingDraftsTable localOnboardingDrafts =
      $LocalOnboardingDraftsTable(this);
  late final $UserDocumentsTable userDocuments = $UserDocumentsTable(this);
  late final $LocalSyncStatesTable localSyncStates = $LocalSyncStatesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    exerciseCatalogEntries,
    exerciseDefinitions,
    workoutPlans,
    workoutPlanVersions,
    workoutPlanExercises,
    workoutSessions,
    sessionExercises,
    workoutSetLogs,
    syncOutboxEntries,
    localOnboardingDrafts,
    userDocuments,
    localSyncStates,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_plans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_plan_versions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_plan_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_plan_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('session_exercises', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'workout_sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_set_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'session_exercises',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('workout_set_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$ExerciseCatalogEntriesTableCreateCompanionBuilder =
    ExerciseCatalogEntriesCompanion Function({
      required String id,
      required String canonicalName,
      required String primaryMuscleGroup,
      required String equipment,
      Value<bool> usesExternalLoad,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$ExerciseCatalogEntriesTableUpdateCompanionBuilder =
    ExerciseCatalogEntriesCompanion Function({
      Value<String> id,
      Value<String> canonicalName,
      Value<String> primaryMuscleGroup,
      Value<String> equipment,
      Value<bool> usesExternalLoad,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$ExerciseCatalogEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExerciseCatalogEntriesTable,
          ExerciseCatalogEntry
        > {
  $$ExerciseCatalogEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $ExerciseDefinitionsTable,
    List<ExerciseDefinition>
  >
  _exerciseDefinitionsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.exerciseDefinitions,
    aliasName:
        'exercise_catalog_entries__id__exercise_definitions__catalog_entry_id',
  );

  $$ExerciseDefinitionsTableProcessedTableManager get exerciseDefinitionsRefs {
    final manager = $$ExerciseDefinitionsTableTableManager(
      $_db,
      $_db.exerciseDefinitions,
    ).filter((f) => f.catalogEntryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _exerciseDefinitionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $WorkoutPlanExercisesTable,
    List<WorkoutPlanExercise>
  >
  _workoutPlanExercisesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutPlanExercises,
        aliasName: 'exercise_catalog_entries__id__workout_plan_exercises__exercise_catalog_id',
      );

  $$WorkoutPlanExercisesTableProcessedTableManager
  get workoutPlanExercisesRefs {
    final manager =
        $$WorkoutPlanExercisesTableTableManager(
          $_db,
          $_db.workoutPlanExercises,
        ).filter(
          (f) => f.exerciseCatalogId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _workoutPlanExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName:
        'exercise_catalog_entries__id__session_exercises__exercise_catalog_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager =
        $$SessionExercisesTableTableManager($_db, $_db.sessionExercises).filter(
          (f) => f.exerciseCatalogId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkoutSetLogsTable, List<WorkoutSetLog>>
  _workoutSetLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSetLogs,
    aliasName:
        'exercise_catalog_entries__id__workout_set_logs__exercise_catalog_id',
  );

  $$WorkoutSetLogsTableProcessedTableManager get workoutSetLogsRefs {
    final manager = $$WorkoutSetLogsTableTableManager($_db, $_db.workoutSetLogs)
        .filter(
          (f) => f.exerciseCatalogId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_workoutSetLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExerciseCatalogEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseCatalogEntriesTable> {
  $$ExerciseCatalogEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canonicalName => $composableBuilder(
    column: $table.canonicalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryMuscleGroup => $composableBuilder(
    column: $table.primaryMuscleGroup,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get usesExternalLoad => $composableBuilder(
    column: $table.usesExternalLoad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> exerciseDefinitionsRefs(
    Expression<bool> Function($$ExerciseDefinitionsTableFilterComposer f) f,
  ) {
    final $$ExerciseDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.exerciseDefinitions,
      getReferencedColumn: (t) => t.catalogEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workoutPlanExercisesRefs(
    Expression<bool> Function($$WorkoutPlanExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutPlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutPlanExercises,
      getReferencedColumn: (t) => t.exerciseCatalogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.exerciseCatalogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workoutSetLogsRefs(
    Expression<bool> Function($$WorkoutSetLogsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetLogs,
      getReferencedColumn: (t) => t.exerciseCatalogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetLogsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseCatalogEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseCatalogEntriesTable> {
  $$ExerciseCatalogEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canonicalName => $composableBuilder(
    column: $table.canonicalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryMuscleGroup => $composableBuilder(
    column: $table.primaryMuscleGroup,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipment => $composableBuilder(
    column: $table.equipment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get usesExternalLoad => $composableBuilder(
    column: $table.usesExternalLoad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseCatalogEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseCatalogEntriesTable> {
  $$ExerciseCatalogEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get canonicalName => $composableBuilder(
    column: $table.canonicalName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryMuscleGroup => $composableBuilder(
    column: $table.primaryMuscleGroup,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipment =>
      $composableBuilder(column: $table.equipment, builder: (column) => column);

  GeneratedColumn<bool> get usesExternalLoad => $composableBuilder(
    column: $table.usesExternalLoad,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  Expression<T> exerciseDefinitionsRefs<T extends Object>(
    Expression<T> Function($$ExerciseDefinitionsTableAnnotationComposer a) f,
  ) {
    final $$ExerciseDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.exerciseDefinitions,
          getReferencedColumn: (t) => t.catalogEntryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> workoutPlanExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutPlanExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutPlanExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutPlanExercises,
          getReferencedColumn: (t) => t.exerciseCatalogId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.exerciseCatalogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workoutSetLogsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetLogsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetLogs,
      getReferencedColumn: (t) => t.exerciseCatalogId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseCatalogEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseCatalogEntriesTable,
          ExerciseCatalogEntry,
          $$ExerciseCatalogEntriesTableFilterComposer,
          $$ExerciseCatalogEntriesTableOrderingComposer,
          $$ExerciseCatalogEntriesTableAnnotationComposer,
          $$ExerciseCatalogEntriesTableCreateCompanionBuilder,
          $$ExerciseCatalogEntriesTableUpdateCompanionBuilder,
          (ExerciseCatalogEntry, $$ExerciseCatalogEntriesTableReferences),
          ExerciseCatalogEntry,
          PrefetchHooks Function({
            bool exerciseDefinitionsRefs,
            bool workoutPlanExercisesRefs,
            bool sessionExercisesRefs,
            bool workoutSetLogsRefs,
          })
        > {
  $$ExerciseCatalogEntriesTableTableManager(
    _$AppDatabase db,
    $ExerciseCatalogEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseCatalogEntriesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ExerciseCatalogEntriesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExerciseCatalogEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> canonicalName = const Value.absent(),
                Value<String> primaryMuscleGroup = const Value.absent(),
                Value<String> equipment = const Value.absent(),
                Value<bool> usesExternalLoad = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseCatalogEntriesCompanion(
                id: id,
                canonicalName: canonicalName,
                primaryMuscleGroup: primaryMuscleGroup,
                equipment: equipment,
                usesExternalLoad: usesExternalLoad,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String canonicalName,
                required String primaryMuscleGroup,
                required String equipment,
                Value<bool> usesExternalLoad = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseCatalogEntriesCompanion.insert(
                id: id,
                canonicalName: canonicalName,
                primaryMuscleGroup: primaryMuscleGroup,
                equipment: equipment,
                usesExternalLoad: usesExternalLoad,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ExerciseCatalogEntriesTable,
                    ExerciseCatalogEntry
                  >(table),
                  $$ExerciseCatalogEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                exerciseDefinitionsRefs = false,
                workoutPlanExercisesRefs = false,
                sessionExercisesRefs = false,
                workoutSetLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (exerciseDefinitionsRefs) db.exerciseDefinitions,
                    if (workoutPlanExercisesRefs) db.workoutPlanExercises,
                    if (sessionExercisesRefs) db.sessionExercises,
                    if (workoutSetLogsRefs) db.workoutSetLogs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (exerciseDefinitionsRefs)
                        await $_getPrefetchedData<
                          ExerciseCatalogEntry,
                          $ExerciseCatalogEntriesTable,
                          ExerciseDefinition
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ExerciseCatalogEntriesTableReferences
                                  ._exerciseDefinitionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExerciseCatalogEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).exerciseDefinitionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.catalogEntryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (workoutPlanExercisesRefs)
                        await $_getPrefetchedData<
                          ExerciseCatalogEntry,
                          $ExerciseCatalogEntriesTable,
                          WorkoutPlanExercise
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ExerciseCatalogEntriesTableReferences
                                  ._workoutPlanExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExerciseCatalogEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutPlanExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exerciseCatalogId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (sessionExercisesRefs)
                        await $_getPrefetchedData<
                          ExerciseCatalogEntry,
                          $ExerciseCatalogEntriesTable,
                          SessionExercise
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ExerciseCatalogEntriesTableReferences
                                  ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExerciseCatalogEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exerciseCatalogId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (workoutSetLogsRefs)
                        await $_getPrefetchedData<
                          ExerciseCatalogEntry,
                          $ExerciseCatalogEntriesTable,
                          WorkoutSetLog
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ExerciseCatalogEntriesTableReferences
                                  ._workoutSetLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExerciseCatalogEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exerciseCatalogId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExerciseCatalogEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseCatalogEntriesTable,
      ExerciseCatalogEntry,
      $$ExerciseCatalogEntriesTableFilterComposer,
      $$ExerciseCatalogEntriesTableOrderingComposer,
      $$ExerciseCatalogEntriesTableAnnotationComposer,
      $$ExerciseCatalogEntriesTableCreateCompanionBuilder,
      $$ExerciseCatalogEntriesTableUpdateCompanionBuilder,
      (ExerciseCatalogEntry, $$ExerciseCatalogEntriesTableReferences),
      ExerciseCatalogEntry,
      PrefetchHooks Function({
        bool exerciseDefinitionsRefs,
        bool workoutPlanExercisesRefs,
        bool sessionExercisesRefs,
        bool workoutSetLogsRefs,
      })
    >;
typedef $$ExerciseDefinitionsTableCreateCompanionBuilder =
    ExerciseDefinitionsCompanion Function({
      required String id,
      required String catalogEntryId,
      required int definitionVersion,
      required String displayName,
      Value<String?> instructions,
      Value<String?> availableIncrementsJson,
      required DateTime createdAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$ExerciseDefinitionsTableUpdateCompanionBuilder =
    ExerciseDefinitionsCompanion Function({
      Value<String> id,
      Value<String> catalogEntryId,
      Value<int> definitionVersion,
      Value<String> displayName,
      Value<String?> instructions,
      Value<String?> availableIncrementsJson,
      Value<DateTime> createdAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$ExerciseDefinitionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExerciseDefinitionsTable,
          ExerciseDefinition
        > {
  $$ExerciseDefinitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExerciseCatalogEntriesTable _catalogEntryIdTable(_$AppDatabase db) =>
      db.exerciseCatalogEntries.createAlias(
        'exercise_definitions__catalog_entry_id__exercise_catalog_entries__id',
      );

  $$ExerciseCatalogEntriesTableProcessedTableManager get catalogEntryId {
    final $_column = $_itemColumn<String>('catalog_entry_id')!;

    final manager = $$ExerciseCatalogEntriesTableTableManager(
      $_db,
      $_db.exerciseCatalogEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_catalogEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $WorkoutPlanExercisesTable,
    List<WorkoutPlanExercise>
  >
  _workoutPlanExercisesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutPlanExercises,
        aliasName: 'exercise_definitions__id__workout_plan_exercises__exercise_definition_id',
      );

  $$WorkoutPlanExercisesTableProcessedTableManager
  get workoutPlanExercisesRefs {
    final manager =
        $$WorkoutPlanExercisesTableTableManager(
          $_db,
          $_db.workoutPlanExercises,
        ).filter(
          (f) =>
              f.exerciseDefinitionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _workoutPlanExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExerciseDefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseDefinitionsTable> {
  $$ExerciseDefinitionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get definitionVersion => $composableBuilder(
    column: $table.definitionVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get availableIncrementsJson => $composableBuilder(
    column: $table.availableIncrementsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$ExerciseCatalogEntriesTableFilterComposer get catalogEntryId {
    final $$ExerciseCatalogEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.catalogEntryId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableFilterComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> workoutPlanExercisesRefs(
    Expression<bool> Function($$WorkoutPlanExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutPlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutPlanExercises,
      getReferencedColumn: (t) => t.exerciseDefinitionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ExerciseDefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseDefinitionsTable> {
  $$ExerciseDefinitionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get definitionVersion => $composableBuilder(
    column: $table.definitionVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availableIncrementsJson => $composableBuilder(
    column: $table.availableIncrementsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExerciseCatalogEntriesTableOrderingComposer get catalogEntryId {
    final $$ExerciseCatalogEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.catalogEntryId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ExerciseDefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseDefinitionsTable> {
  $$ExerciseDefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get definitionVersion => $composableBuilder(
    column: $table.definitionVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get instructions => $composableBuilder(
    column: $table.instructions,
    builder: (column) => column,
  );

  GeneratedColumn<String> get availableIncrementsJson => $composableBuilder(
    column: $table.availableIncrementsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$ExerciseCatalogEntriesTableAnnotationComposer get catalogEntryId {
    final $$ExerciseCatalogEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.catalogEntryId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> workoutPlanExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutPlanExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutPlanExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutPlanExercises,
          getReferencedColumn: (t) => t.exerciseDefinitionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ExerciseDefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseDefinitionsTable,
          ExerciseDefinition,
          $$ExerciseDefinitionsTableFilterComposer,
          $$ExerciseDefinitionsTableOrderingComposer,
          $$ExerciseDefinitionsTableAnnotationComposer,
          $$ExerciseDefinitionsTableCreateCompanionBuilder,
          $$ExerciseDefinitionsTableUpdateCompanionBuilder,
          (ExerciseDefinition, $$ExerciseDefinitionsTableReferences),
          ExerciseDefinition,
          PrefetchHooks Function({
            bool catalogEntryId,
            bool workoutPlanExercisesRefs,
          })
        > {
  $$ExerciseDefinitionsTableTableManager(
    _$AppDatabase db,
    $ExerciseDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseDefinitionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ExerciseDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> catalogEntryId = const Value.absent(),
                Value<int> definitionVersion = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> instructions = const Value.absent(),
                Value<String?> availableIncrementsJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseDefinitionsCompanion(
                id: id,
                catalogEntryId: catalogEntryId,
                definitionVersion: definitionVersion,
                displayName: displayName,
                instructions: instructions,
                availableIncrementsJson: availableIncrementsJson,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String catalogEntryId,
                required int definitionVersion,
                required String displayName,
                Value<String?> instructions = const Value.absent(),
                Value<String?> availableIncrementsJson = const Value.absent(),
                required DateTime createdAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseDefinitionsCompanion.insert(
                id: id,
                catalogEntryId: catalogEntryId,
                definitionVersion: definitionVersion,
                displayName: displayName,
                instructions: instructions,
                availableIncrementsJson: availableIncrementsJson,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseDefinitionsTable, ExerciseDefinition>(
                    table,
                  ),
                  $$ExerciseDefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({catalogEntryId = false, workoutPlanExercisesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutPlanExercisesRefs) db.workoutPlanExercises,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (catalogEntryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.catalogEntryId,
                            referencedTable:
                                $$ExerciseDefinitionsTableReferences
                                    ._catalogEntryIdTable(db),
                            referencedColumn:
                                $$ExerciseDefinitionsTableReferences
                                    ._catalogEntryIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutPlanExercisesRefs)
                        await $_getPrefetchedData<
                          ExerciseDefinition,
                          $ExerciseDefinitionsTable,
                          WorkoutPlanExercise
                        >(
                          currentTable: table,
                          referencedTable: $$ExerciseDefinitionsTableReferences
                              ._workoutPlanExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExerciseDefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutPlanExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.exerciseDefinitionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ExerciseDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseDefinitionsTable,
      ExerciseDefinition,
      $$ExerciseDefinitionsTableFilterComposer,
      $$ExerciseDefinitionsTableOrderingComposer,
      $$ExerciseDefinitionsTableAnnotationComposer,
      $$ExerciseDefinitionsTableCreateCompanionBuilder,
      $$ExerciseDefinitionsTableUpdateCompanionBuilder,
      (ExerciseDefinition, $$ExerciseDefinitionsTableReferences),
      ExerciseDefinition,
      PrefetchHooks Function({
        bool catalogEntryId,
        bool workoutPlanExercisesRefs,
      })
    >;
typedef $$WorkoutPlansTableCreateCompanionBuilder =
    WorkoutPlansCompanion Function({
      Value<String?> userId,
      required String id,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$WorkoutPlansTableUpdateCompanionBuilder =
    WorkoutPlansCompanion Function({
      Value<String?> userId,
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$WorkoutPlansTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutPlansTable, WorkoutPlan> {
  $$WorkoutPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $WorkoutPlanVersionsTable,
    List<WorkoutPlanVersion>
  >
  _workoutPlanVersionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.workoutPlanVersions,
        aliasName: 'workout_plans__id__workout_plan_versions__plan_id',
      );

  $$WorkoutPlanVersionsTableProcessedTableManager get workoutPlanVersionsRefs {
    final manager = $$WorkoutPlanVersionsTableTableManager(
      $_db,
      $_db.workoutPlanVersions,
    ).filter((f) => f.planId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutPlanVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutPlansTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutPlansTable> {
  $$WorkoutPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> workoutPlanVersionsRefs(
    Expression<bool> Function($$WorkoutPlanVersionsTableFilterComposer f) f,
  ) {
    final $$WorkoutPlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutPlanVersions,
      getReferencedColumn: (t) => t.planId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutPlansTable> {
  $$WorkoutPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutPlansTable> {
  $$WorkoutPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  Expression<T> workoutPlanVersionsRefs<T extends Object>(
    Expression<T> Function($$WorkoutPlanVersionsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutPlanVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutPlanVersions,
          getReferencedColumn: (t) => t.planId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$WorkoutPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutPlansTable,
          WorkoutPlan,
          $$WorkoutPlansTableFilterComposer,
          $$WorkoutPlansTableOrderingComposer,
          $$WorkoutPlansTableAnnotationComposer,
          $$WorkoutPlansTableCreateCompanionBuilder,
          $$WorkoutPlansTableUpdateCompanionBuilder,
          (WorkoutPlan, $$WorkoutPlansTableReferences),
          WorkoutPlan,
          PrefetchHooks Function({bool workoutPlanVersionsRefs})
        > {
  $$WorkoutPlansTableTableManager(_$AppDatabase db, $WorkoutPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> userId = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlansCompanion(
                userId: userId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> userId = const Value.absent(),
                required String id,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlansCompanion.insert(
                userId: userId,
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutPlansTable, WorkoutPlan>(table),
                  $$WorkoutPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workoutPlanVersionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (workoutPlanVersionsRefs) db.workoutPlanVersions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (workoutPlanVersionsRefs)
                    await $_getPrefetchedData<
                      WorkoutPlan,
                      $WorkoutPlansTable,
                      WorkoutPlanVersion
                    >(
                      currentTable: table,
                      referencedTable: $$WorkoutPlansTableReferences
                          ._workoutPlanVersionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$WorkoutPlansTableReferences(
                            db,
                            table,
                            p0,
                          ).workoutPlanVersionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.planId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$WorkoutPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutPlansTable,
      WorkoutPlan,
      $$WorkoutPlansTableFilterComposer,
      $$WorkoutPlansTableOrderingComposer,
      $$WorkoutPlansTableAnnotationComposer,
      $$WorkoutPlansTableCreateCompanionBuilder,
      $$WorkoutPlansTableUpdateCompanionBuilder,
      (WorkoutPlan, $$WorkoutPlansTableReferences),
      WorkoutPlan,
      PrefetchHooks Function({bool workoutPlanVersionsRefs})
    >;
typedef $$WorkoutPlanVersionsTableCreateCompanionBuilder =
    WorkoutPlanVersionsCompanion Function({
      required String id,
      required String planId,
      required int versionNumber,
      required String name,
      required String focus,
      required DateTime scheduledDate,
      required int estimatedDurationSeconds,
      required DateTime createdAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$WorkoutPlanVersionsTableUpdateCompanionBuilder =
    WorkoutPlanVersionsCompanion Function({
      Value<String> id,
      Value<String> planId,
      Value<int> versionNumber,
      Value<String> name,
      Value<String> focus,
      Value<DateTime> scheduledDate,
      Value<int> estimatedDurationSeconds,
      Value<DateTime> createdAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$WorkoutPlanVersionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutPlanVersionsTable,
          WorkoutPlanVersion
        > {
  $$WorkoutPlanVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutPlansTable _planIdTable(_$AppDatabase db) => db.workoutPlans
      .createAlias('workout_plan_versions__plan_id__workout_plans__id');

  $$WorkoutPlansTableProcessedTableManager get planId {
    final $_column = $_itemColumn<String>('plan_id')!;

    final manager = $$WorkoutPlansTableTableManager(
      $_db,
      $_db.workoutPlans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $WorkoutPlanExercisesTable,
    List<WorkoutPlanExercise>
  >
  _workoutPlanExercisesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.workoutPlanExercises,
    aliasName:
        'workout_plan_versions__id__workout_plan_exercises__plan_version_id',
  );

  $$WorkoutPlanExercisesTableProcessedTableManager
  get workoutPlanExercisesRefs {
    final manager = $$WorkoutPlanExercisesTableTableManager(
      $_db,
      $_db.workoutPlanExercises,
    ).filter((f) => f.planVersionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutPlanExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkoutSessionsTable, List<WorkoutSession>>
  _workoutSessionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSessions,
    aliasName: 'workout_plan_versions__id__workout_sessions__plan_version_id',
  );

  $$WorkoutSessionsTableProcessedTableManager get workoutSessionsRefs {
    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.planVersionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _workoutSessionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutPlanVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutPlanVersionsTable> {
  $$WorkoutPlanVersionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estimatedDurationSeconds => $composableBuilder(
    column: $table.estimatedDurationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutPlansTableFilterComposer get planId {
    final $$WorkoutPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.workoutPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlansTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> workoutPlanExercisesRefs(
    Expression<bool> Function($$WorkoutPlanExercisesTableFilterComposer f) f,
  ) {
    final $$WorkoutPlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutPlanExercises,
      getReferencedColumn: (t) => t.planVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workoutSessionsRefs(
    Expression<bool> Function($$WorkoutSessionsTableFilterComposer f) f,
  ) {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.planVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlanVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutPlanVersionsTable> {
  $$WorkoutPlanVersionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focus => $composableBuilder(
    column: $table.focus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estimatedDurationSeconds => $composableBuilder(
    column: $table.estimatedDurationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutPlansTableOrderingComposer get planId {
    final $$WorkoutPlansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.workoutPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlansTableOrderingComposer(
            $db: $db,
            $table: $db.workoutPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WorkoutPlanVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutPlanVersionsTable> {
  $$WorkoutPlanVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get focus =>
      $composableBuilder(column: $table.focus, builder: (column) => column);

  GeneratedColumn<DateTime> get scheduledDate => $composableBuilder(
    column: $table.scheduledDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estimatedDurationSeconds => $composableBuilder(
    column: $table.estimatedDurationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$WorkoutPlansTableAnnotationComposer get planId {
    final $$WorkoutPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planId,
      referencedTable: $db.workoutPlans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> workoutPlanExercisesRefs<T extends Object>(
    Expression<T> Function($$WorkoutPlanExercisesTableAnnotationComposer a) f,
  ) {
    final $$WorkoutPlanExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.workoutPlanExercises,
          getReferencedColumn: (t) => t.planVersionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> workoutSessionsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSessionsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.planVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlanVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutPlanVersionsTable,
          WorkoutPlanVersion,
          $$WorkoutPlanVersionsTableFilterComposer,
          $$WorkoutPlanVersionsTableOrderingComposer,
          $$WorkoutPlanVersionsTableAnnotationComposer,
          $$WorkoutPlanVersionsTableCreateCompanionBuilder,
          $$WorkoutPlanVersionsTableUpdateCompanionBuilder,
          (WorkoutPlanVersion, $$WorkoutPlanVersionsTableReferences),
          WorkoutPlanVersion,
          PrefetchHooks Function({
            bool planId,
            bool workoutPlanExercisesRefs,
            bool workoutSessionsRefs,
          })
        > {
  $$WorkoutPlanVersionsTableTableManager(
    _$AppDatabase db,
    $WorkoutPlanVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutPlanVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutPlanVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutPlanVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<int> versionNumber = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> focus = const Value.absent(),
                Value<DateTime> scheduledDate = const Value.absent(),
                Value<int> estimatedDurationSeconds = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlanVersionsCompanion(
                id: id,
                planId: planId,
                versionNumber: versionNumber,
                name: name,
                focus: focus,
                scheduledDate: scheduledDate,
                estimatedDurationSeconds: estimatedDurationSeconds,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planId,
                required int versionNumber,
                required String name,
                required String focus,
                required DateTime scheduledDate,
                required int estimatedDurationSeconds,
                required DateTime createdAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlanVersionsCompanion.insert(
                id: id,
                planId: planId,
                versionNumber: versionNumber,
                name: name,
                focus: focus,
                scheduledDate: scheduledDate,
                estimatedDurationSeconds: estimatedDurationSeconds,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutPlanVersionsTable, WorkoutPlanVersion>(
                    table,
                  ),
                  $$WorkoutPlanVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planId = false,
                workoutPlanExercisesRefs = false,
                workoutSessionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutPlanExercisesRefs) db.workoutPlanExercises,
                    if (workoutSessionsRefs) db.workoutSessions,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planId,
                            referencedTable:
                                $$WorkoutPlanVersionsTableReferences
                                    ._planIdTable(db),
                            referencedColumn:
                                $$WorkoutPlanVersionsTableReferences
                                    ._planIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutPlanExercisesRefs)
                        await $_getPrefetchedData<
                          WorkoutPlanVersion,
                          $WorkoutPlanVersionsTable,
                          WorkoutPlanExercise
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutPlanVersionsTableReferences
                              ._workoutPlanExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutPlanVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutPlanExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.planVersionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (workoutSessionsRefs)
                        await $_getPrefetchedData<
                          WorkoutPlanVersion,
                          $WorkoutPlanVersionsTable,
                          WorkoutSession
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutPlanVersionsTableReferences
                              ._workoutSessionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutPlanVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSessionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.planVersionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutPlanVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutPlanVersionsTable,
      WorkoutPlanVersion,
      $$WorkoutPlanVersionsTableFilterComposer,
      $$WorkoutPlanVersionsTableOrderingComposer,
      $$WorkoutPlanVersionsTableAnnotationComposer,
      $$WorkoutPlanVersionsTableCreateCompanionBuilder,
      $$WorkoutPlanVersionsTableUpdateCompanionBuilder,
      (WorkoutPlanVersion, $$WorkoutPlanVersionsTableReferences),
      WorkoutPlanVersion,
      PrefetchHooks Function({
        bool planId,
        bool workoutPlanExercisesRefs,
        bool workoutSessionsRefs,
      })
    >;
typedef $$WorkoutPlanExercisesTableCreateCompanionBuilder =
    WorkoutPlanExercisesCompanion Function({
      required String id,
      required String planVersionId,
      required String exerciseDefinitionId,
      required String exerciseCatalogId,
      required int position,
      required String nameSnapshot,
      required int targetWorkingSets,
      required int targetReps,
      required double targetWeightKg,
      required int restSeconds,
      required double progressionIncrementKg,
      required DateTime createdAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$WorkoutPlanExercisesTableUpdateCompanionBuilder =
    WorkoutPlanExercisesCompanion Function({
      Value<String> id,
      Value<String> planVersionId,
      Value<String> exerciseDefinitionId,
      Value<String> exerciseCatalogId,
      Value<int> position,
      Value<String> nameSnapshot,
      Value<int> targetWorkingSets,
      Value<int> targetReps,
      Value<double> targetWeightKg,
      Value<int> restSeconds,
      Value<double> progressionIncrementKg,
      Value<DateTime> createdAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$WorkoutPlanExercisesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $WorkoutPlanExercisesTable,
          WorkoutPlanExercise
        > {
  $$WorkoutPlanExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutPlanVersionsTable _planVersionIdTable(_$AppDatabase db) =>
      db.workoutPlanVersions.createAlias(
        'workout_plan_exercises__plan_version_id__workout_plan_versions__id',
      );

  $$WorkoutPlanVersionsTableProcessedTableManager get planVersionId {
    final $_column = $_itemColumn<String>('plan_version_id')!;

    final manager = $$WorkoutPlanVersionsTableTableManager(
      $_db,
      $_db.workoutPlanVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExerciseDefinitionsTable _exerciseDefinitionIdTable(
    _$AppDatabase db,
  ) => db.exerciseDefinitions.createAlias(
    'workout_plan_exercises__exercise_definition_id__exercise_definitions__id',
  );

  $$ExerciseDefinitionsTableProcessedTableManager get exerciseDefinitionId {
    final $_column = $_itemColumn<String>('exercise_definition_id')!;

    final manager = $$ExerciseDefinitionsTableTableManager(
      $_db,
      $_db.exerciseDefinitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _exerciseDefinitionIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExerciseCatalogEntriesTable _exerciseCatalogIdTable(
    _$AppDatabase db,
  ) => db.exerciseCatalogEntries.createAlias(
    'workout_plan_exercises__exercise_catalog_id__exercise_catalog_entries__id',
  );

  $$ExerciseCatalogEntriesTableProcessedTableManager get exerciseCatalogId {
    final $_column = $_itemColumn<String>('exercise_catalog_id')!;

    final manager = $$ExerciseCatalogEntriesTableTableManager(
      $_db,
      $_db.exerciseCatalogEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseCatalogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName:
        'workout_plan_exercises__id__session_exercises__plan_exercise_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.planExerciseId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutPlanExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutPlanExercisesTable> {
  $$WorkoutPlanExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetWorkingSets => $composableBuilder(
    column: $table.targetWorkingSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progressionIncrementKg => $composableBuilder(
    column: $table.progressionIncrementKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutPlanVersionsTableFilterComposer get planVersionId {
    final $$WorkoutPlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planVersionId,
      referencedTable: $db.workoutPlanVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseDefinitionsTableFilterComposer get exerciseDefinitionId {
    final $$ExerciseDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.exerciseDefinitionId,
      referencedTable: $db.exerciseDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExerciseDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.exerciseDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogEntriesTableFilterComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableFilterComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.planExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlanExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutPlanExercisesTable> {
  $$WorkoutPlanExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetWorkingSets => $composableBuilder(
    column: $table.targetWorkingSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progressionIncrementKg => $composableBuilder(
    column: $table.progressionIncrementKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutPlanVersionsTableOrderingComposer get planVersionId {
    final $$WorkoutPlanVersionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.planVersionId,
          referencedTable: $db.workoutPlanVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanVersionsTableOrderingComposer(
                $db: $db,
                $table: $db.workoutPlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExerciseDefinitionsTableOrderingComposer get exerciseDefinitionId {
    final $$ExerciseDefinitionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseDefinitionId,
          referencedTable: $db.exerciseDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseDefinitionsTableOrderingComposer(
                $db: $db,
                $table: $db.exerciseDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExerciseCatalogEntriesTableOrderingComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutPlanExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutPlanExercisesTable> {
  $$WorkoutPlanExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetWorkingSets => $composableBuilder(
    column: $table.targetWorkingSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progressionIncrementKg => $composableBuilder(
    column: $table.progressionIncrementKg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$WorkoutPlanVersionsTableAnnotationComposer get planVersionId {
    final $$WorkoutPlanVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.planVersionId,
          referencedTable: $db.workoutPlanVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExerciseDefinitionsTableAnnotationComposer get exerciseDefinitionId {
    final $$ExerciseDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseDefinitionId,
          referencedTable: $db.exerciseDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExerciseCatalogEntriesTableAnnotationComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.planExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutPlanExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutPlanExercisesTable,
          WorkoutPlanExercise,
          $$WorkoutPlanExercisesTableFilterComposer,
          $$WorkoutPlanExercisesTableOrderingComposer,
          $$WorkoutPlanExercisesTableAnnotationComposer,
          $$WorkoutPlanExercisesTableCreateCompanionBuilder,
          $$WorkoutPlanExercisesTableUpdateCompanionBuilder,
          (WorkoutPlanExercise, $$WorkoutPlanExercisesTableReferences),
          WorkoutPlanExercise,
          PrefetchHooks Function({
            bool planVersionId,
            bool exerciseDefinitionId,
            bool exerciseCatalogId,
            bool sessionExercisesRefs,
          })
        > {
  $$WorkoutPlanExercisesTableTableManager(
    _$AppDatabase db,
    $WorkoutPlanExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutPlanExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutPlanExercisesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$WorkoutPlanExercisesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> planVersionId = const Value.absent(),
                Value<String> exerciseDefinitionId = const Value.absent(),
                Value<String> exerciseCatalogId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> nameSnapshot = const Value.absent(),
                Value<int> targetWorkingSets = const Value.absent(),
                Value<int> targetReps = const Value.absent(),
                Value<double> targetWeightKg = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<double> progressionIncrementKg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlanExercisesCompanion(
                id: id,
                planVersionId: planVersionId,
                exerciseDefinitionId: exerciseDefinitionId,
                exerciseCatalogId: exerciseCatalogId,
                position: position,
                nameSnapshot: nameSnapshot,
                targetWorkingSets: targetWorkingSets,
                targetReps: targetReps,
                targetWeightKg: targetWeightKg,
                restSeconds: restSeconds,
                progressionIncrementKg: progressionIncrementKg,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String planVersionId,
                required String exerciseDefinitionId,
                required String exerciseCatalogId,
                required int position,
                required String nameSnapshot,
                required int targetWorkingSets,
                required int targetReps,
                required double targetWeightKg,
                required int restSeconds,
                required double progressionIncrementKg,
                required DateTime createdAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutPlanExercisesCompanion.insert(
                id: id,
                planVersionId: planVersionId,
                exerciseDefinitionId: exerciseDefinitionId,
                exerciseCatalogId: exerciseCatalogId,
                position: position,
                nameSnapshot: nameSnapshot,
                targetWorkingSets: targetWorkingSets,
                targetReps: targetReps,
                targetWeightKg: targetWeightKg,
                restSeconds: restSeconds,
                progressionIncrementKg: progressionIncrementKg,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutPlanExercisesTable, WorkoutPlanExercise>(
                    table,
                  ),
                  $$WorkoutPlanExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planVersionId = false,
                exerciseDefinitionId = false,
                exerciseCatalogId = false,
                sessionExercisesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionExercisesRefs) db.sessionExercises,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planVersionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planVersionId,
                            referencedTable:
                                $$WorkoutPlanExercisesTableReferences
                                    ._planVersionIdTable(db),
                            referencedColumn:
                                $$WorkoutPlanExercisesTableReferences
                                    ._planVersionIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (exerciseDefinitionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseDefinitionId,
                            referencedTable:
                                $$WorkoutPlanExercisesTableReferences
                                    ._exerciseDefinitionIdTable(db),
                            referencedColumn:
                                $$WorkoutPlanExercisesTableReferences
                                    ._exerciseDefinitionIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (exerciseCatalogId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseCatalogId,
                            referencedTable:
                                $$WorkoutPlanExercisesTableReferences
                                    ._exerciseCatalogIdTable(db),
                            referencedColumn:
                                $$WorkoutPlanExercisesTableReferences
                                    ._exerciseCatalogIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionExercisesRefs)
                        await $_getPrefetchedData<
                          WorkoutPlanExercise,
                          $WorkoutPlanExercisesTable,
                          SessionExercise
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutPlanExercisesTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutPlanExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.planExerciseId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutPlanExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutPlanExercisesTable,
      WorkoutPlanExercise,
      $$WorkoutPlanExercisesTableFilterComposer,
      $$WorkoutPlanExercisesTableOrderingComposer,
      $$WorkoutPlanExercisesTableAnnotationComposer,
      $$WorkoutPlanExercisesTableCreateCompanionBuilder,
      $$WorkoutPlanExercisesTableUpdateCompanionBuilder,
      (WorkoutPlanExercise, $$WorkoutPlanExercisesTableReferences),
      WorkoutPlanExercise,
      PrefetchHooks Function({
        bool planVersionId,
        bool exerciseDefinitionId,
        bool exerciseCatalogId,
        bool sessionExercisesRefs,
      })
    >;
typedef $$WorkoutSessionsTableCreateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<String?> userId,
      Value<String> name,
      Value<String> notes,
      Value<DateTime?> pausedAt,
      Value<int> pausedSeconds,
      Value<int?> pausedRestSeconds,
      Value<DateTime?> deletedAt,
      required String id,
      Value<String?> planVersionId,
      required String status,
      required DateTime startedAt,
      Value<DateTime?> completedAt,
      required int timezoneOffsetMinutes,
      Value<int> activeExerciseIndex,
      Value<int> activeSetIndex,
      required double currentWeightKg,
      required int currentReps,
      Value<DateTime?> restEndsAt,
      required DateTime clientUpdatedAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableUpdateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<String?> userId,
      Value<String> name,
      Value<String> notes,
      Value<DateTime?> pausedAt,
      Value<int> pausedSeconds,
      Value<int?> pausedRestSeconds,
      Value<DateTime?> deletedAt,
      Value<String> id,
      Value<String?> planVersionId,
      Value<String> status,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<int> timezoneOffsetMinutes,
      Value<int> activeExerciseIndex,
      Value<int> activeSetIndex,
      Value<double> currentWeightKg,
      Value<int> currentReps,
      Value<DateTime?> restEndsAt,
      Value<DateTime> clientUpdatedAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$WorkoutSessionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $WorkoutSessionsTable, WorkoutSession> {
  $$WorkoutSessionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutPlanVersionsTable _planVersionIdTable(_$AppDatabase db) =>
      db.workoutPlanVersions.createAlias(
        'workout_sessions__plan_version_id__workout_plan_versions__id',
      );

  $$WorkoutPlanVersionsTableProcessedTableManager? get planVersionId {
    final $_column = $_itemColumn<String>('plan_version_id');
    if ($_column == null) return null;
    final manager = $$WorkoutPlanVersionsTableTableManager(
      $_db,
      $_db.workoutPlanVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SessionExercisesTable, List<SessionExercise>>
  _sessionExercisesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sessionExercises,
    aliasName: 'workout_sessions__id__session_exercises__session_id',
  );

  $$SessionExercisesTableProcessedTableManager get sessionExercisesRefs {
    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _sessionExercisesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WorkoutSetLogsTable, List<WorkoutSetLog>>
  _workoutSetLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSetLogs,
    aliasName: 'workout_sessions__id__workout_set_logs__session_id',
  );

  $$WorkoutSetLogsTableProcessedTableManager get workoutSetLogsRefs {
    final manager = $$WorkoutSetLogsTableTableManager(
      $_db,
      $_db.workoutSetLogs,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_workoutSetLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$WorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedRestSeconds => $composableBuilder(
    column: $table.pausedRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timezoneOffsetMinutes => $composableBuilder(
    column: $table.timezoneOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeExerciseIndex => $composableBuilder(
    column: $table.activeExerciseIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activeSetIndex => $composableBuilder(
    column: $table.activeSetIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get currentWeightKg => $composableBuilder(
    column: $table.currentWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentReps => $composableBuilder(
    column: $table.currentReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get restEndsAt => $composableBuilder(
    column: $table.restEndsAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutPlanVersionsTableFilterComposer get planVersionId {
    final $$WorkoutPlanVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planVersionId,
      referencedTable: $db.workoutPlanVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanVersionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> sessionExercisesRefs(
    Expression<bool> Function($$SessionExercisesTableFilterComposer f) f,
  ) {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> workoutSetLogsRefs(
    Expression<bool> Function($$WorkoutSetLogsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetLogs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetLogsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get pausedAt => $composableBuilder(
    column: $table.pausedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedRestSeconds => $composableBuilder(
    column: $table.pausedRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timezoneOffsetMinutes => $composableBuilder(
    column: $table.timezoneOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeExerciseIndex => $composableBuilder(
    column: $table.activeExerciseIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activeSetIndex => $composableBuilder(
    column: $table.activeSetIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get currentWeightKg => $composableBuilder(
    column: $table.currentWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentReps => $composableBuilder(
    column: $table.currentReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get restEndsAt => $composableBuilder(
    column: $table.restEndsAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutPlanVersionsTableOrderingComposer get planVersionId {
    final $$WorkoutPlanVersionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.planVersionId,
          referencedTable: $db.workoutPlanVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanVersionsTableOrderingComposer(
                $db: $db,
                $table: $db.workoutPlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get pausedAt =>
      $composableBuilder(column: $table.pausedAt, builder: (column) => column);

  GeneratedColumn<int> get pausedSeconds => $composableBuilder(
    column: $table.pausedSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pausedRestSeconds => $composableBuilder(
    column: $table.pausedRestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timezoneOffsetMinutes => $composableBuilder(
    column: $table.timezoneOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeExerciseIndex => $composableBuilder(
    column: $table.activeExerciseIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get activeSetIndex => $composableBuilder(
    column: $table.activeSetIndex,
    builder: (column) => column,
  );

  GeneratedColumn<double> get currentWeightKg => $composableBuilder(
    column: $table.currentWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentReps => $composableBuilder(
    column: $table.currentReps,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get restEndsAt => $composableBuilder(
    column: $table.restEndsAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$WorkoutPlanVersionsTableAnnotationComposer get planVersionId {
    final $$WorkoutPlanVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.planVersionId,
          referencedTable: $db.workoutPlanVersions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> sessionExercisesRefs<T extends Object>(
    Expression<T> Function($$SessionExercisesTableAnnotationComposer a) f,
  ) {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> workoutSetLogsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetLogsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetLogs,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSession,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (WorkoutSession, $$WorkoutSessionsTableReferences),
          WorkoutSession,
          PrefetchHooks Function({
            bool planVersionId,
            bool sessionExercisesRefs,
            bool workoutSetLogsRefs,
          })
        > {
  $$WorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<int> pausedSeconds = const Value.absent(),
                Value<int?> pausedRestSeconds = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String?> planVersionId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int> timezoneOffsetMinutes = const Value.absent(),
                Value<int> activeExerciseIndex = const Value.absent(),
                Value<int> activeSetIndex = const Value.absent(),
                Value<double> currentWeightKg = const Value.absent(),
                Value<int> currentReps = const Value.absent(),
                Value<DateTime?> restEndsAt = const Value.absent(),
                Value<DateTime> clientUpdatedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                userId: userId,
                name: name,
                notes: notes,
                pausedAt: pausedAt,
                pausedSeconds: pausedSeconds,
                pausedRestSeconds: pausedRestSeconds,
                deletedAt: deletedAt,
                id: id,
                planVersionId: planVersionId,
                status: status,
                startedAt: startedAt,
                completedAt: completedAt,
                timezoneOffsetMinutes: timezoneOffsetMinutes,
                activeExerciseIndex: activeExerciseIndex,
                activeSetIndex: activeSetIndex,
                currentWeightKg: currentWeightKg,
                currentReps: currentReps,
                restEndsAt: restEndsAt,
                clientUpdatedAt: clientUpdatedAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<DateTime?> pausedAt = const Value.absent(),
                Value<int> pausedSeconds = const Value.absent(),
                Value<int?> pausedRestSeconds = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String id,
                Value<String?> planVersionId = const Value.absent(),
                required String status,
                required DateTime startedAt,
                Value<DateTime?> completedAt = const Value.absent(),
                required int timezoneOffsetMinutes,
                Value<int> activeExerciseIndex = const Value.absent(),
                Value<int> activeSetIndex = const Value.absent(),
                required double currentWeightKg,
                required int currentReps,
                Value<DateTime?> restEndsAt = const Value.absent(),
                required DateTime clientUpdatedAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                userId: userId,
                name: name,
                notes: notes,
                pausedAt: pausedAt,
                pausedSeconds: pausedSeconds,
                pausedRestSeconds: pausedRestSeconds,
                deletedAt: deletedAt,
                id: id,
                planVersionId: planVersionId,
                status: status,
                startedAt: startedAt,
                completedAt: completedAt,
                timezoneOffsetMinutes: timezoneOffsetMinutes,
                activeExerciseIndex: activeExerciseIndex,
                activeSetIndex: activeSetIndex,
                currentWeightKg: currentWeightKg,
                currentReps: currentReps,
                restEndsAt: restEndsAt,
                clientUpdatedAt: clientUpdatedAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSession>(table),
                  $$WorkoutSessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                planVersionId = false,
                sessionExercisesRefs = false,
                workoutSetLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (sessionExercisesRefs) db.sessionExercises,
                    if (workoutSetLogsRefs) db.workoutSetLogs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (planVersionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planVersionId,
                            referencedTable: $$WorkoutSessionsTableReferences
                                ._planVersionIdTable(db),
                            referencedColumn: $$WorkoutSessionsTableReferences
                                ._planVersionIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (sessionExercisesRefs)
                        await $_getPrefetchedData<
                          WorkoutSession,
                          $WorkoutSessionsTable,
                          SessionExercise
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableReferences
                              ._sessionExercisesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).sessionExercisesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (workoutSetLogsRefs)
                        await $_getPrefetchedData<
                          WorkoutSession,
                          $WorkoutSessionsTable,
                          WorkoutSetLog
                        >(
                          currentTable: table,
                          referencedTable: $$WorkoutSessionsTableReferences
                              ._workoutSetLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$WorkoutSessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTable,
      WorkoutSession,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (WorkoutSession, $$WorkoutSessionsTableReferences),
      WorkoutSession,
      PrefetchHooks Function({
        bool planVersionId,
        bool sessionExercisesRefs,
        bool workoutSetLogsRefs,
      })
    >;
typedef $$SessionExercisesTableCreateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<bool> skipped,
      Value<bool> isExternalLoad,
      required String id,
      required String sessionId,
      Value<String?> planExerciseId,
      required String exerciseCatalogId,
      required int position,
      required String nameSnapshot,
      required int targetWorkingSets,
      required int targetReps,
      required double targetWeightKg,
      required int restSeconds,
      required double progressionIncrementKg,
      required DateTime createdAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$SessionExercisesTableUpdateCompanionBuilder =
    SessionExercisesCompanion Function({
      Value<bool> skipped,
      Value<bool> isExternalLoad,
      Value<String> id,
      Value<String> sessionId,
      Value<String?> planExerciseId,
      Value<String> exerciseCatalogId,
      Value<int> position,
      Value<String> nameSnapshot,
      Value<int> targetWorkingSets,
      Value<int> targetReps,
      Value<double> targetWeightKg,
      Value<int> restSeconds,
      Value<double> progressionIncrementKg,
      Value<DateTime> createdAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$SessionExercisesTableReferences
    extends
        BaseReferences<_$AppDatabase, $SessionExercisesTable, SessionExercise> {
  $$SessionExercisesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('session_exercises__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $WorkoutPlanExercisesTable _planExerciseIdTable(_$AppDatabase db) =>
      db.workoutPlanExercises.createAlias(
        'session_exercises__plan_exercise_id__workout_plan_exercises__id',
      );

  $$WorkoutPlanExercisesTableProcessedTableManager? get planExerciseId {
    final $_column = $_itemColumn<String>('plan_exercise_id');
    if ($_column == null) return null;
    final manager = $$WorkoutPlanExercisesTableTableManager(
      $_db,
      $_db.workoutPlanExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_planExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExerciseCatalogEntriesTable _exerciseCatalogIdTable(
    _$AppDatabase db,
  ) => db.exerciseCatalogEntries.createAlias(
    'session_exercises__exercise_catalog_id__exercise_catalog_entries__id',
  );

  $$ExerciseCatalogEntriesTableProcessedTableManager get exerciseCatalogId {
    final $_column = $_itemColumn<String>('exercise_catalog_id')!;

    final manager = $$ExerciseCatalogEntriesTableTableManager(
      $_db,
      $_db.exerciseCatalogEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseCatalogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$WorkoutSetLogsTable, List<WorkoutSetLog>>
  _workoutSetLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.workoutSetLogs,
    aliasName: 'session_exercises__id__workout_set_logs__session_exercise_id',
  );

  $$WorkoutSetLogsTableProcessedTableManager get workoutSetLogsRefs {
    final manager = $$WorkoutSetLogsTableTableManager($_db, $_db.workoutSetLogs)
        .filter(
          (f) => f.sessionExerciseId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_workoutSetLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isExternalLoad => $composableBuilder(
    column: $table.isExternalLoad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetWorkingSets => $composableBuilder(
    column: $table.targetWorkingSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progressionIncrementKg => $composableBuilder(
    column: $table.progressionIncrementKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutPlanExercisesTableFilterComposer get planExerciseId {
    final $$WorkoutPlanExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.planExerciseId,
      referencedTable: $db.workoutPlanExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutPlanExercisesTableFilterComposer(
            $db: $db,
            $table: $db.workoutPlanExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogEntriesTableFilterComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableFilterComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> workoutSetLogsRefs(
    Expression<bool> Function($$WorkoutSetLogsTableFilterComposer f) f,
  ) {
    final $$WorkoutSetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetLogs,
      getReferencedColumn: (t) => t.sessionExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetLogsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isExternalLoad => $composableBuilder(
    column: $table.isExternalLoad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetWorkingSets => $composableBuilder(
    column: $table.targetWorkingSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progressionIncrementKg => $composableBuilder(
    column: $table.progressionIncrementKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutPlanExercisesTableOrderingComposer get planExerciseId {
    final $$WorkoutPlanExercisesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.planExerciseId,
          referencedTable: $db.workoutPlanExercises,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanExercisesTableOrderingComposer(
                $db: $db,
                $table: $db.workoutPlanExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExerciseCatalogEntriesTableOrderingComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$SessionExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionExercisesTable> {
  $$SessionExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  GeneratedColumn<bool> get isExternalLoad => $composableBuilder(
    column: $table.isExternalLoad,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get nameSnapshot => $composableBuilder(
    column: $table.nameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetWorkingSets => $composableBuilder(
    column: $table.targetWorkingSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progressionIncrementKg => $composableBuilder(
    column: $table.progressionIncrementKg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$WorkoutPlanExercisesTableAnnotationComposer get planExerciseId {
    final $$WorkoutPlanExercisesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.planExerciseId,
          referencedTable: $db.workoutPlanExercises,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$WorkoutPlanExercisesTableAnnotationComposer(
                $db: $db,
                $table: $db.workoutPlanExercises,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ExerciseCatalogEntriesTableAnnotationComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> workoutSetLogsRefs<T extends Object>(
    Expression<T> Function($$WorkoutSetLogsTableAnnotationComposer a) f,
  ) {
    final $$WorkoutSetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.workoutSetLogs,
      getReferencedColumn: (t) => t.sessionExerciseId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionExercisesTable,
          SessionExercise,
          $$SessionExercisesTableFilterComposer,
          $$SessionExercisesTableOrderingComposer,
          $$SessionExercisesTableAnnotationComposer,
          $$SessionExercisesTableCreateCompanionBuilder,
          $$SessionExercisesTableUpdateCompanionBuilder,
          (SessionExercise, $$SessionExercisesTableReferences),
          SessionExercise,
          PrefetchHooks Function({
            bool sessionId,
            bool planExerciseId,
            bool exerciseCatalogId,
            bool workoutSetLogsRefs,
          })
        > {
  $$SessionExercisesTableTableManager(
    _$AppDatabase db,
    $SessionExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<bool> skipped = const Value.absent(),
                Value<bool> isExternalLoad = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String?> planExerciseId = const Value.absent(),
                Value<String> exerciseCatalogId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> nameSnapshot = const Value.absent(),
                Value<int> targetWorkingSets = const Value.absent(),
                Value<int> targetReps = const Value.absent(),
                Value<double> targetWeightKg = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<double> progressionIncrementKg = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionExercisesCompanion(
                skipped: skipped,
                isExternalLoad: isExternalLoad,
                id: id,
                sessionId: sessionId,
                planExerciseId: planExerciseId,
                exerciseCatalogId: exerciseCatalogId,
                position: position,
                nameSnapshot: nameSnapshot,
                targetWorkingSets: targetWorkingSets,
                targetReps: targetReps,
                targetWeightKg: targetWeightKg,
                restSeconds: restSeconds,
                progressionIncrementKg: progressionIncrementKg,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<bool> skipped = const Value.absent(),
                Value<bool> isExternalLoad = const Value.absent(),
                required String id,
                required String sessionId,
                Value<String?> planExerciseId = const Value.absent(),
                required String exerciseCatalogId,
                required int position,
                required String nameSnapshot,
                required int targetWorkingSets,
                required int targetReps,
                required double targetWeightKg,
                required int restSeconds,
                required double progressionIncrementKg,
                required DateTime createdAt,
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SessionExercisesCompanion.insert(
                skipped: skipped,
                isExternalLoad: isExternalLoad,
                id: id,
                sessionId: sessionId,
                planExerciseId: planExerciseId,
                exerciseCatalogId: exerciseCatalogId,
                position: position,
                nameSnapshot: nameSnapshot,
                targetWorkingSets: targetWorkingSets,
                targetReps: targetReps,
                targetWeightKg: targetWeightKg,
                restSeconds: restSeconds,
                progressionIncrementKg: progressionIncrementKg,
                createdAt: createdAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SessionExercisesTable, SessionExercise>(table),
                  $$SessionExercisesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                planExerciseId = false,
                exerciseCatalogId = false,
                workoutSetLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (workoutSetLogsRefs) db.workoutSetLogs,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (planExerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.planExerciseId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._planExerciseIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._planExerciseIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseCatalogId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseCatalogId,
                            referencedTable: $$SessionExercisesTableReferences
                                ._exerciseCatalogIdTable(db),
                            referencedColumn: $$SessionExercisesTableReferences
                                ._exerciseCatalogIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (workoutSetLogsRefs)
                        await $_getPrefetchedData<
                          SessionExercise,
                          $SessionExercisesTable,
                          WorkoutSetLog
                        >(
                          currentTable: table,
                          referencedTable: $$SessionExercisesTableReferences
                              ._workoutSetLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionExercisesTableReferences(
                                db,
                                table,
                                p0,
                              ).workoutSetLogsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionExerciseId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionExercisesTable,
      SessionExercise,
      $$SessionExercisesTableFilterComposer,
      $$SessionExercisesTableOrderingComposer,
      $$SessionExercisesTableAnnotationComposer,
      $$SessionExercisesTableCreateCompanionBuilder,
      $$SessionExercisesTableUpdateCompanionBuilder,
      (SessionExercise, $$SessionExercisesTableReferences),
      SessionExercise,
      PrefetchHooks Function({
        bool sessionId,
        bool planExerciseId,
        bool exerciseCatalogId,
        bool workoutSetLogsRefs,
      })
    >;
typedef $$WorkoutSetLogsTableCreateCompanionBuilder =
    WorkoutSetLogsCompanion Function({
      Value<double?> rir,
      Value<int?> durationSeconds,
      Value<double?> distanceMeters,
      Value<String> notes,
      required String id,
      required String sessionId,
      required String sessionExerciseId,
      required String exerciseCatalogId,
      required int setNumber,
      required String setType,
      required double targetWeightKg,
      required int targetReps,
      required double actualWeightKg,
      required int actualReps,
      Value<double?> rpe,
      required DateTime completedAt,
      required DateTime clientUpdatedAt,
      Value<DateTime?> deletedAt,
      Value<int> revision,
      Value<int> rowid,
    });
typedef $$WorkoutSetLogsTableUpdateCompanionBuilder =
    WorkoutSetLogsCompanion Function({
      Value<double?> rir,
      Value<int?> durationSeconds,
      Value<double?> distanceMeters,
      Value<String> notes,
      Value<String> id,
      Value<String> sessionId,
      Value<String> sessionExerciseId,
      Value<String> exerciseCatalogId,
      Value<int> setNumber,
      Value<String> setType,
      Value<double> targetWeightKg,
      Value<int> targetReps,
      Value<double> actualWeightKg,
      Value<int> actualReps,
      Value<double?> rpe,
      Value<DateTime> completedAt,
      Value<DateTime> clientUpdatedAt,
      Value<DateTime?> deletedAt,
      Value<int> revision,
      Value<int> rowid,
    });

final class $$WorkoutSetLogsTableReferences
    extends BaseReferences<_$AppDatabase, $WorkoutSetLogsTable, WorkoutSetLog> {
  $$WorkoutSetLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $WorkoutSessionsTable _sessionIdTable(_$AppDatabase db) => db
      .workoutSessions
      .createAlias('workout_set_logs__session_id__workout_sessions__id');

  $$WorkoutSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<String>('session_id')!;

    final manager = $$WorkoutSessionsTableTableManager(
      $_db,
      $_db.workoutSessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SessionExercisesTable _sessionExerciseIdTable(_$AppDatabase db) =>
      db.sessionExercises.createAlias(
        'workout_set_logs__session_exercise_id__session_exercises__id',
      );

  $$SessionExercisesTableProcessedTableManager get sessionExerciseId {
    final $_column = $_itemColumn<String>('session_exercise_id')!;

    final manager = $$SessionExercisesTableTableManager(
      $_db,
      $_db.sessionExercises,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionExerciseIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExerciseCatalogEntriesTable _exerciseCatalogIdTable(
    _$AppDatabase db,
  ) => db.exerciseCatalogEntries.createAlias(
    'workout_set_logs__exercise_catalog_id__exercise_catalog_entries__id',
  );

  $$ExerciseCatalogEntriesTableProcessedTableManager get exerciseCatalogId {
    final $_column = $_itemColumn<String>('exercise_catalog_id')!;

    final manager = $$ExerciseCatalogEntriesTableTableManager(
      $_db,
      $_db.exerciseCatalogEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_exerciseCatalogIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WorkoutSetLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSetLogsTable> {
  $$WorkoutSetLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get actualWeightKg => $composableBuilder(
    column: $table.actualWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actualReps => $composableBuilder(
    column: $table.actualReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  $$WorkoutSessionsTableFilterComposer get sessionId {
    final $$WorkoutSessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableFilterComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionExercisesTableFilterComposer get sessionExerciseId {
    final $$SessionExercisesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableFilterComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogEntriesTableFilterComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableFilterComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSetLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSetLogsTable> {
  $$WorkoutSetLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get rir => $composableBuilder(
    column: $table.rir,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get actualWeightKg => $composableBuilder(
    column: $table.actualWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actualReps => $composableBuilder(
    column: $table.actualReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  $$WorkoutSessionsTableOrderingComposer get sessionId {
    final $$WorkoutSessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableOrderingComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionExercisesTableOrderingComposer get sessionExerciseId {
    final $$SessionExercisesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableOrderingComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogEntriesTableOrderingComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableOrderingComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSetLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSetLogsTable> {
  $$WorkoutSetLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get rir =>
      $composableBuilder(column: $table.rir, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceMeters => $composableBuilder(
    column: $table.distanceMeters,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get setNumber =>
      $composableBuilder(column: $table.setNumber, builder: (column) => column);

  GeneratedColumn<String> get setType =>
      $composableBuilder(column: $table.setType, builder: (column) => column);

  GeneratedColumn<double> get targetWeightKg => $composableBuilder(
    column: $table.targetWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get actualWeightKg => $composableBuilder(
    column: $table.actualWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get actualReps => $composableBuilder(
    column: $table.actualReps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get clientUpdatedAt => $composableBuilder(
    column: $table.clientUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  $$WorkoutSessionsTableAnnotationComposer get sessionId {
    final $$WorkoutSessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.workoutSessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WorkoutSessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.workoutSessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SessionExercisesTableAnnotationComposer get sessionExerciseId {
    final $$SessionExercisesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionExerciseId,
      referencedTable: $db.sessionExercises,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionExercisesTableAnnotationComposer(
            $db: $db,
            $table: $db.sessionExercises,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExerciseCatalogEntriesTableAnnotationComposer get exerciseCatalogId {
    final $$ExerciseCatalogEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.exerciseCatalogId,
          referencedTable: $db.exerciseCatalogEntries,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExerciseCatalogEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.exerciseCatalogEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$WorkoutSetLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSetLogsTable,
          WorkoutSetLog,
          $$WorkoutSetLogsTableFilterComposer,
          $$WorkoutSetLogsTableOrderingComposer,
          $$WorkoutSetLogsTableAnnotationComposer,
          $$WorkoutSetLogsTableCreateCompanionBuilder,
          $$WorkoutSetLogsTableUpdateCompanionBuilder,
          (WorkoutSetLog, $$WorkoutSetLogsTableReferences),
          WorkoutSetLog,
          PrefetchHooks Function({
            bool sessionId,
            bool sessionExerciseId,
            bool exerciseCatalogId,
          })
        > {
  $$WorkoutSetLogsTableTableManager(
    _$AppDatabase db,
    $WorkoutSetLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSetLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSetLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSetLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<double?> rir = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> distanceMeters = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> sessionId = const Value.absent(),
                Value<String> sessionExerciseId = const Value.absent(),
                Value<String> exerciseCatalogId = const Value.absent(),
                Value<int> setNumber = const Value.absent(),
                Value<String> setType = const Value.absent(),
                Value<double> targetWeightKg = const Value.absent(),
                Value<int> targetReps = const Value.absent(),
                Value<double> actualWeightKg = const Value.absent(),
                Value<int> actualReps = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<DateTime> clientUpdatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetLogsCompanion(
                rir: rir,
                durationSeconds: durationSeconds,
                distanceMeters: distanceMeters,
                notes: notes,
                id: id,
                sessionId: sessionId,
                sessionExerciseId: sessionExerciseId,
                exerciseCatalogId: exerciseCatalogId,
                setNumber: setNumber,
                setType: setType,
                targetWeightKg: targetWeightKg,
                targetReps: targetReps,
                actualWeightKg: actualWeightKg,
                actualReps: actualReps,
                rpe: rpe,
                completedAt: completedAt,
                clientUpdatedAt: clientUpdatedAt,
                deletedAt: deletedAt,
                revision: revision,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<double?> rir = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double?> distanceMeters = const Value.absent(),
                Value<String> notes = const Value.absent(),
                required String id,
                required String sessionId,
                required String sessionExerciseId,
                required String exerciseCatalogId,
                required int setNumber,
                required String setType,
                required double targetWeightKg,
                required int targetReps,
                required double actualWeightKg,
                required int actualReps,
                Value<double?> rpe = const Value.absent(),
                required DateTime completedAt,
                required DateTime clientUpdatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSetLogsCompanion.insert(
                rir: rir,
                durationSeconds: durationSeconds,
                distanceMeters: distanceMeters,
                notes: notes,
                id: id,
                sessionId: sessionId,
                sessionExerciseId: sessionExerciseId,
                exerciseCatalogId: exerciseCatalogId,
                setNumber: setNumber,
                setType: setType,
                targetWeightKg: targetWeightKg,
                targetReps: targetReps,
                actualWeightKg: actualWeightKg,
                actualReps: actualReps,
                rpe: rpe,
                completedAt: completedAt,
                clientUpdatedAt: clientUpdatedAt,
                deletedAt: deletedAt,
                revision: revision,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSetLogsTable, WorkoutSetLog>(table),
                  $$WorkoutSetLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                sessionId = false,
                sessionExerciseId = false,
                exerciseCatalogId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sessionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionId,
                            referencedTable: $$WorkoutSetLogsTableReferences
                                ._sessionIdTable(db),
                            referencedColumn: $$WorkoutSetLogsTableReferences
                                ._sessionIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sessionExerciseId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sessionExerciseId,
                            referencedTable: $$WorkoutSetLogsTableReferences
                                ._sessionExerciseIdTable(db),
                            referencedColumn: $$WorkoutSetLogsTableReferences
                                ._sessionExerciseIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (exerciseCatalogId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.exerciseCatalogId,
                            referencedTable: $$WorkoutSetLogsTableReferences
                                ._exerciseCatalogIdTable(db),
                            referencedColumn: $$WorkoutSetLogsTableReferences
                                ._exerciseCatalogIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$WorkoutSetLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSetLogsTable,
      WorkoutSetLog,
      $$WorkoutSetLogsTableFilterComposer,
      $$WorkoutSetLogsTableOrderingComposer,
      $$WorkoutSetLogsTableAnnotationComposer,
      $$WorkoutSetLogsTableCreateCompanionBuilder,
      $$WorkoutSetLogsTableUpdateCompanionBuilder,
      (WorkoutSetLog, $$WorkoutSetLogsTableReferences),
      WorkoutSetLog,
      PrefetchHooks Function({
        bool sessionId,
        bool sessionExerciseId,
        bool exerciseCatalogId,
      })
    >;
typedef $$SyncOutboxEntriesTableCreateCompanionBuilder =
    SyncOutboxEntriesCompanion Function({
      Value<int?> baseRemoteRevision,
      Value<String?> userId,
      required String operationId,
      required String entityType,
      required String entityId,
      required int entityRevision,
      required String operationKind,
      required String payloadJson,
      Value<String> status,
      Value<int> retryCount,
      Value<DateTime?> nextAttemptAt,
      Value<DateTime?> lastAttemptAt,
      Value<String?> lastError,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$SyncOutboxEntriesTableUpdateCompanionBuilder =
    SyncOutboxEntriesCompanion Function({
      Value<int?> baseRemoteRevision,
      Value<String?> userId,
      Value<String> operationId,
      Value<String> entityType,
      Value<String> entityId,
      Value<int> entityRevision,
      Value<String> operationKind,
      Value<String> payloadJson,
      Value<String> status,
      Value<int> retryCount,
      Value<DateTime?> nextAttemptAt,
      Value<DateTime?> lastAttemptAt,
      Value<String?> lastError,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$SyncOutboxEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxEntriesTable> {
  $$SyncOutboxEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get baseRemoteRevision => $composableBuilder(
    column: $table.baseRemoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get entityRevision => $composableBuilder(
    column: $table.entityRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncOutboxEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxEntriesTable> {
  $$SyncOutboxEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get baseRemoteRevision => $composableBuilder(
    column: $table.baseRemoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get entityRevision => $composableBuilder(
    column: $table.entityRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncOutboxEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxEntriesTable> {
  $$SyncOutboxEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get baseRemoteRevision => $composableBuilder(
    column: $table.baseRemoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityType => $composableBuilder(
    column: $table.entityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<int> get entityRevision => $composableBuilder(
    column: $table.entityRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get operationKind => $composableBuilder(
    column: $table.operationKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
    column: $table.retryCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextAttemptAt => $composableBuilder(
    column: $table.nextAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAttemptAt => $composableBuilder(
    column: $table.lastAttemptAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SyncOutboxEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncOutboxEntriesTable,
          SyncOutboxEntry,
          $$SyncOutboxEntriesTableFilterComposer,
          $$SyncOutboxEntriesTableOrderingComposer,
          $$SyncOutboxEntriesTableAnnotationComposer,
          $$SyncOutboxEntriesTableCreateCompanionBuilder,
          $$SyncOutboxEntriesTableUpdateCompanionBuilder,
          (
            SyncOutboxEntry,
            BaseReferences<
              _$AppDatabase,
              $SyncOutboxEntriesTable,
              SyncOutboxEntry
            >,
          ),
          SyncOutboxEntry,
          PrefetchHooks Function()
        > {
  $$SyncOutboxEntriesTableTableManager(
    _$AppDatabase db,
    $SyncOutboxEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int?> baseRemoteRevision = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> entityType = const Value.absent(),
                Value<String> entityId = const Value.absent(),
                Value<int> entityRevision = const Value.absent(),
                Value<String> operationKind = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxEntriesCompanion(
                baseRemoteRevision: baseRemoteRevision,
                userId: userId,
                operationId: operationId,
                entityType: entityType,
                entityId: entityId,
                entityRevision: entityRevision,
                operationKind: operationKind,
                payloadJson: payloadJson,
                status: status,
                retryCount: retryCount,
                nextAttemptAt: nextAttemptAt,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int?> baseRemoteRevision = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                required String operationId,
                required String entityType,
                required String entityId,
                required int entityRevision,
                required String operationKind,
                required String payloadJson,
                Value<String> status = const Value.absent(),
                Value<int> retryCount = const Value.absent(),
                Value<DateTime?> nextAttemptAt = const Value.absent(),
                Value<DateTime?> lastAttemptAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => SyncOutboxEntriesCompanion.insert(
                baseRemoteRevision: baseRemoteRevision,
                userId: userId,
                operationId: operationId,
                entityType: entityType,
                entityId: entityId,
                entityRevision: entityRevision,
                operationKind: operationKind,
                payloadJson: payloadJson,
                status: status,
                retryCount: retryCount,
                nextAttemptAt: nextAttemptAt,
                lastAttemptAt: lastAttemptAt,
                lastError: lastError,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncOutboxEntriesTable, SyncOutboxEntry>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncOutboxEntriesTable,
                    SyncOutboxEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncOutboxEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncOutboxEntriesTable,
      SyncOutboxEntry,
      $$SyncOutboxEntriesTableFilterComposer,
      $$SyncOutboxEntriesTableOrderingComposer,
      $$SyncOutboxEntriesTableAnnotationComposer,
      $$SyncOutboxEntriesTableCreateCompanionBuilder,
      $$SyncOutboxEntriesTableUpdateCompanionBuilder,
      (
        SyncOutboxEntry,
        BaseReferences<_$AppDatabase, $SyncOutboxEntriesTable, SyncOutboxEntry>,
      ),
      SyncOutboxEntry,
      PrefetchHooks Function()
    >;
typedef $$LocalOnboardingDraftsTableCreateCompanionBuilder =
    LocalOnboardingDraftsCompanion Function({
      required String userId,
      required String payloadJson,
      Value<int> step,
      Value<int> localRevision,
      Value<int> syncedLocalRevision,
      Value<int> remoteRevision,
      Value<DateTime?> completedAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$LocalOnboardingDraftsTableUpdateCompanionBuilder =
    LocalOnboardingDraftsCompanion Function({
      Value<String> userId,
      Value<String> payloadJson,
      Value<int> step,
      Value<int> localRevision,
      Value<int> syncedLocalRevision,
      Value<int> remoteRevision,
      Value<DateTime?> completedAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LocalOnboardingDraftsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalOnboardingDraftsTable> {
  $$LocalOnboardingDraftsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedLocalRevision => $composableBuilder(
    column: $table.syncedLocalRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalOnboardingDraftsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalOnboardingDraftsTable> {
  $$LocalOnboardingDraftsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedLocalRevision => $composableBuilder(
    column: $table.syncedLocalRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalOnboardingDraftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalOnboardingDraftsTable> {
  $$LocalOnboardingDraftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get localRevision => $composableBuilder(
    column: $table.localRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get syncedLocalRevision => $composableBuilder(
    column: $table.syncedLocalRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalOnboardingDraftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalOnboardingDraftsTable,
          LocalOnboardingDraft,
          $$LocalOnboardingDraftsTableFilterComposer,
          $$LocalOnboardingDraftsTableOrderingComposer,
          $$LocalOnboardingDraftsTableAnnotationComposer,
          $$LocalOnboardingDraftsTableCreateCompanionBuilder,
          $$LocalOnboardingDraftsTableUpdateCompanionBuilder,
          (
            LocalOnboardingDraft,
            BaseReferences<
              _$AppDatabase,
              $LocalOnboardingDraftsTable,
              LocalOnboardingDraft
            >,
          ),
          LocalOnboardingDraft,
          PrefetchHooks Function()
        > {
  $$LocalOnboardingDraftsTableTableManager(
    _$AppDatabase db,
    $LocalOnboardingDraftsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalOnboardingDraftsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalOnboardingDraftsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalOnboardingDraftsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> localRevision = const Value.absent(),
                Value<int> syncedLocalRevision = const Value.absent(),
                Value<int> remoteRevision = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalOnboardingDraftsCompanion(
                userId: userId,
                payloadJson: payloadJson,
                step: step,
                localRevision: localRevision,
                syncedLocalRevision: syncedLocalRevision,
                remoteRevision: remoteRevision,
                completedAt: completedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String payloadJson,
                Value<int> step = const Value.absent(),
                Value<int> localRevision = const Value.absent(),
                Value<int> syncedLocalRevision = const Value.absent(),
                Value<int> remoteRevision = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => LocalOnboardingDraftsCompanion.insert(
                userId: userId,
                payloadJson: payloadJson,
                step: step,
                localRevision: localRevision,
                syncedLocalRevision: syncedLocalRevision,
                remoteRevision: remoteRevision,
                completedAt: completedAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $LocalOnboardingDraftsTable,
                    LocalOnboardingDraft
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalOnboardingDraftsTable,
                    LocalOnboardingDraft
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalOnboardingDraftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalOnboardingDraftsTable,
      LocalOnboardingDraft,
      $$LocalOnboardingDraftsTableFilterComposer,
      $$LocalOnboardingDraftsTableOrderingComposer,
      $$LocalOnboardingDraftsTableAnnotationComposer,
      $$LocalOnboardingDraftsTableCreateCompanionBuilder,
      $$LocalOnboardingDraftsTableUpdateCompanionBuilder,
      (
        LocalOnboardingDraft,
        BaseReferences<
          _$AppDatabase,
          $LocalOnboardingDraftsTable,
          LocalOnboardingDraft
        >,
      ),
      LocalOnboardingDraft,
      PrefetchHooks Function()
    >;
typedef $$UserDocumentsTableCreateCompanionBuilder =
    UserDocumentsCompanion Function({
      required String userId,
      required String kind,
      required String id,
      required String payloadJson,
      Value<int> revision,
      Value<int> syncedRevision,
      Value<int> remoteRevision,
      Value<bool> deleted,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$UserDocumentsTableUpdateCompanionBuilder =
    UserDocumentsCompanion Function({
      Value<String> userId,
      Value<String> kind,
      Value<String> id,
      Value<String> payloadJson,
      Value<int> revision,
      Value<int> syncedRevision,
      Value<int> remoteRevision,
      Value<bool> deleted,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$UserDocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $UserDocumentsTable> {
  $$UserDocumentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserDocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserDocumentsTable> {
  $$UserDocumentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserDocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserDocumentsTable> {
  $$UserDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get syncedRevision => $composableBuilder(
    column: $table.syncedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remoteRevision => $composableBuilder(
    column: $table.remoteRevision,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$UserDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserDocumentsTable,
          UserDocument,
          $$UserDocumentsTableFilterComposer,
          $$UserDocumentsTableOrderingComposer,
          $$UserDocumentsTableAnnotationComposer,
          $$UserDocumentsTableCreateCompanionBuilder,
          $$UserDocumentsTableUpdateCompanionBuilder,
          (
            UserDocument,
            BaseReferences<_$AppDatabase, $UserDocumentsTable, UserDocument>,
          ),
          UserDocument,
          PrefetchHooks Function()
        > {
  $$UserDocumentsTableTableManager(_$AppDatabase db, $UserDocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserDocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> syncedRevision = const Value.absent(),
                Value<int> remoteRevision = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserDocumentsCompanion(
                userId: userId,
                kind: kind,
                id: id,
                payloadJson: payloadJson,
                revision: revision,
                syncedRevision: syncedRevision,
                remoteRevision: remoteRevision,
                deleted: deleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String kind,
                required String id,
                required String payloadJson,
                Value<int> revision = const Value.absent(),
                Value<int> syncedRevision = const Value.absent(),
                Value<int> remoteRevision = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserDocumentsCompanion.insert(
                userId: userId,
                kind: kind,
                id: id,
                payloadJson: payloadJson,
                revision: revision,
                syncedRevision: syncedRevision,
                remoteRevision: remoteRevision,
                deleted: deleted,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserDocumentsTable, UserDocument>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $UserDocumentsTable,
                    UserDocument
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserDocumentsTable,
      UserDocument,
      $$UserDocumentsTableFilterComposer,
      $$UserDocumentsTableOrderingComposer,
      $$UserDocumentsTableAnnotationComposer,
      $$UserDocumentsTableCreateCompanionBuilder,
      $$UserDocumentsTableUpdateCompanionBuilder,
      (
        UserDocument,
        BaseReferences<_$AppDatabase, $UserDocumentsTable, UserDocument>,
      ),
      UserDocument,
      PrefetchHooks Function()
    >;
typedef $$LocalSyncStatesTableCreateCompanionBuilder =
    LocalSyncStatesCompanion Function({
      required String userId,
      Value<int> cursor,
      Value<bool> blocked,
      Value<int> rowid,
    });
typedef $$LocalSyncStatesTableUpdateCompanionBuilder =
    LocalSyncStatesCompanion Function({
      Value<String> userId,
      Value<int> cursor,
      Value<bool> blocked,
      Value<int> rowid,
    });

class $$LocalSyncStatesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSyncStatesTable> {
  $$LocalSyncStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSyncStatesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSyncStatesTable> {
  $$LocalSyncStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cursor => $composableBuilder(
    column: $table.cursor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get blocked => $composableBuilder(
    column: $table.blocked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSyncStatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSyncStatesTable> {
  $$LocalSyncStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<int> get cursor =>
      $composableBuilder(column: $table.cursor, builder: (column) => column);

  GeneratedColumn<bool> get blocked =>
      $composableBuilder(column: $table.blocked, builder: (column) => column);
}

class $$LocalSyncStatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSyncStatesTable,
          LocalSyncState,
          $$LocalSyncStatesTableFilterComposer,
          $$LocalSyncStatesTableOrderingComposer,
          $$LocalSyncStatesTableAnnotationComposer,
          $$LocalSyncStatesTableCreateCompanionBuilder,
          $$LocalSyncStatesTableUpdateCompanionBuilder,
          (
            LocalSyncState,
            BaseReferences<
              _$AppDatabase,
              $LocalSyncStatesTable,
              LocalSyncState
            >,
          ),
          LocalSyncState,
          PrefetchHooks Function()
        > {
  $$LocalSyncStatesTableTableManager(
    _$AppDatabase db,
    $LocalSyncStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSyncStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSyncStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSyncStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<int> cursor = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSyncStatesCompanion(
                userId: userId,
                cursor: cursor,
                blocked: blocked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<int> cursor = const Value.absent(),
                Value<bool> blocked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSyncStatesCompanion.insert(
                userId: userId,
                cursor: cursor,
                blocked: blocked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSyncStatesTable, LocalSyncState>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSyncStatesTable,
                    LocalSyncState
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSyncStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSyncStatesTable,
      LocalSyncState,
      $$LocalSyncStatesTableFilterComposer,
      $$LocalSyncStatesTableOrderingComposer,
      $$LocalSyncStatesTableAnnotationComposer,
      $$LocalSyncStatesTableCreateCompanionBuilder,
      $$LocalSyncStatesTableUpdateCompanionBuilder,
      (
        LocalSyncState,
        BaseReferences<_$AppDatabase, $LocalSyncStatesTable, LocalSyncState>,
      ),
      LocalSyncState,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ExerciseCatalogEntriesTableTableManager get exerciseCatalogEntries =>
      $$ExerciseCatalogEntriesTableTableManager(
        _db,
        _db.exerciseCatalogEntries,
      );
  $$ExerciseDefinitionsTableTableManager get exerciseDefinitions =>
      $$ExerciseDefinitionsTableTableManager(_db, _db.exerciseDefinitions);
  $$WorkoutPlansTableTableManager get workoutPlans =>
      $$WorkoutPlansTableTableManager(_db, _db.workoutPlans);
  $$WorkoutPlanVersionsTableTableManager get workoutPlanVersions =>
      $$WorkoutPlanVersionsTableTableManager(_db, _db.workoutPlanVersions);
  $$WorkoutPlanExercisesTableTableManager get workoutPlanExercises =>
      $$WorkoutPlanExercisesTableTableManager(_db, _db.workoutPlanExercises);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$SessionExercisesTableTableManager get sessionExercises =>
      $$SessionExercisesTableTableManager(_db, _db.sessionExercises);
  $$WorkoutSetLogsTableTableManager get workoutSetLogs =>
      $$WorkoutSetLogsTableTableManager(_db, _db.workoutSetLogs);
  $$SyncOutboxEntriesTableTableManager get syncOutboxEntries =>
      $$SyncOutboxEntriesTableTableManager(_db, _db.syncOutboxEntries);
  $$LocalOnboardingDraftsTableTableManager get localOnboardingDrafts =>
      $$LocalOnboardingDraftsTableTableManager(_db, _db.localOnboardingDrafts);
  $$UserDocumentsTableTableManager get userDocuments =>
      $$UserDocumentsTableTableManager(_db, _db.userDocuments);
  $$LocalSyncStatesTableTableManager get localSyncStates =>
      $$LocalSyncStatesTableTableManager(_db, _db.localSyncStates);
}
