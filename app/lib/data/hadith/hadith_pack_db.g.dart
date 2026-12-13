// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hadith_pack_db.dart';

// ignore_for_file: type=lint
class Book extends Table with TableInfo<Book, BookData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Book(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _authorEnMeta = const VerificationMeta(
    'authorEn',
  );
  late final GeneratedColumn<String> authorEn = GeneratedColumn<String>(
    'author_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _authorArMeta = const VerificationMeta(
    'authorAr',
  );
  late final GeneratedColumn<String> authorAr = GeneratedColumn<String>(
    'author_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _hadithCountMeta = const VerificationMeta(
    'hadithCount',
  );
  late final GeneratedColumn<int> hadithCount = GeneratedColumn<int>(
    'hadith_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    ord,
    nameEn,
    nameAr,
    authorEn,
    authorAr,
    hadithCount,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'book';
  @override
  VerificationContext validateIntegrity(
    Insertable<BookData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('author_en')) {
      context.handle(
        _authorEnMeta,
        authorEn.isAcceptableOrUnknown(data['author_en']!, _authorEnMeta),
      );
    } else if (isInserting) {
      context.missing(_authorEnMeta);
    }
    if (data.containsKey('author_ar')) {
      context.handle(
        _authorArMeta,
        authorAr.isAcceptableOrUnknown(data['author_ar']!, _authorArMeta),
      );
    } else if (isInserting) {
      context.missing(_authorArMeta);
    }
    if (data.containsKey('hadith_count')) {
      context.handle(
        _hadithCountMeta,
        hadithCount.isAcceptableOrUnknown(
          data['hadith_count']!,
          _hadithCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hadithCountMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId};
  @override
  BookData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BookData(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      authorEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_en'],
      )!,
      authorAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author_ar'],
      )!,
      hadithCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_count'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Book createAlias(String alias) {
    return Book(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class BookData extends DataClass implements Insertable<BookData> {
  final String bookId;
  final int ord;
  final String nameEn;
  final String nameAr;
  final String authorEn;
  final String authorAr;
  final int hadithCount;
  final String sourceId;
  const BookData({
    required this.bookId,
    required this.ord,
    required this.nameEn,
    required this.nameAr,
    required this.authorEn,
    required this.authorAr,
    required this.hadithCount,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['ord'] = Variable<int>(ord);
    map['name_en'] = Variable<String>(nameEn);
    map['name_ar'] = Variable<String>(nameAr);
    map['author_en'] = Variable<String>(authorEn);
    map['author_ar'] = Variable<String>(authorAr);
    map['hadith_count'] = Variable<int>(hadithCount);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  BookCompanion toCompanion(bool nullToAbsent) {
    return BookCompanion(
      bookId: Value(bookId),
      ord: Value(ord),
      nameEn: Value(nameEn),
      nameAr: Value(nameAr),
      authorEn: Value(authorEn),
      authorAr: Value(authorAr),
      hadithCount: Value(hadithCount),
      sourceId: Value(sourceId),
    );
  }

  factory BookData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BookData(
      bookId: serializer.fromJson<String>(json['book_id']),
      ord: serializer.fromJson<int>(json['ord']),
      nameEn: serializer.fromJson<String>(json['name_en']),
      nameAr: serializer.fromJson<String>(json['name_ar']),
      authorEn: serializer.fromJson<String>(json['author_en']),
      authorAr: serializer.fromJson<String>(json['author_ar']),
      hadithCount: serializer.fromJson<int>(json['hadith_count']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'ord': serializer.toJson<int>(ord),
      'name_en': serializer.toJson<String>(nameEn),
      'name_ar': serializer.toJson<String>(nameAr),
      'author_en': serializer.toJson<String>(authorEn),
      'author_ar': serializer.toJson<String>(authorAr),
      'hadith_count': serializer.toJson<int>(hadithCount),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  BookData copyWith({
    String? bookId,
    int? ord,
    String? nameEn,
    String? nameAr,
    String? authorEn,
    String? authorAr,
    int? hadithCount,
    String? sourceId,
  }) => BookData(
    bookId: bookId ?? this.bookId,
    ord: ord ?? this.ord,
    nameEn: nameEn ?? this.nameEn,
    nameAr: nameAr ?? this.nameAr,
    authorEn: authorEn ?? this.authorEn,
    authorAr: authorAr ?? this.authorAr,
    hadithCount: hadithCount ?? this.hadithCount,
    sourceId: sourceId ?? this.sourceId,
  );
  BookData copyWithCompanion(BookCompanion data) {
    return BookData(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      ord: data.ord.present ? data.ord.value : this.ord,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      authorEn: data.authorEn.present ? data.authorEn.value : this.authorEn,
      authorAr: data.authorAr.present ? data.authorAr.value : this.authorAr,
      hadithCount: data.hadithCount.present
          ? data.hadithCount.value
          : this.hadithCount,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BookData(')
          ..write('bookId: $bookId, ')
          ..write('ord: $ord, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('authorEn: $authorEn, ')
          ..write('authorAr: $authorAr, ')
          ..write('hadithCount: $hadithCount, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    ord,
    nameEn,
    nameAr,
    authorEn,
    authorAr,
    hadithCount,
    sourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BookData &&
          other.bookId == this.bookId &&
          other.ord == this.ord &&
          other.nameEn == this.nameEn &&
          other.nameAr == this.nameAr &&
          other.authorEn == this.authorEn &&
          other.authorAr == this.authorAr &&
          other.hadithCount == this.hadithCount &&
          other.sourceId == this.sourceId);
}

class BookCompanion extends UpdateCompanion<BookData> {
  final Value<String> bookId;
  final Value<int> ord;
  final Value<String> nameEn;
  final Value<String> nameAr;
  final Value<String> authorEn;
  final Value<String> authorAr;
  final Value<int> hadithCount;
  final Value<String> sourceId;
  const BookCompanion({
    this.bookId = const Value.absent(),
    this.ord = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.authorEn = const Value.absent(),
    this.authorAr = const Value.absent(),
    this.hadithCount = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  BookCompanion.insert({
    required String bookId,
    required int ord,
    required String nameEn,
    required String nameAr,
    required String authorEn,
    required String authorAr,
    required int hadithCount,
    required String sourceId,
  }) : bookId = Value(bookId),
       ord = Value(ord),
       nameEn = Value(nameEn),
       nameAr = Value(nameAr),
       authorEn = Value(authorEn),
       authorAr = Value(authorAr),
       hadithCount = Value(hadithCount),
       sourceId = Value(sourceId);
  static Insertable<BookData> custom({
    Expression<String>? bookId,
    Expression<int>? ord,
    Expression<String>? nameEn,
    Expression<String>? nameAr,
    Expression<String>? authorEn,
    Expression<String>? authorAr,
    Expression<int>? hadithCount,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (ord != null) 'ord': ord,
      if (nameEn != null) 'name_en': nameEn,
      if (nameAr != null) 'name_ar': nameAr,
      if (authorEn != null) 'author_en': authorEn,
      if (authorAr != null) 'author_ar': authorAr,
      if (hadithCount != null) 'hadith_count': hadithCount,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  BookCompanion copyWith({
    Value<String>? bookId,
    Value<int>? ord,
    Value<String>? nameEn,
    Value<String>? nameAr,
    Value<String>? authorEn,
    Value<String>? authorAr,
    Value<int>? hadithCount,
    Value<String>? sourceId,
  }) {
    return BookCompanion(
      bookId: bookId ?? this.bookId,
      ord: ord ?? this.ord,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      authorEn: authorEn ?? this.authorEn,
      authorAr: authorAr ?? this.authorAr,
      hadithCount: hadithCount ?? this.hadithCount,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (authorEn.present) {
      map['author_en'] = Variable<String>(authorEn.value);
    }
    if (authorAr.present) {
      map['author_ar'] = Variable<String>(authorAr.value);
    }
    if (hadithCount.present) {
      map['hadith_count'] = Variable<int>(hadithCount.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BookCompanion(')
          ..write('bookId: $bookId, ')
          ..write('ord: $ord, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('authorEn: $authorEn, ')
          ..write('authorAr: $authorAr, ')
          ..write('hadithCount: $hadithCount, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class Chapter extends Table with TableInfo<Chapter, ChapterData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Chapter(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _firstNMeta = const VerificationMeta('firstN');
  late final GeneratedColumn<int> firstN = GeneratedColumn<int>(
    'first_n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lastNMeta = const VerificationMeta('lastN');
  late final GeneratedColumn<int> lastN = GeneratedColumn<int>(
    'last_n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _hadithCountMeta = const VerificationMeta(
    'hadithCount',
  );
  late final GeneratedColumn<int> hadithCount = GeneratedColumn<int>(
    'hadith_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    bookId,
    chapterId,
    nameEn,
    nameAr,
    firstN,
    lastN,
    hadithCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('first_n')) {
      context.handle(
        _firstNMeta,
        firstN.isAcceptableOrUnknown(data['first_n']!, _firstNMeta),
      );
    } else if (isInserting) {
      context.missing(_firstNMeta);
    }
    if (data.containsKey('last_n')) {
      context.handle(
        _lastNMeta,
        lastN.isAcceptableOrUnknown(data['last_n']!, _lastNMeta),
      );
    } else if (isInserting) {
      context.missing(_lastNMeta);
    }
    if (data.containsKey('hadith_count')) {
      context.handle(
        _hadithCountMeta,
        hadithCount.isAcceptableOrUnknown(
          data['hadith_count']!,
          _hadithCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hadithCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {bookId, chapterId};
  @override
  ChapterData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterData(
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      firstN: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}first_n'],
      )!,
      lastN: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_n'],
      )!,
      hadithCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_count'],
      )!,
    );
  }

  @override
  Chapter createAlias(String alias) {
    return Chapter(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(book_id, chapter_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class ChapterData extends DataClass implements Insertable<ChapterData> {
  final String bookId;
  final int chapterId;
  final String nameEn;
  final String nameAr;
  final int firstN;
  final int lastN;
  final int hadithCount;
  const ChapterData({
    required this.bookId,
    required this.chapterId,
    required this.nameEn,
    required this.nameAr,
    required this.firstN,
    required this.lastN,
    required this.hadithCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['book_id'] = Variable<String>(bookId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['name_en'] = Variable<String>(nameEn);
    map['name_ar'] = Variable<String>(nameAr);
    map['first_n'] = Variable<int>(firstN);
    map['last_n'] = Variable<int>(lastN);
    map['hadith_count'] = Variable<int>(hadithCount);
    return map;
  }

  ChapterCompanion toCompanion(bool nullToAbsent) {
    return ChapterCompanion(
      bookId: Value(bookId),
      chapterId: Value(chapterId),
      nameEn: Value(nameEn),
      nameAr: Value(nameAr),
      firstN: Value(firstN),
      lastN: Value(lastN),
      hadithCount: Value(hadithCount),
    );
  }

  factory ChapterData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterData(
      bookId: serializer.fromJson<String>(json['book_id']),
      chapterId: serializer.fromJson<int>(json['chapter_id']),
      nameEn: serializer.fromJson<String>(json['name_en']),
      nameAr: serializer.fromJson<String>(json['name_ar']),
      firstN: serializer.fromJson<int>(json['first_n']),
      lastN: serializer.fromJson<int>(json['last_n']),
      hadithCount: serializer.fromJson<int>(json['hadith_count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'book_id': serializer.toJson<String>(bookId),
      'chapter_id': serializer.toJson<int>(chapterId),
      'name_en': serializer.toJson<String>(nameEn),
      'name_ar': serializer.toJson<String>(nameAr),
      'first_n': serializer.toJson<int>(firstN),
      'last_n': serializer.toJson<int>(lastN),
      'hadith_count': serializer.toJson<int>(hadithCount),
    };
  }

  ChapterData copyWith({
    String? bookId,
    int? chapterId,
    String? nameEn,
    String? nameAr,
    int? firstN,
    int? lastN,
    int? hadithCount,
  }) => ChapterData(
    bookId: bookId ?? this.bookId,
    chapterId: chapterId ?? this.chapterId,
    nameEn: nameEn ?? this.nameEn,
    nameAr: nameAr ?? this.nameAr,
    firstN: firstN ?? this.firstN,
    lastN: lastN ?? this.lastN,
    hadithCount: hadithCount ?? this.hadithCount,
  );
  ChapterData copyWithCompanion(ChapterCompanion data) {
    return ChapterData(
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      firstN: data.firstN.present ? data.firstN.value : this.firstN,
      lastN: data.lastN.present ? data.lastN.value : this.lastN,
      hadithCount: data.hadithCount.present
          ? data.hadithCount.value
          : this.hadithCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterData(')
          ..write('bookId: $bookId, ')
          ..write('chapterId: $chapterId, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('firstN: $firstN, ')
          ..write('lastN: $lastN, ')
          ..write('hadithCount: $hadithCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    bookId,
    chapterId,
    nameEn,
    nameAr,
    firstN,
    lastN,
    hadithCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterData &&
          other.bookId == this.bookId &&
          other.chapterId == this.chapterId &&
          other.nameEn == this.nameEn &&
          other.nameAr == this.nameAr &&
          other.firstN == this.firstN &&
          other.lastN == this.lastN &&
          other.hadithCount == this.hadithCount);
}

class ChapterCompanion extends UpdateCompanion<ChapterData> {
  final Value<String> bookId;
  final Value<int> chapterId;
  final Value<String> nameEn;
  final Value<String> nameAr;
  final Value<int> firstN;
  final Value<int> lastN;
  final Value<int> hadithCount;
  const ChapterCompanion({
    this.bookId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.firstN = const Value.absent(),
    this.lastN = const Value.absent(),
    this.hadithCount = const Value.absent(),
  });
  ChapterCompanion.insert({
    required String bookId,
    required int chapterId,
    required String nameEn,
    required String nameAr,
    required int firstN,
    required int lastN,
    required int hadithCount,
  }) : bookId = Value(bookId),
       chapterId = Value(chapterId),
       nameEn = Value(nameEn),
       nameAr = Value(nameAr),
       firstN = Value(firstN),
       lastN = Value(lastN),
       hadithCount = Value(hadithCount);
  static Insertable<ChapterData> custom({
    Expression<String>? bookId,
    Expression<int>? chapterId,
    Expression<String>? nameEn,
    Expression<String>? nameAr,
    Expression<int>? firstN,
    Expression<int>? lastN,
    Expression<int>? hadithCount,
  }) {
    return RawValuesInsertable({
      if (bookId != null) 'book_id': bookId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (nameEn != null) 'name_en': nameEn,
      if (nameAr != null) 'name_ar': nameAr,
      if (firstN != null) 'first_n': firstN,
      if (lastN != null) 'last_n': lastN,
      if (hadithCount != null) 'hadith_count': hadithCount,
    });
  }

  ChapterCompanion copyWith({
    Value<String>? bookId,
    Value<int>? chapterId,
    Value<String>? nameEn,
    Value<String>? nameAr,
    Value<int>? firstN,
    Value<int>? lastN,
    Value<int>? hadithCount,
  }) {
    return ChapterCompanion(
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      firstN: firstN ?? this.firstN,
      lastN: lastN ?? this.lastN,
      hadithCount: hadithCount ?? this.hadithCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (firstN.present) {
      map['first_n'] = Variable<int>(firstN.value);
    }
    if (lastN.present) {
      map['last_n'] = Variable<int>(lastN.value);
    }
    if (hadithCount.present) {
      map['hadith_count'] = Variable<int>(hadithCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterCompanion(')
          ..write('bookId: $bookId, ')
          ..write('chapterId: $chapterId, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('firstN: $firstN, ')
          ..write('lastN: $lastN, ')
          ..write('hadithCount: $hadithCount')
          ..write(')'))
        .toString();
  }
}

class Hadith extends Table with TableInfo<Hadith, HadithData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Hadith(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _hadithIdMeta = const VerificationMeta(
    'hadithId',
  );
  late final GeneratedColumn<int> hadithId = GeneratedColumn<int>(
    'hadith_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _bookIdMeta = const VerificationMeta('bookId');
  late final GeneratedColumn<String> bookId = GeneratedColumn<String>(
    'book_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  late final GeneratedColumn<int> n = GeneratedColumn<int>(
    'n',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _inChapterMeta = const VerificationMeta(
    'inChapter',
  );
  late final GeneratedColumn<int> inChapter = GeneratedColumn<int>(
    'in_chapter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _arabicMeta = const VerificationMeta('arabic');
  late final GeneratedColumn<String> arabic = GeneratedColumn<String>(
    'arabic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _narratorEnMeta = const VerificationMeta(
    'narratorEn',
  );
  late final GeneratedColumn<String> narratorEn = GeneratedColumn<String>(
    'narrator_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _textEnMeta = const VerificationMeta('textEn');
  late final GeneratedColumn<String> textEn = GeneratedColumn<String>(
    'text_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  late final GeneratedColumn<String> number = GeneratedColumn<String>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _gradeEnMeta = const VerificationMeta(
    'gradeEn',
  );
  late final GeneratedColumn<String> gradeEn = GeneratedColumn<String>(
    'grade_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    hadithId,
    bookId,
    chapterId,
    n,
    inChapter,
    arabic,
    narratorEn,
    textEn,
    number,
    gradeEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hadith';
  @override
  VerificationContext validateIntegrity(
    Insertable<HadithData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('hadith_id')) {
      context.handle(
        _hadithIdMeta,
        hadithId.isAcceptableOrUnknown(data['hadith_id']!, _hadithIdMeta),
      );
    }
    if (data.containsKey('book_id')) {
      context.handle(
        _bookIdMeta,
        bookId.isAcceptableOrUnknown(data['book_id']!, _bookIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bookIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('in_chapter')) {
      context.handle(
        _inChapterMeta,
        inChapter.isAcceptableOrUnknown(data['in_chapter']!, _inChapterMeta),
      );
    } else if (isInserting) {
      context.missing(_inChapterMeta);
    }
    if (data.containsKey('arabic')) {
      context.handle(
        _arabicMeta,
        arabic.isAcceptableOrUnknown(data['arabic']!, _arabicMeta),
      );
    } else if (isInserting) {
      context.missing(_arabicMeta);
    }
    if (data.containsKey('narrator_en')) {
      context.handle(
        _narratorEnMeta,
        narratorEn.isAcceptableOrUnknown(data['narrator_en']!, _narratorEnMeta),
      );
    } else if (isInserting) {
      context.missing(_narratorEnMeta);
    }
    if (data.containsKey('text_en')) {
      context.handle(
        _textEnMeta,
        textEn.isAcceptableOrUnknown(data['text_en']!, _textEnMeta),
      );
    } else if (isInserting) {
      context.missing(_textEnMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('grade_en')) {
      context.handle(
        _gradeEnMeta,
        gradeEn.isAcceptableOrUnknown(data['grade_en']!, _gradeEnMeta),
      );
    } else if (isInserting) {
      context.missing(_gradeEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {hadithId};
  @override
  HadithData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HadithData(
      hadithId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_id'],
      )!,
      bookId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}book_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}n'],
      )!,
      inChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}in_chapter'],
      )!,
      arabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic'],
      )!,
      narratorEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}narrator_en'],
      )!,
      textEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_en'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number'],
      )!,
      gradeEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grade_en'],
      )!,
    );
  }

  @override
  Hadith createAlias(String alias) {
    return Hadith(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class HadithData extends DataClass implements Insertable<HadithData> {
  final int hadithId;
  final String bookId;
  final int chapterId;
  final int n;
  final int inChapter;
  final String arabic;
  final String narratorEn;
  final String textEn;
  final String number;
  final String gradeEn;
  const HadithData({
    required this.hadithId,
    required this.bookId,
    required this.chapterId,
    required this.n,
    required this.inChapter,
    required this.arabic,
    required this.narratorEn,
    required this.textEn,
    required this.number,
    required this.gradeEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['hadith_id'] = Variable<int>(hadithId);
    map['book_id'] = Variable<String>(bookId);
    map['chapter_id'] = Variable<int>(chapterId);
    map['n'] = Variable<int>(n);
    map['in_chapter'] = Variable<int>(inChapter);
    map['arabic'] = Variable<String>(arabic);
    map['narrator_en'] = Variable<String>(narratorEn);
    map['text_en'] = Variable<String>(textEn);
    map['number'] = Variable<String>(number);
    map['grade_en'] = Variable<String>(gradeEn);
    return map;
  }

  HadithCompanion toCompanion(bool nullToAbsent) {
    return HadithCompanion(
      hadithId: Value(hadithId),
      bookId: Value(bookId),
      chapterId: Value(chapterId),
      n: Value(n),
      inChapter: Value(inChapter),
      arabic: Value(arabic),
      narratorEn: Value(narratorEn),
      textEn: Value(textEn),
      number: Value(number),
      gradeEn: Value(gradeEn),
    );
  }

  factory HadithData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HadithData(
      hadithId: serializer.fromJson<int>(json['hadith_id']),
      bookId: serializer.fromJson<String>(json['book_id']),
      chapterId: serializer.fromJson<int>(json['chapter_id']),
      n: serializer.fromJson<int>(json['n']),
      inChapter: serializer.fromJson<int>(json['in_chapter']),
      arabic: serializer.fromJson<String>(json['arabic']),
      narratorEn: serializer.fromJson<String>(json['narrator_en']),
      textEn: serializer.fromJson<String>(json['text_en']),
      number: serializer.fromJson<String>(json['number']),
      gradeEn: serializer.fromJson<String>(json['grade_en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'hadith_id': serializer.toJson<int>(hadithId),
      'book_id': serializer.toJson<String>(bookId),
      'chapter_id': serializer.toJson<int>(chapterId),
      'n': serializer.toJson<int>(n),
      'in_chapter': serializer.toJson<int>(inChapter),
      'arabic': serializer.toJson<String>(arabic),
      'narrator_en': serializer.toJson<String>(narratorEn),
      'text_en': serializer.toJson<String>(textEn),
      'number': serializer.toJson<String>(number),
      'grade_en': serializer.toJson<String>(gradeEn),
    };
  }

  HadithData copyWith({
    int? hadithId,
    String? bookId,
    int? chapterId,
    int? n,
    int? inChapter,
    String? arabic,
    String? narratorEn,
    String? textEn,
    String? number,
    String? gradeEn,
  }) => HadithData(
    hadithId: hadithId ?? this.hadithId,
    bookId: bookId ?? this.bookId,
    chapterId: chapterId ?? this.chapterId,
    n: n ?? this.n,
    inChapter: inChapter ?? this.inChapter,
    arabic: arabic ?? this.arabic,
    narratorEn: narratorEn ?? this.narratorEn,
    textEn: textEn ?? this.textEn,
    number: number ?? this.number,
    gradeEn: gradeEn ?? this.gradeEn,
  );
  HadithData copyWithCompanion(HadithCompanion data) {
    return HadithData(
      hadithId: data.hadithId.present ? data.hadithId.value : this.hadithId,
      bookId: data.bookId.present ? data.bookId.value : this.bookId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      n: data.n.present ? data.n.value : this.n,
      inChapter: data.inChapter.present ? data.inChapter.value : this.inChapter,
      arabic: data.arabic.present ? data.arabic.value : this.arabic,
      narratorEn: data.narratorEn.present
          ? data.narratorEn.value
          : this.narratorEn,
      textEn: data.textEn.present ? data.textEn.value : this.textEn,
      number: data.number.present ? data.number.value : this.number,
      gradeEn: data.gradeEn.present ? data.gradeEn.value : this.gradeEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HadithData(')
          ..write('hadithId: $hadithId, ')
          ..write('bookId: $bookId, ')
          ..write('chapterId: $chapterId, ')
          ..write('n: $n, ')
          ..write('inChapter: $inChapter, ')
          ..write('arabic: $arabic, ')
          ..write('narratorEn: $narratorEn, ')
          ..write('textEn: $textEn, ')
          ..write('number: $number, ')
          ..write('gradeEn: $gradeEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    hadithId,
    bookId,
    chapterId,
    n,
    inChapter,
    arabic,
    narratorEn,
    textEn,
    number,
    gradeEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HadithData &&
          other.hadithId == this.hadithId &&
          other.bookId == this.bookId &&
          other.chapterId == this.chapterId &&
          other.n == this.n &&
          other.inChapter == this.inChapter &&
          other.arabic == this.arabic &&
          other.narratorEn == this.narratorEn &&
          other.textEn == this.textEn &&
          other.number == this.number &&
          other.gradeEn == this.gradeEn);
}

class HadithCompanion extends UpdateCompanion<HadithData> {
  final Value<int> hadithId;
  final Value<String> bookId;
  final Value<int> chapterId;
  final Value<int> n;
  final Value<int> inChapter;
  final Value<String> arabic;
  final Value<String> narratorEn;
  final Value<String> textEn;
  final Value<String> number;
  final Value<String> gradeEn;
  const HadithCompanion({
    this.hadithId = const Value.absent(),
    this.bookId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.n = const Value.absent(),
    this.inChapter = const Value.absent(),
    this.arabic = const Value.absent(),
    this.narratorEn = const Value.absent(),
    this.textEn = const Value.absent(),
    this.number = const Value.absent(),
    this.gradeEn = const Value.absent(),
  });
  HadithCompanion.insert({
    this.hadithId = const Value.absent(),
    required String bookId,
    required int chapterId,
    required int n,
    required int inChapter,
    required String arabic,
    required String narratorEn,
    required String textEn,
    required String number,
    required String gradeEn,
  }) : bookId = Value(bookId),
       chapterId = Value(chapterId),
       n = Value(n),
       inChapter = Value(inChapter),
       arabic = Value(arabic),
       narratorEn = Value(narratorEn),
       textEn = Value(textEn),
       number = Value(number),
       gradeEn = Value(gradeEn);
  static Insertable<HadithData> custom({
    Expression<int>? hadithId,
    Expression<String>? bookId,
    Expression<int>? chapterId,
    Expression<int>? n,
    Expression<int>? inChapter,
    Expression<String>? arabic,
    Expression<String>? narratorEn,
    Expression<String>? textEn,
    Expression<String>? number,
    Expression<String>? gradeEn,
  }) {
    return RawValuesInsertable({
      if (hadithId != null) 'hadith_id': hadithId,
      if (bookId != null) 'book_id': bookId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (n != null) 'n': n,
      if (inChapter != null) 'in_chapter': inChapter,
      if (arabic != null) 'arabic': arabic,
      if (narratorEn != null) 'narrator_en': narratorEn,
      if (textEn != null) 'text_en': textEn,
      if (number != null) 'number': number,
      if (gradeEn != null) 'grade_en': gradeEn,
    });
  }

  HadithCompanion copyWith({
    Value<int>? hadithId,
    Value<String>? bookId,
    Value<int>? chapterId,
    Value<int>? n,
    Value<int>? inChapter,
    Value<String>? arabic,
    Value<String>? narratorEn,
    Value<String>? textEn,
    Value<String>? number,
    Value<String>? gradeEn,
  }) {
    return HadithCompanion(
      hadithId: hadithId ?? this.hadithId,
      bookId: bookId ?? this.bookId,
      chapterId: chapterId ?? this.chapterId,
      n: n ?? this.n,
      inChapter: inChapter ?? this.inChapter,
      arabic: arabic ?? this.arabic,
      narratorEn: narratorEn ?? this.narratorEn,
      textEn: textEn ?? this.textEn,
      number: number ?? this.number,
      gradeEn: gradeEn ?? this.gradeEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (hadithId.present) {
      map['hadith_id'] = Variable<int>(hadithId.value);
    }
    if (bookId.present) {
      map['book_id'] = Variable<String>(bookId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (n.present) {
      map['n'] = Variable<int>(n.value);
    }
    if (inChapter.present) {
      map['in_chapter'] = Variable<int>(inChapter.value);
    }
    if (arabic.present) {
      map['arabic'] = Variable<String>(arabic.value);
    }
    if (narratorEn.present) {
      map['narrator_en'] = Variable<String>(narratorEn.value);
    }
    if (textEn.present) {
      map['text_en'] = Variable<String>(textEn.value);
    }
    if (number.present) {
      map['number'] = Variable<String>(number.value);
    }
    if (gradeEn.present) {
      map['grade_en'] = Variable<String>(gradeEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HadithCompanion(')
          ..write('hadithId: $hadithId, ')
          ..write('bookId: $bookId, ')
          ..write('chapterId: $chapterId, ')
          ..write('n: $n, ')
          ..write('inChapter: $inChapter, ')
          ..write('arabic: $arabic, ')
          ..write('narratorEn: $narratorEn, ')
          ..write('textEn: $textEn, ')
          ..write('number: $number, ')
          ..write('gradeEn: $gradeEn')
          ..write(')'))
        .toString();
  }
}

class DuaLabel extends Table with TableInfo<DuaLabel, DuaLabelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DuaLabel(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _labelIdMeta = const VerificationMeta(
    'labelId',
  );
  late final GeneratedColumn<String> labelId = GeneratedColumn<String>(
    'label_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _enMeta = const VerificationMeta('en');
  late final GeneratedColumn<String> en = GeneratedColumn<String>(
    'en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _arMeta = const VerificationMeta('ar');
  late final GeneratedColumn<String> ar = GeneratedColumn<String>(
    'ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [labelId, kind, en, ar, ord];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_label';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaLabelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('label_id')) {
      context.handle(
        _labelIdMeta,
        labelId.isAcceptableOrUnknown(data['label_id']!, _labelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_labelIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('en')) {
      context.handle(_enMeta, en.isAcceptableOrUnknown(data['en']!, _enMeta));
    } else if (isInserting) {
      context.missing(_enMeta);
    }
    if (data.containsKey('ar')) {
      context.handle(_arMeta, ar.isAcceptableOrUnknown(data['ar']!, _arMeta));
    } else if (isInserting) {
      context.missing(_arMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {labelId};
  @override
  DuaLabelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaLabelData(
      labelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      en: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}en'],
      )!,
      ar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ar'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
    );
  }

  @override
  DuaLabel createAlias(String alias) {
    return DuaLabel(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class DuaLabelData extends DataClass implements Insertable<DuaLabelData> {
  final String labelId;
  final String kind;
  final String en;
  final String ar;
  final int ord;
  const DuaLabelData({
    required this.labelId,
    required this.kind,
    required this.en,
    required this.ar,
    required this.ord,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['label_id'] = Variable<String>(labelId);
    map['kind'] = Variable<String>(kind);
    map['en'] = Variable<String>(en);
    map['ar'] = Variable<String>(ar);
    map['ord'] = Variable<int>(ord);
    return map;
  }

  DuaLabelCompanion toCompanion(bool nullToAbsent) {
    return DuaLabelCompanion(
      labelId: Value(labelId),
      kind: Value(kind),
      en: Value(en),
      ar: Value(ar),
      ord: Value(ord),
    );
  }

  factory DuaLabelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaLabelData(
      labelId: serializer.fromJson<String>(json['label_id']),
      kind: serializer.fromJson<String>(json['kind']),
      en: serializer.fromJson<String>(json['en']),
      ar: serializer.fromJson<String>(json['ar']),
      ord: serializer.fromJson<int>(json['ord']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'label_id': serializer.toJson<String>(labelId),
      'kind': serializer.toJson<String>(kind),
      'en': serializer.toJson<String>(en),
      'ar': serializer.toJson<String>(ar),
      'ord': serializer.toJson<int>(ord),
    };
  }

  DuaLabelData copyWith({
    String? labelId,
    String? kind,
    String? en,
    String? ar,
    int? ord,
  }) => DuaLabelData(
    labelId: labelId ?? this.labelId,
    kind: kind ?? this.kind,
    en: en ?? this.en,
    ar: ar ?? this.ar,
    ord: ord ?? this.ord,
  );
  DuaLabelData copyWithCompanion(DuaLabelCompanion data) {
    return DuaLabelData(
      labelId: data.labelId.present ? data.labelId.value : this.labelId,
      kind: data.kind.present ? data.kind.value : this.kind,
      en: data.en.present ? data.en.value : this.en,
      ar: data.ar.present ? data.ar.value : this.ar,
      ord: data.ord.present ? data.ord.value : this.ord,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaLabelData(')
          ..write('labelId: $labelId, ')
          ..write('kind: $kind, ')
          ..write('en: $en, ')
          ..write('ar: $ar, ')
          ..write('ord: $ord')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(labelId, kind, en, ar, ord);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaLabelData &&
          other.labelId == this.labelId &&
          other.kind == this.kind &&
          other.en == this.en &&
          other.ar == this.ar &&
          other.ord == this.ord);
}

class DuaLabelCompanion extends UpdateCompanion<DuaLabelData> {
  final Value<String> labelId;
  final Value<String> kind;
  final Value<String> en;
  final Value<String> ar;
  final Value<int> ord;
  const DuaLabelCompanion({
    this.labelId = const Value.absent(),
    this.kind = const Value.absent(),
    this.en = const Value.absent(),
    this.ar = const Value.absent(),
    this.ord = const Value.absent(),
  });
  DuaLabelCompanion.insert({
    required String labelId,
    required String kind,
    required String en,
    required String ar,
    required int ord,
  }) : labelId = Value(labelId),
       kind = Value(kind),
       en = Value(en),
       ar = Value(ar),
       ord = Value(ord);
  static Insertable<DuaLabelData> custom({
    Expression<String>? labelId,
    Expression<String>? kind,
    Expression<String>? en,
    Expression<String>? ar,
    Expression<int>? ord,
  }) {
    return RawValuesInsertable({
      if (labelId != null) 'label_id': labelId,
      if (kind != null) 'kind': kind,
      if (en != null) 'en': en,
      if (ar != null) 'ar': ar,
      if (ord != null) 'ord': ord,
    });
  }

  DuaLabelCompanion copyWith({
    Value<String>? labelId,
    Value<String>? kind,
    Value<String>? en,
    Value<String>? ar,
    Value<int>? ord,
  }) {
    return DuaLabelCompanion(
      labelId: labelId ?? this.labelId,
      kind: kind ?? this.kind,
      en: en ?? this.en,
      ar: ar ?? this.ar,
      ord: ord ?? this.ord,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (labelId.present) {
      map['label_id'] = Variable<String>(labelId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (en.present) {
      map['en'] = Variable<String>(en.value);
    }
    if (ar.present) {
      map['ar'] = Variable<String>(ar.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaLabelCompanion(')
          ..write('labelId: $labelId, ')
          ..write('kind: $kind, ')
          ..write('en: $en, ')
          ..write('ar: $ar, ')
          ..write('ord: $ord')
          ..write(')'))
        .toString();
  }
}

class Dua extends Table with TableInfo<Dua, DuaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Dua(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _duaIdMeta = const VerificationMeta('duaId');
  late final GeneratedColumn<String> duaId = GeneratedColumn<String>(
    'dua_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _arabicMeta = const VerificationMeta('arabic');
  late final GeneratedColumn<String> arabic = GeneratedColumn<String>(
    'arabic',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  late final GeneratedColumn<String> confidence = GeneratedColumn<String>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [duaId, kind, arabic, confidence, ord];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dua_id')) {
      context.handle(
        _duaIdMeta,
        duaId.isAcceptableOrUnknown(data['dua_id']!, _duaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_duaIdMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('arabic')) {
      context.handle(
        _arabicMeta,
        arabic.isAcceptableOrUnknown(data['arabic']!, _arabicMeta),
      );
    } else if (isInserting) {
      context.missing(_arabicMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {duaId};
  @override
  DuaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaData(
      duaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dua_id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      arabic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arabic'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confidence'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
    );
  }

  @override
  Dua createAlias(String alias) {
    return Dua(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class DuaData extends DataClass implements Insertable<DuaData> {
  final String duaId;
  final String kind;
  final String arabic;
  final String confidence;
  final int ord;
  const DuaData({
    required this.duaId,
    required this.kind,
    required this.arabic,
    required this.confidence,
    required this.ord,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dua_id'] = Variable<String>(duaId);
    map['kind'] = Variable<String>(kind);
    map['arabic'] = Variable<String>(arabic);
    map['confidence'] = Variable<String>(confidence);
    map['ord'] = Variable<int>(ord);
    return map;
  }

  DuaCompanion toCompanion(bool nullToAbsent) {
    return DuaCompanion(
      duaId: Value(duaId),
      kind: Value(kind),
      arabic: Value(arabic),
      confidence: Value(confidence),
      ord: Value(ord),
    );
  }

  factory DuaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaData(
      duaId: serializer.fromJson<String>(json['dua_id']),
      kind: serializer.fromJson<String>(json['kind']),
      arabic: serializer.fromJson<String>(json['arabic']),
      confidence: serializer.fromJson<String>(json['confidence']),
      ord: serializer.fromJson<int>(json['ord']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dua_id': serializer.toJson<String>(duaId),
      'kind': serializer.toJson<String>(kind),
      'arabic': serializer.toJson<String>(arabic),
      'confidence': serializer.toJson<String>(confidence),
      'ord': serializer.toJson<int>(ord),
    };
  }

  DuaData copyWith({
    String? duaId,
    String? kind,
    String? arabic,
    String? confidence,
    int? ord,
  }) => DuaData(
    duaId: duaId ?? this.duaId,
    kind: kind ?? this.kind,
    arabic: arabic ?? this.arabic,
    confidence: confidence ?? this.confidence,
    ord: ord ?? this.ord,
  );
  DuaData copyWithCompanion(DuaCompanion data) {
    return DuaData(
      duaId: data.duaId.present ? data.duaId.value : this.duaId,
      kind: data.kind.present ? data.kind.value : this.kind,
      arabic: data.arabic.present ? data.arabic.value : this.arabic,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      ord: data.ord.present ? data.ord.value : this.ord,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaData(')
          ..write('duaId: $duaId, ')
          ..write('kind: $kind, ')
          ..write('arabic: $arabic, ')
          ..write('confidence: $confidence, ')
          ..write('ord: $ord')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(duaId, kind, arabic, confidence, ord);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaData &&
          other.duaId == this.duaId &&
          other.kind == this.kind &&
          other.arabic == this.arabic &&
          other.confidence == this.confidence &&
          other.ord == this.ord);
}

class DuaCompanion extends UpdateCompanion<DuaData> {
  final Value<String> duaId;
  final Value<String> kind;
  final Value<String> arabic;
  final Value<String> confidence;
  final Value<int> ord;
  const DuaCompanion({
    this.duaId = const Value.absent(),
    this.kind = const Value.absent(),
    this.arabic = const Value.absent(),
    this.confidence = const Value.absent(),
    this.ord = const Value.absent(),
  });
  DuaCompanion.insert({
    required String duaId,
    required String kind,
    required String arabic,
    required String confidence,
    required int ord,
  }) : duaId = Value(duaId),
       kind = Value(kind),
       arabic = Value(arabic),
       confidence = Value(confidence),
       ord = Value(ord);
  static Insertable<DuaData> custom({
    Expression<String>? duaId,
    Expression<String>? kind,
    Expression<String>? arabic,
    Expression<String>? confidence,
    Expression<int>? ord,
  }) {
    return RawValuesInsertable({
      if (duaId != null) 'dua_id': duaId,
      if (kind != null) 'kind': kind,
      if (arabic != null) 'arabic': arabic,
      if (confidence != null) 'confidence': confidence,
      if (ord != null) 'ord': ord,
    });
  }

  DuaCompanion copyWith({
    Value<String>? duaId,
    Value<String>? kind,
    Value<String>? arabic,
    Value<String>? confidence,
    Value<int>? ord,
  }) {
    return DuaCompanion(
      duaId: duaId ?? this.duaId,
      kind: kind ?? this.kind,
      arabic: arabic ?? this.arabic,
      confidence: confidence ?? this.confidence,
      ord: ord ?? this.ord,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (duaId.present) {
      map['dua_id'] = Variable<String>(duaId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (arabic.present) {
      map['arabic'] = Variable<String>(arabic.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<String>(confidence.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaCompanion(')
          ..write('duaId: $duaId, ')
          ..write('kind: $kind, ')
          ..write('arabic: $arabic, ')
          ..write('confidence: $confidence, ')
          ..write('ord: $ord')
          ..write(')'))
        .toString();
  }
}

class DuaSource extends Table with TableInfo<DuaSource, DuaSourceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DuaSource(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _duaIdMeta = const VerificationMeta('duaId');
  late final GeneratedColumn<String> duaId = GeneratedColumn<String>(
    'dua_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _hadithIdMeta = const VerificationMeta(
    'hadithId',
  );
  late final GeneratedColumn<int> hadithId = GeneratedColumn<int>(
    'hadith_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _spanStartMeta = const VerificationMeta(
    'spanStart',
  );
  late final GeneratedColumn<int> spanStart = GeneratedColumn<int>(
    'span_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _spanEndMeta = const VerificationMeta(
    'spanEnd',
  );
  late final GeneratedColumn<int> spanEnd = GeneratedColumn<int>(
    'span_end',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _variantMeta = const VerificationMeta(
    'variant',
  );
  late final GeneratedColumn<int> variant = GeneratedColumn<int>(
    'variant',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    duaId,
    ord,
    hadithId,
    spanStart,
    spanEnd,
    variant,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_source';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaSourceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dua_id')) {
      context.handle(
        _duaIdMeta,
        duaId.isAcceptableOrUnknown(data['dua_id']!, _duaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_duaIdMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('hadith_id')) {
      context.handle(
        _hadithIdMeta,
        hadithId.isAcceptableOrUnknown(data['hadith_id']!, _hadithIdMeta),
      );
    } else if (isInserting) {
      context.missing(_hadithIdMeta);
    }
    if (data.containsKey('span_start')) {
      context.handle(
        _spanStartMeta,
        spanStart.isAcceptableOrUnknown(data['span_start']!, _spanStartMeta),
      );
    } else if (isInserting) {
      context.missing(_spanStartMeta);
    }
    if (data.containsKey('span_end')) {
      context.handle(
        _spanEndMeta,
        spanEnd.isAcceptableOrUnknown(data['span_end']!, _spanEndMeta),
      );
    } else if (isInserting) {
      context.missing(_spanEndMeta);
    }
    if (data.containsKey('variant')) {
      context.handle(
        _variantMeta,
        variant.isAcceptableOrUnknown(data['variant']!, _variantMeta),
      );
    } else if (isInserting) {
      context.missing(_variantMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {duaId, ord};
  @override
  DuaSourceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaSourceData(
      duaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dua_id'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      hadithId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hadith_id'],
      )!,
      spanStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}span_start'],
      )!,
      spanEnd: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}span_end'],
      )!,
      variant: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}variant'],
      )!,
    );
  }

  @override
  DuaSource createAlias(String alias) {
    return DuaSource(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(dua_id, ord)'];
  @override
  bool get dontWriteConstraints => true;
}

class DuaSourceData extends DataClass implements Insertable<DuaSourceData> {
  final String duaId;
  final int ord;
  final int hadithId;
  final int spanStart;
  final int spanEnd;
  final int variant;
  const DuaSourceData({
    required this.duaId,
    required this.ord,
    required this.hadithId,
    required this.spanStart,
    required this.spanEnd,
    required this.variant,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dua_id'] = Variable<String>(duaId);
    map['ord'] = Variable<int>(ord);
    map['hadith_id'] = Variable<int>(hadithId);
    map['span_start'] = Variable<int>(spanStart);
    map['span_end'] = Variable<int>(spanEnd);
    map['variant'] = Variable<int>(variant);
    return map;
  }

  DuaSourceCompanion toCompanion(bool nullToAbsent) {
    return DuaSourceCompanion(
      duaId: Value(duaId),
      ord: Value(ord),
      hadithId: Value(hadithId),
      spanStart: Value(spanStart),
      spanEnd: Value(spanEnd),
      variant: Value(variant),
    );
  }

  factory DuaSourceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaSourceData(
      duaId: serializer.fromJson<String>(json['dua_id']),
      ord: serializer.fromJson<int>(json['ord']),
      hadithId: serializer.fromJson<int>(json['hadith_id']),
      spanStart: serializer.fromJson<int>(json['span_start']),
      spanEnd: serializer.fromJson<int>(json['span_end']),
      variant: serializer.fromJson<int>(json['variant']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dua_id': serializer.toJson<String>(duaId),
      'ord': serializer.toJson<int>(ord),
      'hadith_id': serializer.toJson<int>(hadithId),
      'span_start': serializer.toJson<int>(spanStart),
      'span_end': serializer.toJson<int>(spanEnd),
      'variant': serializer.toJson<int>(variant),
    };
  }

  DuaSourceData copyWith({
    String? duaId,
    int? ord,
    int? hadithId,
    int? spanStart,
    int? spanEnd,
    int? variant,
  }) => DuaSourceData(
    duaId: duaId ?? this.duaId,
    ord: ord ?? this.ord,
    hadithId: hadithId ?? this.hadithId,
    spanStart: spanStart ?? this.spanStart,
    spanEnd: spanEnd ?? this.spanEnd,
    variant: variant ?? this.variant,
  );
  DuaSourceData copyWithCompanion(DuaSourceCompanion data) {
    return DuaSourceData(
      duaId: data.duaId.present ? data.duaId.value : this.duaId,
      ord: data.ord.present ? data.ord.value : this.ord,
      hadithId: data.hadithId.present ? data.hadithId.value : this.hadithId,
      spanStart: data.spanStart.present ? data.spanStart.value : this.spanStart,
      spanEnd: data.spanEnd.present ? data.spanEnd.value : this.spanEnd,
      variant: data.variant.present ? data.variant.value : this.variant,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaSourceData(')
          ..write('duaId: $duaId, ')
          ..write('ord: $ord, ')
          ..write('hadithId: $hadithId, ')
          ..write('spanStart: $spanStart, ')
          ..write('spanEnd: $spanEnd, ')
          ..write('variant: $variant')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(duaId, ord, hadithId, spanStart, spanEnd, variant);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaSourceData &&
          other.duaId == this.duaId &&
          other.ord == this.ord &&
          other.hadithId == this.hadithId &&
          other.spanStart == this.spanStart &&
          other.spanEnd == this.spanEnd &&
          other.variant == this.variant);
}

class DuaSourceCompanion extends UpdateCompanion<DuaSourceData> {
  final Value<String> duaId;
  final Value<int> ord;
  final Value<int> hadithId;
  final Value<int> spanStart;
  final Value<int> spanEnd;
  final Value<int> variant;
  const DuaSourceCompanion({
    this.duaId = const Value.absent(),
    this.ord = const Value.absent(),
    this.hadithId = const Value.absent(),
    this.spanStart = const Value.absent(),
    this.spanEnd = const Value.absent(),
    this.variant = const Value.absent(),
  });
  DuaSourceCompanion.insert({
    required String duaId,
    required int ord,
    required int hadithId,
    required int spanStart,
    required int spanEnd,
    required int variant,
  }) : duaId = Value(duaId),
       ord = Value(ord),
       hadithId = Value(hadithId),
       spanStart = Value(spanStart),
       spanEnd = Value(spanEnd),
       variant = Value(variant);
  static Insertable<DuaSourceData> custom({
    Expression<String>? duaId,
    Expression<int>? ord,
    Expression<int>? hadithId,
    Expression<int>? spanStart,
    Expression<int>? spanEnd,
    Expression<int>? variant,
  }) {
    return RawValuesInsertable({
      if (duaId != null) 'dua_id': duaId,
      if (ord != null) 'ord': ord,
      if (hadithId != null) 'hadith_id': hadithId,
      if (spanStart != null) 'span_start': spanStart,
      if (spanEnd != null) 'span_end': spanEnd,
      if (variant != null) 'variant': variant,
    });
  }

  DuaSourceCompanion copyWith({
    Value<String>? duaId,
    Value<int>? ord,
    Value<int>? hadithId,
    Value<int>? spanStart,
    Value<int>? spanEnd,
    Value<int>? variant,
  }) {
    return DuaSourceCompanion(
      duaId: duaId ?? this.duaId,
      ord: ord ?? this.ord,
      hadithId: hadithId ?? this.hadithId,
      spanStart: spanStart ?? this.spanStart,
      spanEnd: spanEnd ?? this.spanEnd,
      variant: variant ?? this.variant,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (duaId.present) {
      map['dua_id'] = Variable<String>(duaId.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (hadithId.present) {
      map['hadith_id'] = Variable<int>(hadithId.value);
    }
    if (spanStart.present) {
      map['span_start'] = Variable<int>(spanStart.value);
    }
    if (spanEnd.present) {
      map['span_end'] = Variable<int>(spanEnd.value);
    }
    if (variant.present) {
      map['variant'] = Variable<int>(variant.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaSourceCompanion(')
          ..write('duaId: $duaId, ')
          ..write('ord: $ord, ')
          ..write('hadithId: $hadithId, ')
          ..write('spanStart: $spanStart, ')
          ..write('spanEnd: $spanEnd, ')
          ..write('variant: $variant')
          ..write(')'))
        .toString();
  }
}

class DuaHas extends Table with TableInfo<DuaHas, DuaHa> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DuaHas(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _duaIdMeta = const VerificationMeta('duaId');
  late final GeneratedColumn<String> duaId = GeneratedColumn<String>(
    'dua_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _labelIdMeta = const VerificationMeta(
    'labelId',
  );
  late final GeneratedColumn<String> labelId = GeneratedColumn<String>(
    'label_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [duaId, labelId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_has';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaHa> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dua_id')) {
      context.handle(
        _duaIdMeta,
        duaId.isAcceptableOrUnknown(data['dua_id']!, _duaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_duaIdMeta);
    }
    if (data.containsKey('label_id')) {
      context.handle(
        _labelIdMeta,
        labelId.isAcceptableOrUnknown(data['label_id']!, _labelIdMeta),
      );
    } else if (isInserting) {
      context.missing(_labelIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {duaId, labelId};
  @override
  DuaHa map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaHa(
      duaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dua_id'],
      )!,
      labelId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label_id'],
      )!,
    );
  }

  @override
  DuaHas createAlias(String alias) {
    return DuaHas(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(dua_id, label_id)'];
  @override
  bool get dontWriteConstraints => true;
}

class DuaHa extends DataClass implements Insertable<DuaHa> {
  final String duaId;
  final String labelId;
  const DuaHa({required this.duaId, required this.labelId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dua_id'] = Variable<String>(duaId);
    map['label_id'] = Variable<String>(labelId);
    return map;
  }

  DuaHasCompanion toCompanion(bool nullToAbsent) {
    return DuaHasCompanion(duaId: Value(duaId), labelId: Value(labelId));
  }

  factory DuaHa.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaHa(
      duaId: serializer.fromJson<String>(json['dua_id']),
      labelId: serializer.fromJson<String>(json['label_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dua_id': serializer.toJson<String>(duaId),
      'label_id': serializer.toJson<String>(labelId),
    };
  }

  DuaHa copyWith({String? duaId, String? labelId}) =>
      DuaHa(duaId: duaId ?? this.duaId, labelId: labelId ?? this.labelId);
  DuaHa copyWithCompanion(DuaHasCompanion data) {
    return DuaHa(
      duaId: data.duaId.present ? data.duaId.value : this.duaId,
      labelId: data.labelId.present ? data.labelId.value : this.labelId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaHa(')
          ..write('duaId: $duaId, ')
          ..write('labelId: $labelId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(duaId, labelId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaHa &&
          other.duaId == this.duaId &&
          other.labelId == this.labelId);
}

class DuaHasCompanion extends UpdateCompanion<DuaHa> {
  final Value<String> duaId;
  final Value<String> labelId;
  const DuaHasCompanion({
    this.duaId = const Value.absent(),
    this.labelId = const Value.absent(),
  });
  DuaHasCompanion.insert({required String duaId, required String labelId})
    : duaId = Value(duaId),
      labelId = Value(labelId);
  static Insertable<DuaHa> custom({
    Expression<String>? duaId,
    Expression<String>? labelId,
  }) {
    return RawValuesInsertable({
      if (duaId != null) 'dua_id': duaId,
      if (labelId != null) 'label_id': labelId,
    });
  }

  DuaHasCompanion copyWith({Value<String>? duaId, Value<String>? labelId}) {
    return DuaHasCompanion(
      duaId: duaId ?? this.duaId,
      labelId: labelId ?? this.labelId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (duaId.present) {
      map['dua_id'] = Variable<String>(duaId.value);
    }
    if (labelId.present) {
      map['label_id'] = Variable<String>(labelId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaHasCompanion(')
          ..write('duaId: $duaId, ')
          ..write('labelId: $labelId')
          ..write(')'))
        .toString();
  }
}

class DailyOccasion extends Table
    with TableInfo<DailyOccasion, DailyOccasionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DailyOccasion(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _occasionIdMeta = const VerificationMeta(
    'occasionId',
  );
  late final GeneratedColumn<int> occasionId = GeneratedColumn<int>(
    'occasion_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _duaCountMeta = const VerificationMeta(
    'duaCount',
  );
  late final GeneratedColumn<int> duaCount = GeneratedColumn<int>(
    'dua_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    occasionId,
    ord,
    nameEn,
    nameAr,
    duaCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_occasion';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyOccasionData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('occasion_id')) {
      context.handle(
        _occasionIdMeta,
        occasionId.isAcceptableOrUnknown(data['occasion_id']!, _occasionIdMeta),
      );
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('dua_count')) {
      context.handle(
        _duaCountMeta,
        duaCount.isAcceptableOrUnknown(data['dua_count']!, _duaCountMeta),
      );
    } else if (isInserting) {
      context.missing(_duaCountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {occasionId};
  @override
  DailyOccasionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyOccasionData(
      occasionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occasion_id'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      duaCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dua_count'],
      )!,
    );
  }

  @override
  DailyOccasion createAlias(String alias) {
    return DailyOccasion(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class DailyOccasionData extends DataClass
    implements Insertable<DailyOccasionData> {
  final int occasionId;
  final int ord;
  final String nameEn;
  final String nameAr;
  final int duaCount;
  const DailyOccasionData({
    required this.occasionId,
    required this.ord,
    required this.nameEn,
    required this.nameAr,
    required this.duaCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['occasion_id'] = Variable<int>(occasionId);
    map['ord'] = Variable<int>(ord);
    map['name_en'] = Variable<String>(nameEn);
    map['name_ar'] = Variable<String>(nameAr);
    map['dua_count'] = Variable<int>(duaCount);
    return map;
  }

  DailyOccasionCompanion toCompanion(bool nullToAbsent) {
    return DailyOccasionCompanion(
      occasionId: Value(occasionId),
      ord: Value(ord),
      nameEn: Value(nameEn),
      nameAr: Value(nameAr),
      duaCount: Value(duaCount),
    );
  }

  factory DailyOccasionData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyOccasionData(
      occasionId: serializer.fromJson<int>(json['occasion_id']),
      ord: serializer.fromJson<int>(json['ord']),
      nameEn: serializer.fromJson<String>(json['name_en']),
      nameAr: serializer.fromJson<String>(json['name_ar']),
      duaCount: serializer.fromJson<int>(json['dua_count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'occasion_id': serializer.toJson<int>(occasionId),
      'ord': serializer.toJson<int>(ord),
      'name_en': serializer.toJson<String>(nameEn),
      'name_ar': serializer.toJson<String>(nameAr),
      'dua_count': serializer.toJson<int>(duaCount),
    };
  }

  DailyOccasionData copyWith({
    int? occasionId,
    int? ord,
    String? nameEn,
    String? nameAr,
    int? duaCount,
  }) => DailyOccasionData(
    occasionId: occasionId ?? this.occasionId,
    ord: ord ?? this.ord,
    nameEn: nameEn ?? this.nameEn,
    nameAr: nameAr ?? this.nameAr,
    duaCount: duaCount ?? this.duaCount,
  );
  DailyOccasionData copyWithCompanion(DailyOccasionCompanion data) {
    return DailyOccasionData(
      occasionId: data.occasionId.present
          ? data.occasionId.value
          : this.occasionId,
      ord: data.ord.present ? data.ord.value : this.ord,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      duaCount: data.duaCount.present ? data.duaCount.value : this.duaCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyOccasionData(')
          ..write('occasionId: $occasionId, ')
          ..write('ord: $ord, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('duaCount: $duaCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(occasionId, ord, nameEn, nameAr, duaCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyOccasionData &&
          other.occasionId == this.occasionId &&
          other.ord == this.ord &&
          other.nameEn == this.nameEn &&
          other.nameAr == this.nameAr &&
          other.duaCount == this.duaCount);
}

class DailyOccasionCompanion extends UpdateCompanion<DailyOccasionData> {
  final Value<int> occasionId;
  final Value<int> ord;
  final Value<String> nameEn;
  final Value<String> nameAr;
  final Value<int> duaCount;
  const DailyOccasionCompanion({
    this.occasionId = const Value.absent(),
    this.ord = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.duaCount = const Value.absent(),
  });
  DailyOccasionCompanion.insert({
    this.occasionId = const Value.absent(),
    required int ord,
    required String nameEn,
    required String nameAr,
    required int duaCount,
  }) : ord = Value(ord),
       nameEn = Value(nameEn),
       nameAr = Value(nameAr),
       duaCount = Value(duaCount);
  static Insertable<DailyOccasionData> custom({
    Expression<int>? occasionId,
    Expression<int>? ord,
    Expression<String>? nameEn,
    Expression<String>? nameAr,
    Expression<int>? duaCount,
  }) {
    return RawValuesInsertable({
      if (occasionId != null) 'occasion_id': occasionId,
      if (ord != null) 'ord': ord,
      if (nameEn != null) 'name_en': nameEn,
      if (nameAr != null) 'name_ar': nameAr,
      if (duaCount != null) 'dua_count': duaCount,
    });
  }

  DailyOccasionCompanion copyWith({
    Value<int>? occasionId,
    Value<int>? ord,
    Value<String>? nameEn,
    Value<String>? nameAr,
    Value<int>? duaCount,
  }) {
    return DailyOccasionCompanion(
      occasionId: occasionId ?? this.occasionId,
      ord: ord ?? this.ord,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      duaCount: duaCount ?? this.duaCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (occasionId.present) {
      map['occasion_id'] = Variable<int>(occasionId.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (duaCount.present) {
      map['dua_count'] = Variable<int>(duaCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyOccasionCompanion(')
          ..write('occasionId: $occasionId, ')
          ..write('ord: $ord, ')
          ..write('nameEn: $nameEn, ')
          ..write('nameAr: $nameAr, ')
          ..write('duaCount: $duaCount')
          ..write(')'))
        .toString();
  }
}

class DailyDua extends Table with TableInfo<DailyDua, DailyDuaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DailyDua(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  late final GeneratedColumn<String> n = GeneratedColumn<String>(
    'n',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _occasionIdMeta = const VerificationMeta(
    'occasionId',
  );
  late final GeneratedColumn<int> occasionId = GeneratedColumn<int>(
    'occasion_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _introEnMeta = const VerificationMeta(
    'introEn',
  );
  late final GeneratedColumn<String> introEn = GeneratedColumn<String>(
    'intro_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _translitMeta = const VerificationMeta(
    'translit',
  );
  late final GeneratedColumn<String> translit = GeneratedColumn<String>(
    'translit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    n,
    ord,
    occasionId,
    introEn,
    translit,
    translation,
    reference,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_dua';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyDuaData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('occasion_id')) {
      context.handle(
        _occasionIdMeta,
        occasionId.isAcceptableOrUnknown(data['occasion_id']!, _occasionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_occasionIdMeta);
    }
    if (data.containsKey('intro_en')) {
      context.handle(
        _introEnMeta,
        introEn.isAcceptableOrUnknown(data['intro_en']!, _introEnMeta),
      );
    } else if (isInserting) {
      context.missing(_introEnMeta);
    }
    if (data.containsKey('translit')) {
      context.handle(
        _translitMeta,
        translit.isAcceptableOrUnknown(data['translit']!, _translitMeta),
      );
    } else if (isInserting) {
      context.missing(_translitMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {n};
  @override
  DailyDuaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyDuaData(
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      occasionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occasion_id'],
      )!,
      introEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intro_en'],
      )!,
      translit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translit'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      )!,
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  DailyDua createAlias(String alias) {
    return DailyDua(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class DailyDuaData extends DataClass implements Insertable<DailyDuaData> {
  final String n;
  final int ord;
  final int occasionId;
  final String introEn;
  final String translit;
  final String translation;
  final String reference;
  final String sourceId;
  const DailyDuaData({
    required this.n,
    required this.ord,
    required this.occasionId,
    required this.introEn,
    required this.translit,
    required this.translation,
    required this.reference,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['n'] = Variable<String>(n);
    map['ord'] = Variable<int>(ord);
    map['occasion_id'] = Variable<int>(occasionId);
    map['intro_en'] = Variable<String>(introEn);
    map['translit'] = Variable<String>(translit);
    map['translation'] = Variable<String>(translation);
    map['reference'] = Variable<String>(reference);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  DailyDuaCompanion toCompanion(bool nullToAbsent) {
    return DailyDuaCompanion(
      n: Value(n),
      ord: Value(ord),
      occasionId: Value(occasionId),
      introEn: Value(introEn),
      translit: Value(translit),
      translation: Value(translation),
      reference: Value(reference),
      sourceId: Value(sourceId),
    );
  }

  factory DailyDuaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyDuaData(
      n: serializer.fromJson<String>(json['n']),
      ord: serializer.fromJson<int>(json['ord']),
      occasionId: serializer.fromJson<int>(json['occasion_id']),
      introEn: serializer.fromJson<String>(json['intro_en']),
      translit: serializer.fromJson<String>(json['translit']),
      translation: serializer.fromJson<String>(json['translation']),
      reference: serializer.fromJson<String>(json['reference']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'n': serializer.toJson<String>(n),
      'ord': serializer.toJson<int>(ord),
      'occasion_id': serializer.toJson<int>(occasionId),
      'intro_en': serializer.toJson<String>(introEn),
      'translit': serializer.toJson<String>(translit),
      'translation': serializer.toJson<String>(translation),
      'reference': serializer.toJson<String>(reference),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  DailyDuaData copyWith({
    String? n,
    int? ord,
    int? occasionId,
    String? introEn,
    String? translit,
    String? translation,
    String? reference,
    String? sourceId,
  }) => DailyDuaData(
    n: n ?? this.n,
    ord: ord ?? this.ord,
    occasionId: occasionId ?? this.occasionId,
    introEn: introEn ?? this.introEn,
    translit: translit ?? this.translit,
    translation: translation ?? this.translation,
    reference: reference ?? this.reference,
    sourceId: sourceId ?? this.sourceId,
  );
  DailyDuaData copyWithCompanion(DailyDuaCompanion data) {
    return DailyDuaData(
      n: data.n.present ? data.n.value : this.n,
      ord: data.ord.present ? data.ord.value : this.ord,
      occasionId: data.occasionId.present
          ? data.occasionId.value
          : this.occasionId,
      introEn: data.introEn.present ? data.introEn.value : this.introEn,
      translit: data.translit.present ? data.translit.value : this.translit,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      reference: data.reference.present ? data.reference.value : this.reference,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyDuaData(')
          ..write('n: $n, ')
          ..write('ord: $ord, ')
          ..write('occasionId: $occasionId, ')
          ..write('introEn: $introEn, ')
          ..write('translit: $translit, ')
          ..write('translation: $translation, ')
          ..write('reference: $reference, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    n,
    ord,
    occasionId,
    introEn,
    translit,
    translation,
    reference,
    sourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyDuaData &&
          other.n == this.n &&
          other.ord == this.ord &&
          other.occasionId == this.occasionId &&
          other.introEn == this.introEn &&
          other.translit == this.translit &&
          other.translation == this.translation &&
          other.reference == this.reference &&
          other.sourceId == this.sourceId);
}

class DailyDuaCompanion extends UpdateCompanion<DailyDuaData> {
  final Value<String> n;
  final Value<int> ord;
  final Value<int> occasionId;
  final Value<String> introEn;
  final Value<String> translit;
  final Value<String> translation;
  final Value<String> reference;
  final Value<String> sourceId;
  const DailyDuaCompanion({
    this.n = const Value.absent(),
    this.ord = const Value.absent(),
    this.occasionId = const Value.absent(),
    this.introEn = const Value.absent(),
    this.translit = const Value.absent(),
    this.translation = const Value.absent(),
    this.reference = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  DailyDuaCompanion.insert({
    required String n,
    required int ord,
    required int occasionId,
    required String introEn,
    required String translit,
    required String translation,
    required String reference,
    required String sourceId,
  }) : n = Value(n),
       ord = Value(ord),
       occasionId = Value(occasionId),
       introEn = Value(introEn),
       translit = Value(translit),
       translation = Value(translation),
       reference = Value(reference),
       sourceId = Value(sourceId);
  static Insertable<DailyDuaData> custom({
    Expression<String>? n,
    Expression<int>? ord,
    Expression<int>? occasionId,
    Expression<String>? introEn,
    Expression<String>? translit,
    Expression<String>? translation,
    Expression<String>? reference,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (n != null) 'n': n,
      if (ord != null) 'ord': ord,
      if (occasionId != null) 'occasion_id': occasionId,
      if (introEn != null) 'intro_en': introEn,
      if (translit != null) 'translit': translit,
      if (translation != null) 'translation': translation,
      if (reference != null) 'reference': reference,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  DailyDuaCompanion copyWith({
    Value<String>? n,
    Value<int>? ord,
    Value<int>? occasionId,
    Value<String>? introEn,
    Value<String>? translit,
    Value<String>? translation,
    Value<String>? reference,
    Value<String>? sourceId,
  }) {
    return DailyDuaCompanion(
      n: n ?? this.n,
      ord: ord ?? this.ord,
      occasionId: occasionId ?? this.occasionId,
      introEn: introEn ?? this.introEn,
      translit: translit ?? this.translit,
      translation: translation ?? this.translation,
      reference: reference ?? this.reference,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (n.present) {
      map['n'] = Variable<String>(n.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (occasionId.present) {
      map['occasion_id'] = Variable<int>(occasionId.value);
    }
    if (introEn.present) {
      map['intro_en'] = Variable<String>(introEn.value);
    }
    if (translit.present) {
      map['translit'] = Variable<String>(translit.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyDuaCompanion(')
          ..write('n: $n, ')
          ..write('ord: $ord, ')
          ..write('occasionId: $occasionId, ')
          ..write('introEn: $introEn, ')
          ..write('translit: $translit, ')
          ..write('translation: $translation, ')
          ..write('reference: $reference, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class DailyPart extends Table with TableInfo<DailyPart, DailyPartData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DailyPart(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  late final GeneratedColumn<String> n = GeneratedColumn<String>(
    'n',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ordMeta = const VerificationMeta('ord');
  late final GeneratedColumn<int> ord = GeneratedColumn<int>(
    'ord',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _ayahFromMeta = const VerificationMeta(
    'ayahFrom',
  );
  late final GeneratedColumn<int> ayahFrom = GeneratedColumn<int>(
    'ayah_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _posFromMeta = const VerificationMeta(
    'posFrom',
  );
  late final GeneratedColumn<int> posFrom = GeneratedColumn<int>(
    'pos_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _ayahToMeta = const VerificationMeta('ayahTo');
  late final GeneratedColumn<int> ayahTo = GeneratedColumn<int>(
    'ayah_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _posToMeta = const VerificationMeta('posTo');
  late final GeneratedColumn<int> posTo = GeneratedColumn<int>(
    'pos_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [
    n,
    ord,
    text$,
    ayahFrom,
    posFrom,
    ayahTo,
    posTo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_part';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyPartData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    if (data.containsKey('ord')) {
      context.handle(
        _ordMeta,
        ord.isAcceptableOrUnknown(data['ord']!, _ordMeta),
      );
    } else if (isInserting) {
      context.missing(_ordMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    }
    if (data.containsKey('ayah_from')) {
      context.handle(
        _ayahFromMeta,
        ayahFrom.isAcceptableOrUnknown(data['ayah_from']!, _ayahFromMeta),
      );
    }
    if (data.containsKey('pos_from')) {
      context.handle(
        _posFromMeta,
        posFrom.isAcceptableOrUnknown(data['pos_from']!, _posFromMeta),
      );
    }
    if (data.containsKey('ayah_to')) {
      context.handle(
        _ayahToMeta,
        ayahTo.isAcceptableOrUnknown(data['ayah_to']!, _ayahToMeta),
      );
    }
    if (data.containsKey('pos_to')) {
      context.handle(
        _posToMeta,
        posTo.isAcceptableOrUnknown(data['pos_to']!, _posToMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {n, ord};
  @override
  DailyPartData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyPartData(
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n'],
      )!,
      ord: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ord'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      ),
      ayahFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_from'],
      ),
      posFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pos_from'],
      ),
      ayahTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_to'],
      ),
      posTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pos_to'],
      ),
    );
  }

  @override
  DailyPart createAlias(String alias) {
    return DailyPart(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const ['PRIMARY KEY(n, ord)'];
  @override
  bool get dontWriteConstraints => true;
}

class DailyPartData extends DataClass implements Insertable<DailyPartData> {
  final String n;
  final int ord;
  final String? text$;
  final int? ayahFrom;
  final int? posFrom;
  final int? ayahTo;
  final int? posTo;
  const DailyPartData({
    required this.n,
    required this.ord,
    this.text$,
    this.ayahFrom,
    this.posFrom,
    this.ayahTo,
    this.posTo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['n'] = Variable<String>(n);
    map['ord'] = Variable<int>(ord);
    if (!nullToAbsent || text$ != null) {
      map['text'] = Variable<String>(text$);
    }
    if (!nullToAbsent || ayahFrom != null) {
      map['ayah_from'] = Variable<int>(ayahFrom);
    }
    if (!nullToAbsent || posFrom != null) {
      map['pos_from'] = Variable<int>(posFrom);
    }
    if (!nullToAbsent || ayahTo != null) {
      map['ayah_to'] = Variable<int>(ayahTo);
    }
    if (!nullToAbsent || posTo != null) {
      map['pos_to'] = Variable<int>(posTo);
    }
    return map;
  }

  DailyPartCompanion toCompanion(bool nullToAbsent) {
    return DailyPartCompanion(
      n: Value(n),
      ord: Value(ord),
      text$: text$ == null && nullToAbsent
          ? const Value.absent()
          : Value(text$),
      ayahFrom: ayahFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(ayahFrom),
      posFrom: posFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(posFrom),
      ayahTo: ayahTo == null && nullToAbsent
          ? const Value.absent()
          : Value(ayahTo),
      posTo: posTo == null && nullToAbsent
          ? const Value.absent()
          : Value(posTo),
    );
  }

  factory DailyPartData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyPartData(
      n: serializer.fromJson<String>(json['n']),
      ord: serializer.fromJson<int>(json['ord']),
      text$: serializer.fromJson<String?>(json['text']),
      ayahFrom: serializer.fromJson<int?>(json['ayah_from']),
      posFrom: serializer.fromJson<int?>(json['pos_from']),
      ayahTo: serializer.fromJson<int?>(json['ayah_to']),
      posTo: serializer.fromJson<int?>(json['pos_to']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'n': serializer.toJson<String>(n),
      'ord': serializer.toJson<int>(ord),
      'text': serializer.toJson<String?>(text$),
      'ayah_from': serializer.toJson<int?>(ayahFrom),
      'pos_from': serializer.toJson<int?>(posFrom),
      'ayah_to': serializer.toJson<int?>(ayahTo),
      'pos_to': serializer.toJson<int?>(posTo),
    };
  }

  DailyPartData copyWith({
    String? n,
    int? ord,
    Value<String?> text$ = const Value.absent(),
    Value<int?> ayahFrom = const Value.absent(),
    Value<int?> posFrom = const Value.absent(),
    Value<int?> ayahTo = const Value.absent(),
    Value<int?> posTo = const Value.absent(),
  }) => DailyPartData(
    n: n ?? this.n,
    ord: ord ?? this.ord,
    text$: text$.present ? text$.value : this.text$,
    ayahFrom: ayahFrom.present ? ayahFrom.value : this.ayahFrom,
    posFrom: posFrom.present ? posFrom.value : this.posFrom,
    ayahTo: ayahTo.present ? ayahTo.value : this.ayahTo,
    posTo: posTo.present ? posTo.value : this.posTo,
  );
  DailyPartData copyWithCompanion(DailyPartCompanion data) {
    return DailyPartData(
      n: data.n.present ? data.n.value : this.n,
      ord: data.ord.present ? data.ord.value : this.ord,
      text$: data.text$.present ? data.text$.value : this.text$,
      ayahFrom: data.ayahFrom.present ? data.ayahFrom.value : this.ayahFrom,
      posFrom: data.posFrom.present ? data.posFrom.value : this.posFrom,
      ayahTo: data.ayahTo.present ? data.ayahTo.value : this.ayahTo,
      posTo: data.posTo.present ? data.posTo.value : this.posTo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyPartData(')
          ..write('n: $n, ')
          ..write('ord: $ord, ')
          ..write('text\$: ${text$}, ')
          ..write('ayahFrom: $ayahFrom, ')
          ..write('posFrom: $posFrom, ')
          ..write('ayahTo: $ayahTo, ')
          ..write('posTo: $posTo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(n, ord, text$, ayahFrom, posFrom, ayahTo, posTo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyPartData &&
          other.n == this.n &&
          other.ord == this.ord &&
          other.text$ == this.text$ &&
          other.ayahFrom == this.ayahFrom &&
          other.posFrom == this.posFrom &&
          other.ayahTo == this.ayahTo &&
          other.posTo == this.posTo);
}

class DailyPartCompanion extends UpdateCompanion<DailyPartData> {
  final Value<String> n;
  final Value<int> ord;
  final Value<String?> text$;
  final Value<int?> ayahFrom;
  final Value<int?> posFrom;
  final Value<int?> ayahTo;
  final Value<int?> posTo;
  const DailyPartCompanion({
    this.n = const Value.absent(),
    this.ord = const Value.absent(),
    this.text$ = const Value.absent(),
    this.ayahFrom = const Value.absent(),
    this.posFrom = const Value.absent(),
    this.ayahTo = const Value.absent(),
    this.posTo = const Value.absent(),
  });
  DailyPartCompanion.insert({
    required String n,
    required int ord,
    this.text$ = const Value.absent(),
    this.ayahFrom = const Value.absent(),
    this.posFrom = const Value.absent(),
    this.ayahTo = const Value.absent(),
    this.posTo = const Value.absent(),
  }) : n = Value(n),
       ord = Value(ord);
  static Insertable<DailyPartData> custom({
    Expression<String>? n,
    Expression<int>? ord,
    Expression<String>? text$,
    Expression<int>? ayahFrom,
    Expression<int>? posFrom,
    Expression<int>? ayahTo,
    Expression<int>? posTo,
  }) {
    return RawValuesInsertable({
      if (n != null) 'n': n,
      if (ord != null) 'ord': ord,
      if (text$ != null) 'text': text$,
      if (ayahFrom != null) 'ayah_from': ayahFrom,
      if (posFrom != null) 'pos_from': posFrom,
      if (ayahTo != null) 'ayah_to': ayahTo,
      if (posTo != null) 'pos_to': posTo,
    });
  }

  DailyPartCompanion copyWith({
    Value<String>? n,
    Value<int>? ord,
    Value<String?>? text$,
    Value<int?>? ayahFrom,
    Value<int?>? posFrom,
    Value<int?>? ayahTo,
    Value<int?>? posTo,
  }) {
    return DailyPartCompanion(
      n: n ?? this.n,
      ord: ord ?? this.ord,
      text$: text$ ?? this.text$,
      ayahFrom: ayahFrom ?? this.ayahFrom,
      posFrom: posFrom ?? this.posFrom,
      ayahTo: ayahTo ?? this.ayahTo,
      posTo: posTo ?? this.posTo,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (n.present) {
      map['n'] = Variable<String>(n.value);
    }
    if (ord.present) {
      map['ord'] = Variable<int>(ord.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (ayahFrom.present) {
      map['ayah_from'] = Variable<int>(ayahFrom.value);
    }
    if (posFrom.present) {
      map['pos_from'] = Variable<int>(posFrom.value);
    }
    if (ayahTo.present) {
      map['ayah_to'] = Variable<int>(ayahTo.value);
    }
    if (posTo.present) {
      map['pos_to'] = Variable<int>(posTo.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyPartCompanion(')
          ..write('n: $n, ')
          ..write('ord: $ord, ')
          ..write('text\$: ${text$}, ')
          ..write('ayahFrom: $ayahFrom, ')
          ..write('posFrom: $posFrom, ')
          ..write('ayahTo: $ayahTo, ')
          ..write('posTo: $posTo')
          ..write(')'))
        .toString();
  }
}

class DuaDaily extends Table with TableInfo<DuaDaily, DuaDailyData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  DuaDaily(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _duaIdMeta = const VerificationMeta('duaId');
  late final GeneratedColumn<String> duaId = GeneratedColumn<String>(
    'dua_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nMeta = const VerificationMeta('n');
  late final GeneratedColumn<String> n = GeneratedColumn<String>(
    'n',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [duaId, n];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dua_daily';
  @override
  VerificationContext validateIntegrity(
    Insertable<DuaDailyData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dua_id')) {
      context.handle(
        _duaIdMeta,
        duaId.isAcceptableOrUnknown(data['dua_id']!, _duaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_duaIdMeta);
    }
    if (data.containsKey('n')) {
      context.handle(_nMeta, n.isAcceptableOrUnknown(data['n']!, _nMeta));
    } else if (isInserting) {
      context.missing(_nMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {duaId};
  @override
  DuaDailyData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DuaDailyData(
      duaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dua_id'],
      )!,
      n: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}n'],
      )!,
    );
  }

  @override
  DuaDaily createAlias(String alias) {
    return DuaDaily(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  bool get dontWriteConstraints => true;
}

class DuaDailyData extends DataClass implements Insertable<DuaDailyData> {
  final String duaId;
  final String n;
  const DuaDailyData({required this.duaId, required this.n});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dua_id'] = Variable<String>(duaId);
    map['n'] = Variable<String>(n);
    return map;
  }

  DuaDailyCompanion toCompanion(bool nullToAbsent) {
    return DuaDailyCompanion(duaId: Value(duaId), n: Value(n));
  }

  factory DuaDailyData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DuaDailyData(
      duaId: serializer.fromJson<String>(json['dua_id']),
      n: serializer.fromJson<String>(json['n']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dua_id': serializer.toJson<String>(duaId),
      'n': serializer.toJson<String>(n),
    };
  }

  DuaDailyData copyWith({String? duaId, String? n}) =>
      DuaDailyData(duaId: duaId ?? this.duaId, n: n ?? this.n);
  DuaDailyData copyWithCompanion(DuaDailyCompanion data) {
    return DuaDailyData(
      duaId: data.duaId.present ? data.duaId.value : this.duaId,
      n: data.n.present ? data.n.value : this.n,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DuaDailyData(')
          ..write('duaId: $duaId, ')
          ..write('n: $n')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(duaId, n);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DuaDailyData && other.duaId == this.duaId && other.n == this.n);
}

class DuaDailyCompanion extends UpdateCompanion<DuaDailyData> {
  final Value<String> duaId;
  final Value<String> n;
  const DuaDailyCompanion({
    this.duaId = const Value.absent(),
    this.n = const Value.absent(),
  });
  DuaDailyCompanion.insert({required String duaId, required String n})
    : duaId = Value(duaId),
      n = Value(n);
  static Insertable<DuaDailyData> custom({
    Expression<String>? duaId,
    Expression<String>? n,
  }) {
    return RawValuesInsertable({
      if (duaId != null) 'dua_id': duaId,
      if (n != null) 'n': n,
    });
  }

  DuaDailyCompanion copyWith({Value<String>? duaId, Value<String>? n}) {
    return DuaDailyCompanion(duaId: duaId ?? this.duaId, n: n ?? this.n);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (duaId.present) {
      map['dua_id'] = Variable<String>(duaId.value);
    }
    if (n.present) {
      map['n'] = Variable<String>(n.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DuaDailyCompanion(')
          ..write('duaId: $duaId, ')
          ..write('n: $n')
          ..write(')'))
        .toString();
  }
}

abstract class _$HadithPackDb extends GeneratedDatabase {
  _$HadithPackDb(QueryExecutor e) : super(e);
  $HadithPackDbManager get managers => $HadithPackDbManager(this);
  late final Book book = Book(this);
  late final Chapter chapter = Chapter(this);
  late final Hadith hadith = Hadith(this);
  late final DuaLabel duaLabel = DuaLabel(this);
  late final Dua dua = Dua(this);
  late final DuaSource duaSource = DuaSource(this);
  late final DuaHas duaHas = DuaHas(this);
  late final DailyOccasion dailyOccasion = DailyOccasion(this);
  late final DailyDua dailyDua = DailyDua(this);
  late final DailyPart dailyPart = DailyPart(this);
  late final DuaDaily duaDaily = DuaDaily(this);
  Selectable<BookData> books() {
    return customSelect(
      'SELECT * FROM book ORDER BY ord',
      variables: [],
      readsFrom: {this.book},
    ).asyncMap(this.book.mapFromRow);
  }

  Selectable<BookData> bookById(String book) {
    return customSelect(
      'SELECT * FROM book WHERE book_id = ?1',
      variables: [Variable<String>(book)],
      readsFrom: {this.book},
    ).asyncMap(this.book.mapFromRow);
  }

  Selectable<ChapterData> chaptersOf(String book) {
    return customSelect(
      'SELECT * FROM chapter WHERE book_id = ?1 ORDER BY first_n',
      variables: [Variable<String>(book)],
      readsFrom: {this.chapter},
    ).asyncMap(this.chapter.mapFromRow);
  }

  Selectable<HadithData> hadithOfChapter(String book, int chapter) {
    return customSelect(
      'SELECT * FROM hadith WHERE book_id = ?1 AND chapter_id = ?2 ORDER BY n',
      variables: [Variable<String>(book), Variable<int>(chapter)],
      readsFrom: {this.hadith},
    ).asyncMap(this.hadith.mapFromRow);
  }

  Selectable<HadithData> hadithById(int id) {
    return customSelect(
      'SELECT * FROM hadith WHERE hadith_id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.hadith},
    ).asyncMap(this.hadith.mapFromRow);
  }

  Selectable<HadithData> hadithInBook(String book, int n) {
    return customSelect(
      'SELECT * FROM hadith WHERE book_id = ?1 AND n = ?2 LIMIT 1',
      variables: [Variable<String>(book), Variable<int>(n)],
      readsFrom: {this.hadith},
    ).asyncMap(this.hadith.mapFromRow);
  }

  Selectable<LabelsResult> labels(String kind) {
    return customSelect(
      'SELECT l.*, (SELECT COUNT(*) FROM dua_has AS x WHERE x.label_id = l.label_id) AS dua_count FROM dua_label AS l WHERE l.kind = ?1 ORDER BY l.ord',
      variables: [Variable<String>(kind)],
      readsFrom: {this.duaHas, this.duaLabel},
    ).map(
      (QueryRow row) => LabelsResult(
        labelId: row.read<String>('label_id'),
        kind: row.read<String>('kind'),
        en: row.read<String>('en'),
        ar: row.read<String>('ar'),
        ord: row.read<int>('ord'),
        duaCount: row.read<int>('dua_count'),
      ),
    );
  }

  Selectable<DuaBooksResult> duaBooks() {
    return customSelect(
      'SELECT b.book_id, b.name_en, b.name_ar, COUNT(DISTINCT s.dua_id) AS dua_count FROM dua_source AS s JOIN hadith AS h ON h.hadith_id = s.hadith_id JOIN book AS b ON b.book_id = h.book_id GROUP BY b.book_id ORDER BY b.ord',
      variables: [],
      readsFrom: {this.book, this.duaSource, this.hadith},
    ).map(
      (QueryRow row) => DuaBooksResult(
        bookId: row.read<String>('book_id'),
        nameEn: row.read<String>('name_en'),
        nameAr: row.read<String>('name_ar'),
        duaCount: row.read<int>('dua_count'),
      ),
    );
  }

  Selectable<DuaData> duasOfBook(String book) {
    return customSelect(
      'SELECT d.* FROM dua AS d WHERE EXISTS (SELECT 1 AS _c0 FROM dua_source AS s JOIN hadith AS h ON h.hadith_id = s.hadith_id WHERE s.dua_id = d.dua_id AND h.book_id = ?1) ORDER BY d.ord',
      variables: [Variable<String>(book)],
      readsFrom: {this.dua, this.duaSource, this.hadith},
    ).asyncMap(this.dua.mapFromRow);
  }

  Selectable<DuaData> duasWithLabel(String label) {
    return customSelect(
      'SELECT d.* FROM dua AS d JOIN dua_has AS x ON x.dua_id = d.dua_id WHERE x.label_id = ?1 ORDER BY d.ord',
      variables: [Variable<String>(label)],
      readsFrom: {this.dua, this.duaHas},
    ).asyncMap(this.dua.mapFromRow);
  }

  Selectable<DuaData> duaById(String dua) {
    return customSelect(
      'SELECT * FROM dua WHERE dua_id = ?1',
      variables: [Variable<String>(dua)],
      readsFrom: {this.dua},
    ).asyncMap(this.dua.mapFromRow);
  }

  Selectable<DuaSourcesResult> duaSources(String dua) {
    return customSelect(
      'SELECT s.ord, s.variant, h.hadith_id, h.book_id, h.chapter_id, h.n, h.in_chapter, h.narrator_en, h.text_en, h.number, h.grade_en, b.name_en AS book_en, b.name_ar AS book_ar FROM dua_source AS s JOIN hadith AS h ON h.hadith_id = s.hadith_id JOIN book AS b ON b.book_id = h.book_id WHERE s.dua_id = ?1 ORDER BY s.ord',
      variables: [Variable<String>(dua)],
      readsFrom: {this.duaSource, this.hadith, this.book},
    ).map(
      (QueryRow row) => DuaSourcesResult(
        ord: row.read<int>('ord'),
        variant: row.read<int>('variant'),
        hadithId: row.read<int>('hadith_id'),
        bookId: row.read<String>('book_id'),
        chapterId: row.read<int>('chapter_id'),
        n: row.read<int>('n'),
        inChapter: row.read<int>('in_chapter'),
        narratorEn: row.read<String>('narrator_en'),
        textEn: row.read<String>('text_en'),
        number: row.read<String>('number'),
        gradeEn: row.read<String>('grade_en'),
        bookEn: row.read<String>('book_en'),
        bookAr: row.read<String>('book_ar'),
      ),
    );
  }

  Selectable<DuaLabelData> duaLabels(String dua) {
    return customSelect(
      'SELECT l.* FROM dua_has AS x JOIN dua_label AS l ON l.label_id = x.label_id WHERE x.dua_id = ?1 ORDER BY l.ord',
      variables: [Variable<String>(dua)],
      readsFrom: {this.duaHas, this.duaLabel},
    ).asyncMap(this.duaLabel.mapFromRow);
  }

  Selectable<DailyOccasionData> dailyOccasions() {
    return customSelect(
      'SELECT * FROM daily_occasion ORDER BY ord',
      variables: [],
      readsFrom: {this.dailyOccasion},
    ).asyncMap(this.dailyOccasion.mapFromRow);
  }

  Selectable<DailyDuaData> dailyOfOccasion(int occasion) {
    return customSelect(
      'SELECT * FROM daily_dua WHERE occasion_id = ?1 ORDER BY ord',
      variables: [Variable<int>(occasion)],
      readsFrom: {this.dailyDua},
    ).asyncMap(this.dailyDua.mapFromRow);
  }

  Selectable<DailyDuaData> dailyDuaById(String n) {
    return customSelect(
      'SELECT * FROM daily_dua WHERE n = ?1',
      variables: [Variable<String>(n)],
      readsFrom: {this.dailyDua},
    ).asyncMap(this.dailyDua.mapFromRow);
  }

  Selectable<DailyPartData> dailyParts(String n) {
    return customSelect(
      'SELECT * FROM daily_part WHERE n = ?1 ORDER BY ord',
      variables: [Variable<String>(n)],
      readsFrom: {this.dailyPart},
    ).asyncMap(this.dailyPart.mapFromRow);
  }

  Selectable<DailyLinksResult> dailyLinks() {
    return customSelect(
      'SELECT x.dua_id, d.n, d.translit, d.translation, d.reference FROM dua_daily AS x JOIN daily_dua AS d ON d.n = x.n',
      variables: [],
      readsFrom: {this.duaDaily, this.dailyDua},
    ).map(
      (QueryRow row) => DailyLinksResult(
        duaId: row.read<String>('dua_id'),
        n: row.read<String>('n'),
        translit: row.read<String>('translit'),
        translation: row.read<String>('translation'),
        reference: row.read<String>('reference'),
      ),
    );
  }

  Selectable<DuaPickListResult> duaPickList() {
    return customSelect(
      'SELECT d.dua_id, d.arabic, dd.translation AS translation FROM dua AS d LEFT JOIN dua_daily AS x ON x.dua_id = d.dua_id LEFT JOIN daily_dua AS dd ON dd.n = x.n ORDER BY d.ord',
      variables: [],
      readsFrom: {this.dua, this.dailyDua, this.duaDaily},
    ).map(
      (QueryRow row) => DuaPickListResult(
        duaId: row.read<String>('dua_id'),
        arabic: row.read<String>('arabic'),
        translation: row.readNullable<String>('translation'),
      ),
    );
  }

  Selectable<DailyPickListResult> dailyPickList() {
    return customSelect(
      'SELECT d.n, d.translation, o.name_en AS occasion, (SELECT group_concat(p.text, \' \') FROM daily_part AS p WHERE p.n = d.n AND p.text IS NOT NULL) AS own FROM daily_dua AS d JOIN daily_occasion AS o ON o.occasion_id = d.occasion_id ORDER BY d.ord',
      variables: [],
      readsFrom: {this.dailyDua, this.dailyOccasion, this.dailyPart},
    ).map(
      (QueryRow row) => DailyPickListResult(
        n: row.read<String>('n'),
        translation: row.read<String>('translation'),
        occasion: row.read<String>('occasion'),
        own: row.readNullable<String>('own'),
      ),
    );
  }

  Selectable<DailyOccasionData> dailyOccasionOf(String n) {
    return customSelect(
      'SELECT o.* FROM daily_occasion AS o JOIN daily_dua AS d ON d.occasion_id = o.occasion_id WHERE d.n = ?1',
      variables: [Variable<String>(n)],
      readsFrom: {this.dailyOccasion, this.dailyDua},
    ).asyncMap(this.dailyOccasion.mapFromRow);
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    book,
    chapter,
    hadith,
    duaLabel,
    dua,
    duaSource,
    duaHas,
    dailyOccasion,
    dailyDua,
    dailyPart,
    duaDaily,
  ];
}

typedef $BookCreateCompanionBuilder = BookCompanion Function({
  required String bookId,
  required int ord,
  required String nameEn,
  required String nameAr,
  required String authorEn,
  required String authorAr,
  required int hadithCount,
  required String sourceId,
});
typedef $BookUpdateCompanionBuilder = BookCompanion Function({
  Value<String> bookId,
  Value<int> ord,
  Value<String> nameEn,
  Value<String> nameAr,
  Value<String> authorEn,
  Value<String> authorAr,
  Value<int> hadithCount,
  Value<String> sourceId,
});

class $BookFilterComposer extends Composer<_$HadithPackDb, Book> {
  $BookFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorEn => $composableBuilder(
    column: $table.authorEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorAr => $composableBuilder(
    column: $table.authorAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $BookOrderingComposer extends Composer<_$HadithPackDb, Book> {
  $BookOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorEn => $composableBuilder(
    column: $table.authorEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorAr => $composableBuilder(
    column: $table.authorAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $BookAnnotationComposer extends Composer<_$HadithPackDb, Book> {
  $BookAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get authorEn =>
      $composableBuilder(column: $table.authorEn, builder: (column) => column);

  GeneratedColumn<String> get authorAr =>
      $composableBuilder(column: $table.authorAr, builder: (column) => column);

  GeneratedColumn<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $BookTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          Book,
          BookData,
          $BookFilterComposer,
          $BookOrderingComposer,
          $BookAnnotationComposer,
          $BookCreateCompanionBuilder,
          $BookUpdateCompanionBuilder,
          (BookData, BaseReferences<_$HadithPackDb, Book, BookData>),
          BookData,
          PrefetchHooks Function()
        > {
  $BookTableManager(_$HadithPackDb db, Book table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $BookFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $BookOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $BookAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String> authorEn = const Value.absent(),
                Value<String> authorAr = const Value.absent(),
                Value<int> hadithCount = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => BookCompanion(
                bookId: bookId,
                ord: ord,
                nameEn: nameEn,
                nameAr: nameAr,
                authorEn: authorEn,
                authorAr: authorAr,
                hadithCount: hadithCount,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required int ord,
                required String nameEn,
                required String nameAr,
                required String authorEn,
                required String authorAr,
                required int hadithCount,
                required String sourceId,
              }) => BookCompanion.insert(
                bookId: bookId,
                ord: ord,
                nameEn: nameEn,
                nameAr: nameAr,
                authorEn: authorEn,
                authorAr: authorAr,
                hadithCount: hadithCount,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Book, BookData>(table),
                  BaseReferences<_$HadithPackDb, Book, BookData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $BookProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      Book,
      BookData,
      $BookFilterComposer,
      $BookOrderingComposer,
      $BookAnnotationComposer,
      $BookCreateCompanionBuilder,
      $BookUpdateCompanionBuilder,
      (BookData, BaseReferences<_$HadithPackDb, Book, BookData>),
      BookData,
      PrefetchHooks Function()
    >;
typedef $ChapterCreateCompanionBuilder = ChapterCompanion Function({
  required String bookId,
  required int chapterId,
  required String nameEn,
  required String nameAr,
  required int firstN,
  required int lastN,
  required int hadithCount,
});
typedef $ChapterUpdateCompanionBuilder = ChapterCompanion Function({
  Value<String> bookId,
  Value<int> chapterId,
  Value<String> nameEn,
  Value<String> nameAr,
  Value<int> firstN,
  Value<int> lastN,
  Value<int> hadithCount,
});

class $ChapterFilterComposer extends Composer<_$HadithPackDb, Chapter> {
  $ChapterFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get firstN => $composableBuilder(
    column: $table.firstN,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastN => $composableBuilder(
    column: $table.lastN,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $ChapterOrderingComposer extends Composer<_$HadithPackDb, Chapter> {
  $ChapterOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get firstN => $composableBuilder(
    column: $table.firstN,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastN => $composableBuilder(
    column: $table.lastN,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $ChapterAnnotationComposer extends Composer<_$HadithPackDb, Chapter> {
  $ChapterAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<int> get firstN =>
      $composableBuilder(column: $table.firstN, builder: (column) => column);

  GeneratedColumn<int> get lastN =>
      $composableBuilder(column: $table.lastN, builder: (column) => column);

  GeneratedColumn<int> get hadithCount => $composableBuilder(
    column: $table.hadithCount,
    builder: (column) => column,
  );
}

class $ChapterTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          Chapter,
          ChapterData,
          $ChapterFilterComposer,
          $ChapterOrderingComposer,
          $ChapterAnnotationComposer,
          $ChapterCreateCompanionBuilder,
          $ChapterUpdateCompanionBuilder,
          (ChapterData, BaseReferences<_$HadithPackDb, Chapter, ChapterData>),
          ChapterData,
          PrefetchHooks Function()
        > {
  $ChapterTableManager(_$HadithPackDb db, Chapter table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ChapterFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ChapterOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ChapterAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> bookId = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<int> firstN = const Value.absent(),
                Value<int> lastN = const Value.absent(),
                Value<int> hadithCount = const Value.absent(),
              }) => ChapterCompanion(
                bookId: bookId,
                chapterId: chapterId,
                nameEn: nameEn,
                nameAr: nameAr,
                firstN: firstN,
                lastN: lastN,
                hadithCount: hadithCount,
              ),
          createCompanionCallback:
              ({
                required String bookId,
                required int chapterId,
                required String nameEn,
                required String nameAr,
                required int firstN,
                required int lastN,
                required int hadithCount,
              }) => ChapterCompanion.insert(
                bookId: bookId,
                chapterId: chapterId,
                nameEn: nameEn,
                nameAr: nameAr,
                firstN: firstN,
                lastN: lastN,
                hadithCount: hadithCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Chapter, ChapterData>(table),
                  BaseReferences<_$HadithPackDb, Chapter, ChapterData>(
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

typedef $ChapterProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      Chapter,
      ChapterData,
      $ChapterFilterComposer,
      $ChapterOrderingComposer,
      $ChapterAnnotationComposer,
      $ChapterCreateCompanionBuilder,
      $ChapterUpdateCompanionBuilder,
      (ChapterData, BaseReferences<_$HadithPackDb, Chapter, ChapterData>),
      ChapterData,
      PrefetchHooks Function()
    >;
typedef $HadithCreateCompanionBuilder = HadithCompanion Function({
  Value<int> hadithId,
  required String bookId,
  required int chapterId,
  required int n,
  required int inChapter,
  required String arabic,
  required String narratorEn,
  required String textEn,
  required String number,
  required String gradeEn,
});
typedef $HadithUpdateCompanionBuilder = HadithCompanion Function({
  Value<int> hadithId,
  Value<String> bookId,
  Value<int> chapterId,
  Value<int> n,
  Value<int> inChapter,
  Value<String> arabic,
  Value<String> narratorEn,
  Value<String> textEn,
  Value<String> number,
  Value<String> gradeEn,
});

class $HadithFilterComposer extends Composer<_$HadithPackDb, Hadith> {
  $HadithFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get hadithId => $composableBuilder(
    column: $table.hadithId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inChapter => $composableBuilder(
    column: $table.inChapter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabic => $composableBuilder(
    column: $table.arabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get narratorEn => $composableBuilder(
    column: $table.narratorEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textEn => $composableBuilder(
    column: $table.textEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gradeEn => $composableBuilder(
    column: $table.gradeEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $HadithOrderingComposer extends Composer<_$HadithPackDb, Hadith> {
  $HadithOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get hadithId => $composableBuilder(
    column: $table.hadithId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookId => $composableBuilder(
    column: $table.bookId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inChapter => $composableBuilder(
    column: $table.inChapter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabic => $composableBuilder(
    column: $table.arabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get narratorEn => $composableBuilder(
    column: $table.narratorEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textEn => $composableBuilder(
    column: $table.textEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gradeEn => $composableBuilder(
    column: $table.gradeEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $HadithAnnotationComposer extends Composer<_$HadithPackDb, Hadith> {
  $HadithAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get hadithId =>
      $composableBuilder(column: $table.hadithId, builder: (column) => column);

  GeneratedColumn<String> get bookId =>
      $composableBuilder(column: $table.bookId, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get inChapter =>
      $composableBuilder(column: $table.inChapter, builder: (column) => column);

  GeneratedColumn<String> get arabic =>
      $composableBuilder(column: $table.arabic, builder: (column) => column);

  GeneratedColumn<String> get narratorEn => $composableBuilder(
    column: $table.narratorEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textEn =>
      $composableBuilder(column: $table.textEn, builder: (column) => column);

  GeneratedColumn<String> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get gradeEn =>
      $composableBuilder(column: $table.gradeEn, builder: (column) => column);
}

class $HadithTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          Hadith,
          HadithData,
          $HadithFilterComposer,
          $HadithOrderingComposer,
          $HadithAnnotationComposer,
          $HadithCreateCompanionBuilder,
          $HadithUpdateCompanionBuilder,
          (HadithData, BaseReferences<_$HadithPackDb, Hadith, HadithData>),
          HadithData,
          PrefetchHooks Function()
        > {
  $HadithTableManager(_$HadithPackDb db, Hadith table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $HadithFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $HadithOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $HadithAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> hadithId = const Value.absent(),
                Value<String> bookId = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<int> n = const Value.absent(),
                Value<int> inChapter = const Value.absent(),
                Value<String> arabic = const Value.absent(),
                Value<String> narratorEn = const Value.absent(),
                Value<String> textEn = const Value.absent(),
                Value<String> number = const Value.absent(),
                Value<String> gradeEn = const Value.absent(),
              }) => HadithCompanion(
                hadithId: hadithId,
                bookId: bookId,
                chapterId: chapterId,
                n: n,
                inChapter: inChapter,
                arabic: arabic,
                narratorEn: narratorEn,
                textEn: textEn,
                number: number,
                gradeEn: gradeEn,
              ),
          createCompanionCallback:
              ({
                Value<int> hadithId = const Value.absent(),
                required String bookId,
                required int chapterId,
                required int n,
                required int inChapter,
                required String arabic,
                required String narratorEn,
                required String textEn,
                required String number,
                required String gradeEn,
              }) => HadithCompanion.insert(
                hadithId: hadithId,
                bookId: bookId,
                chapterId: chapterId,
                n: n,
                inChapter: inChapter,
                arabic: arabic,
                narratorEn: narratorEn,
                textEn: textEn,
                number: number,
                gradeEn: gradeEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Hadith, HadithData>(table),
                  BaseReferences<_$HadithPackDb, Hadith, HadithData>(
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

typedef $HadithProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      Hadith,
      HadithData,
      $HadithFilterComposer,
      $HadithOrderingComposer,
      $HadithAnnotationComposer,
      $HadithCreateCompanionBuilder,
      $HadithUpdateCompanionBuilder,
      (HadithData, BaseReferences<_$HadithPackDb, Hadith, HadithData>),
      HadithData,
      PrefetchHooks Function()
    >;
typedef $DuaLabelCreateCompanionBuilder = DuaLabelCompanion Function({
  required String labelId,
  required String kind,
  required String en,
  required String ar,
  required int ord,
});
typedef $DuaLabelUpdateCompanionBuilder = DuaLabelCompanion Function({
  Value<String> labelId,
  Value<String> kind,
  Value<String> en,
  Value<String> ar,
  Value<int> ord,
});

class $DuaLabelFilterComposer extends Composer<_$HadithPackDb, DuaLabel> {
  $DuaLabelFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get labelId => $composableBuilder(
    column: $table.labelId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get en => $composableBuilder(
    column: $table.en,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ar => $composableBuilder(
    column: $table.ar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );
}

class $DuaLabelOrderingComposer extends Composer<_$HadithPackDb, DuaLabel> {
  $DuaLabelOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get labelId => $composableBuilder(
    column: $table.labelId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get en => $composableBuilder(
    column: $table.en,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ar => $composableBuilder(
    column: $table.ar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DuaLabelAnnotationComposer extends Composer<_$HadithPackDb, DuaLabel> {
  $DuaLabelAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get labelId =>
      $composableBuilder(column: $table.labelId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get en =>
      $composableBuilder(column: $table.en, builder: (column) => column);

  GeneratedColumn<String> get ar =>
      $composableBuilder(column: $table.ar, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);
}

class $DuaLabelTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DuaLabel,
          DuaLabelData,
          $DuaLabelFilterComposer,
          $DuaLabelOrderingComposer,
          $DuaLabelAnnotationComposer,
          $DuaLabelCreateCompanionBuilder,
          $DuaLabelUpdateCompanionBuilder,
          (
            DuaLabelData,
            BaseReferences<_$HadithPackDb, DuaLabel, DuaLabelData>,
          ),
          DuaLabelData,
          PrefetchHooks Function()
        > {
  $DuaLabelTableManager(_$HadithPackDb db, DuaLabel table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DuaLabelFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DuaLabelOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DuaLabelAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> labelId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> en = const Value.absent(),
                Value<String> ar = const Value.absent(),
                Value<int> ord = const Value.absent(),
              }) => DuaLabelCompanion(
                labelId: labelId,
                kind: kind,
                en: en,
                ar: ar,
                ord: ord,
              ),
          createCompanionCallback:
              ({
                required String labelId,
                required String kind,
                required String en,
                required String ar,
                required int ord,
              }) => DuaLabelCompanion.insert(
                labelId: labelId,
                kind: kind,
                en: en,
                ar: ar,
                ord: ord,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DuaLabel, DuaLabelData>(table),
                  BaseReferences<_$HadithPackDb, DuaLabel, DuaLabelData>(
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

typedef $DuaLabelProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DuaLabel,
      DuaLabelData,
      $DuaLabelFilterComposer,
      $DuaLabelOrderingComposer,
      $DuaLabelAnnotationComposer,
      $DuaLabelCreateCompanionBuilder,
      $DuaLabelUpdateCompanionBuilder,
      (DuaLabelData, BaseReferences<_$HadithPackDb, DuaLabel, DuaLabelData>),
      DuaLabelData,
      PrefetchHooks Function()
    >;
typedef $DuaCreateCompanionBuilder = DuaCompanion Function({
  required String duaId,
  required String kind,
  required String arabic,
  required String confidence,
  required int ord,
});
typedef $DuaUpdateCompanionBuilder = DuaCompanion Function({
  Value<String> duaId,
  Value<String> kind,
  Value<String> arabic,
  Value<String> confidence,
  Value<int> ord,
});

class $DuaFilterComposer extends Composer<_$HadithPackDb, Dua> {
  $DuaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arabic => $composableBuilder(
    column: $table.arabic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );
}

class $DuaOrderingComposer extends Composer<_$HadithPackDb, Dua> {
  $DuaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arabic => $composableBuilder(
    column: $table.arabic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DuaAnnotationComposer extends Composer<_$HadithPackDb, Dua> {
  $DuaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get duaId =>
      $composableBuilder(column: $table.duaId, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get arabic =>
      $composableBuilder(column: $table.arabic, builder: (column) => column);

  GeneratedColumn<String> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);
}

class $DuaTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          Dua,
          DuaData,
          $DuaFilterComposer,
          $DuaOrderingComposer,
          $DuaAnnotationComposer,
          $DuaCreateCompanionBuilder,
          $DuaUpdateCompanionBuilder,
          (DuaData, BaseReferences<_$HadithPackDb, Dua, DuaData>),
          DuaData,
          PrefetchHooks Function()
        > {
  $DuaTableManager(_$HadithPackDb db, Dua table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DuaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DuaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DuaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> duaId = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> arabic = const Value.absent(),
                Value<String> confidence = const Value.absent(),
                Value<int> ord = const Value.absent(),
              }) => DuaCompanion(
                duaId: duaId,
                kind: kind,
                arabic: arabic,
                confidence: confidence,
                ord: ord,
              ),
          createCompanionCallback:
              ({
                required String duaId,
                required String kind,
                required String arabic,
                required String confidence,
                required int ord,
              }) => DuaCompanion.insert(
                duaId: duaId,
                kind: kind,
                arabic: arabic,
                confidence: confidence,
                ord: ord,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Dua, DuaData>(table),
                  BaseReferences<_$HadithPackDb, Dua, DuaData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DuaProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      Dua,
      DuaData,
      $DuaFilterComposer,
      $DuaOrderingComposer,
      $DuaAnnotationComposer,
      $DuaCreateCompanionBuilder,
      $DuaUpdateCompanionBuilder,
      (DuaData, BaseReferences<_$HadithPackDb, Dua, DuaData>),
      DuaData,
      PrefetchHooks Function()
    >;
typedef $DuaSourceCreateCompanionBuilder = DuaSourceCompanion Function({
  required String duaId,
  required int ord,
  required int hadithId,
  required int spanStart,
  required int spanEnd,
  required int variant,
});
typedef $DuaSourceUpdateCompanionBuilder = DuaSourceCompanion Function({
  Value<String> duaId,
  Value<int> ord,
  Value<int> hadithId,
  Value<int> spanStart,
  Value<int> spanEnd,
  Value<int> variant,
});

class $DuaSourceFilterComposer extends Composer<_$HadithPackDb, DuaSource> {
  $DuaSourceFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hadithId => $composableBuilder(
    column: $table.hadithId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get spanStart => $composableBuilder(
    column: $table.spanStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get spanEnd => $composableBuilder(
    column: $table.spanEnd,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnFilters(column),
  );
}

class $DuaSourceOrderingComposer extends Composer<_$HadithPackDb, DuaSource> {
  $DuaSourceOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hadithId => $composableBuilder(
    column: $table.hadithId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get spanStart => $composableBuilder(
    column: $table.spanStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get spanEnd => $composableBuilder(
    column: $table.spanEnd,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DuaSourceAnnotationComposer extends Composer<_$HadithPackDb, DuaSource> {
  $DuaSourceAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get duaId =>
      $composableBuilder(column: $table.duaId, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<int> get hadithId =>
      $composableBuilder(column: $table.hadithId, builder: (column) => column);

  GeneratedColumn<int> get spanStart =>
      $composableBuilder(column: $table.spanStart, builder: (column) => column);

  GeneratedColumn<int> get spanEnd =>
      $composableBuilder(column: $table.spanEnd, builder: (column) => column);

  GeneratedColumn<int> get variant =>
      $composableBuilder(column: $table.variant, builder: (column) => column);
}

class $DuaSourceTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DuaSource,
          DuaSourceData,
          $DuaSourceFilterComposer,
          $DuaSourceOrderingComposer,
          $DuaSourceAnnotationComposer,
          $DuaSourceCreateCompanionBuilder,
          $DuaSourceUpdateCompanionBuilder,
          (
            DuaSourceData,
            BaseReferences<_$HadithPackDb, DuaSource, DuaSourceData>,
          ),
          DuaSourceData,
          PrefetchHooks Function()
        > {
  $DuaSourceTableManager(_$HadithPackDb db, DuaSource table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DuaSourceFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DuaSourceOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DuaSourceAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> duaId = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<int> hadithId = const Value.absent(),
                Value<int> spanStart = const Value.absent(),
                Value<int> spanEnd = const Value.absent(),
                Value<int> variant = const Value.absent(),
              }) => DuaSourceCompanion(
                duaId: duaId,
                ord: ord,
                hadithId: hadithId,
                spanStart: spanStart,
                spanEnd: spanEnd,
                variant: variant,
              ),
          createCompanionCallback:
              ({
                required String duaId,
                required int ord,
                required int hadithId,
                required int spanStart,
                required int spanEnd,
                required int variant,
              }) => DuaSourceCompanion.insert(
                duaId: duaId,
                ord: ord,
                hadithId: hadithId,
                spanStart: spanStart,
                spanEnd: spanEnd,
                variant: variant,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DuaSource, DuaSourceData>(table),
                  BaseReferences<_$HadithPackDb, DuaSource, DuaSourceData>(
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

typedef $DuaSourceProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DuaSource,
      DuaSourceData,
      $DuaSourceFilterComposer,
      $DuaSourceOrderingComposer,
      $DuaSourceAnnotationComposer,
      $DuaSourceCreateCompanionBuilder,
      $DuaSourceUpdateCompanionBuilder,
      (DuaSourceData, BaseReferences<_$HadithPackDb, DuaSource, DuaSourceData>),
      DuaSourceData,
      PrefetchHooks Function()
    >;
typedef $DuaHasCreateCompanionBuilder = DuaHasCompanion Function({
  required String duaId,
  required String labelId,
});
typedef $DuaHasUpdateCompanionBuilder = DuaHasCompanion Function({
  Value<String> duaId,
  Value<String> labelId,
});

class $DuaHasFilterComposer extends Composer<_$HadithPackDb, DuaHas> {
  $DuaHasFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get labelId => $composableBuilder(
    column: $table.labelId,
    builder: (column) => ColumnFilters(column),
  );
}

class $DuaHasOrderingComposer extends Composer<_$HadithPackDb, DuaHas> {
  $DuaHasOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get labelId => $composableBuilder(
    column: $table.labelId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DuaHasAnnotationComposer extends Composer<_$HadithPackDb, DuaHas> {
  $DuaHasAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get duaId =>
      $composableBuilder(column: $table.duaId, builder: (column) => column);

  GeneratedColumn<String> get labelId =>
      $composableBuilder(column: $table.labelId, builder: (column) => column);
}

class $DuaHasTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DuaHas,
          DuaHa,
          $DuaHasFilterComposer,
          $DuaHasOrderingComposer,
          $DuaHasAnnotationComposer,
          $DuaHasCreateCompanionBuilder,
          $DuaHasUpdateCompanionBuilder,
          (DuaHa, BaseReferences<_$HadithPackDb, DuaHas, DuaHa>),
          DuaHa,
          PrefetchHooks Function()
        > {
  $DuaHasTableManager(_$HadithPackDb db, DuaHas table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DuaHasFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DuaHasOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DuaHasAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> duaId = const Value.absent(),
            Value<String> labelId = const Value.absent(),
          }) => DuaHasCompanion(duaId: duaId, labelId: labelId),
          createCompanionCallback: ({
            required String duaId,
            required String labelId,
          }) => DuaHasCompanion.insert(duaId: duaId, labelId: labelId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DuaHas, DuaHa>(table),
                  BaseReferences<_$HadithPackDb, DuaHas, DuaHa>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DuaHasProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DuaHas,
      DuaHa,
      $DuaHasFilterComposer,
      $DuaHasOrderingComposer,
      $DuaHasAnnotationComposer,
      $DuaHasCreateCompanionBuilder,
      $DuaHasUpdateCompanionBuilder,
      (DuaHa, BaseReferences<_$HadithPackDb, DuaHas, DuaHa>),
      DuaHa,
      PrefetchHooks Function()
    >;
typedef $DailyOccasionCreateCompanionBuilder = DailyOccasionCompanion Function({
  Value<int> occasionId,
  required int ord,
  required String nameEn,
  required String nameAr,
  required int duaCount,
});
typedef $DailyOccasionUpdateCompanionBuilder = DailyOccasionCompanion Function({
  Value<int> occasionId,
  Value<int> ord,
  Value<String> nameEn,
  Value<String> nameAr,
  Value<int> duaCount,
});

class $DailyOccasionFilterComposer
    extends Composer<_$HadithPackDb, DailyOccasion> {
  $DailyOccasionFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get occasionId => $composableBuilder(
    column: $table.occasionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duaCount => $composableBuilder(
    column: $table.duaCount,
    builder: (column) => ColumnFilters(column),
  );
}

class $DailyOccasionOrderingComposer
    extends Composer<_$HadithPackDb, DailyOccasion> {
  $DailyOccasionOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get occasionId => $composableBuilder(
    column: $table.occasionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duaCount => $composableBuilder(
    column: $table.duaCount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DailyOccasionAnnotationComposer
    extends Composer<_$HadithPackDb, DailyOccasion> {
  $DailyOccasionAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get occasionId => $composableBuilder(
    column: $table.occasionId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<int> get duaCount =>
      $composableBuilder(column: $table.duaCount, builder: (column) => column);
}

class $DailyOccasionTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DailyOccasion,
          DailyOccasionData,
          $DailyOccasionFilterComposer,
          $DailyOccasionOrderingComposer,
          $DailyOccasionAnnotationComposer,
          $DailyOccasionCreateCompanionBuilder,
          $DailyOccasionUpdateCompanionBuilder,
          (
            DailyOccasionData,
            BaseReferences<_$HadithPackDb, DailyOccasion, DailyOccasionData>,
          ),
          DailyOccasionData,
          PrefetchHooks Function()
        > {
  $DailyOccasionTableManager(_$HadithPackDb db, DailyOccasion table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DailyOccasionFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DailyOccasionOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DailyOccasionAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> occasionId = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<int> duaCount = const Value.absent(),
              }) => DailyOccasionCompanion(
                occasionId: occasionId,
                ord: ord,
                nameEn: nameEn,
                nameAr: nameAr,
                duaCount: duaCount,
              ),
          createCompanionCallback:
              ({
                Value<int> occasionId = const Value.absent(),
                required int ord,
                required String nameEn,
                required String nameAr,
                required int duaCount,
              }) => DailyOccasionCompanion.insert(
                occasionId: occasionId,
                ord: ord,
                nameEn: nameEn,
                nameAr: nameAr,
                duaCount: duaCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DailyOccasion, DailyOccasionData>(table),
                  BaseReferences<
                    _$HadithPackDb,
                    DailyOccasion,
                    DailyOccasionData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $DailyOccasionProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DailyOccasion,
      DailyOccasionData,
      $DailyOccasionFilterComposer,
      $DailyOccasionOrderingComposer,
      $DailyOccasionAnnotationComposer,
      $DailyOccasionCreateCompanionBuilder,
      $DailyOccasionUpdateCompanionBuilder,
      (
        DailyOccasionData,
        BaseReferences<_$HadithPackDb, DailyOccasion, DailyOccasionData>,
      ),
      DailyOccasionData,
      PrefetchHooks Function()
    >;
typedef $DailyDuaCreateCompanionBuilder = DailyDuaCompanion Function({
  required String n,
  required int ord,
  required int occasionId,
  required String introEn,
  required String translit,
  required String translation,
  required String reference,
  required String sourceId,
});
typedef $DailyDuaUpdateCompanionBuilder = DailyDuaCompanion Function({
  Value<String> n,
  Value<int> ord,
  Value<int> occasionId,
  Value<String> introEn,
  Value<String> translit,
  Value<String> translation,
  Value<String> reference,
  Value<String> sourceId,
});

class $DailyDuaFilterComposer extends Composer<_$HadithPackDb, DailyDua> {
  $DailyDuaFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occasionId => $composableBuilder(
    column: $table.occasionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get introEn => $composableBuilder(
    column: $table.introEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translit => $composableBuilder(
    column: $table.translit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $DailyDuaOrderingComposer extends Composer<_$HadithPackDb, DailyDua> {
  $DailyDuaOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occasionId => $composableBuilder(
    column: $table.occasionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get introEn => $composableBuilder(
    column: $table.introEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translit => $composableBuilder(
    column: $table.translit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DailyDuaAnnotationComposer extends Composer<_$HadithPackDb, DailyDua> {
  $DailyDuaAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<int> get occasionId => $composableBuilder(
    column: $table.occasionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get introEn =>
      $composableBuilder(column: $table.introEn, builder: (column) => column);

  GeneratedColumn<String> get translit =>
      $composableBuilder(column: $table.translit, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $DailyDuaTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DailyDua,
          DailyDuaData,
          $DailyDuaFilterComposer,
          $DailyDuaOrderingComposer,
          $DailyDuaAnnotationComposer,
          $DailyDuaCreateCompanionBuilder,
          $DailyDuaUpdateCompanionBuilder,
          (
            DailyDuaData,
            BaseReferences<_$HadithPackDb, DailyDua, DailyDuaData>,
          ),
          DailyDuaData,
          PrefetchHooks Function()
        > {
  $DailyDuaTableManager(_$HadithPackDb db, DailyDua table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DailyDuaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DailyDuaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DailyDuaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> n = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<int> occasionId = const Value.absent(),
                Value<String> introEn = const Value.absent(),
                Value<String> translit = const Value.absent(),
                Value<String> translation = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => DailyDuaCompanion(
                n: n,
                ord: ord,
                occasionId: occasionId,
                introEn: introEn,
                translit: translit,
                translation: translation,
                reference: reference,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                required String n,
                required int ord,
                required int occasionId,
                required String introEn,
                required String translit,
                required String translation,
                required String reference,
                required String sourceId,
              }) => DailyDuaCompanion.insert(
                n: n,
                ord: ord,
                occasionId: occasionId,
                introEn: introEn,
                translit: translit,
                translation: translation,
                reference: reference,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DailyDua, DailyDuaData>(table),
                  BaseReferences<_$HadithPackDb, DailyDua, DailyDuaData>(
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

typedef $DailyDuaProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DailyDua,
      DailyDuaData,
      $DailyDuaFilterComposer,
      $DailyDuaOrderingComposer,
      $DailyDuaAnnotationComposer,
      $DailyDuaCreateCompanionBuilder,
      $DailyDuaUpdateCompanionBuilder,
      (DailyDuaData, BaseReferences<_$HadithPackDb, DailyDua, DailyDuaData>),
      DailyDuaData,
      PrefetchHooks Function()
    >;
typedef $DailyPartCreateCompanionBuilder = DailyPartCompanion Function({
  required String n,
  required int ord,
  Value<String?> text$,
  Value<int?> ayahFrom,
  Value<int?> posFrom,
  Value<int?> ayahTo,
  Value<int?> posTo,
});
typedef $DailyPartUpdateCompanionBuilder = DailyPartCompanion Function({
  Value<String> n,
  Value<int> ord,
  Value<String?> text$,
  Value<int?> ayahFrom,
  Value<int?> posFrom,
  Value<int?> ayahTo,
  Value<int?> posTo,
});

class $DailyPartFilterComposer extends Composer<_$HadithPackDb, DailyPart> {
  $DailyPartFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahFrom => $composableBuilder(
    column: $table.ayahFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posFrom => $composableBuilder(
    column: $table.posFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahTo => $composableBuilder(
    column: $table.ayahTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posTo => $composableBuilder(
    column: $table.posTo,
    builder: (column) => ColumnFilters(column),
  );
}

class $DailyPartOrderingComposer extends Composer<_$HadithPackDb, DailyPart> {
  $DailyPartOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ord => $composableBuilder(
    column: $table.ord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahFrom => $composableBuilder(
    column: $table.ayahFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posFrom => $composableBuilder(
    column: $table.posFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahTo => $composableBuilder(
    column: $table.ayahTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posTo => $composableBuilder(
    column: $table.posTo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DailyPartAnnotationComposer extends Composer<_$HadithPackDb, DailyPart> {
  $DailyPartAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);

  GeneratedColumn<int> get ord =>
      $composableBuilder(column: $table.ord, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<int> get ayahFrom =>
      $composableBuilder(column: $table.ayahFrom, builder: (column) => column);

  GeneratedColumn<int> get posFrom =>
      $composableBuilder(column: $table.posFrom, builder: (column) => column);

  GeneratedColumn<int> get ayahTo =>
      $composableBuilder(column: $table.ayahTo, builder: (column) => column);

  GeneratedColumn<int> get posTo =>
      $composableBuilder(column: $table.posTo, builder: (column) => column);
}

class $DailyPartTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DailyPart,
          DailyPartData,
          $DailyPartFilterComposer,
          $DailyPartOrderingComposer,
          $DailyPartAnnotationComposer,
          $DailyPartCreateCompanionBuilder,
          $DailyPartUpdateCompanionBuilder,
          (
            DailyPartData,
            BaseReferences<_$HadithPackDb, DailyPart, DailyPartData>,
          ),
          DailyPartData,
          PrefetchHooks Function()
        > {
  $DailyPartTableManager(_$HadithPackDb db, DailyPart table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DailyPartFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DailyPartOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DailyPartAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> n = const Value.absent(),
                Value<int> ord = const Value.absent(),
                Value<String?> text$ = const Value.absent(),
                Value<int?> ayahFrom = const Value.absent(),
                Value<int?> posFrom = const Value.absent(),
                Value<int?> ayahTo = const Value.absent(),
                Value<int?> posTo = const Value.absent(),
              }) => DailyPartCompanion(
                n: n,
                ord: ord,
                text$: text$,
                ayahFrom: ayahFrom,
                posFrom: posFrom,
                ayahTo: ayahTo,
                posTo: posTo,
              ),
          createCompanionCallback:
              ({
                required String n,
                required int ord,
                Value<String?> text$ = const Value.absent(),
                Value<int?> ayahFrom = const Value.absent(),
                Value<int?> posFrom = const Value.absent(),
                Value<int?> ayahTo = const Value.absent(),
                Value<int?> posTo = const Value.absent(),
              }) => DailyPartCompanion.insert(
                n: n,
                ord: ord,
                text$: text$,
                ayahFrom: ayahFrom,
                posFrom: posFrom,
                ayahTo: ayahTo,
                posTo: posTo,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DailyPart, DailyPartData>(table),
                  BaseReferences<_$HadithPackDb, DailyPart, DailyPartData>(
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

typedef $DailyPartProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DailyPart,
      DailyPartData,
      $DailyPartFilterComposer,
      $DailyPartOrderingComposer,
      $DailyPartAnnotationComposer,
      $DailyPartCreateCompanionBuilder,
      $DailyPartUpdateCompanionBuilder,
      (DailyPartData, BaseReferences<_$HadithPackDb, DailyPart, DailyPartData>),
      DailyPartData,
      PrefetchHooks Function()
    >;
typedef $DuaDailyCreateCompanionBuilder = DuaDailyCompanion Function({
  required String duaId,
  required String n,
});
typedef $DuaDailyUpdateCompanionBuilder = DuaDailyCompanion Function({
  Value<String> duaId,
  Value<String> n,
});

class $DuaDailyFilterComposer extends Composer<_$HadithPackDb, DuaDaily> {
  $DuaDailyFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnFilters(column),
  );
}

class $DuaDailyOrderingComposer extends Composer<_$HadithPackDb, DuaDaily> {
  $DuaDailyOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get duaId => $composableBuilder(
    column: $table.duaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get n => $composableBuilder(
    column: $table.n,
    builder: (column) => ColumnOrderings(column),
  );
}

class $DuaDailyAnnotationComposer extends Composer<_$HadithPackDb, DuaDaily> {
  $DuaDailyAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get duaId =>
      $composableBuilder(column: $table.duaId, builder: (column) => column);

  GeneratedColumn<String> get n =>
      $composableBuilder(column: $table.n, builder: (column) => column);
}

class $DuaDailyTableManager
    extends
        RootTableManager<
          _$HadithPackDb,
          DuaDaily,
          DuaDailyData,
          $DuaDailyFilterComposer,
          $DuaDailyOrderingComposer,
          $DuaDailyAnnotationComposer,
          $DuaDailyCreateCompanionBuilder,
          $DuaDailyUpdateCompanionBuilder,
          (
            DuaDailyData,
            BaseReferences<_$HadithPackDb, DuaDaily, DuaDailyData>,
          ),
          DuaDailyData,
          PrefetchHooks Function()
        > {
  $DuaDailyTableManager(_$HadithPackDb db, DuaDaily table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $DuaDailyFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $DuaDailyOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $DuaDailyAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> duaId = const Value.absent(),
            Value<String> n = const Value.absent(),
          }) => DuaDailyCompanion(duaId: duaId, n: n),
          createCompanionCallback: ({
            required String duaId,
            required String n,
          }) => DuaDailyCompanion.insert(duaId: duaId, n: n),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<DuaDaily, DuaDailyData>(table),
                  BaseReferences<_$HadithPackDb, DuaDaily, DuaDailyData>(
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

typedef $DuaDailyProcessedTableManager =
    ProcessedTableManager<
      _$HadithPackDb,
      DuaDaily,
      DuaDailyData,
      $DuaDailyFilterComposer,
      $DuaDailyOrderingComposer,
      $DuaDailyAnnotationComposer,
      $DuaDailyCreateCompanionBuilder,
      $DuaDailyUpdateCompanionBuilder,
      (DuaDailyData, BaseReferences<_$HadithPackDb, DuaDaily, DuaDailyData>),
      DuaDailyData,
      PrefetchHooks Function()
    >;

class $HadithPackDbManager {
  final _$HadithPackDb _db;
  $HadithPackDbManager(this._db);
  $BookTableManager get book => $BookTableManager(_db, _db.book);
  $ChapterTableManager get chapter => $ChapterTableManager(_db, _db.chapter);
  $HadithTableManager get hadith => $HadithTableManager(_db, _db.hadith);
  $DuaLabelTableManager get duaLabel =>
      $DuaLabelTableManager(_db, _db.duaLabel);
  $DuaTableManager get dua => $DuaTableManager(_db, _db.dua);
  $DuaSourceTableManager get duaSource =>
      $DuaSourceTableManager(_db, _db.duaSource);
  $DuaHasTableManager get duaHas => $DuaHasTableManager(_db, _db.duaHas);
  $DailyOccasionTableManager get dailyOccasion =>
      $DailyOccasionTableManager(_db, _db.dailyOccasion);
  $DailyDuaTableManager get dailyDua =>
      $DailyDuaTableManager(_db, _db.dailyDua);
  $DailyPartTableManager get dailyPart =>
      $DailyPartTableManager(_db, _db.dailyPart);
  $DuaDailyTableManager get duaDaily =>
      $DuaDailyTableManager(_db, _db.duaDaily);
}

class LabelsResult {
  final String labelId;
  final String kind;
  final String en;
  final String ar;
  final int ord;
  final int duaCount;
  LabelsResult({
    required this.labelId,
    required this.kind,
    required this.en,
    required this.ar,
    required this.ord,
    required this.duaCount,
  });
}

class DuaBooksResult {
  final String bookId;
  final String nameEn;
  final String nameAr;
  final int duaCount;
  DuaBooksResult({
    required this.bookId,
    required this.nameEn,
    required this.nameAr,
    required this.duaCount,
  });
}

class DuaSourcesResult {
  final int ord;
  final int variant;
  final int hadithId;
  final String bookId;
  final int chapterId;
  final int n;
  final int inChapter;
  final String narratorEn;
  final String textEn;
  final String number;
  final String gradeEn;
  final String bookEn;
  final String bookAr;
  DuaSourcesResult({
    required this.ord,
    required this.variant,
    required this.hadithId,
    required this.bookId,
    required this.chapterId,
    required this.n,
    required this.inChapter,
    required this.narratorEn,
    required this.textEn,
    required this.number,
    required this.gradeEn,
    required this.bookEn,
    required this.bookAr,
  });
}

class DailyLinksResult {
  final String duaId;
  final String n;
  final String translit;
  final String translation;
  final String reference;
  DailyLinksResult({
    required this.duaId,
    required this.n,
    required this.translit,
    required this.translation,
    required this.reference,
  });
}

class DuaPickListResult {
  final String duaId;
  final String arabic;
  final String? translation;
  DuaPickListResult({
    required this.duaId,
    required this.arabic,
    this.translation,
  });
}

class DailyPickListResult {
  final String n;
  final String translation;
  final String occasion;
  final String? own;
  DailyPickListResult({
    required this.n,
    required this.translation,
    required this.occasion,
    this.own,
  });
}
