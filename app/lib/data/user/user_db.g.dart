// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_db.dart';

// ignore_for_file: type=lint
class $BookmarksTable extends Bookmarks
    with TableInfo<$BookmarksTable, Bookmark> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BookmarksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    ayahId,
    page,
    ref,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bookmarks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bookmark> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bookmark map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bookmark(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      ),
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      ),
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BookmarksTable createAlias(String alias) {
    return $BookmarksTable(attachedDatabase, alias);
  }
}

class Bookmark extends DataClass implements Insertable<Bookmark> {
  final int id;

  /// `ayah`, `page`, `hadith`, `dua` (a dua found in hadith) or `daily`
  /// (Hisn al-Muslim).
  final String kind;
  final int? ayahId;
  final int? page;

  /// `hadith`: its hadith id; `dua`: its dua id; `daily`: its Hisn number.
  final String ref;
  final DateTime createdAt;
  const Bookmark({
    required this.id,
    required this.kind,
    this.ayahId,
    this.page,
    required this.ref,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || ayahId != null) {
      map['ayah_id'] = Variable<int>(ayahId);
    }
    if (!nullToAbsent || page != null) {
      map['page'] = Variable<int>(page);
    }
    map['ref'] = Variable<String>(ref);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BookmarksCompanion toCompanion(bool nullToAbsent) {
    return BookmarksCompanion(
      id: Value(id),
      kind: Value(kind),
      ayahId: ayahId == null && nullToAbsent
          ? const Value.absent()
          : Value(ayahId),
      page: page == null && nullToAbsent ? const Value.absent() : Value(page),
      ref: Value(ref),
      createdAt: Value(createdAt),
    );
  }

  factory Bookmark.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bookmark(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      ayahId: serializer.fromJson<int?>(json['ayahId']),
      page: serializer.fromJson<int?>(json['page']),
      ref: serializer.fromJson<String>(json['ref']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'ayahId': serializer.toJson<int?>(ayahId),
      'page': serializer.toJson<int?>(page),
      'ref': serializer.toJson<String>(ref),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Bookmark copyWith({
    int? id,
    String? kind,
    Value<int?> ayahId = const Value.absent(),
    Value<int?> page = const Value.absent(),
    String? ref,
    DateTime? createdAt,
  }) => Bookmark(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    ayahId: ayahId.present ? ayahId.value : this.ayahId,
    page: page.present ? page.value : this.page,
    ref: ref ?? this.ref,
    createdAt: createdAt ?? this.createdAt,
  );
  Bookmark copyWithCompanion(BookmarksCompanion data) {
    return Bookmark(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      page: data.page.present ? data.page.value : this.page,
      ref: data.ref.present ? data.ref.value : this.ref,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bookmark(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('ayahId: $ayahId, ')
          ..write('page: $page, ')
          ..write('ref: $ref, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, ayahId, page, ref, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bookmark &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.ayahId == this.ayahId &&
          other.page == this.page &&
          other.ref == this.ref &&
          other.createdAt == this.createdAt);
}

class BookmarksCompanion extends UpdateCompanion<Bookmark> {
  final Value<int> id;
  final Value<String> kind;
  final Value<int?> ayahId;
  final Value<int?> page;
  final Value<String> ref;
  final Value<DateTime> createdAt;
  const BookmarksCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.page = const Value.absent(),
    this.ref = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BookmarksCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    this.ayahId = const Value.absent(),
    this.page = const Value.absent(),
    this.ref = const Value.absent(),
    required DateTime createdAt,
  }) : kind = Value(kind),
       createdAt = Value(createdAt);
  static Insertable<Bookmark> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<int>? ayahId,
    Expression<int>? page,
    Expression<String>? ref,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (ayahId != null) 'ayah_id': ayahId,
      if (page != null) 'page': page,
      if (ref != null) 'ref': ref,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BookmarksCompanion copyWith({
    Value<int>? id,
    Value<String>? kind,
    Value<int?>? ayahId,
    Value<int?>? page,
    Value<String>? ref,
    Value<DateTime>? createdAt,
  }) {
    return BookmarksCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      ayahId: ayahId ?? this.ayahId,
      page: page ?? this.page,
      ref: ref ?? this.ref,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookmarksCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('ayahId: $ayahId, ')
          ..write('page: $page, ')
          ..write('ref: $ref, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingPositionsTable extends ReadingPositions
    with TableInfo<$ReadingPositionsTable, ReadingPosition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingPositionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _viewMeta = const VerificationMeta('view');
  @override
  late final GeneratedColumn<String> view = GeneratedColumn<String>(
    'view',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  List<GeneratedColumn> get $columns => [view, ayahId, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_positions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingPosition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('view')) {
      context.handle(
        _viewMeta,
        view.isAcceptableOrUnknown(data['view']!, _viewMeta),
      );
    } else if (isInserting) {
      context.missing(_viewMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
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
  Set<GeneratedColumn> get $primaryKey => {view};
  @override
  ReadingPosition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingPosition(
      view: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}view'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingPositionsTable createAlias(String alias) {
    return $ReadingPositionsTable(attachedDatabase, alias);
  }
}

class ReadingPosition extends DataClass implements Insertable<ReadingPosition> {
  final String view;
  final int ayahId;
  final DateTime updatedAt;
  const ReadingPosition({
    required this.view,
    required this.ayahId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['view'] = Variable<String>(view);
    map['ayah_id'] = Variable<int>(ayahId);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingPositionsCompanion toCompanion(bool nullToAbsent) {
    return ReadingPositionsCompanion(
      view: Value(view),
      ayahId: Value(ayahId),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingPosition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingPosition(
      view: serializer.fromJson<String>(json['view']),
      ayahId: serializer.fromJson<int>(json['ayahId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'view': serializer.toJson<String>(view),
      'ayahId': serializer.toJson<int>(ayahId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingPosition copyWith({String? view, int? ayahId, DateTime? updatedAt}) =>
      ReadingPosition(
        view: view ?? this.view,
        ayahId: ayahId ?? this.ayahId,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ReadingPosition copyWithCompanion(ReadingPositionsCompanion data) {
    return ReadingPosition(
      view: data.view.present ? data.view.value : this.view,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingPosition(')
          ..write('view: $view, ')
          ..write('ayahId: $ayahId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(view, ayahId, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingPosition &&
          other.view == this.view &&
          other.ayahId == this.ayahId &&
          other.updatedAt == this.updatedAt);
}

class ReadingPositionsCompanion extends UpdateCompanion<ReadingPosition> {
  final Value<String> view;
  final Value<int> ayahId;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReadingPositionsCompanion({
    this.view = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingPositionsCompanion.insert({
    required String view,
    required int ayahId,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : view = Value(view),
       ayahId = Value(ayahId),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingPosition> custom({
    Expression<String>? view,
    Expression<int>? ayahId,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (view != null) 'view': view,
      if (ayahId != null) 'ayah_id': ayahId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingPositionsCompanion copyWith({
    Value<String>? view,
    Value<int>? ayahId,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReadingPositionsCompanion(
      view: view ?? this.view,
      ayahId: ayahId ?? this.ayahId,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (view.present) {
      map['view'] = Variable<String>(view.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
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
    return (StringBuffer('ReadingPositionsCompanion(')
          ..write('view: $view, ')
          ..write('ayahId: $ayahId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KeyPointsTable extends KeyPoints
    with TableInfo<$KeyPointsTable, KeyPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeyPointsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _tafsirIdMeta = const VerificationMeta(
    'tafsirId',
  );
  @override
  late final GeneratedColumn<String> tafsirId = GeneratedColumn<String>(
    'tafsir_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startAyahIdMeta = const VerificationMeta(
    'startAyahId',
  );
  @override
  late final GeneratedColumn<int> startAyahId = GeneratedColumn<int>(
    'start_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endAyahIdMeta = const VerificationMeta(
    'endAyahId',
  );
  @override
  late final GeneratedColumn<int> endAyahId = GeneratedColumn<int>(
    'end_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quoteMeta = const VerificationMeta('quote');
  @override
  late final GeneratedColumn<String> quote = GeneratedColumn<String>(
    'quote',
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tafsirId,
    startAyahId,
    endAyahId,
    quote,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'key_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeyPoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tafsir_id')) {
      context.handle(
        _tafsirIdMeta,
        tafsirId.isAcceptableOrUnknown(data['tafsir_id']!, _tafsirIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tafsirIdMeta);
    }
    if (data.containsKey('start_ayah_id')) {
      context.handle(
        _startAyahIdMeta,
        startAyahId.isAcceptableOrUnknown(
          data['start_ayah_id']!,
          _startAyahIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startAyahIdMeta);
    }
    if (data.containsKey('end_ayah_id')) {
      context.handle(
        _endAyahIdMeta,
        endAyahId.isAcceptableOrUnknown(data['end_ayah_id']!, _endAyahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_endAyahIdMeta);
    }
    if (data.containsKey('quote')) {
      context.handle(
        _quoteMeta,
        quote.isAcceptableOrUnknown(data['quote']!, _quoteMeta),
      );
    } else if (isInserting) {
      context.missing(_quoteMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KeyPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeyPoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tafsirId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tafsir_id'],
      )!,
      startAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}start_ayah_id'],
      )!,
      endAyahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_ayah_id'],
      )!,
      quote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quote'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $KeyPointsTable createAlias(String alias) {
    return $KeyPointsTable(attachedDatabase, alias);
  }
}

class KeyPoint extends DataClass implements Insertable<KeyPoint> {
  final int id;
  final String tafsirId;

  /// The tafsir passage it comes from.
  final int startAyahId;
  final int endAyahId;
  final String quote;
  final DateTime createdAt;
  const KeyPoint({
    required this.id,
    required this.tafsirId,
    required this.startAyahId,
    required this.endAyahId,
    required this.quote,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tafsir_id'] = Variable<String>(tafsirId);
    map['start_ayah_id'] = Variable<int>(startAyahId);
    map['end_ayah_id'] = Variable<int>(endAyahId);
    map['quote'] = Variable<String>(quote);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  KeyPointsCompanion toCompanion(bool nullToAbsent) {
    return KeyPointsCompanion(
      id: Value(id),
      tafsirId: Value(tafsirId),
      startAyahId: Value(startAyahId),
      endAyahId: Value(endAyahId),
      quote: Value(quote),
      createdAt: Value(createdAt),
    );
  }

  factory KeyPoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeyPoint(
      id: serializer.fromJson<int>(json['id']),
      tafsirId: serializer.fromJson<String>(json['tafsirId']),
      startAyahId: serializer.fromJson<int>(json['startAyahId']),
      endAyahId: serializer.fromJson<int>(json['endAyahId']),
      quote: serializer.fromJson<String>(json['quote']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tafsirId': serializer.toJson<String>(tafsirId),
      'startAyahId': serializer.toJson<int>(startAyahId),
      'endAyahId': serializer.toJson<int>(endAyahId),
      'quote': serializer.toJson<String>(quote),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  KeyPoint copyWith({
    int? id,
    String? tafsirId,
    int? startAyahId,
    int? endAyahId,
    String? quote,
    DateTime? createdAt,
  }) => KeyPoint(
    id: id ?? this.id,
    tafsirId: tafsirId ?? this.tafsirId,
    startAyahId: startAyahId ?? this.startAyahId,
    endAyahId: endAyahId ?? this.endAyahId,
    quote: quote ?? this.quote,
    createdAt: createdAt ?? this.createdAt,
  );
  KeyPoint copyWithCompanion(KeyPointsCompanion data) {
    return KeyPoint(
      id: data.id.present ? data.id.value : this.id,
      tafsirId: data.tafsirId.present ? data.tafsirId.value : this.tafsirId,
      startAyahId: data.startAyahId.present
          ? data.startAyahId.value
          : this.startAyahId,
      endAyahId: data.endAyahId.present ? data.endAyahId.value : this.endAyahId,
      quote: data.quote.present ? data.quote.value : this.quote,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeyPoint(')
          ..write('id: $id, ')
          ..write('tafsirId: $tafsirId, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('quote: $quote, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, tafsirId, startAyahId, endAyahId, quote, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeyPoint &&
          other.id == this.id &&
          other.tafsirId == this.tafsirId &&
          other.startAyahId == this.startAyahId &&
          other.endAyahId == this.endAyahId &&
          other.quote == this.quote &&
          other.createdAt == this.createdAt);
}

class KeyPointsCompanion extends UpdateCompanion<KeyPoint> {
  final Value<int> id;
  final Value<String> tafsirId;
  final Value<int> startAyahId;
  final Value<int> endAyahId;
  final Value<String> quote;
  final Value<DateTime> createdAt;
  const KeyPointsCompanion({
    this.id = const Value.absent(),
    this.tafsirId = const Value.absent(),
    this.startAyahId = const Value.absent(),
    this.endAyahId = const Value.absent(),
    this.quote = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  KeyPointsCompanion.insert({
    this.id = const Value.absent(),
    required String tafsirId,
    required int startAyahId,
    required int endAyahId,
    required String quote,
    required DateTime createdAt,
  }) : tafsirId = Value(tafsirId),
       startAyahId = Value(startAyahId),
       endAyahId = Value(endAyahId),
       quote = Value(quote),
       createdAt = Value(createdAt);
  static Insertable<KeyPoint> custom({
    Expression<int>? id,
    Expression<String>? tafsirId,
    Expression<int>? startAyahId,
    Expression<int>? endAyahId,
    Expression<String>? quote,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tafsirId != null) 'tafsir_id': tafsirId,
      if (startAyahId != null) 'start_ayah_id': startAyahId,
      if (endAyahId != null) 'end_ayah_id': endAyahId,
      if (quote != null) 'quote': quote,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  KeyPointsCompanion copyWith({
    Value<int>? id,
    Value<String>? tafsirId,
    Value<int>? startAyahId,
    Value<int>? endAyahId,
    Value<String>? quote,
    Value<DateTime>? createdAt,
  }) {
    return KeyPointsCompanion(
      id: id ?? this.id,
      tafsirId: tafsirId ?? this.tafsirId,
      startAyahId: startAyahId ?? this.startAyahId,
      endAyahId: endAyahId ?? this.endAyahId,
      quote: quote ?? this.quote,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tafsirId.present) {
      map['tafsir_id'] = Variable<String>(tafsirId.value);
    }
    if (startAyahId.present) {
      map['start_ayah_id'] = Variable<int>(startAyahId.value);
    }
    if (endAyahId.present) {
      map['end_ayah_id'] = Variable<int>(endAyahId.value);
    }
    if (quote.present) {
      map['quote'] = Variable<String>(quote.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeyPointsCompanion(')
          ..write('id: $id, ')
          ..write('tafsirId: $tafsirId, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('quote: $quote, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReflectionsTable extends Reflections
    with TableInfo<$ReflectionsTable, Reflection> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReflectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  @override
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  List<GeneratedColumn> get $columns => [ayahId, body, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reflections';
  @override
  VerificationContext validateIntegrity(
    Insertable<Reflection> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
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
  Set<GeneratedColumn> get $primaryKey => {ayahId};
  @override
  Reflection map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Reflection(
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReflectionsTable createAlias(String alias) {
    return $ReflectionsTable(attachedDatabase, alias);
  }
}

class Reflection extends DataClass implements Insertable<Reflection> {
  final int ayahId;
  final String body;
  final DateTime updatedAt;
  const Reflection({
    required this.ayahId,
    required this.body,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ayah_id'] = Variable<int>(ayahId);
    map['body'] = Variable<String>(body);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReflectionsCompanion toCompanion(bool nullToAbsent) {
    return ReflectionsCompanion(
      ayahId: Value(ayahId),
      body: Value(body),
      updatedAt: Value(updatedAt),
    );
  }

  factory Reflection.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Reflection(
      ayahId: serializer.fromJson<int>(json['ayahId']),
      body: serializer.fromJson<String>(json['body']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ayahId': serializer.toJson<int>(ayahId),
      'body': serializer.toJson<String>(body),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Reflection copyWith({int? ayahId, String? body, DateTime? updatedAt}) =>
      Reflection(
        ayahId: ayahId ?? this.ayahId,
        body: body ?? this.body,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Reflection copyWithCompanion(ReflectionsCompanion data) {
    return Reflection(
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      body: data.body.present ? data.body.value : this.body,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Reflection(')
          ..write('ayahId: $ayahId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ayahId, body, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Reflection &&
          other.ayahId == this.ayahId &&
          other.body == this.body &&
          other.updatedAt == this.updatedAt);
}

class ReflectionsCompanion extends UpdateCompanion<Reflection> {
  final Value<int> ayahId;
  final Value<String> body;
  final Value<DateTime> updatedAt;
  const ReflectionsCompanion({
    this.ayahId = const Value.absent(),
    this.body = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ReflectionsCompanion.insert({
    this.ayahId = const Value.absent(),
    required String body,
    required DateTime updatedAt,
  }) : body = Value(body),
       updatedAt = Value(updatedAt);
  static Insertable<Reflection> custom({
    Expression<int>? ayahId,
    Expression<String>? body,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (ayahId != null) 'ayah_id': ayahId,
      if (body != null) 'body': body,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ReflectionsCompanion copyWith({
    Value<int>? ayahId,
    Value<String>? body,
    Value<DateTime>? updatedAt,
  }) {
    return ReflectionsCompanion(
      ayahId: ayahId ?? this.ayahId,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReflectionsCompanion(')
          ..write('ayahId: $ayahId, ')
          ..write('body: $body, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ReadingLogTable extends ReadingLog
    with TableInfo<$ReadingLogTable, ReadingLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _secondsMeta = const VerificationMeta(
    'seconds',
  );
  @override
  late final GeneratedColumn<int> seconds = GeneratedColumn<int>(
    'seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, hour, page, goal, seconds];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    if (data.containsKey('seconds')) {
      context.handle(
        _secondsMeta,
        seconds.isAcceptableOrUnknown(data['seconds']!, _secondsMeta),
      );
    } else if (isInserting) {
      context.missing(_secondsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, hour, page, goal};
  @override
  ReadingLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingLogData(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      seconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seconds'],
      )!,
    );
  }

  @override
  $ReadingLogTable createAlias(String alias) {
    return $ReadingLogTable(attachedDatabase, alias);
  }
}

class ReadingLogData extends DataClass implements Insertable<ReadingLogData> {
  /// The local day, `yyyy-mm-dd`.
  final String day;

  /// The local hour, 0–23 (for "when you read" in the wrap-ups).
  final int hour;
  final int page;
  final String goal;
  final int seconds;
  const ReadingLogData({
    required this.day,
    required this.hour,
    required this.page,
    required this.goal,
    required this.seconds,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['hour'] = Variable<int>(hour);
    map['page'] = Variable<int>(page);
    map['goal'] = Variable<String>(goal);
    map['seconds'] = Variable<int>(seconds);
    return map;
  }

  ReadingLogCompanion toCompanion(bool nullToAbsent) {
    return ReadingLogCompanion(
      day: Value(day),
      hour: Value(hour),
      page: Value(page),
      goal: Value(goal),
      seconds: Value(seconds),
    );
  }

  factory ReadingLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingLogData(
      day: serializer.fromJson<String>(json['day']),
      hour: serializer.fromJson<int>(json['hour']),
      page: serializer.fromJson<int>(json['page']),
      goal: serializer.fromJson<String>(json['goal']),
      seconds: serializer.fromJson<int>(json['seconds']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'hour': serializer.toJson<int>(hour),
      'page': serializer.toJson<int>(page),
      'goal': serializer.toJson<String>(goal),
      'seconds': serializer.toJson<int>(seconds),
    };
  }

  ReadingLogData copyWith({
    String? day,
    int? hour,
    int? page,
    String? goal,
    int? seconds,
  }) => ReadingLogData(
    day: day ?? this.day,
    hour: hour ?? this.hour,
    page: page ?? this.page,
    goal: goal ?? this.goal,
    seconds: seconds ?? this.seconds,
  );
  ReadingLogData copyWithCompanion(ReadingLogCompanion data) {
    return ReadingLogData(
      day: data.day.present ? data.day.value : this.day,
      hour: data.hour.present ? data.hour.value : this.hour,
      page: data.page.present ? data.page.value : this.page,
      goal: data.goal.present ? data.goal.value : this.goal,
      seconds: data.seconds.present ? data.seconds.value : this.seconds,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingLogData(')
          ..write('day: $day, ')
          ..write('hour: $hour, ')
          ..write('page: $page, ')
          ..write('goal: $goal, ')
          ..write('seconds: $seconds')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, hour, page, goal, seconds);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingLogData &&
          other.day == this.day &&
          other.hour == this.hour &&
          other.page == this.page &&
          other.goal == this.goal &&
          other.seconds == this.seconds);
}

class ReadingLogCompanion extends UpdateCompanion<ReadingLogData> {
  final Value<String> day;
  final Value<int> hour;
  final Value<int> page;
  final Value<String> goal;
  final Value<int> seconds;
  final Value<int> rowid;
  const ReadingLogCompanion({
    this.day = const Value.absent(),
    this.hour = const Value.absent(),
    this.page = const Value.absent(),
    this.goal = const Value.absent(),
    this.seconds = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingLogCompanion.insert({
    required String day,
    required int hour,
    required int page,
    this.goal = const Value.absent(),
    required int seconds,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       hour = Value(hour),
       page = Value(page),
       seconds = Value(seconds);
  static Insertable<ReadingLogData> custom({
    Expression<String>? day,
    Expression<int>? hour,
    Expression<int>? page,
    Expression<String>? goal,
    Expression<int>? seconds,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (hour != null) 'hour': hour,
      if (page != null) 'page': page,
      if (goal != null) 'goal': goal,
      if (seconds != null) 'seconds': seconds,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingLogCompanion copyWith({
    Value<String>? day,
    Value<int>? hour,
    Value<int>? page,
    Value<String>? goal,
    Value<int>? seconds,
    Value<int>? rowid,
  }) {
    return ReadingLogCompanion(
      day: day ?? this.day,
      hour: hour ?? this.hour,
      page: page ?? this.page,
      goal: goal ?? this.goal,
      seconds: seconds ?? this.seconds,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (seconds.present) {
      map['seconds'] = Variable<int>(seconds.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReadingLogCompanion(')
          ..write('day: $day, ')
          ..write('hour: $hour, ')
          ..write('page: $page, ')
          ..write('goal: $goal, ')
          ..write('seconds: $seconds, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserGoalsTable extends UserGoals
    with TableInfo<$UserGoalsTable, UserGoal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserGoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measureMeta = const VerificationMeta(
    'measure',
  );
  @override
  late final GeneratedColumn<String> measure = GeneratedColumn<String>(
    'measure',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perMeta = const VerificationMeta('per');
  @override
  late final GeneratedColumn<String> per = GeneratedColumn<String>(
    'per',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('day'),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _startDayMeta = const VerificationMeta(
    'startDay',
  );
  @override
  late final GeneratedColumn<String> startDay = GeneratedColumn<String>(
    'start_day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    measure,
    amount,
    per,
    position,
    startDay,
    weekdays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserGoal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('measure')) {
      context.handle(
        _measureMeta,
        measure.isAcceptableOrUnknown(data['measure']!, _measureMeta),
      );
    } else if (isInserting) {
      context.missing(_measureMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('per')) {
      context.handle(
        _perMeta,
        per.isAcceptableOrUnknown(data['per']!, _perMeta),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('start_day')) {
      context.handle(
        _startDayMeta,
        startDay.isAcceptableOrUnknown(data['start_day']!, _startDayMeta),
      );
    } else if (isInserting) {
      context.missing(_startDayMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind};
  @override
  UserGoal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserGoal(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      measure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measure'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      per: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}per'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      startDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_day'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
    );
  }

  @override
  $UserGoalsTable createAlias(String alias) {
    return $UserGoalsTable(attachedDatabase, alias);
  }
}

class UserGoal extends DataClass implements Insertable<UserGoal> {
  /// `quran`, `hadith` or `card:<id>`.
  final String kind;

  /// `pages`, `khatm` or `minutes` for the Quran; `count` for hadith.
  final String measure;

  /// Pages, days (khatm), minutes, or hadith.
  final int amount;

  /// `day` or `week` (pages and hadith; khatm and minutes are daily).
  final String per;

  /// Quran: the goal's own place in the mushaf, the page it opens on.
  final int position;

  /// The day (`yyyy-mm-dd`) it was set; a khatm counts pages from here.
  final String startDay;

  /// Dua card routines: the days it is for, a bit per weekday (Monday = 1,
  /// Sunday = 64); 0 is every day.
  final int weekdays;
  const UserGoal({
    required this.kind,
    required this.measure,
    required this.amount,
    required this.per,
    required this.position,
    required this.startDay,
    required this.weekdays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['measure'] = Variable<String>(measure);
    map['amount'] = Variable<int>(amount);
    map['per'] = Variable<String>(per);
    map['position'] = Variable<int>(position);
    map['start_day'] = Variable<String>(startDay);
    map['weekdays'] = Variable<int>(weekdays);
    return map;
  }

  UserGoalsCompanion toCompanion(bool nullToAbsent) {
    return UserGoalsCompanion(
      kind: Value(kind),
      measure: Value(measure),
      amount: Value(amount),
      per: Value(per),
      position: Value(position),
      startDay: Value(startDay),
      weekdays: Value(weekdays),
    );
  }

  factory UserGoal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserGoal(
      kind: serializer.fromJson<String>(json['kind']),
      measure: serializer.fromJson<String>(json['measure']),
      amount: serializer.fromJson<int>(json['amount']),
      per: serializer.fromJson<String>(json['per']),
      position: serializer.fromJson<int>(json['position']),
      startDay: serializer.fromJson<String>(json['startDay']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'measure': serializer.toJson<String>(measure),
      'amount': serializer.toJson<int>(amount),
      'per': serializer.toJson<String>(per),
      'position': serializer.toJson<int>(position),
      'startDay': serializer.toJson<String>(startDay),
      'weekdays': serializer.toJson<int>(weekdays),
    };
  }

  UserGoal copyWith({
    String? kind,
    String? measure,
    int? amount,
    String? per,
    int? position,
    String? startDay,
    int? weekdays,
  }) => UserGoal(
    kind: kind ?? this.kind,
    measure: measure ?? this.measure,
    amount: amount ?? this.amount,
    per: per ?? this.per,
    position: position ?? this.position,
    startDay: startDay ?? this.startDay,
    weekdays: weekdays ?? this.weekdays,
  );
  UserGoal copyWithCompanion(UserGoalsCompanion data) {
    return UserGoal(
      kind: data.kind.present ? data.kind.value : this.kind,
      measure: data.measure.present ? data.measure.value : this.measure,
      amount: data.amount.present ? data.amount.value : this.amount,
      per: data.per.present ? data.per.value : this.per,
      position: data.position.present ? data.position.value : this.position,
      startDay: data.startDay.present ? data.startDay.value : this.startDay,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserGoal(')
          ..write('kind: $kind, ')
          ..write('measure: $measure, ')
          ..write('amount: $amount, ')
          ..write('per: $per, ')
          ..write('position: $position, ')
          ..write('startDay: $startDay, ')
          ..write('weekdays: $weekdays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(kind, measure, amount, per, position, startDay, weekdays);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserGoal &&
          other.kind == this.kind &&
          other.measure == this.measure &&
          other.amount == this.amount &&
          other.per == this.per &&
          other.position == this.position &&
          other.startDay == this.startDay &&
          other.weekdays == this.weekdays);
}

class UserGoalsCompanion extends UpdateCompanion<UserGoal> {
  final Value<String> kind;
  final Value<String> measure;
  final Value<int> amount;
  final Value<String> per;
  final Value<int> position;
  final Value<String> startDay;
  final Value<int> weekdays;
  final Value<int> rowid;
  const UserGoalsCompanion({
    this.kind = const Value.absent(),
    this.measure = const Value.absent(),
    this.amount = const Value.absent(),
    this.per = const Value.absent(),
    this.position = const Value.absent(),
    this.startDay = const Value.absent(),
    this.weekdays = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserGoalsCompanion.insert({
    required String kind,
    required String measure,
    required int amount,
    this.per = const Value.absent(),
    this.position = const Value.absent(),
    required String startDay,
    this.weekdays = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       measure = Value(measure),
       amount = Value(amount),
       startDay = Value(startDay);
  static Insertable<UserGoal> custom({
    Expression<String>? kind,
    Expression<String>? measure,
    Expression<int>? amount,
    Expression<String>? per,
    Expression<int>? position,
    Expression<String>? startDay,
    Expression<int>? weekdays,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (measure != null) 'measure': measure,
      if (amount != null) 'amount': amount,
      if (per != null) 'per': per,
      if (position != null) 'position': position,
      if (startDay != null) 'start_day': startDay,
      if (weekdays != null) 'weekdays': weekdays,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserGoalsCompanion copyWith({
    Value<String>? kind,
    Value<String>? measure,
    Value<int>? amount,
    Value<String>? per,
    Value<int>? position,
    Value<String>? startDay,
    Value<int>? weekdays,
    Value<int>? rowid,
  }) {
    return UserGoalsCompanion(
      kind: kind ?? this.kind,
      measure: measure ?? this.measure,
      amount: amount ?? this.amount,
      per: per ?? this.per,
      position: position ?? this.position,
      startDay: startDay ?? this.startDay,
      weekdays: weekdays ?? this.weekdays,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (measure.present) {
      map['measure'] = Variable<String>(measure.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (per.present) {
      map['per'] = Variable<String>(per.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (startDay.present) {
      map['start_day'] = Variable<String>(startDay.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserGoalsCompanion(')
          ..write('kind: $kind, ')
          ..write('measure: $measure, ')
          ..write('amount: $amount, ')
          ..write('per: $per, ')
          ..write('position: $position, ')
          ..write('startDay: $startDay, ')
          ..write('weekdays: $weekdays, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalTicksTable extends GoalTicks
    with TableInfo<$GoalTicksTable, GoalTick> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalTicksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, goal, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_ticks';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalTick> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    } else if (isInserting) {
      context.missing(_goalMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, goal};
  @override
  GoalTick map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalTick(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $GoalTicksTable createAlias(String alias) {
    return $GoalTicksTable(attachedDatabase, alias);
  }
}

class GoalTick extends DataClass implements Insertable<GoalTick> {
  final String day;
  final String goal;
  final int count;
  const GoalTick({required this.day, required this.goal, required this.count});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['goal'] = Variable<String>(goal);
    map['count'] = Variable<int>(count);
    return map;
  }

  GoalTicksCompanion toCompanion(bool nullToAbsent) {
    return GoalTicksCompanion(
      day: Value(day),
      goal: Value(goal),
      count: Value(count),
    );
  }

  factory GoalTick.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalTick(
      day: serializer.fromJson<String>(json['day']),
      goal: serializer.fromJson<String>(json['goal']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'goal': serializer.toJson<String>(goal),
      'count': serializer.toJson<int>(count),
    };
  }

  GoalTick copyWith({String? day, String? goal, int? count}) => GoalTick(
    day: day ?? this.day,
    goal: goal ?? this.goal,
    count: count ?? this.count,
  );
  GoalTick copyWithCompanion(GoalTicksCompanion data) {
    return GoalTick(
      day: data.day.present ? data.day.value : this.day,
      goal: data.goal.present ? data.goal.value : this.goal,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalTick(')
          ..write('day: $day, ')
          ..write('goal: $goal, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, goal, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalTick &&
          other.day == this.day &&
          other.goal == this.goal &&
          other.count == this.count);
}

class GoalTicksCompanion extends UpdateCompanion<GoalTick> {
  final Value<String> day;
  final Value<String> goal;
  final Value<int> count;
  final Value<int> rowid;
  const GoalTicksCompanion({
    this.day = const Value.absent(),
    this.goal = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalTicksCompanion.insert({
    required String day,
    required String goal,
    required int count,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       goal = Value(goal),
       count = Value(count);
  static Insertable<GoalTick> custom({
    Expression<String>? day,
    Expression<String>? goal,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (goal != null) 'goal': goal,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalTicksCompanion copyWith({
    Value<String>? day,
    Value<String>? goal,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return GoalTicksCompanion(
      day: day ?? this.day,
      goal: goal ?? this.goal,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalTicksCompanion(')
          ..write('day: $day, ')
          ..write('goal: $goal, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DuaCardsTable extends DuaCards with TableInfo<$DuaCardsTable, DuaCard> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuaCardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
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
  static const VerificationMeta _fromNameMeta = const VerificationMeta(
    'fromName',
  );
  @override
  late final GeneratedColumn<String> fromName = GeneratedColumn<String>(
    'from_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAt, fromName];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaCard> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('from_name')) {
      context.handle(
        _fromNameMeta,
        fromName.isAcceptableOrUnknown(data['from_name']!, _fromNameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DuaCard map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaCard(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      fromName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_name'],
      ),
    );
  }

  @override
  $DuaCardsTable createAlias(String alias) {
    return $DuaCardsTable(attachedDatabase, alias);
  }
}

class DuaCard extends DataClass implements Insertable<DuaCard> {
  final int id;
  final String name;
  final DateTime createdAt;

  /// Who sent it, for a card added from someone's link or code.
  final String? fromName;
  const DuaCard({
    required this.id,
    required this.name,
    required this.createdAt,
    this.fromName,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || fromName != null) {
      map['from_name'] = Variable<String>(fromName);
    }
    return map;
  }

  DuaCardsCompanion toCompanion(bool nullToAbsent) {
    return DuaCardsCompanion(
      id: Value(id),
      name: Value(name),
      createdAt: Value(createdAt),
      fromName: fromName == null && nullToAbsent
          ? const Value.absent()
          : Value(fromName),
    );
  }

  factory DuaCard.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaCard(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      fromName: serializer.fromJson<String?>(json['fromName']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'fromName': serializer.toJson<String?>(fromName),
    };
  }

  DuaCard copyWith({
    int? id,
    String? name,
    DateTime? createdAt,
    Value<String?> fromName = const Value.absent(),
  }) => DuaCard(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    fromName: fromName.present ? fromName.value : this.fromName,
  );
  DuaCard copyWithCompanion(DuaCardsCompanion data) {
    return DuaCard(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      fromName: data.fromName.present ? data.fromName.value : this.fromName,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaCard(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('fromName: $fromName')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAt, fromName);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaCard &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.fromName == this.fromName);
}

class DuaCardsCompanion extends UpdateCompanion<DuaCard> {
  final Value<int> id;
  final Value<String> name;
  final Value<DateTime> createdAt;
  final Value<String?> fromName;
  const DuaCardsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.fromName = const Value.absent(),
  });
  DuaCardsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DateTime createdAt,
    this.fromName = const Value.absent(),
  }) : name = Value(name),
       createdAt = Value(createdAt);
  static Insertable<DuaCard> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<String>? fromName,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (fromName != null) 'from_name': fromName,
    });
  }

  DuaCardsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DateTime>? createdAt,
    Value<String?>? fromName,
  }) {
    return DuaCardsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      fromName: fromName ?? this.fromName,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (fromName.present) {
      map['from_name'] = Variable<String>(fromName.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaCardsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('fromName: $fromName')
          ..write(')'))
        .toString();
  }
}

class $DuaCardItemsTable extends DuaCardItems
    with TableInfo<$DuaCardItemsTable, DuaCardItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DuaCardItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cardMeta = const VerificationMeta('card');
  @override
  late final GeneratedColumn<int> card = GeneratedColumn<int>(
    'card',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refMeta = const VerificationMeta('ref');
  @override
  late final GeneratedColumn<String> ref = GeneratedColumn<String>(
    'ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ayahFromMeta = const VerificationMeta(
    'ayahFrom',
  );
  @override
  late final GeneratedColumn<int> ayahFrom = GeneratedColumn<int>(
    'ayah_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ayahToMeta = const VerificationMeta('ayahTo');
  @override
  late final GeneratedColumn<int> ayahTo = GeneratedColumn<int>(
    'ayah_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _repeatMeta = const VerificationMeta('repeat');
  @override
  late final GeneratedColumn<int> repeat = GeneratedColumn<int>(
    'repeat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    card,
    position,
    kind,
    ref,
    ayahFrom,
    ayahTo,
    title,
    body,
    repeat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_card_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaCardItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card')) {
      context.handle(
        _cardMeta,
        card.isAcceptableOrUnknown(data['card']!, _cardMeta),
      );
    } else if (isInserting) {
      context.missing(_cardMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('ref')) {
      context.handle(
        _refMeta,
        ref.isAcceptableOrUnknown(data['ref']!, _refMeta),
      );
    }
    if (data.containsKey('ayah_from')) {
      context.handle(
        _ayahFromMeta,
        ayahFrom.isAcceptableOrUnknown(data['ayah_from']!, _ayahFromMeta),
      );
    }
    if (data.containsKey('ayah_to')) {
      context.handle(
        _ayahToMeta,
        ayahTo.isAcceptableOrUnknown(data['ayah_to']!, _ayahToMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('repeat')) {
      context.handle(
        _repeatMeta,
        repeat.isAcceptableOrUnknown(data['repeat']!, _repeatMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DuaCardItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaCardItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      card: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      ref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref'],
      )!,
      ayahFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_from'],
      ),
      ayahTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_to'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      repeat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repeat'],
      )!,
    );
  }

  @override
  $DuaCardItemsTable createAlias(String alias) {
    return $DuaCardItemsTable(attachedDatabase, alias);
  }
}

class DuaCardItem extends DataClass implements Insertable<DuaCardItem> {
  final int id;
  final int card;
  final int position;

  /// `quran`, `own`, `dua` (a dua found in hadith) or `daily` (Hisn al-Muslim).
  final String kind;

  /// `dua`: its dua id in the hadith pack; `daily`: its Hisn number.
  final String ref;

  /// Quran: the first and last ayah id of the range.
  final int? ayahFrom;
  final int? ayahTo;

  /// Own words: a title and the text, written by the person.
  final String title;
  final String body;

  /// How many times it is recited each time.
  final int repeat;
  const DuaCardItem({
    required this.id,
    required this.card,
    required this.position,
    required this.kind,
    required this.ref,
    this.ayahFrom,
    this.ayahTo,
    required this.title,
    required this.body,
    required this.repeat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card'] = Variable<int>(card);
    map['position'] = Variable<int>(position);
    map['kind'] = Variable<String>(kind);
    map['ref'] = Variable<String>(ref);
    if (!nullToAbsent || ayahFrom != null) {
      map['ayah_from'] = Variable<int>(ayahFrom);
    }
    if (!nullToAbsent || ayahTo != null) {
      map['ayah_to'] = Variable<int>(ayahTo);
    }
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['repeat'] = Variable<int>(repeat);
    return map;
  }

  DuaCardItemsCompanion toCompanion(bool nullToAbsent) {
    return DuaCardItemsCompanion(
      id: Value(id),
      card: Value(card),
      position: Value(position),
      kind: Value(kind),
      ref: Value(ref),
      ayahFrom: ayahFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(ayahFrom),
      ayahTo: ayahTo == null && nullToAbsent
          ? const Value.absent()
          : Value(ayahTo),
      title: Value(title),
      body: Value(body),
      repeat: Value(repeat),
    );
  }

  factory DuaCardItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaCardItem(
      id: serializer.fromJson<int>(json['id']),
      card: serializer.fromJson<int>(json['card']),
      position: serializer.fromJson<int>(json['position']),
      kind: serializer.fromJson<String>(json['kind']),
      ref: serializer.fromJson<String>(json['ref']),
      ayahFrom: serializer.fromJson<int?>(json['ayahFrom']),
      ayahTo: serializer.fromJson<int?>(json['ayahTo']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      repeat: serializer.fromJson<int>(json['repeat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'card': serializer.toJson<int>(card),
      'position': serializer.toJson<int>(position),
      'kind': serializer.toJson<String>(kind),
      'ref': serializer.toJson<String>(ref),
      'ayahFrom': serializer.toJson<int?>(ayahFrom),
      'ayahTo': serializer.toJson<int?>(ayahTo),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'repeat': serializer.toJson<int>(repeat),
    };
  }

  DuaCardItem copyWith({
    int? id,
    int? card,
    int? position,
    String? kind,
    String? ref,
    Value<int?> ayahFrom = const Value.absent(),
    Value<int?> ayahTo = const Value.absent(),
    String? title,
    String? body,
    int? repeat,
  }) => DuaCardItem(
    id: id ?? this.id,
    card: card ?? this.card,
    position: position ?? this.position,
    kind: kind ?? this.kind,
    ref: ref ?? this.ref,
    ayahFrom: ayahFrom.present ? ayahFrom.value : this.ayahFrom,
    ayahTo: ayahTo.present ? ayahTo.value : this.ayahTo,
    title: title ?? this.title,
    body: body ?? this.body,
    repeat: repeat ?? this.repeat,
  );
  DuaCardItem copyWithCompanion(DuaCardItemsCompanion data) {
    return DuaCardItem(
      id: data.id.present ? data.id.value : this.id,
      card: data.card.present ? data.card.value : this.card,
      position: data.position.present ? data.position.value : this.position,
      kind: data.kind.present ? data.kind.value : this.kind,
      ref: data.ref.present ? data.ref.value : this.ref,
      ayahFrom: data.ayahFrom.present ? data.ayahFrom.value : this.ayahFrom,
      ayahTo: data.ayahTo.present ? data.ayahTo.value : this.ayahTo,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      repeat: data.repeat.present ? data.repeat.value : this.repeat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaCardItem(')
          ..write('id: $id, ')
          ..write('card: $card, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('ayahFrom: $ayahFrom, ')
          ..write('ayahTo: $ayahTo, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('repeat: $repeat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    card,
    position,
    kind,
    ref,
    ayahFrom,
    ayahTo,
    title,
    body,
    repeat,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaCardItem &&
          other.id == this.id &&
          other.card == this.card &&
          other.position == this.position &&
          other.kind == this.kind &&
          other.ref == this.ref &&
          other.ayahFrom == this.ayahFrom &&
          other.ayahTo == this.ayahTo &&
          other.title == this.title &&
          other.body == this.body &&
          other.repeat == this.repeat);
}

class DuaCardItemsCompanion extends UpdateCompanion<DuaCardItem> {
  final Value<int> id;
  final Value<int> card;
  final Value<int> position;
  final Value<String> kind;
  final Value<String> ref;
  final Value<int?> ayahFrom;
  final Value<int?> ayahTo;
  final Value<String> title;
  final Value<String> body;
  final Value<int> repeat;
  const DuaCardItemsCompanion({
    this.id = const Value.absent(),
    this.card = const Value.absent(),
    this.position = const Value.absent(),
    this.kind = const Value.absent(),
    this.ref = const Value.absent(),
    this.ayahFrom = const Value.absent(),
    this.ayahTo = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.repeat = const Value.absent(),
  });
  DuaCardItemsCompanion.insert({
    this.id = const Value.absent(),
    required int card,
    required int position,
    required String kind,
    this.ref = const Value.absent(),
    this.ayahFrom = const Value.absent(),
    this.ayahTo = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.repeat = const Value.absent(),
  }) : card = Value(card),
       position = Value(position),
       kind = Value(kind);
  static Insertable<DuaCardItem> custom({
    Expression<int>? id,
    Expression<int>? card,
    Expression<int>? position,
    Expression<String>? kind,
    Expression<String>? ref,
    Expression<int>? ayahFrom,
    Expression<int>? ayahTo,
    Expression<String>? title,
    Expression<String>? body,
    Expression<int>? repeat,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (card != null) 'card': card,
      if (position != null) 'position': position,
      if (kind != null) 'kind': kind,
      if (ref != null) 'ref': ref,
      if (ayahFrom != null) 'ayah_from': ayahFrom,
      if (ayahTo != null) 'ayah_to': ayahTo,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (repeat != null) 'repeat': repeat,
    });
  }

  DuaCardItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? card,
    Value<int>? position,
    Value<String>? kind,
    Value<String>? ref,
    Value<int?>? ayahFrom,
    Value<int?>? ayahTo,
    Value<String>? title,
    Value<String>? body,
    Value<int>? repeat,
  }) {
    return DuaCardItemsCompanion(
      id: id ?? this.id,
      card: card ?? this.card,
      position: position ?? this.position,
      kind: kind ?? this.kind,
      ref: ref ?? this.ref,
      ayahFrom: ayahFrom ?? this.ayahFrom,
      ayahTo: ayahTo ?? this.ayahTo,
      title: title ?? this.title,
      body: body ?? this.body,
      repeat: repeat ?? this.repeat,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (card.present) {
      map['card'] = Variable<int>(card.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (ref.present) {
      map['ref'] = Variable<String>(ref.value);
    }
    if (ayahFrom.present) {
      map['ayah_from'] = Variable<int>(ayahFrom.value);
    }
    if (ayahTo.present) {
      map['ayah_to'] = Variable<int>(ayahTo.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (repeat.present) {
      map['repeat'] = Variable<int>(repeat.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaCardItemsCompanion(')
          ..write('id: $id, ')
          ..write('card: $card, ')
          ..write('position: $position, ')
          ..write('kind: $kind, ')
          ..write('ref: $ref, ')
          ..write('ayahFrom: $ayahFrom, ')
          ..write('ayahTo: $ayahTo, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('repeat: $repeat')
          ..write(')'))
        .toString();
  }
}

class $GoalRemindersTable extends GoalReminders
    with TableInfo<$GoalRemindersTable, GoalReminder> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalRemindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _goalMeta = const VerificationMeta('goal');
  @override
  late final GeneratedColumn<String> goal = GeneratedColumn<String>(
    'goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prayerMeta = const VerificationMeta('prayer');
  @override
  late final GeneratedColumn<String> prayer = GeneratedColumn<String>(
    'prayer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offsetMeta = const VerificationMeta('offset');
  @override
  late final GeneratedColumn<int> offset = GeneratedColumn<int>(
    'offset',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    goal,
    mode,
    prayer,
    offset,
    minuteOfDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goal_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<GoalReminder> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('goal')) {
      context.handle(
        _goalMeta,
        goal.isAcceptableOrUnknown(data['goal']!, _goalMeta),
      );
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('prayer')) {
      context.handle(
        _prayerMeta,
        prayer.isAcceptableOrUnknown(data['prayer']!, _prayerMeta),
      );
    }
    if (data.containsKey('offset')) {
      context.handle(
        _offsetMeta,
        offset.isAcceptableOrUnknown(data['offset']!, _offsetMeta),
      );
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GoalReminder map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GoalReminder(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      goal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      prayer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prayer'],
      ),
      offset: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      ),
    );
  }

  @override
  $GoalRemindersTable createAlias(String alias) {
    return $GoalRemindersTable(attachedDatabase, alias);
  }
}

class GoalReminder extends DataClass implements Insertable<GoalReminder> {
  final int id;
  final String goal;

  /// `prayer`: [offset] minutes after (negative: before) [prayer];
  /// `time`: at [minuteOfDay].
  final String mode;
  final String? prayer;
  final int offset;
  final int? minuteOfDay;
  const GoalReminder({
    required this.id,
    required this.goal,
    required this.mode,
    this.prayer,
    required this.offset,
    this.minuteOfDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['goal'] = Variable<String>(goal);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || prayer != null) {
      map['prayer'] = Variable<String>(prayer);
    }
    map['offset'] = Variable<int>(offset);
    if (!nullToAbsent || minuteOfDay != null) {
      map['minute_of_day'] = Variable<int>(minuteOfDay);
    }
    return map;
  }

  GoalRemindersCompanion toCompanion(bool nullToAbsent) {
    return GoalRemindersCompanion(
      id: Value(id),
      goal: Value(goal),
      mode: Value(mode),
      prayer: prayer == null && nullToAbsent
          ? const Value.absent()
          : Value(prayer),
      offset: Value(offset),
      minuteOfDay: minuteOfDay == null && nullToAbsent
          ? const Value.absent()
          : Value(minuteOfDay),
    );
  }

  factory GoalReminder.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GoalReminder(
      id: serializer.fromJson<int>(json['id']),
      goal: serializer.fromJson<String>(json['goal']),
      mode: serializer.fromJson<String>(json['mode']),
      prayer: serializer.fromJson<String?>(json['prayer']),
      offset: serializer.fromJson<int>(json['offset']),
      minuteOfDay: serializer.fromJson<int?>(json['minuteOfDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'goal': serializer.toJson<String>(goal),
      'mode': serializer.toJson<String>(mode),
      'prayer': serializer.toJson<String?>(prayer),
      'offset': serializer.toJson<int>(offset),
      'minuteOfDay': serializer.toJson<int?>(minuteOfDay),
    };
  }

  GoalReminder copyWith({
    int? id,
    String? goal,
    String? mode,
    Value<String?> prayer = const Value.absent(),
    int? offset,
    Value<int?> minuteOfDay = const Value.absent(),
  }) => GoalReminder(
    id: id ?? this.id,
    goal: goal ?? this.goal,
    mode: mode ?? this.mode,
    prayer: prayer.present ? prayer.value : this.prayer,
    offset: offset ?? this.offset,
    minuteOfDay: minuteOfDay.present ? minuteOfDay.value : this.minuteOfDay,
  );
  GoalReminder copyWithCompanion(GoalRemindersCompanion data) {
    return GoalReminder(
      id: data.id.present ? data.id.value : this.id,
      goal: data.goal.present ? data.goal.value : this.goal,
      mode: data.mode.present ? data.mode.value : this.mode,
      prayer: data.prayer.present ? data.prayer.value : this.prayer,
      offset: data.offset.present ? data.offset.value : this.offset,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GoalReminder(')
          ..write('id: $id, ')
          ..write('goal: $goal, ')
          ..write('mode: $mode, ')
          ..write('prayer: $prayer, ')
          ..write('offset: $offset, ')
          ..write('minuteOfDay: $minuteOfDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, goal, mode, prayer, offset, minuteOfDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GoalReminder &&
          other.id == this.id &&
          other.goal == this.goal &&
          other.mode == this.mode &&
          other.prayer == this.prayer &&
          other.offset == this.offset &&
          other.minuteOfDay == this.minuteOfDay);
}

class GoalRemindersCompanion extends UpdateCompanion<GoalReminder> {
  final Value<int> id;
  final Value<String> goal;
  final Value<String> mode;
  final Value<String?> prayer;
  final Value<int> offset;
  final Value<int?> minuteOfDay;
  const GoalRemindersCompanion({
    this.id = const Value.absent(),
    this.goal = const Value.absent(),
    this.mode = const Value.absent(),
    this.prayer = const Value.absent(),
    this.offset = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
  });
  GoalRemindersCompanion.insert({
    this.id = const Value.absent(),
    this.goal = const Value.absent(),
    required String mode,
    this.prayer = const Value.absent(),
    this.offset = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
  }) : mode = Value(mode);
  static Insertable<GoalReminder> custom({
    Expression<int>? id,
    Expression<String>? goal,
    Expression<String>? mode,
    Expression<String>? prayer,
    Expression<int>? offset,
    Expression<int>? minuteOfDay,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (goal != null) 'goal': goal,
      if (mode != null) 'mode': mode,
      if (prayer != null) 'prayer': prayer,
      if (offset != null) 'offset': offset,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
    });
  }

  GoalRemindersCompanion copyWith({
    Value<int>? id,
    Value<String>? goal,
    Value<String>? mode,
    Value<String?>? prayer,
    Value<int>? offset,
    Value<int?>? minuteOfDay,
  }) {
    return GoalRemindersCompanion(
      id: id ?? this.id,
      goal: goal ?? this.goal,
      mode: mode ?? this.mode,
      prayer: prayer ?? this.prayer,
      offset: offset ?? this.offset,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (goal.present) {
      map['goal'] = Variable<String>(goal.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (prayer.present) {
      map['prayer'] = Variable<String>(prayer.value);
    }
    if (offset.present) {
      map['offset'] = Variable<int>(offset.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalRemindersCompanion(')
          ..write('id: $id, ')
          ..write('goal: $goal, ')
          ..write('mode: $mode, ')
          ..write('prayer: $prayer, ')
          ..write('offset: $offset, ')
          ..write('minuteOfDay: $minuteOfDay')
          ..write(')'))
        .toString();
  }
}

class $SyncMirrorTable extends SyncMirror
    with TableInfo<$SyncMirrorTable, SyncMirrorData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMirrorTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tblMeta = const VerificationMeta('tbl');
  @override
  late final GeneratedColumn<String> tbl = GeneratedColumn<String>(
    'tbl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<String> hash = GeneratedColumn<String>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tbl, key, hash];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_mirror';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncMirrorData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tbl')) {
      context.handle(
        _tblMeta,
        tbl.isAcceptableOrUnknown(data['tbl']!, _tblMeta),
      );
    } else if (isInserting) {
      context.missing(_tblMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tbl, key};
  @override
  SyncMirrorData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMirrorData(
      tbl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tbl'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hash'],
      )!,
    );
  }

  @override
  $SyncMirrorTable createAlias(String alias) {
    return $SyncMirrorTable(attachedDatabase, alias);
  }
}

class SyncMirrorData extends DataClass implements Insertable<SyncMirrorData> {
  final String tbl;
  final String key;
  final String hash;
  const SyncMirrorData({
    required this.tbl,
    required this.key,
    required this.hash,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tbl'] = Variable<String>(tbl);
    map['key'] = Variable<String>(key);
    map['hash'] = Variable<String>(hash);
    return map;
  }

  SyncMirrorCompanion toCompanion(bool nullToAbsent) {
    return SyncMirrorCompanion(
      tbl: Value(tbl),
      key: Value(key),
      hash: Value(hash),
    );
  }

  factory SyncMirrorData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMirrorData(
      tbl: serializer.fromJson<String>(json['tbl']),
      key: serializer.fromJson<String>(json['key']),
      hash: serializer.fromJson<String>(json['hash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tbl': serializer.toJson<String>(tbl),
      'key': serializer.toJson<String>(key),
      'hash': serializer.toJson<String>(hash),
    };
  }

  SyncMirrorData copyWith({String? tbl, String? key, String? hash}) =>
      SyncMirrorData(
        tbl: tbl ?? this.tbl,
        key: key ?? this.key,
        hash: hash ?? this.hash,
      );
  SyncMirrorData copyWithCompanion(SyncMirrorCompanion data) {
    return SyncMirrorData(
      tbl: data.tbl.present ? data.tbl.value : this.tbl,
      key: data.key.present ? data.key.value : this.key,
      hash: data.hash.present ? data.hash.value : this.hash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMirrorData(')
          ..write('tbl: $tbl, ')
          ..write('key: $key, ')
          ..write('hash: $hash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tbl, key, hash);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMirrorData &&
          other.tbl == this.tbl &&
          other.key == this.key &&
          other.hash == this.hash);
}

class SyncMirrorCompanion extends UpdateCompanion<SyncMirrorData> {
  final Value<String> tbl;
  final Value<String> key;
  final Value<String> hash;
  final Value<int> rowid;
  const SyncMirrorCompanion({
    this.tbl = const Value.absent(),
    this.key = const Value.absent(),
    this.hash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMirrorCompanion.insert({
    required String tbl,
    required String key,
    required String hash,
    this.rowid = const Value.absent(),
  }) : tbl = Value(tbl),
       key = Value(key),
       hash = Value(hash);
  static Insertable<SyncMirrorData> custom({
    Expression<String>? tbl,
    Expression<String>? key,
    Expression<String>? hash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tbl != null) 'tbl': tbl,
      if (key != null) 'key': key,
      if (hash != null) 'hash': hash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMirrorCompanion copyWith({
    Value<String>? tbl,
    Value<String>? key,
    Value<String>? hash,
    Value<int>? rowid,
  }) {
    return SyncMirrorCompanion(
      tbl: tbl ?? this.tbl,
      key: key ?? this.key,
      hash: hash ?? this.hash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tbl.present) {
      map['tbl'] = Variable<String>(tbl.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (hash.present) {
      map['hash'] = Variable<String>(hash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMirrorCompanion(')
          ..write('tbl: $tbl, ')
          ..write('key: $key, ')
          ..write('hash: $hash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncIdsTable extends SyncIds with TableInfo<$SyncIdsTable, SyncId> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncIdsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tblMeta = const VerificationMeta('tbl');
  @override
  late final GeneratedColumn<String> tbl = GeneratedColumn<String>(
    'tbl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tbl, localId, uid];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_ids';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncId> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tbl')) {
      context.handle(
        _tblMeta,
        tbl.isAcceptableOrUnknown(data['tbl']!, _tblMeta),
      );
    } else if (isInserting) {
      context.missing(_tblMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tbl, localId};
  @override
  SyncId map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncId(
      tbl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tbl'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
    );
  }

  @override
  $SyncIdsTable createAlias(String alias) {
    return $SyncIdsTable(attachedDatabase, alias);
  }
}

class SyncId extends DataClass implements Insertable<SyncId> {
  final String tbl;
  final int localId;
  final String uid;
  const SyncId({required this.tbl, required this.localId, required this.uid});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tbl'] = Variable<String>(tbl);
    map['local_id'] = Variable<int>(localId);
    map['uid'] = Variable<String>(uid);
    return map;
  }

  SyncIdsCompanion toCompanion(bool nullToAbsent) {
    return SyncIdsCompanion(
      tbl: Value(tbl),
      localId: Value(localId),
      uid: Value(uid),
    );
  }

  factory SyncId.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncId(
      tbl: serializer.fromJson<String>(json['tbl']),
      localId: serializer.fromJson<int>(json['localId']),
      uid: serializer.fromJson<String>(json['uid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tbl': serializer.toJson<String>(tbl),
      'localId': serializer.toJson<int>(localId),
      'uid': serializer.toJson<String>(uid),
    };
  }

  SyncId copyWith({String? tbl, int? localId, String? uid}) => SyncId(
    tbl: tbl ?? this.tbl,
    localId: localId ?? this.localId,
    uid: uid ?? this.uid,
  );
  SyncId copyWithCompanion(SyncIdsCompanion data) {
    return SyncId(
      tbl: data.tbl.present ? data.tbl.value : this.tbl,
      localId: data.localId.present ? data.localId.value : this.localId,
      uid: data.uid.present ? data.uid.value : this.uid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncId(')
          ..write('tbl: $tbl, ')
          ..write('localId: $localId, ')
          ..write('uid: $uid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tbl, localId, uid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncId &&
          other.tbl == this.tbl &&
          other.localId == this.localId &&
          other.uid == this.uid);
}

class SyncIdsCompanion extends UpdateCompanion<SyncId> {
  final Value<String> tbl;
  final Value<int> localId;
  final Value<String> uid;
  final Value<int> rowid;
  const SyncIdsCompanion({
    this.tbl = const Value.absent(),
    this.localId = const Value.absent(),
    this.uid = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncIdsCompanion.insert({
    required String tbl,
    required int localId,
    required String uid,
    this.rowid = const Value.absent(),
  }) : tbl = Value(tbl),
       localId = Value(localId),
       uid = Value(uid);
  static Insertable<SyncId> custom({
    Expression<String>? tbl,
    Expression<int>? localId,
    Expression<String>? uid,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tbl != null) 'tbl': tbl,
      if (localId != null) 'local_id': localId,
      if (uid != null) 'uid': uid,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncIdsCompanion copyWith({
    Value<String>? tbl,
    Value<int>? localId,
    Value<String>? uid,
    Value<int>? rowid,
  }) {
    return SyncIdsCompanion(
      tbl: tbl ?? this.tbl,
      localId: localId ?? this.localId,
      uid: uid ?? this.uid,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tbl.present) {
      map['tbl'] = Variable<String>(tbl.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncIdsCompanion(')
          ..write('tbl: $tbl, ')
          ..write('localId: $localId, ')
          ..write('uid: $uid, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncRemoteTable extends SyncRemote
    with TableInfo<$SyncRemoteTable, SyncRemoteData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncRemoteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tblMeta = const VerificationMeta('tbl');
  @override
  late final GeneratedColumn<String> tbl = GeneratedColumn<String>(
    'tbl',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [tbl, key, device, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_remote';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncRemoteData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tbl')) {
      context.handle(
        _tblMeta,
        tbl.isAcceptableOrUnknown(data['tbl']!, _tblMeta),
      );
    } else if (isInserting) {
      context.missing(_tblMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceMeta);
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
  Set<GeneratedColumn> get $primaryKey => {tbl, key, device};
  @override
  SyncRemoteData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncRemoteData(
      tbl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tbl'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SyncRemoteTable createAlias(String alias) {
    return $SyncRemoteTable(attachedDatabase, alias);
  }
}

class SyncRemoteData extends DataClass implements Insertable<SyncRemoteData> {
  final String tbl;
  final String key;
  final String device;
  final int value;
  const SyncRemoteData({
    required this.tbl,
    required this.key,
    required this.device,
    required this.value,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tbl'] = Variable<String>(tbl);
    map['key'] = Variable<String>(key);
    map['device'] = Variable<String>(device);
    map['value'] = Variable<int>(value);
    return map;
  }

  SyncRemoteCompanion toCompanion(bool nullToAbsent) {
    return SyncRemoteCompanion(
      tbl: Value(tbl),
      key: Value(key),
      device: Value(device),
      value: Value(value),
    );
  }

  factory SyncRemoteData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncRemoteData(
      tbl: serializer.fromJson<String>(json['tbl']),
      key: serializer.fromJson<String>(json['key']),
      device: serializer.fromJson<String>(json['device']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tbl': serializer.toJson<String>(tbl),
      'key': serializer.toJson<String>(key),
      'device': serializer.toJson<String>(device),
      'value': serializer.toJson<int>(value),
    };
  }

  SyncRemoteData copyWith({
    String? tbl,
    String? key,
    String? device,
    int? value,
  }) => SyncRemoteData(
    tbl: tbl ?? this.tbl,
    key: key ?? this.key,
    device: device ?? this.device,
    value: value ?? this.value,
  );
  SyncRemoteData copyWithCompanion(SyncRemoteCompanion data) {
    return SyncRemoteData(
      tbl: data.tbl.present ? data.tbl.value : this.tbl,
      key: data.key.present ? data.key.value : this.key,
      device: data.device.present ? data.device.value : this.device,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncRemoteData(')
          ..write('tbl: $tbl, ')
          ..write('key: $key, ')
          ..write('device: $device, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tbl, key, device, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncRemoteData &&
          other.tbl == this.tbl &&
          other.key == this.key &&
          other.device == this.device &&
          other.value == this.value);
}

class SyncRemoteCompanion extends UpdateCompanion<SyncRemoteData> {
  final Value<String> tbl;
  final Value<String> key;
  final Value<String> device;
  final Value<int> value;
  final Value<int> rowid;
  const SyncRemoteCompanion({
    this.tbl = const Value.absent(),
    this.key = const Value.absent(),
    this.device = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncRemoteCompanion.insert({
    required String tbl,
    required String key,
    required String device,
    required int value,
    this.rowid = const Value.absent(),
  }) : tbl = Value(tbl),
       key = Value(key),
       device = Value(device),
       value = Value(value);
  static Insertable<SyncRemoteData> custom({
    Expression<String>? tbl,
    Expression<String>? key,
    Expression<String>? device,
    Expression<int>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tbl != null) 'tbl': tbl,
      if (key != null) 'key': key,
      if (device != null) 'device': device,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncRemoteCompanion copyWith({
    Value<String>? tbl,
    Value<String>? key,
    Value<String>? device,
    Value<int>? value,
    Value<int>? rowid,
  }) {
    return SyncRemoteCompanion(
      tbl: tbl ?? this.tbl,
      key: key ?? this.key,
      device: device ?? this.device,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tbl.present) {
      map['tbl'] = Variable<String>(tbl.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncRemoteCompanion(')
          ..write('tbl: $tbl, ')
          ..write('key: $key, ')
          ..write('device: $device, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$UserDb extends GeneratedDatabase {
  _$UserDb(QueryExecutor e) : super(e);
  $UserDbManager get managers => $UserDbManager(this);
  late final $BookmarksTable bookmarks = $BookmarksTable(this);
  late final $ReadingPositionsTable readingPositions = $ReadingPositionsTable(
    this,
  );
  late final $KeyPointsTable keyPoints = $KeyPointsTable(this);
  late final $ReflectionsTable reflections = $ReflectionsTable(this);
  late final $ReadingLogTable readingLog = $ReadingLogTable(this);
  late final $UserGoalsTable userGoals = $UserGoalsTable(this);
  late final $GoalTicksTable goalTicks = $GoalTicksTable(this);
  late final $DuaCardsTable duaCards = $DuaCardsTable(this);
  late final $DuaCardItemsTable duaCardItems = $DuaCardItemsTable(this);
  late final $GoalRemindersTable goalReminders = $GoalRemindersTable(this);
  late final $SyncMirrorTable syncMirror = $SyncMirrorTable(this);
  late final $SyncIdsTable syncIds = $SyncIdsTable(this);
  late final $SyncRemoteTable syncRemote = $SyncRemoteTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    bookmarks,
    readingPositions,
    keyPoints,
    reflections,
    readingLog,
    userGoals,
    goalTicks,
    duaCards,
    duaCardItems,
    goalReminders,
    syncMirror,
    syncIds,
    syncRemote,
  ];
}

typedef $$BookmarksTableCreateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  required String kind,
  Value<int?> ayahId,
  Value<int?> page,
  Value<String> ref,
  required DateTime createdAt,
});
typedef $$BookmarksTableUpdateCompanionBuilder = BookmarksCompanion Function({
  Value<int> id,
  Value<String> kind,
  Value<int?> ayahId,
  Value<int?> page,
  Value<String> ref,
  Value<DateTime> createdAt,
});

class $$BookmarksTableFilterComposer
    extends Composer<_$UserDb, $BookmarksTable> {
  $$BookmarksTableFilterComposer({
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

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BookmarksTableOrderingComposer
    extends Composer<_$UserDb, $BookmarksTable> {
  $$BookmarksTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BookmarksTableAnnotationComposer
    extends Composer<_$UserDb, $BookmarksTable> {
  $$BookmarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BookmarksTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $BookmarksTable,
          Bookmark,
          $$BookmarksTableFilterComposer,
          $$BookmarksTableOrderingComposer,
          $$BookmarksTableAnnotationComposer,
          $$BookmarksTableCreateCompanionBuilder,
          $$BookmarksTableUpdateCompanionBuilder,
          (Bookmark, BaseReferences<_$UserDb, $BookmarksTable, Bookmark>),
          Bookmark,
          PrefetchHooks Function()
        > {
  $$BookmarksTableTableManager(_$UserDb db, $BookmarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BookmarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BookmarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BookmarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int?> ayahId = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BookmarksCompanion(
                id: id,
                kind: kind,
                ayahId: ayahId,
                page: page,
                ref: ref,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kind,
                Value<int?> ayahId = const Value.absent(),
                Value<int?> page = const Value.absent(),
                Value<String> ref = const Value.absent(),
                required DateTime createdAt,
              }) => BookmarksCompanion.insert(
                id: id,
                kind: kind,
                ayahId: ayahId,
                page: page,
                ref: ref,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BookmarksTable, Bookmark>(table),
                  BaseReferences<_$UserDb, $BookmarksTable, Bookmark>(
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

typedef $$BookmarksTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $BookmarksTable,
      Bookmark,
      $$BookmarksTableFilterComposer,
      $$BookmarksTableOrderingComposer,
      $$BookmarksTableAnnotationComposer,
      $$BookmarksTableCreateCompanionBuilder,
      $$BookmarksTableUpdateCompanionBuilder,
      (Bookmark, BaseReferences<_$UserDb, $BookmarksTable, Bookmark>),
      Bookmark,
      PrefetchHooks Function()
    >;
typedef $$ReadingPositionsTableCreateCompanionBuilder =
    ReadingPositionsCompanion Function({
      required String view,
      required int ayahId,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReadingPositionsTableUpdateCompanionBuilder =
    ReadingPositionsCompanion Function({
      Value<String> view,
      Value<int> ayahId,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$ReadingPositionsTableFilterComposer
    extends Composer<_$UserDb, $ReadingPositionsTable> {
  $$ReadingPositionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingPositionsTableOrderingComposer
    extends Composer<_$UserDb, $ReadingPositionsTable> {
  $$ReadingPositionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get view => $composableBuilder(
    column: $table.view,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingPositionsTableAnnotationComposer
    extends Composer<_$UserDb, $ReadingPositionsTable> {
  $$ReadingPositionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get view =>
      $composableBuilder(column: $table.view, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReadingPositionsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $ReadingPositionsTable,
          ReadingPosition,
          $$ReadingPositionsTableFilterComposer,
          $$ReadingPositionsTableOrderingComposer,
          $$ReadingPositionsTableAnnotationComposer,
          $$ReadingPositionsTableCreateCompanionBuilder,
          $$ReadingPositionsTableUpdateCompanionBuilder,
          (
            ReadingPosition,
            BaseReferences<_$UserDb, $ReadingPositionsTable, ReadingPosition>,
          ),
          ReadingPosition,
          PrefetchHooks Function()
        > {
  $$ReadingPositionsTableTableManager(_$UserDb db, $ReadingPositionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingPositionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingPositionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingPositionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> view = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingPositionsCompanion(
                view: view,
                ayahId: ayahId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String view,
                required int ayahId,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadingPositionsCompanion.insert(
                view: view,
                ayahId: ayahId,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingPositionsTable, ReadingPosition>(table),
                  BaseReferences<
                    _$UserDb,
                    $ReadingPositionsTable,
                    ReadingPosition
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReadingPositionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $ReadingPositionsTable,
      ReadingPosition,
      $$ReadingPositionsTableFilterComposer,
      $$ReadingPositionsTableOrderingComposer,
      $$ReadingPositionsTableAnnotationComposer,
      $$ReadingPositionsTableCreateCompanionBuilder,
      $$ReadingPositionsTableUpdateCompanionBuilder,
      (
        ReadingPosition,
        BaseReferences<_$UserDb, $ReadingPositionsTable, ReadingPosition>,
      ),
      ReadingPosition,
      PrefetchHooks Function()
    >;
typedef $$KeyPointsTableCreateCompanionBuilder = KeyPointsCompanion Function({
  Value<int> id,
  required String tafsirId,
  required int startAyahId,
  required int endAyahId,
  required String quote,
  required DateTime createdAt,
});
typedef $$KeyPointsTableUpdateCompanionBuilder = KeyPointsCompanion Function({
  Value<int> id,
  Value<String> tafsirId,
  Value<int> startAyahId,
  Value<int> endAyahId,
  Value<String> quote,
  Value<DateTime> createdAt,
});

class $$KeyPointsTableFilterComposer
    extends Composer<_$UserDb, $KeyPointsTable> {
  $$KeyPointsTableFilterComposer({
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

  ColumnFilters<String> get tafsirId => $composableBuilder(
    column: $table.tafsirId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endAyahId => $composableBuilder(
    column: $table.endAyahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KeyPointsTableOrderingComposer
    extends Composer<_$UserDb, $KeyPointsTable> {
  $$KeyPointsTableOrderingComposer({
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

  ColumnOrderings<String> get tafsirId => $composableBuilder(
    column: $table.tafsirId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endAyahId => $composableBuilder(
    column: $table.endAyahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quote => $composableBuilder(
    column: $table.quote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KeyPointsTableAnnotationComposer
    extends Composer<_$UserDb, $KeyPointsTable> {
  $$KeyPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tafsirId =>
      $composableBuilder(column: $table.tafsirId, builder: (column) => column);

  GeneratedColumn<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endAyahId =>
      $composableBuilder(column: $table.endAyahId, builder: (column) => column);

  GeneratedColumn<String> get quote =>
      $composableBuilder(column: $table.quote, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$KeyPointsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $KeyPointsTable,
          KeyPoint,
          $$KeyPointsTableFilterComposer,
          $$KeyPointsTableOrderingComposer,
          $$KeyPointsTableAnnotationComposer,
          $$KeyPointsTableCreateCompanionBuilder,
          $$KeyPointsTableUpdateCompanionBuilder,
          (KeyPoint, BaseReferences<_$UserDb, $KeyPointsTable, KeyPoint>),
          KeyPoint,
          PrefetchHooks Function()
        > {
  $$KeyPointsTableTableManager(_$UserDb db, $KeyPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeyPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeyPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeyPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tafsirId = const Value.absent(),
                Value<int> startAyahId = const Value.absent(),
                Value<int> endAyahId = const Value.absent(),
                Value<String> quote = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => KeyPointsCompanion(
                id: id,
                tafsirId: tafsirId,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                quote: quote,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tafsirId,
                required int startAyahId,
                required int endAyahId,
                required String quote,
                required DateTime createdAt,
              }) => KeyPointsCompanion.insert(
                id: id,
                tafsirId: tafsirId,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                quote: quote,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeyPointsTable, KeyPoint>(table),
                  BaseReferences<_$UserDb, $KeyPointsTable, KeyPoint>(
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

typedef $$KeyPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $KeyPointsTable,
      KeyPoint,
      $$KeyPointsTableFilterComposer,
      $$KeyPointsTableOrderingComposer,
      $$KeyPointsTableAnnotationComposer,
      $$KeyPointsTableCreateCompanionBuilder,
      $$KeyPointsTableUpdateCompanionBuilder,
      (KeyPoint, BaseReferences<_$UserDb, $KeyPointsTable, KeyPoint>),
      KeyPoint,
      PrefetchHooks Function()
    >;
typedef $$ReflectionsTableCreateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<int> ayahId,
      required String body,
      required DateTime updatedAt,
    });
typedef $$ReflectionsTableUpdateCompanionBuilder =
    ReflectionsCompanion Function({
      Value<int> ayahId,
      Value<String> body,
      Value<DateTime> updatedAt,
    });

class $$ReflectionsTableFilterComposer
    extends Composer<_$UserDb, $ReflectionsTable> {
  $$ReflectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReflectionsTableOrderingComposer
    extends Composer<_$UserDb, $ReflectionsTable> {
  $$ReflectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReflectionsTableAnnotationComposer
    extends Composer<_$UserDb, $ReflectionsTable> {
  $$ReflectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ReflectionsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $ReflectionsTable,
          Reflection,
          $$ReflectionsTableFilterComposer,
          $$ReflectionsTableOrderingComposer,
          $$ReflectionsTableAnnotationComposer,
          $$ReflectionsTableCreateCompanionBuilder,
          $$ReflectionsTableUpdateCompanionBuilder,
          (Reflection, BaseReferences<_$UserDb, $ReflectionsTable, Reflection>),
          Reflection,
          PrefetchHooks Function()
        > {
  $$ReflectionsTableTableManager(_$UserDb db, $ReflectionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReflectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReflectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReflectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ReflectionsCompanion(
                ayahId: ayahId,
                body: body,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                required String body,
                required DateTime updatedAt,
              }) => ReflectionsCompanion.insert(
                ayahId: ayahId,
                body: body,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReflectionsTable, Reflection>(table),
                  BaseReferences<_$UserDb, $ReflectionsTable, Reflection>(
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

typedef $$ReflectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $ReflectionsTable,
      Reflection,
      $$ReflectionsTableFilterComposer,
      $$ReflectionsTableOrderingComposer,
      $$ReflectionsTableAnnotationComposer,
      $$ReflectionsTableCreateCompanionBuilder,
      $$ReflectionsTableUpdateCompanionBuilder,
      (Reflection, BaseReferences<_$UserDb, $ReflectionsTable, Reflection>),
      Reflection,
      PrefetchHooks Function()
    >;
typedef $$ReadingLogTableCreateCompanionBuilder = ReadingLogCompanion Function({
  required String day,
  required int hour,
  required int page,
  Value<String> goal,
  required int seconds,
  Value<int> rowid,
});
typedef $$ReadingLogTableUpdateCompanionBuilder = ReadingLogCompanion Function({
  Value<String> day,
  Value<int> hour,
  Value<int> page,
  Value<String> goal,
  Value<int> seconds,
  Value<int> rowid,
});

class $$ReadingLogTableFilterComposer
    extends Composer<_$UserDb, $ReadingLogTable> {
  $$ReadingLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReadingLogTableOrderingComposer
    extends Composer<_$UserDb, $ReadingLogTable> {
  $$ReadingLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seconds => $composableBuilder(
    column: $table.seconds,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReadingLogTableAnnotationComposer
    extends Composer<_$UserDb, $ReadingLogTable> {
  $$ReadingLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<int> get seconds =>
      $composableBuilder(column: $table.seconds, builder: (column) => column);
}

class $$ReadingLogTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $ReadingLogTable,
          ReadingLogData,
          $$ReadingLogTableFilterComposer,
          $$ReadingLogTableOrderingComposer,
          $$ReadingLogTableAnnotationComposer,
          $$ReadingLogTableCreateCompanionBuilder,
          $$ReadingLogTableUpdateCompanionBuilder,
          (
            ReadingLogData,
            BaseReferences<_$UserDb, $ReadingLogTable, ReadingLogData>,
          ),
          ReadingLogData,
          PrefetchHooks Function()
        > {
  $$ReadingLogTableTableManager(_$UserDb db, $ReadingLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<int> seconds = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingLogCompanion(
                day: day,
                hour: hour,
                page: page,
                goal: goal,
                seconds: seconds,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required int hour,
                required int page,
                Value<String> goal = const Value.absent(),
                required int seconds,
                Value<int> rowid = const Value.absent(),
              }) => ReadingLogCompanion.insert(
                day: day,
                hour: hour,
                page: page,
                goal: goal,
                seconds: seconds,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingLogTable, ReadingLogData>(table),
                  BaseReferences<_$UserDb, $ReadingLogTable, ReadingLogData>(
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

typedef $$ReadingLogTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $ReadingLogTable,
      ReadingLogData,
      $$ReadingLogTableFilterComposer,
      $$ReadingLogTableOrderingComposer,
      $$ReadingLogTableAnnotationComposer,
      $$ReadingLogTableCreateCompanionBuilder,
      $$ReadingLogTableUpdateCompanionBuilder,
      (
        ReadingLogData,
        BaseReferences<_$UserDb, $ReadingLogTable, ReadingLogData>,
      ),
      ReadingLogData,
      PrefetchHooks Function()
    >;
typedef $$UserGoalsTableCreateCompanionBuilder = UserGoalsCompanion Function({
  required String kind,
  required String measure,
  required int amount,
  Value<String> per,
  Value<int> position,
  required String startDay,
  Value<int> weekdays,
  Value<int> rowid,
});
typedef $$UserGoalsTableUpdateCompanionBuilder = UserGoalsCompanion Function({
  Value<String> kind,
  Value<String> measure,
  Value<int> amount,
  Value<String> per,
  Value<int> position,
  Value<String> startDay,
  Value<int> weekdays,
  Value<int> rowid,
});

class $$UserGoalsTableFilterComposer
    extends Composer<_$UserDb, $UserGoalsTable> {
  $$UserGoalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get measure => $composableBuilder(
    column: $table.measure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get per => $composableBuilder(
    column: $table.per,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserGoalsTableOrderingComposer
    extends Composer<_$UserDb, $UserGoalsTable> {
  $$UserGoalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get measure => $composableBuilder(
    column: $table.measure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get per => $composableBuilder(
    column: $table.per,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDay => $composableBuilder(
    column: $table.startDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserGoalsTableAnnotationComposer
    extends Composer<_$UserDb, $UserGoalsTable> {
  $$UserGoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get measure =>
      $composableBuilder(column: $table.measure, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get per =>
      $composableBuilder(column: $table.per, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get startDay =>
      $composableBuilder(column: $table.startDay, builder: (column) => column);

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);
}

class $$UserGoalsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $UserGoalsTable,
          UserGoal,
          $$UserGoalsTableFilterComposer,
          $$UserGoalsTableOrderingComposer,
          $$UserGoalsTableAnnotationComposer,
          $$UserGoalsTableCreateCompanionBuilder,
          $$UserGoalsTableUpdateCompanionBuilder,
          (UserGoal, BaseReferences<_$UserDb, $UserGoalsTable, UserGoal>),
          UserGoal,
          PrefetchHooks Function()
        > {
  $$UserGoalsTableTableManager(_$UserDb db, $UserGoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserGoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserGoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserGoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<String> measure = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> per = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> startDay = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserGoalsCompanion(
                kind: kind,
                measure: measure,
                amount: amount,
                per: per,
                position: position,
                startDay: startDay,
                weekdays: weekdays,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required String measure,
                required int amount,
                Value<String> per = const Value.absent(),
                Value<int> position = const Value.absent(),
                required String startDay,
                Value<int> weekdays = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserGoalsCompanion.insert(
                kind: kind,
                measure: measure,
                amount: amount,
                per: per,
                position: position,
                startDay: startDay,
                weekdays: weekdays,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserGoalsTable, UserGoal>(table),
                  BaseReferences<_$UserDb, $UserGoalsTable, UserGoal>(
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

typedef $$UserGoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $UserGoalsTable,
      UserGoal,
      $$UserGoalsTableFilterComposer,
      $$UserGoalsTableOrderingComposer,
      $$UserGoalsTableAnnotationComposer,
      $$UserGoalsTableCreateCompanionBuilder,
      $$UserGoalsTableUpdateCompanionBuilder,
      (UserGoal, BaseReferences<_$UserDb, $UserGoalsTable, UserGoal>),
      UserGoal,
      PrefetchHooks Function()
    >;
typedef $$GoalTicksTableCreateCompanionBuilder = GoalTicksCompanion Function({
  required String day,
  required String goal,
  required int count,
  Value<int> rowid,
});
typedef $$GoalTicksTableUpdateCompanionBuilder = GoalTicksCompanion Function({
  Value<String> day,
  Value<String> goal,
  Value<int> count,
  Value<int> rowid,
});

class $$GoalTicksTableFilterComposer
    extends Composer<_$UserDb, $GoalTicksTable> {
  $$GoalTicksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalTicksTableOrderingComposer
    extends Composer<_$UserDb, $GoalTicksTable> {
  $$GoalTicksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalTicksTableAnnotationComposer
    extends Composer<_$UserDb, $GoalTicksTable> {
  $$GoalTicksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);
}

class $$GoalTicksTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $GoalTicksTable,
          GoalTick,
          $$GoalTicksTableFilterComposer,
          $$GoalTicksTableOrderingComposer,
          $$GoalTicksTableAnnotationComposer,
          $$GoalTicksTableCreateCompanionBuilder,
          $$GoalTicksTableUpdateCompanionBuilder,
          (GoalTick, BaseReferences<_$UserDb, $GoalTicksTable, GoalTick>),
          GoalTick,
          PrefetchHooks Function()
        > {
  $$GoalTicksTableTableManager(_$UserDb db, $GoalTicksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalTicksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalTicksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalTicksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalTicksCompanion(
                day: day,
                goal: goal,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required String goal,
                required int count,
                Value<int> rowid = const Value.absent(),
              }) => GoalTicksCompanion.insert(
                day: day,
                goal: goal,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalTicksTable, GoalTick>(table),
                  BaseReferences<_$UserDb, $GoalTicksTable, GoalTick>(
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

typedef $$GoalTicksTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $GoalTicksTable,
      GoalTick,
      $$GoalTicksTableFilterComposer,
      $$GoalTicksTableOrderingComposer,
      $$GoalTicksTableAnnotationComposer,
      $$GoalTicksTableCreateCompanionBuilder,
      $$GoalTicksTableUpdateCompanionBuilder,
      (GoalTick, BaseReferences<_$UserDb, $GoalTicksTable, GoalTick>),
      GoalTick,
      PrefetchHooks Function()
    >;
typedef $$DuaCardsTableCreateCompanionBuilder = DuaCardsCompanion Function({
  Value<int> id,
  required String name,
  required DateTime createdAt,
  Value<String?> fromName,
});
typedef $$DuaCardsTableUpdateCompanionBuilder = DuaCardsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DateTime> createdAt,
  Value<String?> fromName,
});

class $$DuaCardsTableFilterComposer extends Composer<_$UserDb, $DuaCardsTable> {
  $$DuaCardsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuaCardsTableOrderingComposer
    extends Composer<_$UserDb, $DuaCardsTable> {
  $$DuaCardsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fromName => $composableBuilder(
    column: $table.fromName,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuaCardsTableAnnotationComposer
    extends Composer<_$UserDb, $DuaCardsTable> {
  $$DuaCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get fromName =>
      $composableBuilder(column: $table.fromName, builder: (column) => column);
}

class $$DuaCardsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $DuaCardsTable,
          DuaCard,
          $$DuaCardsTableFilterComposer,
          $$DuaCardsTableOrderingComposer,
          $$DuaCardsTableAnnotationComposer,
          $$DuaCardsTableCreateCompanionBuilder,
          $$DuaCardsTableUpdateCompanionBuilder,
          (DuaCard, BaseReferences<_$UserDb, $DuaCardsTable, DuaCard>),
          DuaCard,
          PrefetchHooks Function()
        > {
  $$DuaCardsTableTableManager(_$UserDb db, $DuaCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuaCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DuaCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DuaCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> fromName = const Value.absent(),
              }) => DuaCardsCompanion(
                id: id,
                name: name,
                createdAt: createdAt,
                fromName: fromName,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DateTime createdAt,
                Value<String?> fromName = const Value.absent(),
              }) => DuaCardsCompanion.insert(
                id: id,
                name: name,
                createdAt: createdAt,
                fromName: fromName,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DuaCardsTable, DuaCard>(table),
                  BaseReferences<_$UserDb, $DuaCardsTable, DuaCard>(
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

typedef $$DuaCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $DuaCardsTable,
      DuaCard,
      $$DuaCardsTableFilterComposer,
      $$DuaCardsTableOrderingComposer,
      $$DuaCardsTableAnnotationComposer,
      $$DuaCardsTableCreateCompanionBuilder,
      $$DuaCardsTableUpdateCompanionBuilder,
      (DuaCard, BaseReferences<_$UserDb, $DuaCardsTable, DuaCard>),
      DuaCard,
      PrefetchHooks Function()
    >;
typedef $$DuaCardItemsTableCreateCompanionBuilder =
    DuaCardItemsCompanion Function({
      Value<int> id,
      required int card,
      required int position,
      required String kind,
      Value<String> ref,
      Value<int?> ayahFrom,
      Value<int?> ayahTo,
      Value<String> title,
      Value<String> body,
      Value<int> repeat,
    });
typedef $$DuaCardItemsTableUpdateCompanionBuilder =
    DuaCardItemsCompanion Function({
      Value<int> id,
      Value<int> card,
      Value<int> position,
      Value<String> kind,
      Value<String> ref,
      Value<int?> ayahFrom,
      Value<int?> ayahTo,
      Value<String> title,
      Value<String> body,
      Value<int> repeat,
    });

class $$DuaCardItemsTableFilterComposer
    extends Composer<_$UserDb, $DuaCardItemsTable> {
  $$DuaCardItemsTableFilterComposer({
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

  ColumnFilters<int> get card => $composableBuilder(
    column: $table.card,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahFrom => $composableBuilder(
    column: $table.ayahFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahTo => $composableBuilder(
    column: $table.ayahTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DuaCardItemsTableOrderingComposer
    extends Composer<_$UserDb, $DuaCardItemsTable> {
  $$DuaCardItemsTableOrderingComposer({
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

  ColumnOrderings<int> get card => $composableBuilder(
    column: $table.card,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ref => $composableBuilder(
    column: $table.ref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahFrom => $composableBuilder(
    column: $table.ayahFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahTo => $composableBuilder(
    column: $table.ayahTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repeat => $composableBuilder(
    column: $table.repeat,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DuaCardItemsTableAnnotationComposer
    extends Composer<_$UserDb, $DuaCardItemsTable> {
  $$DuaCardItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get card =>
      $composableBuilder(column: $table.card, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get ref =>
      $composableBuilder(column: $table.ref, builder: (column) => column);

  GeneratedColumn<int> get ayahFrom =>
      $composableBuilder(column: $table.ayahFrom, builder: (column) => column);

  GeneratedColumn<int> get ayahTo =>
      $composableBuilder(column: $table.ayahTo, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<int> get repeat =>
      $composableBuilder(column: $table.repeat, builder: (column) => column);
}

class $$DuaCardItemsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $DuaCardItemsTable,
          DuaCardItem,
          $$DuaCardItemsTableFilterComposer,
          $$DuaCardItemsTableOrderingComposer,
          $$DuaCardItemsTableAnnotationComposer,
          $$DuaCardItemsTableCreateCompanionBuilder,
          $$DuaCardItemsTableUpdateCompanionBuilder,
          (
            DuaCardItem,
            BaseReferences<_$UserDb, $DuaCardItemsTable, DuaCardItem>,
          ),
          DuaCardItem,
          PrefetchHooks Function()
        > {
  $$DuaCardItemsTableTableManager(_$UserDb db, $DuaCardItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DuaCardItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DuaCardItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DuaCardItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> card = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> ref = const Value.absent(),
                Value<int?> ayahFrom = const Value.absent(),
                Value<int?> ayahTo = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> repeat = const Value.absent(),
              }) => DuaCardItemsCompanion(
                id: id,
                card: card,
                position: position,
                kind: kind,
                ref: ref,
                ayahFrom: ayahFrom,
                ayahTo: ayahTo,
                title: title,
                body: body,
                repeat: repeat,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int card,
                required int position,
                required String kind,
                Value<String> ref = const Value.absent(),
                Value<int?> ayahFrom = const Value.absent(),
                Value<int?> ayahTo = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<int> repeat = const Value.absent(),
              }) => DuaCardItemsCompanion.insert(
                id: id,
                card: card,
                position: position,
                kind: kind,
                ref: ref,
                ayahFrom: ayahFrom,
                ayahTo: ayahTo,
                title: title,
                body: body,
                repeat: repeat,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DuaCardItemsTable, DuaCardItem>(table),
                  BaseReferences<_$UserDb, $DuaCardItemsTable, DuaCardItem>(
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

typedef $$DuaCardItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $DuaCardItemsTable,
      DuaCardItem,
      $$DuaCardItemsTableFilterComposer,
      $$DuaCardItemsTableOrderingComposer,
      $$DuaCardItemsTableAnnotationComposer,
      $$DuaCardItemsTableCreateCompanionBuilder,
      $$DuaCardItemsTableUpdateCompanionBuilder,
      (DuaCardItem, BaseReferences<_$UserDb, $DuaCardItemsTable, DuaCardItem>),
      DuaCardItem,
      PrefetchHooks Function()
    >;
typedef $$GoalRemindersTableCreateCompanionBuilder =
    GoalRemindersCompanion Function({
      Value<int> id,
      Value<String> goal,
      required String mode,
      Value<String?> prayer,
      Value<int> offset,
      Value<int?> minuteOfDay,
    });
typedef $$GoalRemindersTableUpdateCompanionBuilder =
    GoalRemindersCompanion Function({
      Value<int> id,
      Value<String> goal,
      Value<String> mode,
      Value<String?> prayer,
      Value<int> offset,
      Value<int?> minuteOfDay,
    });

class $$GoalRemindersTableFilterComposer
    extends Composer<_$UserDb, $GoalRemindersTable> {
  $$GoalRemindersTableFilterComposer({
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

  ColumnFilters<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offset => $composableBuilder(
    column: $table.offset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GoalRemindersTableOrderingComposer
    extends Composer<_$UserDb, $GoalRemindersTable> {
  $$GoalRemindersTableOrderingComposer({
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

  ColumnOrderings<String> get goal => $composableBuilder(
    column: $table.goal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prayer => $composableBuilder(
    column: $table.prayer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offset => $composableBuilder(
    column: $table.offset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalRemindersTableAnnotationComposer
    extends Composer<_$UserDb, $GoalRemindersTable> {
  $$GoalRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get goal =>
      $composableBuilder(column: $table.goal, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get prayer =>
      $composableBuilder(column: $table.prayer, builder: (column) => column);

  GeneratedColumn<int> get offset =>
      $composableBuilder(column: $table.offset, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );
}

class $$GoalRemindersTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $GoalRemindersTable,
          GoalReminder,
          $$GoalRemindersTableFilterComposer,
          $$GoalRemindersTableOrderingComposer,
          $$GoalRemindersTableAnnotationComposer,
          $$GoalRemindersTableCreateCompanionBuilder,
          $$GoalRemindersTableUpdateCompanionBuilder,
          (
            GoalReminder,
            BaseReferences<_$UserDb, $GoalRemindersTable, GoalReminder>,
          ),
          GoalReminder,
          PrefetchHooks Function()
        > {
  $$GoalRemindersTableTableManager(_$UserDb db, $GoalRemindersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalRemindersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> goal = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> prayer = const Value.absent(),
                Value<int> offset = const Value.absent(),
                Value<int?> minuteOfDay = const Value.absent(),
              }) => GoalRemindersCompanion(
                id: id,
                goal: goal,
                mode: mode,
                prayer: prayer,
                offset: offset,
                minuteOfDay: minuteOfDay,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> goal = const Value.absent(),
                required String mode,
                Value<String?> prayer = const Value.absent(),
                Value<int> offset = const Value.absent(),
                Value<int?> minuteOfDay = const Value.absent(),
              }) => GoalRemindersCompanion.insert(
                id: id,
                goal: goal,
                mode: mode,
                prayer: prayer,
                offset: offset,
                minuteOfDay: minuteOfDay,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalRemindersTable, GoalReminder>(table),
                  BaseReferences<_$UserDb, $GoalRemindersTable, GoalReminder>(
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

typedef $$GoalRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $GoalRemindersTable,
      GoalReminder,
      $$GoalRemindersTableFilterComposer,
      $$GoalRemindersTableOrderingComposer,
      $$GoalRemindersTableAnnotationComposer,
      $$GoalRemindersTableCreateCompanionBuilder,
      $$GoalRemindersTableUpdateCompanionBuilder,
      (
        GoalReminder,
        BaseReferences<_$UserDb, $GoalRemindersTable, GoalReminder>,
      ),
      GoalReminder,
      PrefetchHooks Function()
    >;
typedef $$SyncMirrorTableCreateCompanionBuilder = SyncMirrorCompanion Function({
  required String tbl,
  required String key,
  required String hash,
  Value<int> rowid,
});
typedef $$SyncMirrorTableUpdateCompanionBuilder = SyncMirrorCompanion Function({
  Value<String> tbl,
  Value<String> key,
  Value<String> hash,
  Value<int> rowid,
});

class $$SyncMirrorTableFilterComposer
    extends Composer<_$UserDb, $SyncMirrorTable> {
  $$SyncMirrorTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncMirrorTableOrderingComposer
    extends Composer<_$UserDb, $SyncMirrorTable> {
  $$SyncMirrorTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncMirrorTableAnnotationComposer
    extends Composer<_$UserDb, $SyncMirrorTable> {
  $$SyncMirrorTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tbl =>
      $composableBuilder(column: $table.tbl, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);
}

class $$SyncMirrorTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $SyncMirrorTable,
          SyncMirrorData,
          $$SyncMirrorTableFilterComposer,
          $$SyncMirrorTableOrderingComposer,
          $$SyncMirrorTableAnnotationComposer,
          $$SyncMirrorTableCreateCompanionBuilder,
          $$SyncMirrorTableUpdateCompanionBuilder,
          (
            SyncMirrorData,
            BaseReferences<_$UserDb, $SyncMirrorTable, SyncMirrorData>,
          ),
          SyncMirrorData,
          PrefetchHooks Function()
        > {
  $$SyncMirrorTableTableManager(_$UserDb db, $SyncMirrorTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMirrorTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMirrorTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMirrorTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tbl = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> hash = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncMirrorCompanion(
                tbl: tbl,
                key: key,
                hash: hash,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tbl,
                required String key,
                required String hash,
                Value<int> rowid = const Value.absent(),
              }) => SyncMirrorCompanion.insert(
                tbl: tbl,
                key: key,
                hash: hash,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncMirrorTable, SyncMirrorData>(table),
                  BaseReferences<_$UserDb, $SyncMirrorTable, SyncMirrorData>(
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

typedef $$SyncMirrorTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $SyncMirrorTable,
      SyncMirrorData,
      $$SyncMirrorTableFilterComposer,
      $$SyncMirrorTableOrderingComposer,
      $$SyncMirrorTableAnnotationComposer,
      $$SyncMirrorTableCreateCompanionBuilder,
      $$SyncMirrorTableUpdateCompanionBuilder,
      (
        SyncMirrorData,
        BaseReferences<_$UserDb, $SyncMirrorTable, SyncMirrorData>,
      ),
      SyncMirrorData,
      PrefetchHooks Function()
    >;
typedef $$SyncIdsTableCreateCompanionBuilder = SyncIdsCompanion Function({
  required String tbl,
  required int localId,
  required String uid,
  Value<int> rowid,
});
typedef $$SyncIdsTableUpdateCompanionBuilder = SyncIdsCompanion Function({
  Value<String> tbl,
  Value<int> localId,
  Value<String> uid,
  Value<int> rowid,
});

class $$SyncIdsTableFilterComposer extends Composer<_$UserDb, $SyncIdsTable> {
  $$SyncIdsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncIdsTableOrderingComposer extends Composer<_$UserDb, $SyncIdsTable> {
  $$SyncIdsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncIdsTableAnnotationComposer
    extends Composer<_$UserDb, $SyncIdsTable> {
  $$SyncIdsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tbl =>
      $composableBuilder(column: $table.tbl, builder: (column) => column);

  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);
}

class $$SyncIdsTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $SyncIdsTable,
          SyncId,
          $$SyncIdsTableFilterComposer,
          $$SyncIdsTableOrderingComposer,
          $$SyncIdsTableAnnotationComposer,
          $$SyncIdsTableCreateCompanionBuilder,
          $$SyncIdsTableUpdateCompanionBuilder,
          (SyncId, BaseReferences<_$UserDb, $SyncIdsTable, SyncId>),
          SyncId,
          PrefetchHooks Function()
        > {
  $$SyncIdsTableTableManager(_$UserDb db, $SyncIdsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncIdsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncIdsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncIdsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tbl = const Value.absent(),
                Value<int> localId = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncIdsCompanion(
                tbl: tbl,
                localId: localId,
                uid: uid,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tbl,
                required int localId,
                required String uid,
                Value<int> rowid = const Value.absent(),
              }) => SyncIdsCompanion.insert(
                tbl: tbl,
                localId: localId,
                uid: uid,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncIdsTable, SyncId>(table),
                  BaseReferences<_$UserDb, $SyncIdsTable, SyncId>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncIdsTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $SyncIdsTable,
      SyncId,
      $$SyncIdsTableFilterComposer,
      $$SyncIdsTableOrderingComposer,
      $$SyncIdsTableAnnotationComposer,
      $$SyncIdsTableCreateCompanionBuilder,
      $$SyncIdsTableUpdateCompanionBuilder,
      (SyncId, BaseReferences<_$UserDb, $SyncIdsTable, SyncId>),
      SyncId,
      PrefetchHooks Function()
    >;
typedef $$SyncRemoteTableCreateCompanionBuilder = SyncRemoteCompanion Function({
  required String tbl,
  required String key,
  required String device,
  required int value,
  Value<int> rowid,
});
typedef $$SyncRemoteTableUpdateCompanionBuilder = SyncRemoteCompanion Function({
  Value<String> tbl,
  Value<String> key,
  Value<String> device,
  Value<int> value,
  Value<int> rowid,
});

class $$SyncRemoteTableFilterComposer
    extends Composer<_$UserDb, $SyncRemoteTable> {
  $$SyncRemoteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncRemoteTableOrderingComposer
    extends Composer<_$UserDb, $SyncRemoteTable> {
  $$SyncRemoteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tbl => $composableBuilder(
    column: $table.tbl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncRemoteTableAnnotationComposer
    extends Composer<_$UserDb, $SyncRemoteTable> {
  $$SyncRemoteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tbl =>
      $composableBuilder(column: $table.tbl, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncRemoteTableTableManager
    extends
        RootTableManager<
          _$UserDb,
          $SyncRemoteTable,
          SyncRemoteData,
          $$SyncRemoteTableFilterComposer,
          $$SyncRemoteTableOrderingComposer,
          $$SyncRemoteTableAnnotationComposer,
          $$SyncRemoteTableCreateCompanionBuilder,
          $$SyncRemoteTableUpdateCompanionBuilder,
          (
            SyncRemoteData,
            BaseReferences<_$UserDb, $SyncRemoteTable, SyncRemoteData>,
          ),
          SyncRemoteData,
          PrefetchHooks Function()
        > {
  $$SyncRemoteTableTableManager(_$UserDb db, $SyncRemoteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncRemoteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncRemoteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncRemoteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tbl = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> device = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncRemoteCompanion(
                tbl: tbl,
                key: key,
                device: device,
                value: value,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tbl,
                required String key,
                required String device,
                required int value,
                Value<int> rowid = const Value.absent(),
              }) => SyncRemoteCompanion.insert(
                tbl: tbl,
                key: key,
                device: device,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncRemoteTable, SyncRemoteData>(table),
                  BaseReferences<_$UserDb, $SyncRemoteTable, SyncRemoteData>(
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

typedef $$SyncRemoteTableProcessedTableManager =
    ProcessedTableManager<
      _$UserDb,
      $SyncRemoteTable,
      SyncRemoteData,
      $$SyncRemoteTableFilterComposer,
      $$SyncRemoteTableOrderingComposer,
      $$SyncRemoteTableAnnotationComposer,
      $$SyncRemoteTableCreateCompanionBuilder,
      $$SyncRemoteTableUpdateCompanionBuilder,
      (
        SyncRemoteData,
        BaseReferences<_$UserDb, $SyncRemoteTable, SyncRemoteData>,
      ),
      SyncRemoteData,
      PrefetchHooks Function()
    >;

class $UserDbManager {
  final _$UserDb _db;
  $UserDbManager(this._db);
  $$BookmarksTableTableManager get bookmarks =>
      $$BookmarksTableTableManager(_db, _db.bookmarks);
  $$ReadingPositionsTableTableManager get readingPositions =>
      $$ReadingPositionsTableTableManager(_db, _db.readingPositions);
  $$KeyPointsTableTableManager get keyPoints =>
      $$KeyPointsTableTableManager(_db, _db.keyPoints);
  $$ReflectionsTableTableManager get reflections =>
      $$ReflectionsTableTableManager(_db, _db.reflections);
  $$ReadingLogTableTableManager get readingLog =>
      $$ReadingLogTableTableManager(_db, _db.readingLog);
  $$UserGoalsTableTableManager get userGoals =>
      $$UserGoalsTableTableManager(_db, _db.userGoals);
  $$GoalTicksTableTableManager get goalTicks =>
      $$GoalTicksTableTableManager(_db, _db.goalTicks);
  $$DuaCardsTableTableManager get duaCards =>
      $$DuaCardsTableTableManager(_db, _db.duaCards);
  $$DuaCardItemsTableTableManager get duaCardItems =>
      $$DuaCardItemsTableTableManager(_db, _db.duaCardItems);
  $$GoalRemindersTableTableManager get goalReminders =>
      $$GoalRemindersTableTableManager(_db, _db.goalReminders);
  $$SyncMirrorTableTableManager get syncMirror =>
      $$SyncMirrorTableTableManager(_db, _db.syncMirror);
  $$SyncIdsTableTableManager get syncIds =>
      $$SyncIdsTableTableManager(_db, _db.syncIds);
  $$SyncRemoteTableTableManager get syncRemote =>
      $$SyncRemoteTableTableManager(_db, _db.syncRemote);
}
