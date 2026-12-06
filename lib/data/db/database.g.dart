// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DecksTable extends Decks with TableInfo<$DecksTable, DeckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ankiIdMeta = const VerificationMeta('ankiId');
  @override
  late final GeneratedColumn<int> ankiId = GeneratedColumn<int>(
    'anki_id',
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
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _desiredRetentionMeta = const VerificationMeta(
    'desiredRetention',
  );
  @override
  late final GeneratedColumn<double> desiredRetention = GeneratedColumn<double>(
    'desired_retention',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.9),
  );
  static const VerificationMeta _fsrsWeightsMeta = const VerificationMeta(
    'fsrsWeights',
  );
  @override
  late final GeneratedColumn<String> fsrsWeights = GeneratedColumn<String>(
    'fsrs_weights',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newPerDayMeta = const VerificationMeta(
    'newPerDay',
  );
  @override
  late final GeneratedColumn<int> newPerDay = GeneratedColumn<int>(
    'new_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _reviewsPerDayMeta = const VerificationMeta(
    'reviewsPerDay',
  );
  @override
  late final GeneratedColumn<int> reviewsPerDay = GeneratedColumn<int>(
    'reviews_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(200),
  );
  static const VerificationMeta _maxIntervalDaysMeta = const VerificationMeta(
    'maxIntervalDays',
  );
  @override
  late final GeneratedColumn<int> maxIntervalDays = GeneratedColumn<int>(
    'max_interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(36500),
  );
  static const VerificationMeta _learningStepsMinutesMeta =
      const VerificationMeta('learningStepsMinutes');
  @override
  late final GeneratedColumn<String> learningStepsMinutes =
      GeneratedColumn<String>(
        'learning_steps_minutes',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[1.0,10.0]'),
      );
  static const VerificationMeta _relearningStepsMinutesMeta =
      const VerificationMeta('relearningStepsMinutes');
  @override
  late final GeneratedColumn<String> relearningStepsMinutes =
      GeneratedColumn<String>(
        'relearning_steps_minutes',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[10.0]'),
      );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _randomOrderMeta = const VerificationMeta(
    'randomOrder',
  );
  @override
  late final GeneratedColumn<bool> randomOrder = GeneratedColumn<bool>(
    'random_order',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("random_order" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ankiId,
    name,
    desiredRetention,
    fsrsWeights,
    newPerDay,
    reviewsPerDay,
    maxIntervalDays,
    learningStepsMinutes,
    relearningStepsMinutes,
    enabled,
    randomOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('anki_id')) {
      context.handle(
        _ankiIdMeta,
        ankiId.isAcceptableOrUnknown(data['anki_id']!, _ankiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ankiIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('desired_retention')) {
      context.handle(
        _desiredRetentionMeta,
        desiredRetention.isAcceptableOrUnknown(
          data['desired_retention']!,
          _desiredRetentionMeta,
        ),
      );
    }
    if (data.containsKey('fsrs_weights')) {
      context.handle(
        _fsrsWeightsMeta,
        fsrsWeights.isAcceptableOrUnknown(
          data['fsrs_weights']!,
          _fsrsWeightsMeta,
        ),
      );
    }
    if (data.containsKey('new_per_day')) {
      context.handle(
        _newPerDayMeta,
        newPerDay.isAcceptableOrUnknown(data['new_per_day']!, _newPerDayMeta),
      );
    }
    if (data.containsKey('reviews_per_day')) {
      context.handle(
        _reviewsPerDayMeta,
        reviewsPerDay.isAcceptableOrUnknown(
          data['reviews_per_day']!,
          _reviewsPerDayMeta,
        ),
      );
    }
    if (data.containsKey('max_interval_days')) {
      context.handle(
        _maxIntervalDaysMeta,
        maxIntervalDays.isAcceptableOrUnknown(
          data['max_interval_days']!,
          _maxIntervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('learning_steps_minutes')) {
      context.handle(
        _learningStepsMinutesMeta,
        learningStepsMinutes.isAcceptableOrUnknown(
          data['learning_steps_minutes']!,
          _learningStepsMinutesMeta,
        ),
      );
    }
    if (data.containsKey('relearning_steps_minutes')) {
      context.handle(
        _relearningStepsMinutesMeta,
        relearningStepsMinutes.isAcceptableOrUnknown(
          data['relearning_steps_minutes']!,
          _relearningStepsMinutesMeta,
        ),
      );
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('random_order')) {
      context.handle(
        _randomOrderMeta,
        randomOrder.isAcceptableOrUnknown(
          data['random_order']!,
          _randomOrderMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ankiId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anki_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      desiredRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}desired_retention'],
      )!,
      fsrsWeights: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fsrs_weights'],
      ),
      newPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_per_day'],
      )!,
      reviewsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviews_per_day'],
      )!,
      maxIntervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_interval_days'],
      )!,
      learningStepsMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}learning_steps_minutes'],
      )!,
      relearningStepsMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relearning_steps_minutes'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      randomOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}random_order'],
      )!,
    );
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(attachedDatabase, alias);
  }
}

class DeckRow extends DataClass implements Insertable<DeckRow> {
  final int id;
  final int ankiId;
  final String name;
  final double desiredRetention;
  final String? fsrsWeights;
  final int newPerDay;
  final int reviewsPerDay;
  final int maxIntervalDays;
  final String learningStepsMinutes;
  final String relearningStepsMinutes;
  final bool enabled;
  final bool randomOrder;
  const DeckRow({
    required this.id,
    required this.ankiId,
    required this.name,
    required this.desiredRetention,
    this.fsrsWeights,
    required this.newPerDay,
    required this.reviewsPerDay,
    required this.maxIntervalDays,
    required this.learningStepsMinutes,
    required this.relearningStepsMinutes,
    required this.enabled,
    required this.randomOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['anki_id'] = Variable<int>(ankiId);
    map['name'] = Variable<String>(name);
    map['desired_retention'] = Variable<double>(desiredRetention);
    if (!nullToAbsent || fsrsWeights != null) {
      map['fsrs_weights'] = Variable<String>(fsrsWeights);
    }
    map['new_per_day'] = Variable<int>(newPerDay);
    map['reviews_per_day'] = Variable<int>(reviewsPerDay);
    map['max_interval_days'] = Variable<int>(maxIntervalDays);
    map['learning_steps_minutes'] = Variable<String>(learningStepsMinutes);
    map['relearning_steps_minutes'] = Variable<String>(relearningStepsMinutes);
    map['enabled'] = Variable<bool>(enabled);
    map['random_order'] = Variable<bool>(randomOrder);
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: Value(id),
      ankiId: Value(ankiId),
      name: Value(name),
      desiredRetention: Value(desiredRetention),
      fsrsWeights: fsrsWeights == null && nullToAbsent
          ? const Value.absent()
          : Value(fsrsWeights),
      newPerDay: Value(newPerDay),
      reviewsPerDay: Value(reviewsPerDay),
      maxIntervalDays: Value(maxIntervalDays),
      learningStepsMinutes: Value(learningStepsMinutes),
      relearningStepsMinutes: Value(relearningStepsMinutes),
      enabled: Value(enabled),
      randomOrder: Value(randomOrder),
    );
  }

