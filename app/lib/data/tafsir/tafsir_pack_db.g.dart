// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tafsir_pack_db.dart';

// ignore_for_file: type=lint
class Source extends Table with TableInfo<Source, SourceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Source(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _providerMeta = const VerificationMeta(
    'provider',
  );
  late final GeneratedColumn<String> provider = GeneratedColumn<String>(
    'provider',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _editionMeta = const VerificationMeta(
    'edition',
  );
  late final GeneratedColumn<String> edition = GeneratedColumn<String>(
    'edition',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _retrievalUrlMeta = const VerificationMeta(
    'retrievalUrl',
  );
  late final GeneratedColumn<String> retrievalUrl = GeneratedColumn<String>(
    'retrieval_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _retrievedAtMeta = const VerificationMeta(
    'retrievedAt',
  );
  late final GeneratedColumn<String> retrievedAt = GeneratedColumn<String>(
    'retrieved_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _licenceMeta = const VerificationMeta(
    'licence',
  );
  late final GeneratedColumn<String> licence = GeneratedColumn<String>(
    'licence',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _licenceUrlMeta = const VerificationMeta(
    'licenceUrl',
  );
  late final GeneratedColumn<String> licenceUrl = GeneratedColumn<String>(
    'licence_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _permittedUsesMeta = const VerificationMeta(
    'permittedUses',
  );
  late final GeneratedColumn<String> permittedUses = GeneratedColumn<String>(
    'permitted_uses',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _attributionMeta = const VerificationMeta(
    'attribution',
  );
  late final GeneratedColumn<String> attribution = GeneratedColumn<String>(
    'attribution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    provider,
    edition,
    sha256,
    retrievalUrl,
    retrievedAt,
    licence,
    licenceUrl,
    permittedUses,
    attribution,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('provider')) {
      context.handle(
        _providerMeta,
        provider.isAcceptableOrUnknown(data['provider']!, _providerMeta),
      );
    } else if (isInserting) {
      context.missing(_providerMeta);
    }
    if (data.containsKey('edition')) {
      context.handle(
        _editionMeta,
        edition.isAcceptableOrUnknown(data['edition']!, _editionMeta),
      );
    } else if (isInserting) {
      context.missing(_editionMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('retrieval_url')) {
      context.handle(
        _retrievalUrlMeta,
        retrievalUrl.isAcceptableOrUnknown(
          data['retrieval_url']!,
          _retrievalUrlMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_retrievalUrlMeta);
    }
    if (data.containsKey('retrieved_at')) {
      context.handle(
        _retrievedAtMeta,
        retrievedAt.isAcceptableOrUnknown(
          data['retrieved_at']!,
          _retrievedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_retrievedAtMeta);
    }
    if (data.containsKey('licence')) {
      context.handle(
        _licenceMeta,
        licence.isAcceptableOrUnknown(data['licence']!, _licenceMeta),
      );
    } else if (isInserting) {
      context.missing(_licenceMeta);
    }
    if (data.containsKey('licence_url')) {
      context.handle(
        _licenceUrlMeta,
        licenceUrl.isAcceptableOrUnknown(data['licence_url']!, _licenceUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_licenceUrlMeta);
    }
    if (data.containsKey('permitted_uses')) {
      context.handle(
        _permittedUsesMeta,
        permittedUses.isAcceptableOrUnknown(
          data['permitted_uses']!,
          _permittedUsesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_permittedUsesMeta);
    }
    if (data.containsKey('attribution')) {
      context.handle(
        _attributionMeta,
        attribution.isAcceptableOrUnknown(
          data['attribution']!,
          _attributionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_attributionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId};
  @override
  SourceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceData(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      provider: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provider'],
      )!,
      edition: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}edition'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      retrievalUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retrieval_url'],
      )!,
      retrievedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}retrieved_at'],
      )!,
      licence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence'],
      )!,
      licenceUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence_url'],
      )!,
      permittedUses: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}permitted_uses'],
      )!,
      attribution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attribution'],
      )!,
    );
  }

  @override
  Source createAlias(String alias) {
    return Source(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SourceData extends DataClass implements Insertable<SourceData> {
  final String sourceId;
  final String provider;
  final String edition;
  final String sha256;
  final String retrievalUrl;
  final String retrievedAt;
  final String licence;
  final String licenceUrl;
  final String permittedUses;
  final String attribution;
  const SourceData({
    required this.sourceId,
    required this.provider,
    required this.edition,
    required this.sha256,
    required this.retrievalUrl,
    required this.retrievedAt,
    required this.licence,
    required this.licenceUrl,
    required this.permittedUses,
    required this.attribution,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['provider'] = Variable<String>(provider);
    map['edition'] = Variable<String>(edition);
    map['sha256'] = Variable<String>(sha256);
    map['retrieval_url'] = Variable<String>(retrievalUrl);
    map['retrieved_at'] = Variable<String>(retrievedAt);
    map['licence'] = Variable<String>(licence);
    map['licence_url'] = Variable<String>(licenceUrl);
    map['permitted_uses'] = Variable<String>(permittedUses);
    map['attribution'] = Variable<String>(attribution);
    return map;
  }

  SourceCompanion toCompanion(bool nullToAbsent) {
    return SourceCompanion(
      sourceId: Value(sourceId),
      provider: Value(provider),
      edition: Value(edition),
      sha256: Value(sha256),
      retrievalUrl: Value(retrievalUrl),
      retrievedAt: Value(retrievedAt),
      licence: Value(licence),
      licenceUrl: Value(licenceUrl),
      permittedUses: Value(permittedUses),
      attribution: Value(attribution),
    );
  }

  factory SourceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceData(
      sourceId: serializer.fromJson<String>(json['source_id']),
      provider: serializer.fromJson<String>(json['provider']),
      edition: serializer.fromJson<String>(json['edition']),
      sha256: serializer.fromJson<String>(json['sha256']),
      retrievalUrl: serializer.fromJson<String>(json['retrieval_url']),
      retrievedAt: serializer.fromJson<String>(json['retrieved_at']),
      licence: serializer.fromJson<String>(json['licence']),
      licenceUrl: serializer.fromJson<String>(json['licence_url']),
      permittedUses: serializer.fromJson<String>(json['permitted_uses']),
      attribution: serializer.fromJson<String>(json['attribution']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'source_id': serializer.toJson<String>(sourceId),
      'provider': serializer.toJson<String>(provider),
      'edition': serializer.toJson<String>(edition),
      'sha256': serializer.toJson<String>(sha256),
      'retrieval_url': serializer.toJson<String>(retrievalUrl),
      'retrieved_at': serializer.toJson<String>(retrievedAt),
      'licence': serializer.toJson<String>(licence),
      'licence_url': serializer.toJson<String>(licenceUrl),
      'permitted_uses': serializer.toJson<String>(permittedUses),
      'attribution': serializer.toJson<String>(attribution),
    };
  }

  SourceData copyWith({
    String? sourceId,
    String? provider,
    String? edition,
    String? sha256,
    String? retrievalUrl,
    String? retrievedAt,
    String? licence,
    String? licenceUrl,
    String? permittedUses,
    String? attribution,
  }) => SourceData(
    sourceId: sourceId ?? this.sourceId,
    provider: provider ?? this.provider,
    edition: edition ?? this.edition,
    sha256: sha256 ?? this.sha256,
    retrievalUrl: retrievalUrl ?? this.retrievalUrl,
    retrievedAt: retrievedAt ?? this.retrievedAt,
    licence: licence ?? this.licence,
    licenceUrl: licenceUrl ?? this.licenceUrl,
    permittedUses: permittedUses ?? this.permittedUses,
    attribution: attribution ?? this.attribution,
  );
  SourceData copyWithCompanion(SourceCompanion data) {
    return SourceData(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      provider: data.provider.present ? data.provider.value : this.provider,
      edition: data.edition.present ? data.edition.value : this.edition,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      retrievalUrl: data.retrievalUrl.present
          ? data.retrievalUrl.value
          : this.retrievalUrl,
      retrievedAt: data.retrievedAt.present
          ? data.retrievedAt.value
          : this.retrievedAt,
      licence: data.licence.present ? data.licence.value : this.licence,
      licenceUrl: data.licenceUrl.present
          ? data.licenceUrl.value
          : this.licenceUrl,
      permittedUses: data.permittedUses.present
          ? data.permittedUses.value
          : this.permittedUses,
      attribution: data.attribution.present
          ? data.attribution.value
          : this.attribution,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceData(')
          ..write('sourceId: $sourceId, ')
          ..write('provider: $provider, ')
          ..write('edition: $edition, ')
          ..write('sha256: $sha256, ')
          ..write('retrievalUrl: $retrievalUrl, ')
          ..write('retrievedAt: $retrievedAt, ')
          ..write('licence: $licence, ')
          ..write('licenceUrl: $licenceUrl, ')
          ..write('permittedUses: $permittedUses, ')
          ..write('attribution: $attribution')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sourceId,
    provider,
    edition,
    sha256,
    retrievalUrl,
    retrievedAt,
    licence,
    licenceUrl,
    permittedUses,
    attribution,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceData &&
          other.sourceId == this.sourceId &&
          other.provider == this.provider &&
          other.edition == this.edition &&
          other.sha256 == this.sha256 &&
          other.retrievalUrl == this.retrievalUrl &&
          other.retrievedAt == this.retrievedAt &&
          other.licence == this.licence &&
          other.licenceUrl == this.licenceUrl &&
          other.permittedUses == this.permittedUses &&
          other.attribution == this.attribution);
}

class SourceCompanion extends UpdateCompanion<SourceData> {
  final Value<String> sourceId;
  final Value<String> provider;
  final Value<String> edition;
  final Value<String> sha256;
  final Value<String> retrievalUrl;
  final Value<String> retrievedAt;
  final Value<String> licence;
  final Value<String> licenceUrl;
  final Value<String> permittedUses;
  final Value<String> attribution;
  final Value<int> rowid;
  const SourceCompanion({
    this.sourceId = const Value.absent(),
    this.provider = const Value.absent(),
    this.edition = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.retrievalUrl = const Value.absent(),
    this.retrievedAt = const Value.absent(),
    this.licence = const Value.absent(),
    this.licenceUrl = const Value.absent(),
    this.permittedUses = const Value.absent(),
    this.attribution = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourceCompanion.insert({
    required String sourceId,
    required String provider,
    required String edition,
    required String sha256,
    required String retrievalUrl,
    required String retrievedAt,
    required String licence,
    required String licenceUrl,
    required String permittedUses,
    required String attribution,
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       provider = Value(provider),
       edition = Value(edition),
       sha256 = Value(sha256),
       retrievalUrl = Value(retrievalUrl),
       retrievedAt = Value(retrievedAt),
       licence = Value(licence),
       licenceUrl = Value(licenceUrl),
       permittedUses = Value(permittedUses),
       attribution = Value(attribution);
  static Insertable<SourceData> custom({
    Expression<String>? sourceId,
    Expression<String>? provider,
    Expression<String>? edition,
    Expression<String>? sha256,
    Expression<String>? retrievalUrl,
    Expression<String>? retrievedAt,
    Expression<String>? licence,
    Expression<String>? licenceUrl,
    Expression<String>? permittedUses,
    Expression<String>? attribution,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (provider != null) 'provider': provider,
      if (edition != null) 'edition': edition,
      if (sha256 != null) 'sha256': sha256,
      if (retrievalUrl != null) 'retrieval_url': retrievalUrl,
      if (retrievedAt != null) 'retrieved_at': retrievedAt,
      if (licence != null) 'licence': licence,
      if (licenceUrl != null) 'licence_url': licenceUrl,
      if (permittedUses != null) 'permitted_uses': permittedUses,
      if (attribution != null) 'attribution': attribution,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourceCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? provider,
    Value<String>? edition,
    Value<String>? sha256,
    Value<String>? retrievalUrl,
    Value<String>? retrievedAt,
    Value<String>? licence,
    Value<String>? licenceUrl,
    Value<String>? permittedUses,
    Value<String>? attribution,
    Value<int>? rowid,
  }) {
    return SourceCompanion(
      sourceId: sourceId ?? this.sourceId,
      provider: provider ?? this.provider,
      edition: edition ?? this.edition,
      sha256: sha256 ?? this.sha256,
      retrievalUrl: retrievalUrl ?? this.retrievalUrl,
      retrievedAt: retrievedAt ?? this.retrievedAt,
      licence: licence ?? this.licence,
      licenceUrl: licenceUrl ?? this.licenceUrl,
      permittedUses: permittedUses ?? this.permittedUses,
      attribution: attribution ?? this.attribution,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (provider.present) {
      map['provider'] = Variable<String>(provider.value);
    }
    if (edition.present) {
      map['edition'] = Variable<String>(edition.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (retrievalUrl.present) {
      map['retrieval_url'] = Variable<String>(retrievalUrl.value);
    }
    if (retrievedAt.present) {
      map['retrieved_at'] = Variable<String>(retrievedAt.value);
    }
    if (licence.present) {
      map['licence'] = Variable<String>(licence.value);
    }
    if (licenceUrl.present) {
      map['licence_url'] = Variable<String>(licenceUrl.value);
    }
    if (permittedUses.present) {
      map['permitted_uses'] = Variable<String>(permittedUses.value);
    }
    if (attribution.present) {
      map['attribution'] = Variable<String>(attribution.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('provider: $provider, ')
          ..write('edition: $edition, ')
          ..write('sha256: $sha256, ')
          ..write('retrievalUrl: $retrievalUrl, ')
          ..write('retrievedAt: $retrievedAt, ')
          ..write('licence: $licence, ')
          ..write('licenceUrl: $licenceUrl, ')
          ..write('permittedUses: $permittedUses, ')
          ..write('attribution: $attribution, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tafsir extends Table with TableInfo<Tafsir, TafsirData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tafsir(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tafsirIdMeta = const VerificationMeta(
    'tafsirId',
  );
  late final GeneratedColumn<String> tafsirId = GeneratedColumn<String>(
    'tafsir_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _startAyahIdMeta = const VerificationMeta(
    'startAyahId',
  );
  late final GeneratedColumn<int> startAyahId = GeneratedColumn<int>(
    'start_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _endAyahIdMeta = const VerificationMeta(
    'endAyahId',
  );
  late final GeneratedColumn<int> endAyahId = GeneratedColumn<int>(
    'end_ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _textHtmlMeta = const VerificationMeta(
    'textHtml',
  );
  late final GeneratedColumn<String> textHtml = GeneratedColumn<String>(
    'text_html',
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
    tafsirId,
    startAyahId,
    endAyahId,
    textHtml,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tafsir';
  @override
  VerificationContext validateIntegrity(
    Insertable<TafsirData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
    if (data.containsKey('text_html')) {
      context.handle(
        _textHtmlMeta,
        textHtml.isAcceptableOrUnknown(data['text_html']!, _textHtmlMeta),
      );
    } else if (isInserting) {
      context.missing(_textHtmlMeta);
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
  Set<GeneratedColumn> get $primaryKey => {tafsirId, startAyahId};
  @override
  TafsirData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TafsirData(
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
      textHtml: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_html'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Tafsir createAlias(String alias) {
    return Tafsir(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(tafsir_id, start_ayah_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TafsirData extends DataClass implements Insertable<TafsirData> {
  final String tafsirId;
  final int startAyahId;
  final int endAyahId;
  final String textHtml;
  final String sourceId;
  const TafsirData({
    required this.tafsirId,
    required this.startAyahId,
    required this.endAyahId,
    required this.textHtml,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tafsir_id'] = Variable<String>(tafsirId);
    map['start_ayah_id'] = Variable<int>(startAyahId);
    map['end_ayah_id'] = Variable<int>(endAyahId);
    map['text_html'] = Variable<String>(textHtml);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  TafsirCompanion toCompanion(bool nullToAbsent) {
    return TafsirCompanion(
      tafsirId: Value(tafsirId),
      startAyahId: Value(startAyahId),
      endAyahId: Value(endAyahId),
      textHtml: Value(textHtml),
      sourceId: Value(sourceId),
    );
  }

  factory TafsirData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TafsirData(
      tafsirId: serializer.fromJson<String>(json['tafsir_id']),
      startAyahId: serializer.fromJson<int>(json['start_ayah_id']),
      endAyahId: serializer.fromJson<int>(json['end_ayah_id']),
      textHtml: serializer.fromJson<String>(json['text_html']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tafsir_id': serializer.toJson<String>(tafsirId),
      'start_ayah_id': serializer.toJson<int>(startAyahId),
      'end_ayah_id': serializer.toJson<int>(endAyahId),
      'text_html': serializer.toJson<String>(textHtml),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  TafsirData copyWith({
    String? tafsirId,
    int? startAyahId,
    int? endAyahId,
    String? textHtml,
    String? sourceId,
  }) => TafsirData(
    tafsirId: tafsirId ?? this.tafsirId,
    startAyahId: startAyahId ?? this.startAyahId,
    endAyahId: endAyahId ?? this.endAyahId,
    textHtml: textHtml ?? this.textHtml,
    sourceId: sourceId ?? this.sourceId,
  );
  TafsirData copyWithCompanion(TafsirCompanion data) {
    return TafsirData(
      tafsirId: data.tafsirId.present ? data.tafsirId.value : this.tafsirId,
      startAyahId: data.startAyahId.present
          ? data.startAyahId.value
          : this.startAyahId,
      endAyahId: data.endAyahId.present ? data.endAyahId.value : this.endAyahId,
      textHtml: data.textHtml.present ? data.textHtml.value : this.textHtml,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TafsirData(')
          ..write('tafsirId: $tafsirId, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('textHtml: $textHtml, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(tafsirId, startAyahId, endAyahId, textHtml, sourceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TafsirData &&
          other.tafsirId == this.tafsirId &&
          other.startAyahId == this.startAyahId &&
          other.endAyahId == this.endAyahId &&
          other.textHtml == this.textHtml &&
          other.sourceId == this.sourceId);
}

class TafsirCompanion extends UpdateCompanion<TafsirData> {
  final Value<String> tafsirId;
  final Value<int> startAyahId;
  final Value<int> endAyahId;
  final Value<String> textHtml;
  final Value<String> sourceId;
  const TafsirCompanion({
    this.tafsirId = const Value.absent(),
    this.startAyahId = const Value.absent(),
    this.endAyahId = const Value.absent(),
    this.textHtml = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  TafsirCompanion.insert({
    required String tafsirId,
    required int startAyahId,
    required int endAyahId,
    required String textHtml,
    required String sourceId,
  }) : tafsirId = Value(tafsirId),
       startAyahId = Value(startAyahId),
       endAyahId = Value(endAyahId),
       textHtml = Value(textHtml),
       sourceId = Value(sourceId);
  static Insertable<TafsirData> custom({
    Expression<String>? tafsirId,
    Expression<int>? startAyahId,
    Expression<int>? endAyahId,
    Expression<String>? textHtml,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (tafsirId != null) 'tafsir_id': tafsirId,
      if (startAyahId != null) 'start_ayah_id': startAyahId,
      if (endAyahId != null) 'end_ayah_id': endAyahId,
      if (textHtml != null) 'text_html': textHtml,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  TafsirCompanion copyWith({
    Value<String>? tafsirId,
    Value<int>? startAyahId,
    Value<int>? endAyahId,
    Value<String>? textHtml,
    Value<String>? sourceId,
  }) {
    return TafsirCompanion(
      tafsirId: tafsirId ?? this.tafsirId,
      startAyahId: startAyahId ?? this.startAyahId,
      endAyahId: endAyahId ?? this.endAyahId,
      textHtml: textHtml ?? this.textHtml,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tafsirId.present) {
      map['tafsir_id'] = Variable<String>(tafsirId.value);
    }
    if (startAyahId.present) {
      map['start_ayah_id'] = Variable<int>(startAyahId.value);
    }
    if (endAyahId.present) {
      map['end_ayah_id'] = Variable<int>(endAyahId.value);
    }
    if (textHtml.present) {
      map['text_html'] = Variable<String>(textHtml.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TafsirCompanion(')
          ..write('tafsirId: $tafsirId, ')
          ..write('startAyahId: $startAyahId, ')
          ..write('endAyahId: $endAyahId, ')
          ..write('textHtml: $textHtml, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

abstract class _$TafsirPackDb extends GeneratedDatabase {
  _$TafsirPackDb(QueryExecutor e) : super(e);
  $TafsirPackDbManager get managers => $TafsirPackDbManager(this);
  late final Source source = Source(this);
  late final Tafsir tafsir = Tafsir(this);
  Selectable<TafsirData> passageFor(String tafsir, int ayah) {
    return customSelect(
      'SELECT * FROM tafsir WHERE tafsir_id = ?1 AND start_ayah_id <= ?2 AND end_ayah_id >= ?2',
      variables: [Variable<String>(tafsir), Variable<int>(ayah)],
      readsFrom: {this.tafsir},
    ).asyncMap(this.tafsir.mapFromRow);
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [source, tafsir];
}

typedef $SourceCreateCompanionBuilder = SourceCompanion Function({
  required String sourceId,
  required String provider,
  required String edition,
  required String sha256,
  required String retrievalUrl,
  required String retrievedAt,
  required String licence,
  required String licenceUrl,
  required String permittedUses,
  required String attribution,
  Value<int> rowid,
});
typedef $SourceUpdateCompanionBuilder = SourceCompanion Function({
  Value<String> sourceId,
  Value<String> provider,
  Value<String> edition,
  Value<String> sha256,
  Value<String> retrievalUrl,
  Value<String> retrievedAt,
  Value<String> licence,
  Value<String> licenceUrl,
  Value<String> permittedUses,
  Value<String> attribution,
  Value<int> rowid,
});

class $SourceFilterComposer extends Composer<_$TafsirPackDb, Source> {
  $SourceFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retrievalUrl => $composableBuilder(
    column: $table.retrievalUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get retrievedAt => $composableBuilder(
    column: $table.retrievedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licence => $composableBuilder(
    column: $table.licence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get licenceUrl => $composableBuilder(
    column: $table.licenceUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get permittedUses => $composableBuilder(
    column: $table.permittedUses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnFilters(column),
  );
}

class $SourceOrderingComposer extends Composer<_$TafsirPackDb, Source> {
  $SourceOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provider => $composableBuilder(
    column: $table.provider,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get edition => $composableBuilder(
    column: $table.edition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retrievalUrl => $composableBuilder(
    column: $table.retrievalUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get retrievedAt => $composableBuilder(
    column: $table.retrievedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licence => $composableBuilder(
    column: $table.licence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get licenceUrl => $composableBuilder(
    column: $table.licenceUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get permittedUses => $composableBuilder(
    column: $table.permittedUses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SourceAnnotationComposer extends Composer<_$TafsirPackDb, Source> {
  $SourceAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get provider =>
      $composableBuilder(column: $table.provider, builder: (column) => column);

  GeneratedColumn<String> get edition =>
      $composableBuilder(column: $table.edition, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get retrievalUrl => $composableBuilder(
    column: $table.retrievalUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get retrievedAt => $composableBuilder(
    column: $table.retrievedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get licence =>
      $composableBuilder(column: $table.licence, builder: (column) => column);

  GeneratedColumn<String> get licenceUrl => $composableBuilder(
    column: $table.licenceUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get permittedUses => $composableBuilder(
    column: $table.permittedUses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get attribution => $composableBuilder(
    column: $table.attribution,
    builder: (column) => column,
  );
}

class $SourceTableManager
    extends
        RootTableManager<
          _$TafsirPackDb,
          Source,
          SourceData,
          $SourceFilterComposer,
          $SourceOrderingComposer,
          $SourceAnnotationComposer,
          $SourceCreateCompanionBuilder,
          $SourceUpdateCompanionBuilder,
          (SourceData, BaseReferences<_$TafsirPackDb, Source, SourceData>),
          SourceData,
          PrefetchHooks Function()
        > {
  $SourceTableManager(_$TafsirPackDb db, Source table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SourceFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SourceOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SourceAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> provider = const Value.absent(),
                Value<String> edition = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> retrievalUrl = const Value.absent(),
                Value<String> retrievedAt = const Value.absent(),
                Value<String> licence = const Value.absent(),
                Value<String> licenceUrl = const Value.absent(),
                Value<String> permittedUses = const Value.absent(),
                Value<String> attribution = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourceCompanion(
                sourceId: sourceId,
                provider: provider,
                edition: edition,
                sha256: sha256,
                retrievalUrl: retrievalUrl,
                retrievedAt: retrievedAt,
                licence: licence,
                licenceUrl: licenceUrl,
                permittedUses: permittedUses,
                attribution: attribution,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String provider,
                required String edition,
                required String sha256,
                required String retrievalUrl,
                required String retrievedAt,
                required String licence,
                required String licenceUrl,
                required String permittedUses,
                required String attribution,
                Value<int> rowid = const Value.absent(),
              }) => SourceCompanion.insert(
                sourceId: sourceId,
                provider: provider,
                edition: edition,
                sha256: sha256,
                retrievalUrl: retrievalUrl,
                retrievedAt: retrievedAt,
                licence: licence,
                licenceUrl: licenceUrl,
                permittedUses: permittedUses,
                attribution: attribution,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Source, SourceData>(table),
                  BaseReferences<_$TafsirPackDb, Source, SourceData>(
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

typedef $SourceProcessedTableManager =
    ProcessedTableManager<
      _$TafsirPackDb,
      Source,
      SourceData,
      $SourceFilterComposer,
      $SourceOrderingComposer,
      $SourceAnnotationComposer,
      $SourceCreateCompanionBuilder,
      $SourceUpdateCompanionBuilder,
      (SourceData, BaseReferences<_$TafsirPackDb, Source, SourceData>),
      SourceData,
      PrefetchHooks Function()
    >;
typedef $TafsirCreateCompanionBuilder = TafsirCompanion Function({
  required String tafsirId,
  required int startAyahId,
  required int endAyahId,
  required String textHtml,
  required String sourceId,
});
typedef $TafsirUpdateCompanionBuilder = TafsirCompanion Function({
  Value<String> tafsirId,
  Value<int> startAyahId,
  Value<int> endAyahId,
  Value<String> textHtml,
  Value<String> sourceId,
});

class $TafsirFilterComposer extends Composer<_$TafsirPackDb, Tafsir> {
  $TafsirFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  ColumnFilters<String> get textHtml => $composableBuilder(
    column: $table.textHtml,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TafsirOrderingComposer extends Composer<_$TafsirPackDb, Tafsir> {
  $TafsirOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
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

  ColumnOrderings<String> get textHtml => $composableBuilder(
    column: $table.textHtml,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TafsirAnnotationComposer extends Composer<_$TafsirPackDb, Tafsir> {
  $TafsirAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tafsirId =>
      $composableBuilder(column: $table.tafsirId, builder: (column) => column);

  GeneratedColumn<int> get startAyahId => $composableBuilder(
    column: $table.startAyahId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get endAyahId =>
      $composableBuilder(column: $table.endAyahId, builder: (column) => column);

  GeneratedColumn<String> get textHtml =>
      $composableBuilder(column: $table.textHtml, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $TafsirTableManager
    extends
        RootTableManager<
          _$TafsirPackDb,
          Tafsir,
          TafsirData,
          $TafsirFilterComposer,
          $TafsirOrderingComposer,
          $TafsirAnnotationComposer,
          $TafsirCreateCompanionBuilder,
          $TafsirUpdateCompanionBuilder,
          (TafsirData, BaseReferences<_$TafsirPackDb, Tafsir, TafsirData>),
          TafsirData,
          PrefetchHooks Function()
        > {
  $TafsirTableManager(_$TafsirPackDb db, Tafsir table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TafsirFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TafsirOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TafsirAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tafsirId = const Value.absent(),
                Value<int> startAyahId = const Value.absent(),
                Value<int> endAyahId = const Value.absent(),
                Value<String> textHtml = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => TafsirCompanion(
                tafsirId: tafsirId,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                textHtml: textHtml,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                required String tafsirId,
                required int startAyahId,
                required int endAyahId,
                required String textHtml,
                required String sourceId,
              }) => TafsirCompanion.insert(
                tafsirId: tafsirId,
                startAyahId: startAyahId,
                endAyahId: endAyahId,
                textHtml: textHtml,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tafsir, TafsirData>(table),
                  BaseReferences<_$TafsirPackDb, Tafsir, TafsirData>(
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

typedef $TafsirProcessedTableManager =
    ProcessedTableManager<
      _$TafsirPackDb,
      Tafsir,
      TafsirData,
      $TafsirFilterComposer,
      $TafsirOrderingComposer,
      $TafsirAnnotationComposer,
      $TafsirCreateCompanionBuilder,
      $TafsirUpdateCompanionBuilder,
      (TafsirData, BaseReferences<_$TafsirPackDb, Tafsir, TafsirData>),
      TafsirData,
      PrefetchHooks Function()
    >;

class $TafsirPackDbManager {
  final _$TafsirPackDb _db;
  $TafsirPackDbManager(this._db);
  $SourceTableManager get source => $SourceTableManager(_db, _db.source);
  $TafsirTableManager get tafsir => $TafsirTableManager(_db, _db.tafsir);
}
