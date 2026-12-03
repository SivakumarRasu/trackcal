// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<Preference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Preference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Preference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(attachedDatabase, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String key;
  final String value;
  const Preference({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(key: Value(key), value: Value(value));
  }

  factory Preference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Preference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Preference copyWith({String? key, String? value}) =>
      Preference(key: key ?? this.key, value: value ?? this.value);
  Preference copyWithCompanion(PreferencesCompanion data) {
    return Preference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Preference &&
          other.key == this.key &&
          other.value == this.value);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Preference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalProfilesTable extends JournalProfiles
    with TableInfo<$JournalProfilesTable, JournalProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fieldsMeta = const VerificationMeta('fields');
  @override
  late final GeneratedColumn<String> fields = GeneratedColumn<String>(
    'fields',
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
  static const VerificationMeta _completeMeta = const VerificationMeta(
    'complete',
  );
  @override
  late final GeneratedColumn<bool> complete = GeneratedColumn<bool>(
    'complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("complete" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [owner, fields, step, complete];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('fields')) {
      context.handle(
        _fieldsMeta,
        fields.isAcceptableOrUnknown(data['fields']!, _fieldsMeta),
      );
    } else if (isInserting) {
      context.missing(_fieldsMeta);
    }
    if (data.containsKey('step')) {
      context.handle(
        _stepMeta,
        step.isAcceptableOrUnknown(data['step']!, _stepMeta),
      );
    }
    if (data.containsKey('complete')) {
      context.handle(
        _completeMeta,
        complete.isAcceptableOrUnknown(data['complete']!, _completeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {owner};
  @override
  JournalProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalProfile(
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      fields: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fields'],
      )!,
      step: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step'],
      )!,
      complete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}complete'],
      )!,
    );
  }

  @override
  $JournalProfilesTable createAlias(String alias) {
    return $JournalProfilesTable(attachedDatabase, alias);
  }
}