  factory DeckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckRow(
      id: serializer.fromJson<int>(json['id']),
      ankiId: serializer.fromJson<int>(json['ankiId']),
      name: serializer.fromJson<String>(json['name']),
      desiredRetention: serializer.fromJson<double>(json['desiredRetention']),
      fsrsWeights: serializer.fromJson<String?>(json['fsrsWeights']),
      newPerDay: serializer.fromJson<int>(json['newPerDay']),
      reviewsPerDay: serializer.fromJson<int>(json['reviewsPerDay']),
      maxIntervalDays: serializer.fromJson<int>(json['maxIntervalDays']),
      learningStepsMinutes: serializer.fromJson<String>(
        json['learningStepsMinutes'],
      ),
      relearningStepsMinutes: serializer.fromJson<String>(
        json['relearningStepsMinutes'],
      ),
      enabled: serializer.fromJson<bool>(json['enabled']),
      randomOrder: serializer.fromJson<bool>(json['randomOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ankiId': serializer.toJson<int>(ankiId),
      'name': serializer.toJson<String>(name),
      'desiredRetention': serializer.toJson<double>(desiredRetention),
      'fsrsWeights': serializer.toJson<String?>(fsrsWeights),
      'newPerDay': serializer.toJson<int>(newPerDay),
      'reviewsPerDay': serializer.toJson<int>(reviewsPerDay),
      'maxIntervalDays': serializer.toJson<int>(maxIntervalDays),
      'learningStepsMinutes': serializer.toJson<String>(learningStepsMinutes),
      'relearningStepsMinutes': serializer.toJson<String>(
        relearningStepsMinutes,
      ),
      'enabled': serializer.toJson<bool>(enabled),
      'randomOrder': serializer.toJson<bool>(randomOrder),
    };
  }

  DeckRow copyWith({
    int? id,
    int? ankiId,
    String? name,
    double? desiredRetention,
    Value<String?> fsrsWeights = const Value.absent(),
    int? newPerDay,
    int? reviewsPerDay,
    int? maxIntervalDays,
    String? learningStepsMinutes,
    String? relearningStepsMinutes,
    bool? enabled,
    bool? randomOrder,
  }) => DeckRow(
    id: id ?? this.id,
    ankiId: ankiId ?? this.ankiId,
    name: name ?? this.name,
    desiredRetention: desiredRetention ?? this.desiredRetention,
    fsrsWeights: fsrsWeights.present ? fsrsWeights.value : this.fsrsWeights,
    newPerDay: newPerDay ?? this.newPerDay,
    reviewsPerDay: reviewsPerDay ?? this.reviewsPerDay,
    maxIntervalDays: maxIntervalDays ?? this.maxIntervalDays,
    learningStepsMinutes: learningStepsMinutes ?? this.learningStepsMinutes,
    relearningStepsMinutes:
        relearningStepsMinutes ?? this.relearningStepsMinutes,
    enabled: enabled ?? this.enabled,
    randomOrder: randomOrder ?? this.randomOrder,
  );
  DeckRow copyWithCompanion(DecksCompanion data) {
    return DeckRow(
      id: data.id.present ? data.id.value : this.id,
      ankiId: data.ankiId.present ? data.ankiId.value : this.ankiId,
      name: data.name.present ? data.name.value : this.name,
      desiredRetention: data.desiredRetention.present
          ? data.desiredRetention.value
          : this.desiredRetention,
      fsrsWeights: data.fsrsWeights.present
          ? data.fsrsWeights.value
          : this.fsrsWeights,
      newPerDay: data.newPerDay.present ? data.newPerDay.value : this.newPerDay,
      reviewsPerDay: data.reviewsPerDay.present
          ? data.reviewsPerDay.value
          : this.reviewsPerDay,
      maxIntervalDays: data.maxIntervalDays.present
          ? data.maxIntervalDays.value
          : this.maxIntervalDays,
      learningStepsMinutes: data.learningStepsMinutes.present
          ? data.learningStepsMinutes.value
          : this.learningStepsMinutes,
      relearningStepsMinutes: data.relearningStepsMinutes.present
          ? data.relearningStepsMinutes.value
          : this.relearningStepsMinutes,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      randomOrder: data.randomOrder.present
          ? data.randomOrder.value
          : this.randomOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckRow(')
          ..write('id: $id, ')
          ..write('ankiId: $ankiId, ')
          ..write('name: $name, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('fsrsWeights: $fsrsWeights, ')
          ..write('newPerDay: $newPerDay, ')
          ..write('reviewsPerDay: $reviewsPerDay, ')
          ..write('maxIntervalDays: $maxIntervalDays, ')
          ..write('learningStepsMinutes: $learningStepsMinutes, ')
          ..write('relearningStepsMinutes: $relearningStepsMinutes, ')
          ..write('enabled: $enabled, ')
          ..write('randomOrder: $randomOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ankiId,
    name,
    desiredRetention,
    fsrsWeights,
    newPerDay,
    reviewsPerDay,
    maxIntervalDays,
    learningStepsMinutes,
    relearningStepsMinutes,
    enabled,
    randomOrder,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckRow &&
          other.id == this.id &&
          other.ankiId == this.ankiId &&
          other.name == this.name &&
          other.desiredRetention == this.desiredRetention &&
          other.fsrsWeights == this.fsrsWeights &&
          other.newPerDay == this.newPerDay &&
          other.reviewsPerDay == this.reviewsPerDay &&
          other.maxIntervalDays == this.maxIntervalDays &&
          other.learningStepsMinutes == this.learningStepsMinutes &&
          other.relearningStepsMinutes == this.relearningStepsMinutes &&
          other.enabled == this.enabled &&
          other.randomOrder == this.randomOrder);
}

class DecksCompanion extends UpdateCompanion<DeckRow> {
  final Value<int> id;
  final Value<int> ankiId;
  final Value<String> name;
  final Value<double> desiredRetention;
  final Value<String?> fsrsWeights;
  final Value<int> newPerDay;
  final Value<int> reviewsPerDay;
  final Value<int> maxIntervalDays;
  final Value<String> learningStepsMinutes;
  final Value<String> relearningStepsMinutes;
  final Value<bool> enabled;
  final Value<bool> randomOrder;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.ankiId = const Value.absent(),
    this.name = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.fsrsWeights = const Value.absent(),
    this.newPerDay = const Value.absent(),
    this.reviewsPerDay = const Value.absent(),
    this.maxIntervalDays = const Value.absent(),
    this.learningStepsMinutes = const Value.absent(),
    this.relearningStepsMinutes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.randomOrder = const Value.absent(),
  });
  DecksCompanion.insert({
    this.id = const Value.absent(),
    required int ankiId,
    required String name,
    this.desiredRetention = const Value.absent(),
    this.fsrsWeights = const Value.absent(),
    this.newPerDay = const Value.absent(),
    this.reviewsPerDay = const Value.absent(),
    this.maxIntervalDays = const Value.absent(),
    this.learningStepsMinutes = const Value.absent(),
    this.relearningStepsMinutes = const Value.absent(),
    this.enabled = const Value.absent(),
    this.randomOrder = const Value.absent(),
  }) : ankiId = Value(ankiId),
       name = Value(name);
  static Insertable<DeckRow> custom({
    Expression<int>? id,
    Expression<int>? ankiId,
    Expression<String>? name,
    Expression<double>? desiredRetention,
    Expression<String>? fsrsWeights,
    Expression<int>? newPerDay,
    Expression<int>? reviewsPerDay,
    Expression<int>? maxIntervalDays,
    Expression<String>? learningStepsMinutes,
    Expression<String>? relearningStepsMinutes,
    Expression<bool>? enabled,
    Expression<bool>? randomOrder,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ankiId != null) 'anki_id': ankiId,
      if (name != null) 'name': name,
      if (desiredRetention != null) 'desired_retention': desiredRetention,
      if (fsrsWeights != null) 'fsrs_weights': fsrsWeights,
      if (newPerDay != null) 'new_per_day': newPerDay,
      if (reviewsPerDay != null) 'reviews_per_day': reviewsPerDay,
      if (maxIntervalDays != null) 'max_interval_days': maxIntervalDays,
      if (learningStepsMinutes != null)
        'learning_steps_minutes': learningStepsMinutes,
      if (relearningStepsMinutes != null)
        'relearning_steps_minutes': relearningStepsMinutes,
      if (enabled != null) 'enabled': enabled,
      if (randomOrder != null) 'random_order': randomOrder,
    });
  }

  DecksCompanion copyWith({
    Value<int>? id,
    Value<int>? ankiId,
    Value<String>? name,
    Value<double>? desiredRetention,
    Value<String?>? fsrsWeights,
    Value<int>? newPerDay,
    Value<int>? reviewsPerDay,
    Value<int>? maxIntervalDays,
    Value<String>? learningStepsMinutes,
    Value<String>? relearningStepsMinutes,
    Value<bool>? enabled,
    Value<bool>? randomOrder,
  }) {
    return DecksCompanion(
      id: id ?? this.id,
      ankiId: ankiId ?? this.ankiId,
      name: name ?? this.name,
      desiredRetention: desiredRetention ?? this.desiredRetention,
      fsrsWeights: fsrsWeights ?? this.fsrsWeights,
      newPerDay: newPerDay ?? this.newPerDay,
      reviewsPerDay: reviewsPerDay ?? this.reviewsPerDay,
      maxIntervalDays: maxIntervalDays ?? this.maxIntervalDays,
      learningStepsMinutes: learningStepsMinutes ?? this.learningStepsMinutes,
      relearningStepsMinutes:
          relearningStepsMinutes ?? this.relearningStepsMinutes,
      enabled: enabled ?? this.enabled,
      randomOrder: randomOrder ?? this.randomOrder,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ankiId.present) {
      map['anki_id'] = Variable<int>(ankiId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (desiredRetention.present) {
      map['desired_retention'] = Variable<double>(desiredRetention.value);
    }
    if (fsrsWeights.present) {
      map['fsrs_weights'] = Variable<String>(fsrsWeights.value);
    }
    if (newPerDay.present) {
      map['new_per_day'] = Variable<int>(newPerDay.value);
    }
    if (reviewsPerDay.present) {
      map['reviews_per_day'] = Variable<int>(reviewsPerDay.value);
    }
    if (maxIntervalDays.present) {
      map['max_interval_days'] = Variable<int>(maxIntervalDays.value);
    }
    if (learningStepsMinutes.present) {
      map['learning_steps_minutes'] = Variable<String>(
        learningStepsMinutes.value,
      );
    }
    if (relearningStepsMinutes.present) {
      map['relearning_steps_minutes'] = Variable<String>(
        relearningStepsMinutes.value,
      );
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (randomOrder.present) {
      map['random_order'] = Variable<bool>(randomOrder.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('ankiId: $ankiId, ')
          ..write('name: $name, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('fsrsWeights: $fsrsWeights, ')
          ..write('newPerDay: $newPerDay, ')
          ..write('reviewsPerDay: $reviewsPerDay, ')
          ..write('maxIntervalDays: $maxIntervalDays, ')
          ..write('learningStepsMinutes: $learningStepsMinutes, ')
          ..write('relearningStepsMinutes: $relearningStepsMinutes, ')
          ..write('enabled: $enabled, ')
          ..write('randomOrder: $randomOrder')
          ..write(')'))
        .toString();
  }
}

class $NoteTypesTable extends NoteTypes
    with TableInfo<$NoteTypesTable, NoteTypeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoteTypesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _ankiIdMeta = const VerificationMeta('ankiId');
  @override
  late final GeneratedColumn<int> ankiId = GeneratedColumn<int>(
    'anki_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _cssMeta = const VerificationMeta('css');
  @override
  late final GeneratedColumn<String> css = GeneratedColumn<String>(
    'css',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _fieldsJsonMeta = const VerificationMeta(
    'fieldsJson',
  );
  @override
  late final GeneratedColumn<String> fieldsJson = GeneratedColumn<String>(
    'fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templatesJsonMeta = const VerificationMeta(
    'templatesJson',
  );
  @override
  late final GeneratedColumn<String> templatesJson = GeneratedColumn<String>(
    'templates_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ankiId,
    name,
    css,
    fieldsJson,
    templatesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'note_types';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteTypeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('anki_id')) {
      context.handle(
        _ankiIdMeta,
        ankiId.isAcceptableOrUnknown(data['anki_id']!, _ankiIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ankiIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('css')) {
      context.handle(
        _cssMeta,
        css.isAcceptableOrUnknown(data['css']!, _cssMeta),
      );
    }
    if (data.containsKey('fields_json')) {
      context.handle(
        _fieldsJsonMeta,
        fieldsJson.isAcceptableOrUnknown(data['fields_json']!, _fieldsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsJsonMeta);
    }
    if (data.containsKey('templates_json')) {
      context.handle(
        _templatesJsonMeta,
        templatesJson.isAcceptableOrUnknown(
          data['templates_json']!,
          _templatesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templatesJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteTypeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteTypeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      ankiId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anki_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      css: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}css'],
      )!,
      fieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields_json'],
      )!,
      templatesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}templates_json'],
      )!,
    );
  }

  @override
  $NoteTypesTable createAlias(String alias) {
    return $NoteTypesTable(attachedDatabase, alias);
  }
}

class NoteTypeRow extends DataClass implements Insertable<NoteTypeRow> {
  final int id;
  final int ankiId;
  final String name;
  final String css;
  final String fieldsJson;
  final String templatesJson;
  const NoteTypeRow({
    required this.id,
    required this.ankiId,
    required this.name,
    required this.css,
    required this.fieldsJson,
    required this.templatesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['anki_id'] = Variable<int>(ankiId);
    map['name'] = Variable<String>(name);
    map['css'] = Variable<String>(css);
    map['fields_json'] = Variable<String>(fieldsJson);
    map['templates_json'] = Variable<String>(templatesJson);
    return map;
  }

  NoteTypesCompanion toCompanion(bool nullToAbsent) {
    return NoteTypesCompanion(
      id: Value(id),
      ankiId: Value(ankiId),
      name: Value(name),
      css: Value(css),
      fieldsJson: Value(fieldsJson),
      templatesJson: Value(templatesJson),
    );
  }

  factory NoteTypeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteTypeRow(
      id: serializer.fromJson<int>(json['id']),
      ankiId: serializer.fromJson<int>(json['ankiId']),
      name: serializer.fromJson<String>(json['name']),
      css: serializer.fromJson<String>(json['css']),
      fieldsJson: serializer.fromJson<String>(json['fieldsJson']),
      templatesJson: serializer.fromJson<String>(json['templatesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'ankiId': serializer.toJson<int>(ankiId),
      'name': serializer.toJson<String>(name),
      'css': serializer.toJson<String>(css),
      'fieldsJson': serializer.toJson<String>(fieldsJson),
      'templatesJson': serializer.toJson<String>(templatesJson),
    };
  }

  NoteTypeRow copyWith({
    int? id,
    int? ankiId,
    String? name,
    String? css,
    String? fieldsJson,
    String? templatesJson,
  }) => NoteTypeRow(
    id: id ?? this.id,
    ankiId: ankiId ?? this.ankiId,
    name: name ?? this.name,
    css: css ?? this.css,
    fieldsJson: fieldsJson ?? this.fieldsJson,
    templatesJson: templatesJson ?? this.templatesJson,
  );
  NoteTypeRow copyWithCompanion(NoteTypesCompanion data) {
    return NoteTypeRow(
      id: data.id.present ? data.id.value : this.id,
      ankiId: data.ankiId.present ? data.ankiId.value : this.ankiId,
      name: data.name.present ? data.name.value : this.name,
      css: data.css.present ? data.css.value : this.css,
      fieldsJson: data.fieldsJson.present
          ? data.fieldsJson.value
          : this.fieldsJson,
      templatesJson: data.templatesJson.present
          ? data.templatesJson.value
          : this.templatesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteTypeRow(')
          ..write('id: $id, ')
          ..write('ankiId: $ankiId, ')
          ..write('name: $name, ')
          ..write('css: $css, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('templatesJson: $templatesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ankiId, name, css, fieldsJson, templatesJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteTypeRow &&
          other.id == this.id &&
          other.ankiId == this.ankiId &&
          other.name == this.name &&
          other.css == this.css &&
          other.fieldsJson == this.fieldsJson &&
          other.templatesJson == this.templatesJson);
}

class NoteTypesCompanion extends UpdateCompanion<NoteTypeRow> {
  final Value<int> id;
  final Value<int> ankiId;
  final Value<String> name;
  final Value<String> css;
  final Value<String> fieldsJson;
  final Value<String> templatesJson;
  const NoteTypesCompanion({
    this.id = const Value.absent(),
    this.ankiId = const Value.absent(),
    this.name = const Value.absent(),
    this.css = const Value.absent(),
    this.fieldsJson = const Value.absent(),
    this.templatesJson = const Value.absent(),
  });
  NoteTypesCompanion.insert({
    this.id = const Value.absent(),
    required int ankiId,
    required String name,
    this.css = const Value.absent(),
    required String fieldsJson,
    required String templatesJson,
  }) : ankiId = Value(ankiId),
       name = Value(name),
       fieldsJson = Value(fieldsJson),
       templatesJson = Value(templatesJson);
  static Insertable<NoteTypeRow> custom({
    Expression<int>? id,
    Expression<int>? ankiId,
    Expression<String>? name,
    Expression<String>? css,
    Expression<String>? fieldsJson,
    Expression<String>? templatesJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ankiId != null) 'anki_id': ankiId,
      if (name != null) 'name': name,
      if (css != null) 'css': css,
      if (fieldsJson != null) 'fields_json': fieldsJson,
      if (templatesJson != null) 'templates_json': templatesJson,
    });
  }

  NoteTypesCompanion copyWith({
    Value<int>? id,
    Value<int>? ankiId,
    Value<String>? name,
    Value<String>? css,
    Value<String>? fieldsJson,
    Value<String>? templatesJson,
  }) {
    return NoteTypesCompanion(
      id: id ?? this.id,
      ankiId: ankiId ?? this.ankiId,
      name: name ?? this.name,
      css: css ?? this.css,
      fieldsJson: fieldsJson ?? this.fieldsJson,
      templatesJson: templatesJson ?? this.templatesJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (ankiId.present) {
      map['anki_id'] = Variable<int>(ankiId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (css.present) {
      map['css'] = Variable<String>(css.value);
    }
    if (fieldsJson.present) {
      map['fields_json'] = Variable<String>(fieldsJson.value);
    }
    if (templatesJson.present) {
      map['templates_json'] = Variable<String>(templatesJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoteTypesCompanion(')
          ..write('id: $id, ')
          ..write('ankiId: $ankiId, ')
          ..write('name: $name, ')
          ..write('css: $css, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('templatesJson: $templatesJson')
          ..write(')'))
        .toString();
  }
}

class $NotesTable extends Notes with TableInfo<$NotesTable, NoteRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _guidMeta = const VerificationMeta('guid');
  @override
  late final GeneratedColumn<String> guid = GeneratedColumn<String>(
    'guid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _noteTypeIdMeta = const VerificationMeta(
    'noteTypeId',
  );
  @override
  late final GeneratedColumn<int> noteTypeId = GeneratedColumn<int>(
    'note_type_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldsJsonMeta = const VerificationMeta(
    'fieldsJson',
  );
  @override
  late final GeneratedColumn<String> fieldsJson = GeneratedColumn<String>(
    'fields_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tagsMeta = const VerificationMeta('tags');
  @override
  late final GeneratedColumn<String> tags = GeneratedColumn<String>(
    'tags',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guid,
    noteTypeId,
    fieldsJson,
    tags,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<NoteRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('guid')) {
      context.handle(
        _guidMeta,
        guid.isAcceptableOrUnknown(data['guid']!, _guidMeta),
      );
    } else if (isInserting) {
      context.missing(_guidMeta);
    }
    if (data.containsKey('note_type_id')) {
      context.handle(
        _noteTypeIdMeta,
        noteTypeId.isAcceptableOrUnknown(
          data['note_type_id']!,
          _noteTypeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_noteTypeIdMeta);
    }
    if (data.containsKey('fields_json')) {
      context.handle(
        _fieldsJsonMeta,
        fieldsJson.isAcceptableOrUnknown(data['fields_json']!, _fieldsJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsJsonMeta);
    }
    if (data.containsKey('tags')) {
      context.handle(
        _tagsMeta,
        tags.isAcceptableOrUnknown(data['tags']!, _tagsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NoteRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NoteRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      guid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}guid'],
      )!,
      noteTypeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_type_id'],
      )!,
      fieldsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields_json'],
      )!,
      tags: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tags'],
      )!,
    );
  }

  @override
  $NotesTable createAlias(String alias) {
    return $NotesTable(attachedDatabase, alias);
  }
}

class NoteRow extends DataClass implements Insertable<NoteRow> {
  final int id;
  final String guid;
  final int noteTypeId;
  final String fieldsJson;
  final String tags;
  const NoteRow({
    required this.id,
    required this.guid,
    required this.noteTypeId,
    required this.fieldsJson,
    required this.tags,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['guid'] = Variable<String>(guid);
    map['note_type_id'] = Variable<int>(noteTypeId);
    map['fields_json'] = Variable<String>(fieldsJson);
    map['tags'] = Variable<String>(tags);
    return map;
  }

  NotesCompanion toCompanion(bool nullToAbsent) {
    return NotesCompanion(
      id: Value(id),
      guid: Value(guid),
      noteTypeId: Value(noteTypeId),
      fieldsJson: Value(fieldsJson),
      tags: Value(tags),
    );
  }

  factory NoteRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NoteRow(
      id: serializer.fromJson<int>(json['id']),
      guid: serializer.fromJson<String>(json['guid']),
      noteTypeId: serializer.fromJson<int>(json['noteTypeId']),
      fieldsJson: serializer.fromJson<String>(json['fieldsJson']),
      tags: serializer.fromJson<String>(json['tags']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'guid': serializer.toJson<String>(guid),
      'noteTypeId': serializer.toJson<int>(noteTypeId),
      'fieldsJson': serializer.toJson<String>(fieldsJson),
      'tags': serializer.toJson<String>(tags),
    };
  }

  NoteRow copyWith({
    int? id,
    String? guid,
    int? noteTypeId,
    String? fieldsJson,
    String? tags,
  }) => NoteRow(
    id: id ?? this.id,
    guid: guid ?? this.guid,
    noteTypeId: noteTypeId ?? this.noteTypeId,
    fieldsJson: fieldsJson ?? this.fieldsJson,
    tags: tags ?? this.tags,
  );
  NoteRow copyWithCompanion(NotesCompanion data) {
    return NoteRow(
      id: data.id.present ? data.id.value : this.id,
      guid: data.guid.present ? data.guid.value : this.guid,
      noteTypeId: data.noteTypeId.present
          ? data.noteTypeId.value
          : this.noteTypeId,
      fieldsJson: data.fieldsJson.present
          ? data.fieldsJson.value
          : this.fieldsJson,
      tags: data.tags.present ? data.tags.value : this.tags,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NoteRow(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('noteTypeId: $noteTypeId, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('tags: $tags')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, guid, noteTypeId, fieldsJson, tags);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NoteRow &&
          other.id == this.id &&
          other.guid == this.guid &&
          other.noteTypeId == this.noteTypeId &&
          other.fieldsJson == this.fieldsJson &&
          other.tags == this.tags);
}

class NotesCompanion extends UpdateCompanion<NoteRow> {
  final Value<int> id;
  final Value<String> guid;
  final Value<int> noteTypeId;
  final Value<String> fieldsJson;
  final Value<String> tags;
  const NotesCompanion({
    this.id = const Value.absent(),
    this.guid = const Value.absent(),
    this.noteTypeId = const Value.absent(),
    this.fieldsJson = const Value.absent(),
    this.tags = const Value.absent(),
  });
  NotesCompanion.insert({
    this.id = const Value.absent(),
    required String guid,
    required int noteTypeId,
    required String fieldsJson,
    this.tags = const Value.absent(),
  }) : guid = Value(guid),
       noteTypeId = Value(noteTypeId),
       fieldsJson = Value(fieldsJson);
  static Insertable<NoteRow> custom({
    Expression<int>? id,
    Expression<String>? guid,
    Expression<int>? noteTypeId,
    Expression<String>? fieldsJson,
    Expression<String>? tags,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guid != null) 'guid': guid,
      if (noteTypeId != null) 'note_type_id': noteTypeId,
      if (fieldsJson != null) 'fields_json': fieldsJson,
      if (tags != null) 'tags': tags,
    });
  }

  NotesCompanion copyWith({
    Value<int>? id,
    Value<String>? guid,
    Value<int>? noteTypeId,
    Value<String>? fieldsJson,
    Value<String>? tags,
  }) {
    return NotesCompanion(
      id: id ?? this.id,
      guid: guid ?? this.guid,
      noteTypeId: noteTypeId ?? this.noteTypeId,
      fieldsJson: fieldsJson ?? this.fieldsJson,
      tags: tags ?? this.tags,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (guid.present) {
      map['guid'] = Variable<String>(guid.value);
    }
    if (noteTypeId.present) {
      map['note_type_id'] = Variable<int>(noteTypeId.value);
    }
    if (fieldsJson.present) {
      map['fields_json'] = Variable<String>(fieldsJson.value);
    }
    if (tags.present) {
      map['tags'] = Variable<String>(tags.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotesCompanion(')
          ..write('id: $id, ')
          ..write('guid: $guid, ')
          ..write('noteTypeId: $noteTypeId, ')
          ..write('fieldsJson: $fieldsJson, ')
          ..write('tags: $tags')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _noteIdMeta = const VerificationMeta('noteId');
  @override
  late final GeneratedColumn<int> noteId = GeneratedColumn<int>(
    'note_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateOrdMeta = const VerificationMeta(
    'templateOrd',
  );
  @override
  late final GeneratedColumn<int> templateOrd = GeneratedColumn<int>(
    'template_ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phaseMeta = const VerificationMeta('phase');
  @override
  late final GeneratedColumn<String> phase = GeneratedColumn<String>(
    'phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueMillisMeta = const VerificationMeta(
    'dueMillis',
  );
  @override
  late final GeneratedColumn<int> dueMillis = GeneratedColumn<int>(
    'due_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewMillisMeta = const VerificationMeta(
    'lastReviewMillis',
  );
  @override
  late final GeneratedColumn<int> lastReviewMillis = GeneratedColumn<int>(
    'last_review_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _newPositionMeta = const VerificationMeta(
    'newPosition',
  );
  @override
  late final GeneratedColumn<int> newPosition = GeneratedColumn<int>(
    'new_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _suspendedMeta = const VerificationMeta(
    'suspended',
  );
  @override
  late final GeneratedColumn<bool> suspended = GeneratedColumn<bool>(
    'suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("suspended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _buriedUntilMillisMeta = const VerificationMeta(
    'buriedUntilMillis',
  );
  @override
  late final GeneratedColumn<int> buriedUntilMillis = GeneratedColumn<int>(
    'buried_until_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduleLockedMeta = const VerificationMeta(
    'scheduleLocked',
  );
  @override
  late final GeneratedColumn<bool> scheduleLocked = GeneratedColumn<bool>(
    'schedule_locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("schedule_locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    noteId,
    deckId,
    templateOrd,
    phase,
    stability,
    difficulty,
    dueMillis,
    lastReviewMillis,
    step,
    reps,
    lapses,
    newPosition,
    suspended,
    buriedUntilMillis,
    scheduleLocked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('note_id')) {
      context.handle(
        _noteIdMeta,
        noteId.isAcceptableOrUnknown(data['note_id']!, _noteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_noteIdMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('template_ord')) {
      context.handle(
        _templateOrdMeta,
        templateOrd.isAcceptableOrUnknown(
          data['template_ord']!,
          _templateOrdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_templateOrdMeta);
    }
    if (data.containsKey('phase')) {
      context.handle(
        _phaseMeta,
        phase.isAcceptableOrUnknown(data['phase']!, _phaseMeta),
      );
    } else if (isInserting) {
      context.missing(_phaseMeta);
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('due_millis')) {
      context.handle(
        _dueMillisMeta,
        dueMillis.isAcceptableOrUnknown(data['due_millis']!, _dueMillisMeta),
      );
    } else if (isInserting) {
      context.missing(_dueMillisMeta);
    }
    if (data.containsKey('last_review_millis')) {
      context.handle(
        _lastReviewMillisMeta,
        lastReviewMillis.isAcceptableOrUnknown(
          data['last_review_millis']!,
          _lastReviewMillisMeta,
        ),
      );
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('new_position')) {
      context.handle(
        _newPositionMeta,
        newPosition.isAcceptableOrUnknown(
          data['new_position']!,
          _newPositionMeta,
        ),
      );
    }
    if (data.containsKey('suspended')) {
      context.handle(
        _suspendedMeta,
        suspended.isAcceptableOrUnknown(data['suspended']!, _suspendedMeta),
      );
    }
    if (data.containsKey('buried_until_millis')) {
      context.handle(
        _buriedUntilMillisMeta,
        buriedUntilMillis.isAcceptableOrUnknown(
          data['buried_until_millis']!,
          _buriedUntilMillisMeta,
        ),
      );
    }
    if (data.containsKey('schedule_locked')) {
      context.handle(
        _scheduleLockedMeta,
        scheduleLocked.isAcceptableOrUnknown(
          data['schedule_locked']!,
          _scheduleLockedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {noteId, templateOrd},
  ];
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      noteId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}note_id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      )!,
      templateOrd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_ord'],
      )!,
      phase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phase'],
      )!,
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      dueMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_millis'],
      )!,
      lastReviewMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_review_millis'],
      ),
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      newPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_position'],
      )!,
      suspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}suspended'],
      )!,
      buriedUntilMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}buried_until_millis'],
      ),
      scheduleLocked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}schedule_locked'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final int id;
  final int noteId;
  final int deckId;
  final int templateOrd;
  final String phase;
  final double? stability;
  final double? difficulty;
  final int dueMillis;
  final int? lastReviewMillis;
  final int step;
  final int reps;
  final int lapses;
  final int newPosition;
  final bool suspended;
  final int? buriedUntilMillis;
  final bool scheduleLocked;
  const CardRow({
    required this.id,
    required this.noteId,
    required this.deckId,
    required this.templateOrd,
    required this.phase,
    this.stability,
    this.difficulty,
    required this.dueMillis,
    this.lastReviewMillis,
    required this.step,
    required this.reps,
    required this.lapses,
    required this.newPosition,
    required this.suspended,
    this.buriedUntilMillis,
    required this.scheduleLocked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['note_id'] = Variable<int>(noteId);
    map['deck_id'] = Variable<int>(deckId);
    map['template_ord'] = Variable<int>(templateOrd);
    map['phase'] = Variable<String>(phase);
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    map['due_millis'] = Variable<int>(dueMillis);
    if (!nullToAbsent || lastReviewMillis != null) {
      map['last_review_millis'] = Variable<int>(lastReviewMillis);
    }
    map['step'] = Variable<int>(step);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    map['new_position'] = Variable<int>(newPosition);
    map['suspended'] = Variable<bool>(suspended);
    if (!nullToAbsent || buriedUntilMillis != null) {
      map['buried_until_millis'] = Variable<int>(buriedUntilMillis);
    }
    map['schedule_locked'] = Variable<bool>(scheduleLocked);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      noteId: Value(noteId),
      deckId: Value(deckId),
      templateOrd: Value(templateOrd),
      phase: Value(phase),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      dueMillis: Value(dueMillis),
      lastReviewMillis: lastReviewMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewMillis),
      step: Value(step),
      reps: Value(reps),
      lapses: Value(lapses),
      newPosition: Value(newPosition),
      suspended: Value(suspended),
      buriedUntilMillis: buriedUntilMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(buriedUntilMillis),
      scheduleLocked: Value(scheduleLocked),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<int>(json['id']),
      noteId: serializer.fromJson<int>(json['noteId']),
      deckId: serializer.fromJson<int>(json['deckId']),
      templateOrd: serializer.fromJson<int>(json['templateOrd']),
      phase: serializer.fromJson<String>(json['phase']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      dueMillis: serializer.fromJson<int>(json['dueMillis']),
      lastReviewMillis: serializer.fromJson<int?>(json['lastReviewMillis']),
      step: serializer.fromJson<int>(json['step']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
      newPosition: serializer.fromJson<int>(json['newPosition']),
      suspended: serializer.fromJson<bool>(json['suspended']),
      buriedUntilMillis: serializer.fromJson<int?>(json['buriedUntilMillis']),
      scheduleLocked: serializer.fromJson<bool>(json['scheduleLocked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'noteId': serializer.toJson<int>(noteId),
      'deckId': serializer.toJson<int>(deckId),
      'templateOrd': serializer.toJson<int>(templateOrd),
      'phase': serializer.toJson<String>(phase),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'dueMillis': serializer.toJson<int>(dueMillis),
      'lastReviewMillis': serializer.toJson<int?>(lastReviewMillis),
      'step': serializer.toJson<int>(step),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
      'newPosition': serializer.toJson<int>(newPosition),
      'suspended': serializer.toJson<bool>(suspended),
      'buriedUntilMillis': serializer.toJson<int?>(buriedUntilMillis),
      'scheduleLocked': serializer.toJson<bool>(scheduleLocked),
    };
  }

  CardRow copyWith({
    int? id,
    int? noteId,
    int? deckId,
    int? templateOrd,
    String? phase,
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    int? dueMillis,
    Value<int?> lastReviewMillis = const Value.absent(),
    int? step,
    int? reps,
    int? lapses,
    int? newPosition,
    bool? suspended,
    Value<int?> buriedUntilMillis = const Value.absent(),
    bool? scheduleLocked,
  }) => CardRow(
    id: id ?? this.id,
    noteId: noteId ?? this.noteId,
    deckId: deckId ?? this.deckId,
    templateOrd: templateOrd ?? this.templateOrd,
    phase: phase ?? this.phase,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    dueMillis: dueMillis ?? this.dueMillis,
    lastReviewMillis: lastReviewMillis.present
        ? lastReviewMillis.value
        : this.lastReviewMillis,
    step: step ?? this.step,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
    newPosition: newPosition ?? this.newPosition,
    suspended: suspended ?? this.suspended,
    buriedUntilMillis: buriedUntilMillis.present
        ? buriedUntilMillis.value
        : this.buriedUntilMillis,
    scheduleLocked: scheduleLocked ?? this.scheduleLocked,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      noteId: data.noteId.present ? data.noteId.value : this.noteId,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      templateOrd: data.templateOrd.present
          ? data.templateOrd.value
          : this.templateOrd,
      phase: data.phase.present ? data.phase.value : this.phase,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      dueMillis: data.dueMillis.present ? data.dueMillis.value : this.dueMillis,
      lastReviewMillis: data.lastReviewMillis.present
          ? data.lastReviewMillis.value
          : this.lastReviewMillis,
      step: data.step.present ? data.step.value : this.step,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      newPosition: data.newPosition.present
          ? data.newPosition.value
          : this.newPosition,
      suspended: data.suspended.present ? data.suspended.value : this.suspended,
      buriedUntilMillis: data.buriedUntilMillis.present
          ? data.buriedUntilMillis.value
          : this.buriedUntilMillis,
      scheduleLocked: data.scheduleLocked.present
          ? data.scheduleLocked.value
          : this.scheduleLocked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('deckId: $deckId, ')
          ..write('templateOrd: $templateOrd, ')
          ..write('phase: $phase, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueMillis: $dueMillis, ')
          ..write('lastReviewMillis: $lastReviewMillis, ')
          ..write('step: $step, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('newPosition: $newPosition, ')
          ..write('suspended: $suspended, ')
          ..write('buriedUntilMillis: $buriedUntilMillis, ')
          ..write('scheduleLocked: $scheduleLocked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    noteId,
    deckId,
    templateOrd,
    phase,
    stability,
    difficulty,
    dueMillis,
    lastReviewMillis,
    step,
    reps,
    lapses,
    newPosition,
    suspended,
    buriedUntilMillis,
    scheduleLocked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.noteId == this.noteId &&
          other.deckId == this.deckId &&
          other.templateOrd == this.templateOrd &&
          other.phase == this.phase &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.dueMillis == this.dueMillis &&
          other.lastReviewMillis == this.lastReviewMillis &&
          other.step == this.step &&
          other.reps == this.reps &&
          other.lapses == this.lapses &&
          other.newPosition == this.newPosition &&
          other.suspended == this.suspended &&
          other.buriedUntilMillis == this.buriedUntilMillis &&
          other.scheduleLocked == this.scheduleLocked);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<int> id;
  final Value<int> noteId;
  final Value<int> deckId;
  final Value<int> templateOrd;
  final Value<String> phase;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<int> dueMillis;
  final Value<int?> lastReviewMillis;
  final Value<int> step;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int> newPosition;
  final Value<bool> suspended;
  final Value<int?> buriedUntilMillis;
  final Value<bool> scheduleLocked;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.noteId = const Value.absent(),
    this.deckId = const Value.absent(),
    this.templateOrd = const Value.absent(),
    this.phase = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.dueMillis = const Value.absent(),
    this.lastReviewMillis = const Value.absent(),
    this.step = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.newPosition = const Value.absent(),
    this.suspended = const Value.absent(),
    this.buriedUntilMillis = const Value.absent(),
    this.scheduleLocked = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    required int noteId,
    required int deckId,
    required int templateOrd,
    required String phase,
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    required int dueMillis,
    this.lastReviewMillis = const Value.absent(),
    this.step = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.newPosition = const Value.absent(),
    this.suspended = const Value.absent(),
    this.buriedUntilMillis = const Value.absent(),
    this.scheduleLocked = const Value.absent(),
  }) : noteId = Value(noteId),
       deckId = Value(deckId),
       templateOrd = Value(templateOrd),
       phase = Value(phase),
       dueMillis = Value(dueMillis);
  static Insertable<CardRow> custom({
    Expression<int>? id,
    Expression<int>? noteId,
    Expression<int>? deckId,
    Expression<int>? templateOrd,
    Expression<String>? phase,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? dueMillis,
    Expression<int>? lastReviewMillis,
    Expression<int>? step,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? newPosition,
    Expression<bool>? suspended,
    Expression<int>? buriedUntilMillis,
    Expression<bool>? scheduleLocked,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (noteId != null) 'note_id': noteId,
      if (deckId != null) 'deck_id': deckId,
      if (templateOrd != null) 'template_ord': templateOrd,
      if (phase != null) 'phase': phase,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (dueMillis != null) 'due_millis': dueMillis,
      if (lastReviewMillis != null) 'last_review_millis': lastReviewMillis,
      if (step != null) 'step': step,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (newPosition != null) 'new_position': newPosition,
      if (suspended != null) 'suspended': suspended,
      if (buriedUntilMillis != null) 'buried_until_millis': buriedUntilMillis,
      if (scheduleLocked != null) 'schedule_locked': scheduleLocked,
    });
  }

  CardsCompanion copyWith({
    Value<int>? id,
    Value<int>? noteId,
    Value<int>? deckId,
    Value<int>? templateOrd,
    Value<String>? phase,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<int>? dueMillis,
    Value<int?>? lastReviewMillis,
    Value<int>? step,
    Value<int>? reps,
    Value<int>? lapses,
    Value<int>? newPosition,
    Value<bool>? suspended,
    Value<int?>? buriedUntilMillis,
    Value<bool>? scheduleLocked,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      noteId: noteId ?? this.noteId,
      deckId: deckId ?? this.deckId,
      templateOrd: templateOrd ?? this.templateOrd,
      phase: phase ?? this.phase,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      dueMillis: dueMillis ?? this.dueMillis,
      lastReviewMillis: lastReviewMillis ?? this.lastReviewMillis,
      step: step ?? this.step,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      newPosition: newPosition ?? this.newPosition,
      suspended: suspended ?? this.suspended,
      buriedUntilMillis: buriedUntilMillis ?? this.buriedUntilMillis,
      scheduleLocked: scheduleLocked ?? this.scheduleLocked,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (noteId.present) {
      map['note_id'] = Variable<int>(noteId.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (templateOrd.present) {
      map['template_ord'] = Variable<int>(templateOrd.value);
    }
    if (phase.present) {
      map['phase'] = Variable<String>(phase.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (dueMillis.present) {
      map['due_millis'] = Variable<int>(dueMillis.value);
    }
    if (lastReviewMillis.present) {
      map['last_review_millis'] = Variable<int>(lastReviewMillis.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (newPosition.present) {
      map['new_position'] = Variable<int>(newPosition.value);
    }
    if (suspended.present) {
      map['suspended'] = Variable<bool>(suspended.value);
    }
    if (buriedUntilMillis.present) {
      map['buried_until_millis'] = Variable<int>(buriedUntilMillis.value);
    }
    if (scheduleLocked.present) {
      map['schedule_locked'] = Variable<bool>(scheduleLocked.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('noteId: $noteId, ')
          ..write('deckId: $deckId, ')
          ..write('templateOrd: $templateOrd, ')
          ..write('phase: $phase, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('dueMillis: $dueMillis, ')
          ..write('lastReviewMillis: $lastReviewMillis, ')
          ..write('step: $step, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('newPosition: $newPosition, ')
          ..write('suspended: $suspended, ')
          ..write('buriedUntilMillis: $buriedUntilMillis, ')
          ..write('scheduleLocked: $scheduleLocked')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewedAtMillisMeta = const VerificationMeta(
    'reviewedAtMillis',
  );
  @override
  late final GeneratedColumn<int> reviewedAtMillis = GeneratedColumn<int>(
    'reviewed_at_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _introducedNewMeta = const VerificationMeta(
    'introducedNew',
  );
  @override
  late final GeneratedColumn<bool> introducedNew = GeneratedColumn<bool>(
    'introduced_new',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("introduced_new" IN (0, 1))',
    ),
  );
  static const VerificationMeta _countedReviewMeta = const VerificationMeta(
    'countedReview',
  );
  @override
  late final GeneratedColumn<bool> countedReview = GeneratedColumn<bool>(
    'counted_review',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("counted_review" IN (0, 1))',
    ),
  );
  static const VerificationMeta _previousPhaseMeta = const VerificationMeta(
    'previousPhase',
  );
  @override
  late final GeneratedColumn<String> previousPhase = GeneratedColumn<String>(
    'previous_phase',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousStabilityMeta = const VerificationMeta(
    'previousStability',
  );
  @override
  late final GeneratedColumn<double> previousStability =
      GeneratedColumn<double>(
        'previous_stability',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousDifficultyMeta =
      const VerificationMeta('previousDifficulty');
  @override
  late final GeneratedColumn<double> previousDifficulty =
      GeneratedColumn<double>(
        'previous_difficulty',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousDueMillisMeta = const VerificationMeta(
    'previousDueMillis',
  );
  @override
  late final GeneratedColumn<int> previousDueMillis = GeneratedColumn<int>(
    'previous_due_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousLastReviewMillisMeta =
      const VerificationMeta('previousLastReviewMillis');
  @override
  late final GeneratedColumn<int> previousLastReviewMillis =
      GeneratedColumn<int>(
        'previous_last_review_millis',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousStepMeta = const VerificationMeta(
    'previousStep',
  );
  @override
  late final GeneratedColumn<int> previousStep = GeneratedColumn<int>(
    'previous_step',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousRepsMeta = const VerificationMeta(
    'previousReps',
  );
  @override
  late final GeneratedColumn<int> previousReps = GeneratedColumn<int>(
    'previous_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousLapsesMeta = const VerificationMeta(
    'previousLapses',
  );
  @override
  late final GeneratedColumn<int> previousLapses = GeneratedColumn<int>(
    'previous_lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousNewPositionMeta =
      const VerificationMeta('previousNewPosition');
  @override
  late final GeneratedColumn<int> previousNewPosition = GeneratedColumn<int>(
    'previous_new_position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousSuspendedMeta = const VerificationMeta(
    'previousSuspended',
  );
  @override
  late final GeneratedColumn<bool> previousSuspended = GeneratedColumn<bool>(
    'previous_suspended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("previous_suspended" IN (0, 1))',
    ),
  );
  static const VerificationMeta _previousBuriedUntilMillisMeta =
      const VerificationMeta('previousBuriedUntilMillis');
  @override
  late final GeneratedColumn<int> previousBuriedUntilMillis =
      GeneratedColumn<int>(
        'previous_buried_until_millis',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    deckId,
    rating,
    reviewedAtMillis,
    introducedNew,
    countedReview,
    previousPhase,
    previousStability,
    previousDifficulty,
    previousDueMillis,
    previousLastReviewMillis,
    previousStep,
    previousReps,
    previousLapses,
    previousNewPosition,
    previousSuspended,
    previousBuriedUntilMillis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
    }
    if (data.containsKey('reviewed_at_millis')) {
      context.handle(
        _reviewedAtMillisMeta,
        reviewedAtMillis.isAcceptableOrUnknown(
          data['reviewed_at_millis']!,
          _reviewedAtMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMillisMeta);
    }
    if (data.containsKey('introduced_new')) {
      context.handle(
        _introducedNewMeta,
        introducedNew.isAcceptableOrUnknown(
          data['introduced_new']!,
          _introducedNewMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_introducedNewMeta);
    }
    if (data.containsKey('counted_review')) {
      context.handle(
        _countedReviewMeta,
        countedReview.isAcceptableOrUnknown(
          data['counted_review']!,
          _countedReviewMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countedReviewMeta);
    }
    if (data.containsKey('previous_phase')) {
      context.handle(
        _previousPhaseMeta,
        previousPhase.isAcceptableOrUnknown(
          data['previous_phase']!,
          _previousPhaseMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousPhaseMeta);
    }
    if (data.containsKey('previous_stability')) {
      context.handle(
        _previousStabilityMeta,
        previousStability.isAcceptableOrUnknown(
          data['previous_stability']!,
          _previousStabilityMeta,
        ),
      );
    }
    if (data.containsKey('previous_difficulty')) {
      context.handle(
        _previousDifficultyMeta,
        previousDifficulty.isAcceptableOrUnknown(
          data['previous_difficulty']!,
          _previousDifficultyMeta,
        ),
      );
    }
    if (data.containsKey('previous_due_millis')) {
      context.handle(
        _previousDueMillisMeta,
        previousDueMillis.isAcceptableOrUnknown(
          data['previous_due_millis']!,
          _previousDueMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousDueMillisMeta);
    }
    if (data.containsKey('previous_last_review_millis')) {
      context.handle(
        _previousLastReviewMillisMeta,
        previousLastReviewMillis.isAcceptableOrUnknown(
          data['previous_last_review_millis']!,
          _previousLastReviewMillisMeta,
        ),
      );
    }
    if (data.containsKey('previous_step')) {
      context.handle(
        _previousStepMeta,
        previousStep.isAcceptableOrUnknown(
          data['previous_step']!,
          _previousStepMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousStepMeta);
    }
    if (data.containsKey('previous_reps')) {
      context.handle(
        _previousRepsMeta,
        previousReps.isAcceptableOrUnknown(
          data['previous_reps']!,
          _previousRepsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousRepsMeta);
    }
    if (data.containsKey('previous_lapses')) {
      context.handle(
        _previousLapsesMeta,
        previousLapses.isAcceptableOrUnknown(
          data['previous_lapses']!,
          _previousLapsesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousLapsesMeta);
    }
    if (data.containsKey('previous_new_position')) {
      context.handle(
        _previousNewPositionMeta,
        previousNewPosition.isAcceptableOrUnknown(
          data['previous_new_position']!,
          _previousNewPositionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousNewPositionMeta);
    }
    if (data.containsKey('previous_suspended')) {
      context.handle(
        _previousSuspendedMeta,
        previousSuspended.isAcceptableOrUnknown(
          data['previous_suspended']!,
          _previousSuspendedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousSuspendedMeta);
    }
    if (data.containsKey('previous_buried_until_millis')) {
      context.handle(
        _previousBuriedUntilMillisMeta,
        previousBuriedUntilMillis.isAcceptableOrUnknown(
          data['previous_buried_until_millis']!,
          _previousBuriedUntilMillisMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      reviewedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reviewed_at_millis'],
      )!,
      introducedNew: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}introduced_new'],
      )!,
      countedReview: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}counted_review'],
      )!,
      previousPhase: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}previous_phase'],
      )!,
      previousStability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}previous_stability'],
      ),
      previousDifficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}previous_difficulty'],
      ),
      previousDueMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_due_millis'],
      )!,
      previousLastReviewMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_last_review_millis'],
      ),
      previousStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_step'],
      )!,
      previousReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_reps'],
      )!,
      previousLapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_lapses'],
      )!,
      previousNewPosition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_new_position'],
      )!,
      previousSuspended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}previous_suspended'],
      )!,
      previousBuriedUntilMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_buried_until_millis'],
      ),
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final int id;
  final int cardId;
  final int deckId;
  final int rating;
  final int reviewedAtMillis;
  final bool introducedNew;
  final bool countedReview;
  final String previousPhase;
  final double? previousStability;
  final double? previousDifficulty;
  final int previousDueMillis;
  final int? previousLastReviewMillis;
  final int previousStep;
  final int previousReps;
  final int previousLapses;
  final int previousNewPosition;
  final bool previousSuspended;
  final int? previousBuriedUntilMillis;
  const ReviewLogRow({
    required this.id,
    required this.cardId,
    required this.deckId,
    required this.rating,
    required this.reviewedAtMillis,
    required this.introducedNew,
    required this.countedReview,
    required this.previousPhase,
    this.previousStability,
    this.previousDifficulty,
    required this.previousDueMillis,
    this.previousLastReviewMillis,
    required this.previousStep,
    required this.previousReps,
    required this.previousLapses,
    required this.previousNewPosition,
    required this.previousSuspended,
    this.previousBuriedUntilMillis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    map['deck_id'] = Variable<int>(deckId);
    map['rating'] = Variable<int>(rating);
    map['reviewed_at_millis'] = Variable<int>(reviewedAtMillis);
    map['introduced_new'] = Variable<bool>(introducedNew);
    map['counted_review'] = Variable<bool>(countedReview);
    map['previous_phase'] = Variable<String>(previousPhase);
    if (!nullToAbsent || previousStability != null) {
      map['previous_stability'] = Variable<double>(previousStability);
    }
    if (!nullToAbsent || previousDifficulty != null) {
      map['previous_difficulty'] = Variable<double>(previousDifficulty);
    }
    map['previous_due_millis'] = Variable<int>(previousDueMillis);
    if (!nullToAbsent || previousLastReviewMillis != null) {
      map['previous_last_review_millis'] = Variable<int>(
        previousLastReviewMillis,
      );
    }
    map['previous_step'] = Variable<int>(previousStep);
    map['previous_reps'] = Variable<int>(previousReps);
    map['previous_lapses'] = Variable<int>(previousLapses);
    map['previous_new_position'] = Variable<int>(previousNewPosition);
    map['previous_suspended'] = Variable<bool>(previousSuspended);
    if (!nullToAbsent || previousBuriedUntilMillis != null) {
      map['previous_buried_until_millis'] = Variable<int>(
        previousBuriedUntilMillis,
      );
    }
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      deckId: Value(deckId),
      rating: Value(rating),
      reviewedAtMillis: Value(reviewedAtMillis),
      introducedNew: Value(introducedNew),
      countedReview: Value(countedReview),
      previousPhase: Value(previousPhase),
      previousStability: previousStability == null && nullToAbsent
          ? const Value.absent()
          : Value(previousStability),
      previousDifficulty: previousDifficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(previousDifficulty),
      previousDueMillis: Value(previousDueMillis),
      previousLastReviewMillis: previousLastReviewMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(previousLastReviewMillis),
      previousStep: Value(previousStep),
      previousReps: Value(previousReps),
      previousLapses: Value(previousLapses),
      previousNewPosition: Value(previousNewPosition),
      previousSuspended: Value(previousSuspended),
      previousBuriedUntilMillis:
          previousBuriedUntilMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(previousBuriedUntilMillis),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      deckId: serializer.fromJson<int>(json['deckId']),
      rating: serializer.fromJson<int>(json['rating']),
      reviewedAtMillis: serializer.fromJson<int>(json['reviewedAtMillis']),
      introducedNew: serializer.fromJson<bool>(json['introducedNew']),
      countedReview: serializer.fromJson<bool>(json['countedReview']),
      previousPhase: serializer.fromJson<String>(json['previousPhase']),
      previousStability: serializer.fromJson<double?>(
        json['previousStability'],
      ),
      previousDifficulty: serializer.fromJson<double?>(
        json['previousDifficulty'],
      ),
      previousDueMillis: serializer.fromJson<int>(json['previousDueMillis']),
      previousLastReviewMillis: serializer.fromJson<int?>(
        json['previousLastReviewMillis'],
      ),
      previousStep: serializer.fromJson<int>(json['previousStep']),
      previousReps: serializer.fromJson<int>(json['previousReps']),
      previousLapses: serializer.fromJson<int>(json['previousLapses']),
      previousNewPosition: serializer.fromJson<int>(
        json['previousNewPosition'],
      ),
      previousSuspended: serializer.fromJson<bool>(json['previousSuspended']),
      previousBuriedUntilMillis: serializer.fromJson<int?>(
        json['previousBuriedUntilMillis'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'deckId': serializer.toJson<int>(deckId),
      'rating': serializer.toJson<int>(rating),
      'reviewedAtMillis': serializer.toJson<int>(reviewedAtMillis),
      'introducedNew': serializer.toJson<bool>(introducedNew),
      'countedReview': serializer.toJson<bool>(countedReview),
      'previousPhase': serializer.toJson<String>(previousPhase),
      'previousStability': serializer.toJson<double?>(previousStability),
      'previousDifficulty': serializer.toJson<double?>(previousDifficulty),
      'previousDueMillis': serializer.toJson<int>(previousDueMillis),
      'previousLastReviewMillis': serializer.toJson<int?>(
        previousLastReviewMillis,
      ),
      'previousStep': serializer.toJson<int>(previousStep),
      'previousReps': serializer.toJson<int>(previousReps),
      'previousLapses': serializer.toJson<int>(previousLapses),
      'previousNewPosition': serializer.toJson<int>(previousNewPosition),
      'previousSuspended': serializer.toJson<bool>(previousSuspended),
      'previousBuriedUntilMillis': serializer.toJson<int?>(
        previousBuriedUntilMillis,
      ),
    };
  }

  ReviewLogRow copyWith({
    int? id,
    int? cardId,
    int? deckId,
    int? rating,
    int? reviewedAtMillis,
    bool? introducedNew,
    bool? countedReview,
    String? previousPhase,
    Value<double?> previousStability = const Value.absent(),
    Value<double?> previousDifficulty = const Value.absent(),
    int? previousDueMillis,
    Value<int?> previousLastReviewMillis = const Value.absent(),
    int? previousStep,
    int? previousReps,
    int? previousLapses,
    int? previousNewPosition,
    bool? previousSuspended,
    Value<int?> previousBuriedUntilMillis = const Value.absent(),
  }) => ReviewLogRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    deckId: deckId ?? this.deckId,
    rating: rating ?? this.rating,
    reviewedAtMillis: reviewedAtMillis ?? this.reviewedAtMillis,
    introducedNew: introducedNew ?? this.introducedNew,
    countedReview: countedReview ?? this.countedReview,
    previousPhase: previousPhase ?? this.previousPhase,
    previousStability: previousStability.present
        ? previousStability.value
        : this.previousStability,
    previousDifficulty: previousDifficulty.present
        ? previousDifficulty.value
        : this.previousDifficulty,
    previousDueMillis: previousDueMillis ?? this.previousDueMillis,
    previousLastReviewMillis: previousLastReviewMillis.present
        ? previousLastReviewMillis.value
        : this.previousLastReviewMillis,
    previousStep: previousStep ?? this.previousStep,
    previousReps: previousReps ?? this.previousReps,
    previousLapses: previousLapses ?? this.previousLapses,
    previousNewPosition: previousNewPosition ?? this.previousNewPosition,
    previousSuspended: previousSuspended ?? this.previousSuspended,
    previousBuriedUntilMillis: previousBuriedUntilMillis.present
        ? previousBuriedUntilMillis.value
        : this.previousBuriedUntilMillis,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      rating: data.rating.present ? data.rating.value : this.rating,
      reviewedAtMillis: data.reviewedAtMillis.present
          ? data.reviewedAtMillis.value
          : this.reviewedAtMillis,
      introducedNew: data.introducedNew.present
          ? data.introducedNew.value
          : this.introducedNew,
      countedReview: data.countedReview.present
          ? data.countedReview.value
          : this.countedReview,
      previousPhase: data.previousPhase.present
          ? data.previousPhase.value
          : this.previousPhase,
      previousStability: data.previousStability.present
          ? data.previousStability.value
          : this.previousStability,
      previousDifficulty: data.previousDifficulty.present
          ? data.previousDifficulty.value
          : this.previousDifficulty,
      previousDueMillis: data.previousDueMillis.present
          ? data.previousDueMillis.value
          : this.previousDueMillis,
      previousLastReviewMillis: data.previousLastReviewMillis.present
          ? data.previousLastReviewMillis.value
          : this.previousLastReviewMillis,
      previousStep: data.previousStep.present
          ? data.previousStep.value
          : this.previousStep,
      previousReps: data.previousReps.present
          ? data.previousReps.value
          : this.previousReps,
      previousLapses: data.previousLapses.present
          ? data.previousLapses.value
          : this.previousLapses,
      previousNewPosition: data.previousNewPosition.present
          ? data.previousNewPosition.value
          : this.previousNewPosition,
      previousSuspended: data.previousSuspended.present
          ? data.previousSuspended.value
          : this.previousSuspended,
      previousBuriedUntilMillis: data.previousBuriedUntilMillis.present
          ? data.previousBuriedUntilMillis.value
          : this.previousBuriedUntilMillis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('deckId: $deckId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAtMillis: $reviewedAtMillis, ')
          ..write('introducedNew: $introducedNew, ')
          ..write('countedReview: $countedReview, ')
          ..write('previousPhase: $previousPhase, ')
          ..write('previousStability: $previousStability, ')
          ..write('previousDifficulty: $previousDifficulty, ')
          ..write('previousDueMillis: $previousDueMillis, ')
          ..write('previousLastReviewMillis: $previousLastReviewMillis, ')
          ..write('previousStep: $previousStep, ')
          ..write('previousReps: $previousReps, ')
          ..write('previousLapses: $previousLapses, ')
          ..write('previousNewPosition: $previousNewPosition, ')
          ..write('previousSuspended: $previousSuspended, ')
          ..write('previousBuriedUntilMillis: $previousBuriedUntilMillis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    deckId,
    rating,
    reviewedAtMillis,
    introducedNew,
    countedReview,
    previousPhase,
    previousStability,
    previousDifficulty,
    previousDueMillis,
    previousLastReviewMillis,
    previousStep,
    previousReps,
    previousLapses,
    previousNewPosition,
    previousSuspended,
    previousBuriedUntilMillis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.deckId == this.deckId &&
          other.rating == this.rating &&
          other.reviewedAtMillis == this.reviewedAtMillis &&
          other.introducedNew == this.introducedNew &&
          other.countedReview == this.countedReview &&
          other.previousPhase == this.previousPhase &&
          other.previousStability == this.previousStability &&
          other.previousDifficulty == this.previousDifficulty &&
          other.previousDueMillis == this.previousDueMillis &&
          other.previousLastReviewMillis == this.previousLastReviewMillis &&
          other.previousStep == this.previousStep &&
          other.previousReps == this.previousReps &&
          other.previousLapses == this.previousLapses &&
          other.previousNewPosition == this.previousNewPosition &&
          other.previousSuspended == this.previousSuspended &&
          other.previousBuriedUntilMillis == this.previousBuriedUntilMillis);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<int> deckId;
  final Value<int> rating;
  final Value<int> reviewedAtMillis;
  final Value<bool> introducedNew;
  final Value<bool> countedReview;
  final Value<String> previousPhase;
  final Value<double?> previousStability;
  final Value<double?> previousDifficulty;
  final Value<int> previousDueMillis;
  final Value<int?> previousLastReviewMillis;
  final Value<int> previousStep;
  final Value<int> previousReps;
  final Value<int> previousLapses;
  final Value<int> previousNewPosition;
  final Value<bool> previousSuspended;
  final Value<int?> previousBuriedUntilMillis;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.deckId = const Value.absent(),
    this.rating = const Value.absent(),
    this.reviewedAtMillis = const Value.absent(),
    this.introducedNew = const Value.absent(),
    this.countedReview = const Value.absent(),
    this.previousPhase = const Value.absent(),
    this.previousStability = const Value.absent(),
    this.previousDifficulty = const Value.absent(),
    this.previousDueMillis = const Value.absent(),
    this.previousLastReviewMillis = const Value.absent(),
    this.previousStep = const Value.absent(),
    this.previousReps = const Value.absent(),
    this.previousLapses = const Value.absent(),
    this.previousNewPosition = const Value.absent(),
    this.previousSuspended = const Value.absent(),
    this.previousBuriedUntilMillis = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required int deckId,
    required int rating,
    required int reviewedAtMillis,
    required bool introducedNew,
    required bool countedReview,
    required String previousPhase,
    this.previousStability = const Value.absent(),
    this.previousDifficulty = const Value.absent(),
    required int previousDueMillis,
    this.previousLastReviewMillis = const Value.absent(),
    required int previousStep,
    required int previousReps,
    required int previousLapses,
    required int previousNewPosition,
    required bool previousSuspended,
    this.previousBuriedUntilMillis = const Value.absent(),
  }) : cardId = Value(cardId),
       deckId = Value(deckId),
       rating = Value(rating),
       reviewedAtMillis = Value(reviewedAtMillis),
       introducedNew = Value(introducedNew),
       countedReview = Value(countedReview),
       previousPhase = Value(previousPhase),
       previousDueMillis = Value(previousDueMillis),
       previousStep = Value(previousStep),
       previousReps = Value(previousReps),
       previousLapses = Value(previousLapses),
       previousNewPosition = Value(previousNewPosition),
       previousSuspended = Value(previousSuspended);
  static Insertable<ReviewLogRow> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<int>? deckId,
    Expression<int>? rating,
    Expression<int>? reviewedAtMillis,
    Expression<bool>? introducedNew,
    Expression<bool>? countedReview,
    Expression<String>? previousPhase,
    Expression<double>? previousStability,
    Expression<double>? previousDifficulty,
    Expression<int>? previousDueMillis,
    Expression<int>? previousLastReviewMillis,
    Expression<int>? previousStep,
    Expression<int>? previousReps,
    Expression<int>? previousLapses,
    Expression<int>? previousNewPosition,
    Expression<bool>? previousSuspended,
    Expression<int>? previousBuriedUntilMillis,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (deckId != null) 'deck_id': deckId,
      if (rating != null) 'rating': rating,
      if (reviewedAtMillis != null) 'reviewed_at_millis': reviewedAtMillis,
      if (introducedNew != null) 'introduced_new': introducedNew,
      if (countedReview != null) 'counted_review': countedReview,
      if (previousPhase != null) 'previous_phase': previousPhase,
      if (previousStability != null) 'previous_stability': previousStability,
      if (previousDifficulty != null) 'previous_difficulty': previousDifficulty,
      if (previousDueMillis != null) 'previous_due_millis': previousDueMillis,
      if (previousLastReviewMillis != null)
        'previous_last_review_millis': previousLastReviewMillis,
      if (previousStep != null) 'previous_step': previousStep,
      if (previousReps != null) 'previous_reps': previousReps,
      if (previousLapses != null) 'previous_lapses': previousLapses,
      if (previousNewPosition != null)
        'previous_new_position': previousNewPosition,
      if (previousSuspended != null) 'previous_suspended': previousSuspended,
      if (previousBuriedUntilMillis != null)
        'previous_buried_until_millis': previousBuriedUntilMillis,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<int>? deckId,
    Value<int>? rating,
    Value<int>? reviewedAtMillis,
    Value<bool>? introducedNew,
    Value<bool>? countedReview,
    Value<String>? previousPhase,
    Value<double?>? previousStability,
    Value<double?>? previousDifficulty,
    Value<int>? previousDueMillis,
    Value<int?>? previousLastReviewMillis,
    Value<int>? previousStep,
    Value<int>? previousReps,
    Value<int>? previousLapses,
    Value<int>? previousNewPosition,
    Value<bool>? previousSuspended,
    Value<int?>? previousBuriedUntilMillis,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      deckId: deckId ?? this.deckId,
      rating: rating ?? this.rating,
      reviewedAtMillis: reviewedAtMillis ?? this.reviewedAtMillis,
      introducedNew: introducedNew ?? this.introducedNew,
      countedReview: countedReview ?? this.countedReview,
      previousPhase: previousPhase ?? this.previousPhase,
      previousStability: previousStability ?? this.previousStability,
      previousDifficulty: previousDifficulty ?? this.previousDifficulty,
      previousDueMillis: previousDueMillis ?? this.previousDueMillis,
      previousLastReviewMillis:
          previousLastReviewMillis ?? this.previousLastReviewMillis,
      previousStep: previousStep ?? this.previousStep,
      previousReps: previousReps ?? this.previousReps,
      previousLapses: previousLapses ?? this.previousLapses,
      previousNewPosition: previousNewPosition ?? this.previousNewPosition,
      previousSuspended: previousSuspended ?? this.previousSuspended,
      previousBuriedUntilMillis:
          previousBuriedUntilMillis ?? this.previousBuriedUntilMillis,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (reviewedAtMillis.present) {
      map['reviewed_at_millis'] = Variable<int>(reviewedAtMillis.value);
    }
    if (introducedNew.present) {
      map['introduced_new'] = Variable<bool>(introducedNew.value);
    }
    if (countedReview.present) {
      map['counted_review'] = Variable<bool>(countedReview.value);
    }
    if (previousPhase.present) {
      map['previous_phase'] = Variable<String>(previousPhase.value);
    }
    if (previousStability.present) {
      map['previous_stability'] = Variable<double>(previousStability.value);
    }
    if (previousDifficulty.present) {
      map['previous_difficulty'] = Variable<double>(previousDifficulty.value);
    }
    if (previousDueMillis.present) {
      map['previous_due_millis'] = Variable<int>(previousDueMillis.value);
    }
    if (previousLastReviewMillis.present) {
      map['previous_last_review_millis'] = Variable<int>(
        previousLastReviewMillis.value,
      );
    }
    if (previousStep.present) {
      map['previous_step'] = Variable<int>(previousStep.value);
    }
    if (previousReps.present) {
      map['previous_reps'] = Variable<int>(previousReps.value);
    }
    if (previousLapses.present) {
      map['previous_lapses'] = Variable<int>(previousLapses.value);
    }
    if (previousNewPosition.present) {
      map['previous_new_position'] = Variable<int>(previousNewPosition.value);
    }
    if (previousSuspended.present) {
      map['previous_suspended'] = Variable<bool>(previousSuspended.value);
    }
    if (previousBuriedUntilMillis.present) {
      map['previous_buried_until_millis'] = Variable<int>(
        previousBuriedUntilMillis.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('deckId: $deckId, ')
          ..write('rating: $rating, ')
          ..write('reviewedAtMillis: $reviewedAtMillis, ')
          ..write('introducedNew: $introducedNew, ')
          ..write('countedReview: $countedReview, ')
          ..write('previousPhase: $previousPhase, ')
          ..write('previousStability: $previousStability, ')
          ..write('previousDifficulty: $previousDifficulty, ')
          ..write('previousDueMillis: $previousDueMillis, ')
          ..write('previousLastReviewMillis: $previousLastReviewMillis, ')
          ..write('previousStep: $previousStep, ')
          ..write('previousReps: $previousReps, ')
          ..write('previousLapses: $previousLapses, ')
          ..write('previousNewPosition: $previousNewPosition, ')
          ..write('previousSuspended: $previousSuspended, ')
          ..write('previousBuriedUntilMillis: $previousBuriedUntilMillis')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DecksTable decks = $DecksTable(this);
  late final $NoteTypesTable noteTypes = $NoteTypesTable(this);
  late final $NotesTable notes = $NotesTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final Index cardsDeckDue = Index(
    'cards_deck_due',
    'CREATE INDEX cards_deck_due ON cards (deck_id, due_millis)',
  );
  late final Index reviewLogsReviewedDeck = Index(
    'review_logs_reviewed_deck',
    'CREATE INDEX review_logs_reviewed_deck ON review_logs (reviewed_at_millis, deck_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    decks,
    noteTypes,
    notes,
    cards,
    reviewLogs,
    cardsDeckDue,
    reviewLogsReviewedDeck,
  ];
}

typedef $$DecksTableCreateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  required int ankiId,
  required String name,
  Value<double> desiredRetention,
  Value<String?> fsrsWeights,
  Value<int> newPerDay,
  Value<int> reviewsPerDay,
  Value<int> maxIntervalDays,
  Value<String> learningStepsMinutes,
  Value<String> relearningStepsMinutes,
  Value<bool> enabled,
  Value<bool> randomOrder,
});
typedef $$DecksTableUpdateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  Value<int> ankiId,
  Value<String> name,
  Value<double> desiredRetention,
  Value<String?> fsrsWeights,
  Value<int> newPerDay,
  Value<int> reviewsPerDay,
  Value<int> maxIntervalDays,
  Value<String> learningStepsMinutes,
  Value<String> relearningStepsMinutes,
  Value<bool> enabled,
  Value<bool> randomOrder,
});

class $$DecksTableFilterComposer extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ankiId => $composableBuilder(
    column: $table.ankiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fsrsWeights => $composableBuilder(
    column: $table.fsrsWeights,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newPerDay => $composableBuilder(
    column: $table.newPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewsPerDay => $composableBuilder(
    column: $table.reviewsPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxIntervalDays => $composableBuilder(
    column: $table.maxIntervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get learningStepsMinutes => $composableBuilder(
    column: $table.learningStepsMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relearningStepsMinutes => $composableBuilder(
    column: $table.relearningStepsMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get randomOrder => $composableBuilder(
    column: $table.randomOrder,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DecksTableOrderingComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ankiId => $composableBuilder(
    column: $table.ankiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fsrsWeights => $composableBuilder(
    column: $table.fsrsWeights,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newPerDay => $composableBuilder(
    column: $table.newPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewsPerDay => $composableBuilder(
    column: $table.reviewsPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxIntervalDays => $composableBuilder(
    column: $table.maxIntervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get learningStepsMinutes => $composableBuilder(
    column: $table.learningStepsMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relearningStepsMinutes => $composableBuilder(
    column: $table.relearningStepsMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get randomOrder => $composableBuilder(
    column: $table.randomOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ankiId =>
      $composableBuilder(column: $table.ankiId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fsrsWeights => $composableBuilder(
    column: $table.fsrsWeights,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newPerDay =>
      $composableBuilder(column: $table.newPerDay, builder: (column) => column);

  GeneratedColumn<int> get reviewsPerDay => $composableBuilder(
    column: $table.reviewsPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxIntervalDays => $composableBuilder(
    column: $table.maxIntervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get learningStepsMinutes => $composableBuilder(
    column: $table.learningStepsMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relearningStepsMinutes => $composableBuilder(
    column: $table.relearningStepsMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get randomOrder => $composableBuilder(
    column: $table.randomOrder,
    builder: (column) => column,
  );
}

class $$DecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecksTable,
          DeckRow,
          $$DecksTableFilterComposer,
          $$DecksTableOrderingComposer,
          $$DecksTableAnnotationComposer,
          $$DecksTableCreateCompanionBuilder,
          $$DecksTableUpdateCompanionBuilder,
          (DeckRow, BaseReferences<_$AppDatabase, $DecksTable, DeckRow>),
          DeckRow,
          PrefetchHooks Function()
        > {
  $$DecksTableTableManager(_$AppDatabase db, $DecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ankiId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<String?> fsrsWeights = const Value.absent(),
                Value<int> newPerDay = const Value.absent(),
                Value<int> reviewsPerDay = const Value.absent(),
                Value<int> maxIntervalDays = const Value.absent(),
                Value<String> learningStepsMinutes = const Value.absent(),
                Value<String> relearningStepsMinutes = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> randomOrder = const Value.absent(),
              }) => DecksCompanion(
                id: id,
                ankiId: ankiId,
                name: name,
                desiredRetention: desiredRetention,
                fsrsWeights: fsrsWeights,
                newPerDay: newPerDay,
                reviewsPerDay: reviewsPerDay,
                maxIntervalDays: maxIntervalDays,
                learningStepsMinutes: learningStepsMinutes,
                relearningStepsMinutes: relearningStepsMinutes,
                enabled: enabled,
                randomOrder: randomOrder,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ankiId,
                required String name,
                Value<double> desiredRetention = const Value.absent(),
                Value<String?> fsrsWeights = const Value.absent(),
                Value<int> newPerDay = const Value.absent(),
                Value<int> reviewsPerDay = const Value.absent(),
                Value<int> maxIntervalDays = const Value.absent(),
                Value<String> learningStepsMinutes = const Value.absent(),
                Value<String> relearningStepsMinutes = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> randomOrder = const Value.absent(),
              }) => DecksCompanion.insert(
                id: id,
                ankiId: ankiId,
                name: name,
                desiredRetention: desiredRetention,
                fsrsWeights: fsrsWeights,
                newPerDay: newPerDay,
                reviewsPerDay: reviewsPerDay,
                maxIntervalDays: maxIntervalDays,
                learningStepsMinutes: learningStepsMinutes,
                relearningStepsMinutes: relearningStepsMinutes,
                enabled: enabled,
                randomOrder: randomOrder,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksTable, DeckRow>(table),
                  BaseReferences<_$AppDatabase, $DecksTable, DeckRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecksTable,
      DeckRow,
      $$DecksTableFilterComposer,
      $$DecksTableOrderingComposer,
      $$DecksTableAnnotationComposer,
      $$DecksTableCreateCompanionBuilder,
      $$DecksTableUpdateCompanionBuilder,
      (DeckRow, BaseReferences<_$AppDatabase, $DecksTable, DeckRow>),
      DeckRow,
      PrefetchHooks Function()
    >;
typedef $$NoteTypesTableCreateCompanionBuilder = NoteTypesCompanion Function({
  Value<int> id,
  required int ankiId,
  required String name,
  Value<String> css,
  required String fieldsJson,
  required String templatesJson,
});
typedef $$NoteTypesTableUpdateCompanionBuilder = NoteTypesCompanion Function({
  Value<int> id,
  Value<int> ankiId,
  Value<String> name,
  Value<String> css,
  Value<String> fieldsJson,
  Value<String> templatesJson,
});

class $$NoteTypesTableFilterComposer
    extends Composer<_$AppDatabase, $NoteTypesTable> {
  $$NoteTypesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ankiId => $composableBuilder(
    column: $table.ankiId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get css => $composableBuilder(
    column: $table.css,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get templatesJson => $composableBuilder(
    column: $table.templatesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoteTypesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoteTypesTable> {
  $$NoteTypesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ankiId => $composableBuilder(
    column: $table.ankiId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get css => $composableBuilder(
    column: $table.css,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get templatesJson => $composableBuilder(
    column: $table.templatesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoteTypesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoteTypesTable> {
  $$NoteTypesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ankiId =>
      $composableBuilder(column: $table.ankiId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get css =>
      $composableBuilder(column: $table.css, builder: (column) => column);

  GeneratedColumn<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get templatesJson => $composableBuilder(
    column: $table.templatesJson,
    builder: (column) => column,
  );
}

class $$NoteTypesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoteTypesTable,
          NoteTypeRow,
          $$NoteTypesTableFilterComposer,
          $$NoteTypesTableOrderingComposer,
          $$NoteTypesTableAnnotationComposer,
          $$NoteTypesTableCreateCompanionBuilder,
          $$NoteTypesTableUpdateCompanionBuilder,
          (
            NoteTypeRow,
            BaseReferences<_$AppDatabase, $NoteTypesTable, NoteTypeRow>,
          ),
          NoteTypeRow,
          PrefetchHooks Function()
        > {
  $$NoteTypesTableTableManager(_$AppDatabase db, $NoteTypesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoteTypesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoteTypesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoteTypesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> ankiId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> css = const Value.absent(),
                Value<String> fieldsJson = const Value.absent(),
                Value<String> templatesJson = const Value.absent(),
              }) => NoteTypesCompanion(
                id: id,
                ankiId: ankiId,
                name: name,
                css: css,
                fieldsJson: fieldsJson,
                templatesJson: templatesJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int ankiId,
                required String name,
                Value<String> css = const Value.absent(),
                required String fieldsJson,
                required String templatesJson,
              }) => NoteTypesCompanion.insert(
                id: id,
                ankiId: ankiId,
                name: name,
                css: css,
                fieldsJson: fieldsJson,
                templatesJson: templatesJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoteTypesTable, NoteTypeRow>(table),
                  BaseReferences<_$AppDatabase, $NoteTypesTable, NoteTypeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoteTypesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoteTypesTable,
      NoteTypeRow,
      $$NoteTypesTableFilterComposer,
      $$NoteTypesTableOrderingComposer,
      $$NoteTypesTableAnnotationComposer,
      $$NoteTypesTableCreateCompanionBuilder,
      $$NoteTypesTableUpdateCompanionBuilder,
      (
        NoteTypeRow,
        BaseReferences<_$AppDatabase, $NoteTypesTable, NoteTypeRow>,
      ),
      NoteTypeRow,
      PrefetchHooks Function()
    >;
typedef $$NotesTableCreateCompanionBuilder = NotesCompanion Function({
  Value<int> id,
  required String guid,
  required int noteTypeId,
  required String fieldsJson,
  Value<String> tags,
});
typedef $$NotesTableUpdateCompanionBuilder = NotesCompanion Function({
  Value<int> id,
  Value<String> guid,
  Value<int> noteTypeId,
  Value<String> fieldsJson,
  Value<String> tags,
});

class $$NotesTableFilterComposer extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteTypeId => $composableBuilder(
    column: $table.noteTypeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get guid => $composableBuilder(
    column: $table.guid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteTypeId => $composableBuilder(
    column: $table.noteTypeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tags => $composableBuilder(
    column: $table.tags,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotesTable> {
  $$NotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get guid =>
      $composableBuilder(column: $table.guid, builder: (column) => column);

  GeneratedColumn<int> get noteTypeId => $composableBuilder(
    column: $table.noteTypeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fieldsJson => $composableBuilder(
    column: $table.fieldsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);
}

class $$NotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotesTable,
          NoteRow,
          $$NotesTableFilterComposer,
          $$NotesTableOrderingComposer,
          $$NotesTableAnnotationComposer,
          $$NotesTableCreateCompanionBuilder,
          $$NotesTableUpdateCompanionBuilder,
          (NoteRow, BaseReferences<_$AppDatabase, $NotesTable, NoteRow>),
          NoteRow,
          PrefetchHooks Function()
        > {
  $$NotesTableTableManager(_$AppDatabase db, $NotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> guid = const Value.absent(),
                Value<int> noteTypeId = const Value.absent(),
                Value<String> fieldsJson = const Value.absent(),
                Value<String> tags = const Value.absent(),
              }) => NotesCompanion(
                id: id,
                guid: guid,
                noteTypeId: noteTypeId,
                fieldsJson: fieldsJson,
                tags: tags,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String guid,
                required int noteTypeId,
                required String fieldsJson,
                Value<String> tags = const Value.absent(),
              }) => NotesCompanion.insert(
                id: id,
                guid: guid,
                noteTypeId: noteTypeId,
                fieldsJson: fieldsJson,
                tags: tags,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NotesTable, NoteRow>(table),
                  BaseReferences<_$AppDatabase, $NotesTable, NoteRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotesTable,
      NoteRow,
      $$NotesTableFilterComposer,
      $$NotesTableOrderingComposer,
      $$NotesTableAnnotationComposer,
      $$NotesTableCreateCompanionBuilder,
      $$NotesTableUpdateCompanionBuilder,
      (NoteRow, BaseReferences<_$AppDatabase, $NotesTable, NoteRow>),
      NoteRow,
      PrefetchHooks Function()
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  required int noteId,
  required int deckId,
  required int templateOrd,
  required String phase,
  Value<double?> stability,
  Value<double?> difficulty,
  required int dueMillis,
  Value<int?> lastReviewMillis,
  Value<int> step,
  Value<int> reps,
  Value<int> lapses,
  Value<int> newPosition,
  Value<bool> suspended,
  Value<int?> buriedUntilMillis,
  Value<bool> scheduleLocked,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  Value<int> noteId,
  Value<int> deckId,
  Value<int> templateOrd,
  Value<String> phase,
  Value<double?> stability,
  Value<double?> difficulty,
  Value<int> dueMillis,
  Value<int?> lastReviewMillis,
  Value<int> step,
  Value<int> reps,
  Value<int> lapses,
  Value<int> newPosition,
  Value<bool> suspended,
  Value<int?> buriedUntilMillis,
  Value<bool> scheduleLocked,
});

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get templateOrd => $composableBuilder(
    column: $table.templateOrd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueMillis => $composableBuilder(
    column: $table.dueMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewMillis => $composableBuilder(
    column: $table.lastReviewMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newPosition => $composableBuilder(
    column: $table.newPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get buriedUntilMillis => $composableBuilder(
    column: $table.buriedUntilMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get scheduleLocked => $composableBuilder(
    column: $table.scheduleLocked,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get noteId => $composableBuilder(
    column: $table.noteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get templateOrd => $composableBuilder(
    column: $table.templateOrd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phase => $composableBuilder(
    column: $table.phase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueMillis => $composableBuilder(
    column: $table.dueMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewMillis => $composableBuilder(
    column: $table.lastReviewMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newPosition => $composableBuilder(
    column: $table.newPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get suspended => $composableBuilder(
    column: $table.suspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get buriedUntilMillis => $composableBuilder(
    column: $table.buriedUntilMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get scheduleLocked => $composableBuilder(
    column: $table.scheduleLocked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get noteId =>
      $composableBuilder(column: $table.noteId, builder: (column) => column);

  GeneratedColumn<int> get deckId =>
      $composableBuilder(column: $table.deckId, builder: (column) => column);

  GeneratedColumn<int> get templateOrd => $composableBuilder(
    column: $table.templateOrd,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phase =>
      $composableBuilder(column: $table.phase, builder: (column) => column);

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueMillis =>
      $composableBuilder(column: $table.dueMillis, builder: (column) => column);

  GeneratedColumn<int> get lastReviewMillis => $composableBuilder(
    column: $table.lastReviewMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<int> get newPosition => $composableBuilder(
    column: $table.newPosition,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get suspended =>
      $composableBuilder(column: $table.suspended, builder: (column) => column);

  GeneratedColumn<int> get buriedUntilMillis => $composableBuilder(
    column: $table.buriedUntilMillis,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get scheduleLocked => $composableBuilder(
    column: $table.scheduleLocked,
    builder: (column) => column,
  );
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, BaseReferences<_$AppDatabase, $CardsTable, CardRow>),
          CardRow,
          PrefetchHooks Function()
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> noteId = const Value.absent(),
                Value<int> deckId = const Value.absent(),
                Value<int> templateOrd = const Value.absent(),
                Value<String> phase = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<int> dueMillis = const Value.absent(),
                Value<int?> lastReviewMillis = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> newPosition = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<int?> buriedUntilMillis = const Value.absent(),
                Value<bool> scheduleLocked = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                noteId: noteId,
                deckId: deckId,
                templateOrd: templateOrd,
                phase: phase,
                stability: stability,
                difficulty: difficulty,
                dueMillis: dueMillis,
                lastReviewMillis: lastReviewMillis,
                step: step,
                reps: reps,
                lapses: lapses,
                newPosition: newPosition,
                suspended: suspended,
                buriedUntilMillis: buriedUntilMillis,
                scheduleLocked: scheduleLocked,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int noteId,
                required int deckId,
                required int templateOrd,
                required String phase,
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                required int dueMillis,
                Value<int?> lastReviewMillis = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> newPosition = const Value.absent(),
                Value<bool> suspended = const Value.absent(),
                Value<int?> buriedUntilMillis = const Value.absent(),
                Value<bool> scheduleLocked = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                noteId: noteId,
                deckId: deckId,
                templateOrd: templateOrd,
                phase: phase,
                stability: stability,
                difficulty: difficulty,
                dueMillis: dueMillis,
                lastReviewMillis: lastReviewMillis,
                step: step,
                reps: reps,
                lapses: lapses,
                newPosition: newPosition,
                suspended: suspended,
                buriedUntilMillis: buriedUntilMillis,
                scheduleLocked: scheduleLocked,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CardRow>(table),
                  BaseReferences<_$AppDatabase, $CardsTable, CardRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, BaseReferences<_$AppDatabase, $CardsTable, CardRow>),
      CardRow,
      PrefetchHooks Function()
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder = ReviewLogsCompanion Function({
  Value<int> id,
  required int cardId,
  required int deckId,
  required int rating,
  required int reviewedAtMillis,
  required bool introducedNew,
  required bool countedReview,
  required String previousPhase,
  Value<double?> previousStability,
  Value<double?> previousDifficulty,
  required int previousDueMillis,
  Value<int?> previousLastReviewMillis,
  required int previousStep,
  required int previousReps,
  required int previousLapses,
  required int previousNewPosition,
  required bool previousSuspended,
  Value<int?> previousBuriedUntilMillis,
});
typedef $$ReviewLogsTableUpdateCompanionBuilder = ReviewLogsCompanion Function({
  Value<int> id,
  Value<int> cardId,
  Value<int> deckId,
  Value<int> rating,
  Value<int> reviewedAtMillis,
  Value<bool> introducedNew,
  Value<bool> countedReview,
  Value<String> previousPhase,
  Value<double?> previousStability,
  Value<double?> previousDifficulty,
  Value<int> previousDueMillis,
  Value<int?> previousLastReviewMillis,
  Value<int> previousStep,
  Value<int> previousReps,
  Value<int> previousLapses,
  Value<int> previousNewPosition,
  Value<bool> previousSuspended,
  Value<int?> previousBuriedUntilMillis,
});

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewedAtMillis => $composableBuilder(
    column: $table.reviewedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get introducedNew => $composableBuilder(
    column: $table.introducedNew,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get countedReview => $composableBuilder(
    column: $table.countedReview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get previousPhase => $composableBuilder(
    column: $table.previousPhase,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get previousStability => $composableBuilder(
    column: $table.previousStability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get previousDifficulty => $composableBuilder(
    column: $table.previousDifficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousDueMillis => $composableBuilder(
    column: $table.previousDueMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousLastReviewMillis => $composableBuilder(
    column: $table.previousLastReviewMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousStep => $composableBuilder(
    column: $table.previousStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousReps => $composableBuilder(
    column: $table.previousReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousLapses => $composableBuilder(
    column: $table.previousLapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousNewPosition => $composableBuilder(
    column: $table.previousNewPosition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get previousSuspended => $composableBuilder(
    column: $table.previousSuspended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousBuriedUntilMillis => $composableBuilder(
    column: $table.previousBuriedUntilMillis,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cardId => $composableBuilder(
    column: $table.cardId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deckId => $composableBuilder(
    column: $table.deckId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAtMillis => $composableBuilder(
    column: $table.reviewedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get introducedNew => $composableBuilder(
    column: $table.introducedNew,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get countedReview => $composableBuilder(
    column: $table.countedReview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get previousPhase => $composableBuilder(
    column: $table.previousPhase,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get previousStability => $composableBuilder(
    column: $table.previousStability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get previousDifficulty => $composableBuilder(
    column: $table.previousDifficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousDueMillis => $composableBuilder(
    column: $table.previousDueMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousLastReviewMillis => $composableBuilder(
    column: $table.previousLastReviewMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousStep => $composableBuilder(
    column: $table.previousStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousReps => $composableBuilder(
    column: $table.previousReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousLapses => $composableBuilder(
    column: $table.previousLapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousNewPosition => $composableBuilder(
    column: $table.previousNewPosition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get previousSuspended => $composableBuilder(
    column: $table.previousSuspended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousBuriedUntilMillis => $composableBuilder(
    column: $table.previousBuriedUntilMillis,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get cardId =>
      $composableBuilder(column: $table.cardId, builder: (column) => column);

  GeneratedColumn<int> get deckId =>
      $composableBuilder(column: $table.deckId, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<int> get reviewedAtMillis => $composableBuilder(
    column: $table.reviewedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get introducedNew => $composableBuilder(
    column: $table.introducedNew,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get countedReview => $composableBuilder(
    column: $table.countedReview,
    builder: (column) => column,
  );

  GeneratedColumn<String> get previousPhase => $composableBuilder(
    column: $table.previousPhase,
    builder: (column) => column,
  );

  GeneratedColumn<double> get previousStability => $composableBuilder(
    column: $table.previousStability,
    builder: (column) => column,
  );

  GeneratedColumn<double> get previousDifficulty => $composableBuilder(
    column: $table.previousDifficulty,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousDueMillis => $composableBuilder(
    column: $table.previousDueMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousLastReviewMillis => $composableBuilder(
    column: $table.previousLastReviewMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousStep => $composableBuilder(
    column: $table.previousStep,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousReps => $composableBuilder(
    column: $table.previousReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousLapses => $composableBuilder(
    column: $table.previousLapses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousNewPosition => $composableBuilder(
    column: $table.previousNewPosition,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get previousSuspended => $composableBuilder(
    column: $table.previousSuspended,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousBuriedUntilMillis => $composableBuilder(
    column: $table.previousBuriedUntilMillis,
    builder: (column) => column,
  );
}

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (
            ReviewLogRow,
            BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow>,
          ),
          ReviewLogRow,
          PrefetchHooks Function()
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> deckId = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<int> reviewedAtMillis = const Value.absent(),
                Value<bool> introducedNew = const Value.absent(),
                Value<bool> countedReview = const Value.absent(),
                Value<String> previousPhase = const Value.absent(),
                Value<double?> previousStability = const Value.absent(),
                Value<double?> previousDifficulty = const Value.absent(),
                Value<int> previousDueMillis = const Value.absent(),
                Value<int?> previousLastReviewMillis = const Value.absent(),
                Value<int> previousStep = const Value.absent(),
                Value<int> previousReps = const Value.absent(),
                Value<int> previousLapses = const Value.absent(),
                Value<int> previousNewPosition = const Value.absent(),
                Value<bool> previousSuspended = const Value.absent(),
                Value<int?> previousBuriedUntilMillis = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                cardId: cardId,
                deckId: deckId,
                rating: rating,
                reviewedAtMillis: reviewedAtMillis,
                introducedNew: introducedNew,
                countedReview: countedReview,
                previousPhase: previousPhase,
                previousStability: previousStability,
                previousDifficulty: previousDifficulty,
                previousDueMillis: previousDueMillis,
                previousLastReviewMillis: previousLastReviewMillis,
                previousStep: previousStep,
                previousReps: previousReps,
                previousLapses: previousLapses,
                previousNewPosition: previousNewPosition,
                previousSuspended: previousSuspended,
                previousBuriedUntilMillis: previousBuriedUntilMillis,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                required int deckId,
                required int rating,
                required int reviewedAtMillis,
                required bool introducedNew,
                required bool countedReview,
                required String previousPhase,
                Value<double?> previousStability = const Value.absent(),
                Value<double?> previousDifficulty = const Value.absent(),
                required int previousDueMillis,
                Value<int?> previousLastReviewMillis = const Value.absent(),
                required int previousStep,
                required int previousReps,
                required int previousLapses,
                required int previousNewPosition,
                required bool previousSuspended,
                Value<int?> previousBuriedUntilMillis = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                cardId: cardId,
                deckId: deckId,
                rating: rating,
                reviewedAtMillis: reviewedAtMillis,
                introducedNew: introducedNew,
                countedReview: countedReview,
                previousPhase: previousPhase,
                previousStability: previousStability,
                previousDifficulty: previousDifficulty,
                previousDueMillis: previousDueMillis,
                previousLastReviewMillis: previousLastReviewMillis,
                previousStep: previousStep,
                previousReps: previousReps,
                previousLapses: previousLapses,
                previousNewPosition: previousNewPosition,
                previousSuspended: previousSuspended,
                previousBuriedUntilMillis: previousBuriedUntilMillis,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogRow>(table),
                  BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (
        ReviewLogRow,
        BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow>,
      ),
      ReviewLogRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db, _db.decks);
  $$NoteTypesTableTableManager get noteTypes =>
      $$NoteTypesTableTableManager(_db, _db.noteTypes);
  $$NotesTableTableManager get notes =>
      $$NotesTableTableManager(_db, _db.notes);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
}