class JournalProfile extends DataClass implements Insertable<JournalProfile> {
  final String owner;
  final String fields;
  final int step;
  final bool complete;
  const JournalProfile({
    required this.owner,
    required this.fields,
    required this.step,
    required this.complete,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner'] = Variable<String>(owner);
    map['fields'] = Variable<String>(fields);
    map['step'] = Variable<int>(step);
    map['complete'] = Variable<bool>(complete);
    return map;
  }

  JournalProfilesCompanion toCompanion(bool nullToAbsent) {
    return JournalProfilesCompanion(
      owner: Value(owner),
      fields: Value(fields),
      step: Value(step),
      complete: Value(complete),
    );
  }

  factory JournalProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalProfile(
      owner: serializer.fromJson<String>(json['owner']),
      fields: serializer.fromJson<String>(json['fields']),
      step: serializer.fromJson<int>(json['step']),
      complete: serializer.fromJson<bool>(json['complete']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner': serializer.toJson<String>(owner),
      'fields': serializer.toJson<String>(fields),
      'step': serializer.toJson<int>(step),
      'complete': serializer.toJson<bool>(complete),
    };
  }

  JournalProfile copyWith({
    String? owner,
    String? fields,
    int? step,
    bool? complete,
  }) => JournalProfile(
    owner: owner ?? this.owner,
    fields: fields ?? this.fields,
    step: step ?? this.step,
    complete: complete ?? this.complete,
  );
  JournalProfile copyWithCompanion(JournalProfilesCompanion data) {
    return JournalProfile(
      owner: data.owner.present ? data.owner.value : this.owner,
      fields: data.fields.present ? data.fields.value : this.fields,
      step: data.step.present ? data.step.value : this.step,
      complete: data.complete.present ? data.complete.value : this.complete,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalProfile(')
          ..write('owner: $owner, ')
          ..write('fields: $fields, ')
          ..write('step: $step, ')
          ..write('complete: $complete')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(owner, fields, step, complete);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalProfile &&
          other.owner == this.owner &&
          other.fields == this.fields &&
          other.step == this.step &&
          other.complete == this.complete);
}

class JournalProfilesCompanion extends UpdateCompanion<JournalProfile> {
  final Value<String> owner;
  final Value<String> fields;
  final Value<int> step;
  final Value<bool> complete;
  final Value<int> rowid;
  const JournalProfilesCompanion({
    this.owner = const Value.absent(),
    this.fields = const Value.absent(),
    this.step = const Value.absent(),
    this.complete = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalProfilesCompanion.insert({
    required String owner,
    required String fields,
    this.step = const Value.absent(),
    this.complete = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : owner = Value(owner),
       fields = Value(fields);
  static Insertable<JournalProfile> custom({
    Expression<String>? owner,
    Expression<String>? fields,
    Expression<int>? step,
    Expression<bool>? complete,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (owner != null) 'owner': owner,
      if (fields != null) 'fields': fields,
      if (step != null) 'step': step,
      if (complete != null) 'complete': complete,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalProfilesCompanion copyWith({
    Value<String>? owner,
    Value<String>? fields,
    Value<int>? step,
    Value<bool>? complete,
    Value<int>? rowid,
  }) {
    return JournalProfilesCompanion(
      owner: owner ?? this.owner,
      fields: fields ?? this.fields,
      step: step ?? this.step,
      complete: complete ?? this.complete,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(fields.value);
    }
    if (step.present) {
      map['step'] = Variable<int>(step.value);
    }
    if (complete.present) {
      map['complete'] = Variable<bool>(complete.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalProfilesCompanion(')
          ..write('owner: $owner, ')
          ..write('fields: $fields, ')
          ..write('step: $step, ')
          ..write('complete: $complete, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JournalRecordsTable extends JournalRecords
    with TableInfo<$JournalRecordsTable, JournalRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JournalRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
    'dirty',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dirty" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remoteTimeMeta = const VerificationMeta(
    'remoteTime',
  );
  @override
  late final GeneratedColumn<int> remoteTime = GeneratedColumn<int>(
    'remote_time',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    owner,
    id,
    kind,
    day,
    body,
    deleted,
    dirty,
    revision,
    remoteTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'journal_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<JournalRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('dirty')) {
      context.handle(
        _dirtyMeta,
        dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('remote_time')) {
      context.handle(
        _remoteTimeMeta,
        remoteTime.isAcceptableOrUnknown(data['remote_time']!, _remoteTimeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {owner, id};
  @override
  JournalRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JournalRecord(
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      dirty: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dirty'],
      )!,
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      remoteTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remote_time'],
      )!,
    );
  }

  @override
  $JournalRecordsTable createAlias(String alias) {
    return $JournalRecordsTable(attachedDatabase, alias);
  }
}

class JournalRecord extends DataClass implements Insertable<JournalRecord> {
  final String owner;
  final String id;
  final String kind;
  final String day;
  final String body;
  final bool deleted;
  final bool dirty;
  final int revision;
  final int remoteTime;
  const JournalRecord({
    required this.owner,
    required this.id,
    required this.kind,
    required this.day,
    required this.body,
    required this.deleted,
    required this.dirty,
    required this.revision,
    required this.remoteTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['owner'] = Variable<String>(owner);
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    map['day'] = Variable<String>(day);
    map['body'] = Variable<String>(body);
    map['deleted'] = Variable<bool>(deleted);
    map['dirty'] = Variable<bool>(dirty);
    map['revision'] = Variable<int>(revision);
    map['remote_time'] = Variable<int>(remoteTime);
    return map;
  }

  JournalRecordsCompanion toCompanion(bool nullToAbsent) {
    return JournalRecordsCompanion(
      owner: Value(owner),
      id: Value(id),
      kind: Value(kind),
      day: Value(day),
      body: Value(body),
      deleted: Value(deleted),
      dirty: Value(dirty),
      revision: Value(revision),
      remoteTime: Value(remoteTime),
    );
  }

  factory JournalRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JournalRecord(
      owner: serializer.fromJson<String>(json['owner']),
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      day: serializer.fromJson<String>(json['day']),
      body: serializer.fromJson<String>(json['body']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      dirty: serializer.fromJson<bool>(json['dirty']),
      revision: serializer.fromJson<int>(json['revision']),
      remoteTime: serializer.fromJson<int>(json['remoteTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'owner': serializer.toJson<String>(owner),
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'day': serializer.toJson<String>(day),
      'body': serializer.toJson<String>(body),
      'deleted': serializer.toJson<bool>(deleted),
      'dirty': serializer.toJson<bool>(dirty),
      'revision': serializer.toJson<int>(revision),
      'remoteTime': serializer.toJson<int>(remoteTime),
    };
  }

  JournalRecord copyWith({
    String? owner,
    String? id,
    String? kind,
    String? day,
    String? body,
    bool? deleted,
    bool? dirty,
    int? revision,
    int? remoteTime,
  }) => JournalRecord(
    owner: owner ?? this.owner,
    id: id ?? this.id,
    kind: kind ?? this.kind,
    day: day ?? this.day,
    body: body ?? this.body,
    deleted: deleted ?? this.deleted,
    dirty: dirty ?? this.dirty,
    revision: revision ?? this.revision,
    remoteTime: remoteTime ?? this.remoteTime,
  );
  JournalRecord copyWithCompanion(JournalRecordsCompanion data) {
    return JournalRecord(
      owner: data.owner.present ? data.owner.value : this.owner,
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      day: data.day.present ? data.day.value : this.day,
      body: data.body.present ? data.body.value : this.body,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
      revision: data.revision.present ? data.revision.value : this.revision,
      remoteTime: data.remoteTime.present
          ? data.remoteTime.value
          : this.remoteTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JournalRecord(')
          ..write('owner: $owner, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('day: $day, ')
          ..write('body: $body, ')
          ..write('deleted: $deleted, ')
          ..write('dirty: $dirty, ')
          ..write('revision: $revision, ')
          ..write('remoteTime: $remoteTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    owner,
    id,
    kind,
    day,
    body,
    deleted,
    dirty,
    revision,
    remoteTime,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JournalRecord &&
          other.owner == this.owner &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.day == this.day &&
          other.body == this.body &&
          other.deleted == this.deleted &&
          other.dirty == this.dirty &&
          other.revision == this.revision &&
          other.remoteTime == this.remoteTime);
}

class JournalRecordsCompanion extends UpdateCompanion<JournalRecord> {
  final Value<String> owner;
  final Value<String> id;
  final Value<String> kind;
  final Value<String> day;
  final Value<String> body;
  final Value<bool> deleted;
  final Value<bool> dirty;
  final Value<int> revision;
  final Value<int> remoteTime;
  final Value<int> rowid;
  const JournalRecordsCompanion({
    this.owner = const Value.absent(),
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.day = const Value.absent(),
    this.body = const Value.absent(),
    this.deleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.revision = const Value.absent(),
    this.remoteTime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JournalRecordsCompanion.insert({
    required String owner,
    required String id,
    required String kind,
    required String day,
    required String body,
    this.deleted = const Value.absent(),
    this.dirty = const Value.absent(),
    this.revision = const Value.absent(),
    this.remoteTime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : owner = Value(owner),
       id = Value(id),
       kind = Value(kind),
       day = Value(day),
       body = Value(body);
  static Insertable<JournalRecord> custom({
    Expression<String>? owner,
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? day,
    Expression<String>? body,
    Expression<bool>? deleted,
    Expression<bool>? dirty,
    Expression<int>? revision,
    Expression<int>? remoteTime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (owner != null) 'owner': owner,
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (day != null) 'day': day,
      if (body != null) 'body': body,
      if (deleted != null) 'deleted': deleted,
      if (dirty != null) 'dirty': dirty,
      if (revision != null) 'revision': revision,
      if (remoteTime != null) 'remote_time': remoteTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JournalRecordsCompanion copyWith({
    Value<String>? owner,
    Value<String>? id,
    Value<String>? kind,
    Value<String>? day,
    Value<String>? body,
    Value<bool>? deleted,
    Value<bool>? dirty,
    Value<int>? revision,
    Value<int>? remoteTime,
    Value<int>? rowid,
  }) {
    return JournalRecordsCompanion(
      owner: owner ?? this.owner,
      id: id ?? this.id,
      kind: kind ?? this.kind,
      day: day ?? this.day,
      body: body ?? this.body,
      deleted: deleted ?? this.deleted,
      dirty: dirty ?? this.dirty,
      revision: revision ?? this.revision,
      remoteTime: remoteTime ?? this.remoteTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (remoteTime.present) {
      map['remote_time'] = Variable<int>(remoteTime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JournalRecordsCompanion(')
          ..write('owner: $owner, ')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('day: $day, ')
          ..write('body: $body, ')
          ..write('deleted: $deleted, ')
          ..write('dirty: $dirty, ')
          ..write('revision: $revision, ')
          ..write('remoteTime: $remoteTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PreferencesTable preferences = $PreferencesTable(this);
  late final $JournalProfilesTable journalProfiles = $JournalProfilesTable(
    this,
  );
  late final $JournalRecordsTable journalRecords = $JournalRecordsTable(this);
  late final Index journalOwnerKindDay = Index(
    'journal_owner_kind_day',
    'CREATE INDEX journal_owner_kind_day ON journal_records (owner, kind, day)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    preferences,
    journalProfiles,
    journalRecords,
    journalOwnerKindDay,
  ];
}

typedef $$PreferencesTableCreateCompanionBuilder =
    PreferencesCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$PreferencesTableUpdateCompanionBuilder =
    PreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$PreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTable> {
  $$PreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$PreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTable,
          Preference,
          $$PreferencesTableFilterComposer,
          $$PreferencesTableOrderingComposer,
          $$PreferencesTableAnnotationComposer,
          $$PreferencesTableCreateCompanionBuilder,
          $$PreferencesTableUpdateCompanionBuilder,
          (
            Preference,
            BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
          ),
          Preference,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableManager(_$AppDatabase db, $PreferencesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => PreferencesCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTable, Preference>(table),
                  BaseReferences<_$AppDatabase, $PreferencesTable, Preference>(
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

typedef $$PreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTable,
      Preference,
      $$PreferencesTableFilterComposer,
      $$PreferencesTableOrderingComposer,
      $$PreferencesTableAnnotationComposer,
      $$PreferencesTableCreateCompanionBuilder,
      $$PreferencesTableUpdateCompanionBuilder,
      (
        Preference,
        BaseReferences<_$AppDatabase, $PreferencesTable, Preference>,
      ),
      Preference,
      PrefetchHooks Function()
    >;
typedef $$JournalProfilesTableCreateCompanionBuilder =
    JournalProfilesCompanion Function({
      required String owner,
      required String fields,
      Value<int> step,
      Value<bool> complete,
      Value<int> rowid,
    });
typedef $$JournalProfilesTableUpdateCompanionBuilder =
    JournalProfilesCompanion Function({
      Value<String> owner,
      Value<String> fields,
      Value<int> step,
      Value<bool> complete,
      Value<int> rowid,
    });

class $$JournalProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $JournalProfilesTable> {
  $$JournalProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalProfilesTable> {
  $$JournalProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fields => $composableBuilder(
    column: $table.fields,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get step => $composableBuilder(
    column: $table.step,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get complete => $composableBuilder(
    column: $table.complete,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalProfilesTable> {
  $$JournalProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);

  GeneratedColumn<int> get step =>
      $composableBuilder(column: $table.step, builder: (column) => column);

  GeneratedColumn<bool> get complete =>
      $composableBuilder(column: $table.complete, builder: (column) => column);
}

class $$JournalProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalProfilesTable,
          JournalProfile,
          $$JournalProfilesTableFilterComposer,
          $$JournalProfilesTableOrderingComposer,
          $$JournalProfilesTableAnnotationComposer,
          $$JournalProfilesTableCreateCompanionBuilder,
          $$JournalProfilesTableUpdateCompanionBuilder,
          (
            JournalProfile,
            BaseReferences<
              _$AppDatabase,
              $JournalProfilesTable,
              JournalProfile
            >,
          ),
          JournalProfile,
          PrefetchHooks Function()
        > {
  $$JournalProfilesTableTableManager(
    _$AppDatabase db,
    $JournalProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> owner = const Value.absent(),
                Value<String> fields = const Value.absent(),
                Value<int> step = const Value.absent(),
                Value<bool> complete = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalProfilesCompanion(
                owner: owner,
                fields: fields,
                step: step,
                complete: complete,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String owner,
                required String fields,
                Value<int> step = const Value.absent(),
                Value<bool> complete = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalProfilesCompanion.insert(
                owner: owner,
                fields: fields,
                step: step,
                complete: complete,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalProfilesTable, JournalProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $JournalProfilesTable,
                    JournalProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalProfilesTable,
      JournalProfile,
      $$JournalProfilesTableFilterComposer,
      $$JournalProfilesTableOrderingComposer,
      $$JournalProfilesTableAnnotationComposer,
      $$JournalProfilesTableCreateCompanionBuilder,
      $$JournalProfilesTableUpdateCompanionBuilder,
      (
        JournalProfile,
        BaseReferences<_$AppDatabase, $JournalProfilesTable, JournalProfile>,
      ),
      JournalProfile,
      PrefetchHooks Function()
    >;
typedef $$JournalRecordsTableCreateCompanionBuilder =
    JournalRecordsCompanion Function({
      required String owner,
      required String id,
      required String kind,
      required String day,
      required String body,
      Value<bool> deleted,
      Value<bool> dirty,
      Value<int> revision,
      Value<int> remoteTime,
      Value<int> rowid,
    });
typedef $$JournalRecordsTableUpdateCompanionBuilder =
    JournalRecordsCompanion Function({
      Value<String> owner,
      Value<String> id,
      Value<String> kind,
      Value<String> day,
      Value<String> body,
      Value<bool> deleted,
      Value<bool> dirty,
      Value<int> revision,
      Value<int> remoteTime,
      Value<int> rowid,
    });

class $$JournalRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $JournalRecordsTable> {
  $$JournalRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remoteTime => $composableBuilder(
    column: $table.remoteTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JournalRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $JournalRecordsTable> {
  $$JournalRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dirty => $composableBuilder(
    column: $table.dirty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remoteTime => $composableBuilder(
    column: $table.remoteTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JournalRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $JournalRecordsTable> {
  $$JournalRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<int> get remoteTime => $composableBuilder(
    column: $table.remoteTime,
    builder: (column) => column,
  );
}

class $$JournalRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JournalRecordsTable,
          JournalRecord,
          $$JournalRecordsTableFilterComposer,
          $$JournalRecordsTableOrderingComposer,
          $$JournalRecordsTableAnnotationComposer,
          $$JournalRecordsTableCreateCompanionBuilder,
          $$JournalRecordsTableUpdateCompanionBuilder,
          (
            JournalRecord,
            BaseReferences<_$AppDatabase, $JournalRecordsTable, JournalRecord>,
          ),
          JournalRecord,
          PrefetchHooks Function()
        > {
  $$JournalRecordsTableTableManager(
    _$AppDatabase db,
    $JournalRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JournalRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JournalRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JournalRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> owner = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> remoteTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalRecordsCompanion(
                owner: owner,
                id: id,
                kind: kind,
                day: day,
                body: body,
                deleted: deleted,
                dirty: dirty,
                revision: revision,
                remoteTime: remoteTime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String owner,
                required String id,
                required String kind,
                required String day,
                required String body,
                Value<bool> deleted = const Value.absent(),
                Value<bool> dirty = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<int> remoteTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JournalRecordsCompanion.insert(
                owner: owner,
                id: id,
                kind: kind,
                day: day,
                body: body,
                deleted: deleted,
                dirty: dirty,
                revision: revision,
                remoteTime: remoteTime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JournalRecordsTable, JournalRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $JournalRecordsTable,
                    JournalRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JournalRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JournalRecordsTable,
      JournalRecord,
      $$JournalRecordsTableFilterComposer,
      $$JournalRecordsTableOrderingComposer,
      $$JournalRecordsTableAnnotationComposer,
      $$JournalRecordsTableCreateCompanionBuilder,
      $$JournalRecordsTableUpdateCompanionBuilder,
      (
        JournalRecord,
        BaseReferences<_$AppDatabase, $JournalRecordsTable, JournalRecord>,
      ),
      JournalRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PreferencesTableTableManager get preferences =>
      $$PreferencesTableTableManager(_db, _db.preferences);
  $$JournalProfilesTableTableManager get journalProfiles =>
      $$JournalProfilesTableTableManager(_db, _db.journalProfiles);
  $$JournalRecordsTableTableManager get journalRecords =>
      $$JournalRecordsTableTableManager(_db, _db.journalRecords);
}
