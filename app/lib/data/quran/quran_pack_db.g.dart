// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quran_pack_db.dart';

// ignore_for_file: type=lint
class PackMeta extends Table with TableInfo<PackMeta, PackMetaData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PackMeta(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pack_meta';
  @override
  VerificationContext validateIntegrity(
    Insertable<PackMetaData> instance, {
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
  PackMetaData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PackMetaData(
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
  PackMeta createAlias(String alias) {
    return PackMeta(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class PackMetaData extends DataClass implements Insertable<PackMetaData> {
  final String key;
  final String value;
  const PackMetaData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  PackMetaCompanion toCompanion(bool nullToAbsent) {
    return PackMetaCompanion(key: Value(key), value: Value(value));
  }

  factory PackMetaData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PackMetaData(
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

  PackMetaData copyWith({String? key, String? value}) =>
      PackMetaData(key: key ?? this.key, value: value ?? this.value);
  PackMetaData copyWithCompanion(PackMetaCompanion data) {
    return PackMetaData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PackMetaData(')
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
      (other is PackMetaData &&
          other.key == this.key &&
          other.value == this.value);
}

class PackMetaCompanion extends UpdateCompanion<PackMetaData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const PackMetaCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackMetaCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<PackMetaData> custom({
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

  PackMetaCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return PackMetaCompanion(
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
    return (StringBuffer('PackMetaCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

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

class Surah extends Table with TableInfo<Surah, SurahData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Surah(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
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
  static const VerificationMeta _nameTranslitMeta = const VerificationMeta(
    'nameTranslit',
  );
  late final GeneratedColumn<String> nameTranslit = GeneratedColumn<String>(
    'name_translit',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _revelationPlaceMeta = const VerificationMeta(
    'revelationPlace',
  );
  late final GeneratedColumn<String> revelationPlace = GeneratedColumn<String>(
    'revelation_place',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _revelationOrderMeta = const VerificationMeta(
    'revelationOrder',
  );
  late final GeneratedColumn<int> revelationOrder = GeneratedColumn<int>(
    'revelation_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahCountMeta = const VerificationMeta(
    'ayahCount',
  );
  late final GeneratedColumn<int> ayahCount = GeneratedColumn<int>(
    'ayah_count',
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
    surah,
    nameAr,
    nameTranslit,
    nameEn,
    revelationPlace,
    revelationOrder,
    ayahCount,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surah';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurahData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_translit')) {
      context.handle(
        _nameTranslitMeta,
        nameTranslit.isAcceptableOrUnknown(
          data['name_translit']!,
          _nameTranslitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nameTranslitMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('revelation_place')) {
      context.handle(
        _revelationPlaceMeta,
        revelationPlace.isAcceptableOrUnknown(
          data['revelation_place']!,
          _revelationPlaceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revelationPlaceMeta);
    }
    if (data.containsKey('revelation_order')) {
      context.handle(
        _revelationOrderMeta,
        revelationOrder.isAcceptableOrUnknown(
          data['revelation_order']!,
          _revelationOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revelationOrderMeta);
    }
    if (data.containsKey('ayah_count')) {
      context.handle(
        _ayahCountMeta,
        ayahCount.isAcceptableOrUnknown(data['ayah_count']!, _ayahCountMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahCountMeta);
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
  Set<GeneratedColumn> get $primaryKey => {surah};
  @override
  SurahData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurahData(
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      nameTranslit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_translit'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      revelationPlace: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}revelation_place'],
      )!,
      revelationOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revelation_order'],
      )!,
      ayahCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_count'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Surah createAlias(String alias) {
    return Surah(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SurahData extends DataClass implements Insertable<SurahData> {
  final int surah;
  final String nameAr;
  final String nameTranslit;
  final String nameEn;
  final String revelationPlace;
  final int revelationOrder;
  final int ayahCount;
  final String sourceId;
  const SurahData({
    required this.surah,
    required this.nameAr,
    required this.nameTranslit,
    required this.nameEn,
    required this.revelationPlace,
    required this.revelationOrder,
    required this.ayahCount,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['surah'] = Variable<int>(surah);
    map['name_ar'] = Variable<String>(nameAr);
    map['name_translit'] = Variable<String>(nameTranslit);
    map['name_en'] = Variable<String>(nameEn);
    map['revelation_place'] = Variable<String>(revelationPlace);
    map['revelation_order'] = Variable<int>(revelationOrder);
    map['ayah_count'] = Variable<int>(ayahCount);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  SurahCompanion toCompanion(bool nullToAbsent) {
    return SurahCompanion(
      surah: Value(surah),
      nameAr: Value(nameAr),
      nameTranslit: Value(nameTranslit),
      nameEn: Value(nameEn),
      revelationPlace: Value(revelationPlace),
      revelationOrder: Value(revelationOrder),
      ayahCount: Value(ayahCount),
      sourceId: Value(sourceId),
    );
  }

  factory SurahData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurahData(
      surah: serializer.fromJson<int>(json['surah']),
      nameAr: serializer.fromJson<String>(json['name_ar']),
      nameTranslit: serializer.fromJson<String>(json['name_translit']),
      nameEn: serializer.fromJson<String>(json['name_en']),
      revelationPlace: serializer.fromJson<String>(json['revelation_place']),
      revelationOrder: serializer.fromJson<int>(json['revelation_order']),
      ayahCount: serializer.fromJson<int>(json['ayah_count']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'surah': serializer.toJson<int>(surah),
      'name_ar': serializer.toJson<String>(nameAr),
      'name_translit': serializer.toJson<String>(nameTranslit),
      'name_en': serializer.toJson<String>(nameEn),
      'revelation_place': serializer.toJson<String>(revelationPlace),
      'revelation_order': serializer.toJson<int>(revelationOrder),
      'ayah_count': serializer.toJson<int>(ayahCount),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  SurahData copyWith({
    int? surah,
    String? nameAr,
    String? nameTranslit,
    String? nameEn,
    String? revelationPlace,
    int? revelationOrder,
    int? ayahCount,
    String? sourceId,
  }) => SurahData(
    surah: surah ?? this.surah,
    nameAr: nameAr ?? this.nameAr,
    nameTranslit: nameTranslit ?? this.nameTranslit,
    nameEn: nameEn ?? this.nameEn,
    revelationPlace: revelationPlace ?? this.revelationPlace,
    revelationOrder: revelationOrder ?? this.revelationOrder,
    ayahCount: ayahCount ?? this.ayahCount,
    sourceId: sourceId ?? this.sourceId,
  );
  SurahData copyWithCompanion(SurahCompanion data) {
    return SurahData(
      surah: data.surah.present ? data.surah.value : this.surah,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameTranslit: data.nameTranslit.present
          ? data.nameTranslit.value
          : this.nameTranslit,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      revelationPlace: data.revelationPlace.present
          ? data.revelationPlace.value
          : this.revelationPlace,
      revelationOrder: data.revelationOrder.present
          ? data.revelationOrder.value
          : this.revelationOrder,
      ayahCount: data.ayahCount.present ? data.ayahCount.value : this.ayahCount,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurahData(')
          ..write('surah: $surah, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameTranslit: $nameTranslit, ')
          ..write('nameEn: $nameEn, ')
          ..write('revelationPlace: $revelationPlace, ')
          ..write('revelationOrder: $revelationOrder, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    surah,
    nameAr,
    nameTranslit,
    nameEn,
    revelationPlace,
    revelationOrder,
    ayahCount,
    sourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurahData &&
          other.surah == this.surah &&
          other.nameAr == this.nameAr &&
          other.nameTranslit == this.nameTranslit &&
          other.nameEn == this.nameEn &&
          other.revelationPlace == this.revelationPlace &&
          other.revelationOrder == this.revelationOrder &&
          other.ayahCount == this.ayahCount &&
          other.sourceId == this.sourceId);
}

class SurahCompanion extends UpdateCompanion<SurahData> {
  final Value<int> surah;
  final Value<String> nameAr;
  final Value<String> nameTranslit;
  final Value<String> nameEn;
  final Value<String> revelationPlace;
  final Value<int> revelationOrder;
  final Value<int> ayahCount;
  final Value<String> sourceId;
  const SurahCompanion({
    this.surah = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameTranslit = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.revelationPlace = const Value.absent(),
    this.revelationOrder = const Value.absent(),
    this.ayahCount = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  SurahCompanion.insert({
    this.surah = const Value.absent(),
    required String nameAr,
    required String nameTranslit,
    required String nameEn,
    required String revelationPlace,
    required int revelationOrder,
    required int ayahCount,
    required String sourceId,
  }) : nameAr = Value(nameAr),
       nameTranslit = Value(nameTranslit),
       nameEn = Value(nameEn),
       revelationPlace = Value(revelationPlace),
       revelationOrder = Value(revelationOrder),
       ayahCount = Value(ayahCount),
       sourceId = Value(sourceId);
  static Insertable<SurahData> custom({
    Expression<int>? surah,
    Expression<String>? nameAr,
    Expression<String>? nameTranslit,
    Expression<String>? nameEn,
    Expression<String>? revelationPlace,
    Expression<int>? revelationOrder,
    Expression<int>? ayahCount,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (surah != null) 'surah': surah,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameTranslit != null) 'name_translit': nameTranslit,
      if (nameEn != null) 'name_en': nameEn,
      if (revelationPlace != null) 'revelation_place': revelationPlace,
      if (revelationOrder != null) 'revelation_order': revelationOrder,
      if (ayahCount != null) 'ayah_count': ayahCount,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  SurahCompanion copyWith({
    Value<int>? surah,
    Value<String>? nameAr,
    Value<String>? nameTranslit,
    Value<String>? nameEn,
    Value<String>? revelationPlace,
    Value<int>? revelationOrder,
    Value<int>? ayahCount,
    Value<String>? sourceId,
  }) {
    return SurahCompanion(
      surah: surah ?? this.surah,
      nameAr: nameAr ?? this.nameAr,
      nameTranslit: nameTranslit ?? this.nameTranslit,
      nameEn: nameEn ?? this.nameEn,
      revelationPlace: revelationPlace ?? this.revelationPlace,
      revelationOrder: revelationOrder ?? this.revelationOrder,
      ayahCount: ayahCount ?? this.ayahCount,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameTranslit.present) {
      map['name_translit'] = Variable<String>(nameTranslit.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (revelationPlace.present) {
      map['revelation_place'] = Variable<String>(revelationPlace.value);
    }
    if (revelationOrder.present) {
      map['revelation_order'] = Variable<int>(revelationOrder.value);
    }
    if (ayahCount.present) {
      map['ayah_count'] = Variable<int>(ayahCount.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurahCompanion(')
          ..write('surah: $surah, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameTranslit: $nameTranslit, ')
          ..write('nameEn: $nameEn, ')
          ..write('revelationPlace: $revelationPlace, ')
          ..write('revelationOrder: $revelationOrder, ')
          ..write('ayahCount: $ayahCount, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class Ayah extends Table with TableInfo<Ayah, AyahData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Ayah(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _surahMeta = const VerificationMeta('surah');
  late final GeneratedColumn<int> surah = GeneratedColumn<int>(
    'surah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahMeta = const VerificationMeta('ayah');
  late final GeneratedColumn<int> ayah = GeneratedColumn<int>(
    'ayah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _textUthmaniMeta = const VerificationMeta(
    'textUthmani',
  );
  late final GeneratedColumn<String> textUthmani = GeneratedColumn<String>(
    'text_uthmani',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bismillahMeta = const VerificationMeta(
    'bismillah',
  );
  late final GeneratedColumn<String> bismillah = GeneratedColumn<String>(
    'bismillah',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _juzMeta = const VerificationMeta('juz');
  late final GeneratedColumn<int> juz = GeneratedColumn<int>(
    'juz',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _hizbQuarterMeta = const VerificationMeta(
    'hizbQuarter',
  );
  late final GeneratedColumn<int> hizbQuarter = GeneratedColumn<int>(
    'hizb_quarter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _manzilMeta = const VerificationMeta('manzil');
  late final GeneratedColumn<int> manzil = GeneratedColumn<int>(
    'manzil',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _rukuMeta = const VerificationMeta('ruku');
  late final GeneratedColumn<int> ruku = GeneratedColumn<int>(
    'ruku',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _sajdahMeta = const VerificationMeta('sajdah');
  late final GeneratedColumn<String> sajdah = GeneratedColumn<String>(
    'sajdah',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  static const VerificationMeta _textSourceIdMeta = const VerificationMeta(
    'textSourceId',
  );
  late final GeneratedColumn<String> textSourceId = GeneratedColumn<String>(
    'text_source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _metaSourceIdMeta = const VerificationMeta(
    'metaSourceId',
  );
  late final GeneratedColumn<String> metaSourceId = GeneratedColumn<String>(
    'meta_source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    ayahId,
    surah,
    ayah,
    textUthmani,
    bismillah,
    juz,
    hizbQuarter,
    manzil,
    ruku,
    page,
    sajdah,
    textSourceId,
    metaSourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahData> instance, {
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
    if (data.containsKey('surah')) {
      context.handle(
        _surahMeta,
        surah.isAcceptableOrUnknown(data['surah']!, _surahMeta),
      );
    } else if (isInserting) {
      context.missing(_surahMeta);
    }
    if (data.containsKey('ayah')) {
      context.handle(
        _ayahMeta,
        ayah.isAcceptableOrUnknown(data['ayah']!, _ayahMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahMeta);
    }
    if (data.containsKey('text_uthmani')) {
      context.handle(
        _textUthmaniMeta,
        textUthmani.isAcceptableOrUnknown(
          data['text_uthmani']!,
          _textUthmaniMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textUthmaniMeta);
    }
    if (data.containsKey('bismillah')) {
      context.handle(
        _bismillahMeta,
        bismillah.isAcceptableOrUnknown(data['bismillah']!, _bismillahMeta),
      );
    }
    if (data.containsKey('juz')) {
      context.handle(
        _juzMeta,
        juz.isAcceptableOrUnknown(data['juz']!, _juzMeta),
      );
    } else if (isInserting) {
      context.missing(_juzMeta);
    }
    if (data.containsKey('hizb_quarter')) {
      context.handle(
        _hizbQuarterMeta,
        hizbQuarter.isAcceptableOrUnknown(
          data['hizb_quarter']!,
          _hizbQuarterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_hizbQuarterMeta);
    }
    if (data.containsKey('manzil')) {
      context.handle(
        _manzilMeta,
        manzil.isAcceptableOrUnknown(data['manzil']!, _manzilMeta),
      );
    } else if (isInserting) {
      context.missing(_manzilMeta);
    }
    if (data.containsKey('ruku')) {
      context.handle(
        _rukuMeta,
        ruku.isAcceptableOrUnknown(data['ruku']!, _rukuMeta),
      );
    } else if (isInserting) {
      context.missing(_rukuMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('sajdah')) {
      context.handle(
        _sajdahMeta,
        sajdah.isAcceptableOrUnknown(data['sajdah']!, _sajdahMeta),
      );
    }
    if (data.containsKey('text_source_id')) {
      context.handle(
        _textSourceIdMeta,
        textSourceId.isAcceptableOrUnknown(
          data['text_source_id']!,
          _textSourceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_textSourceIdMeta);
    }
    if (data.containsKey('meta_source_id')) {
      context.handle(
        _metaSourceIdMeta,
        metaSourceId.isAcceptableOrUnknown(
          data['meta_source_id']!,
          _metaSourceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_metaSourceIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ayahId};
  @override
  AyahData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahData(
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      surah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}surah'],
      )!,
      ayah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah'],
      )!,
      textUthmani: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_uthmani'],
      )!,
      bismillah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bismillah'],
      ),
      juz: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}juz'],
      )!,
      hizbQuarter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hizb_quarter'],
      )!,
      manzil: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}manzil'],
      )!,
      ruku: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ruku'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      sajdah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sajdah'],
      ),
      textSourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_source_id'],
      )!,
      metaSourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meta_source_id'],
      )!,
    );
  }

  @override
  Ayah createAlias(String alias) {
    return Ayah(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class AyahData extends DataClass implements Insertable<AyahData> {
  final int ayahId;
  final int surah;
  final int ayah;
  final String textUthmani;
  final String? bismillah;
  final int juz;
  final int hizbQuarter;
  final int manzil;
  final int ruku;
  final int page;
  final String? sajdah;
  final String textSourceId;
  final String metaSourceId;
  const AyahData({
    required this.ayahId,
    required this.surah,
    required this.ayah,
    required this.textUthmani,
    this.bismillah,
    required this.juz,
    required this.hizbQuarter,
    required this.manzil,
    required this.ruku,
    required this.page,
    this.sajdah,
    required this.textSourceId,
    required this.metaSourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ayah_id'] = Variable<int>(ayahId);
    map['surah'] = Variable<int>(surah);
    map['ayah'] = Variable<int>(ayah);
    map['text_uthmani'] = Variable<String>(textUthmani);
    if (!nullToAbsent || bismillah != null) {
      map['bismillah'] = Variable<String>(bismillah);
    }
    map['juz'] = Variable<int>(juz);
    map['hizb_quarter'] = Variable<int>(hizbQuarter);
    map['manzil'] = Variable<int>(manzil);
    map['ruku'] = Variable<int>(ruku);
    map['page'] = Variable<int>(page);
    if (!nullToAbsent || sajdah != null) {
      map['sajdah'] = Variable<String>(sajdah);
    }
    map['text_source_id'] = Variable<String>(textSourceId);
    map['meta_source_id'] = Variable<String>(metaSourceId);
    return map;
  }

  AyahCompanion toCompanion(bool nullToAbsent) {
    return AyahCompanion(
      ayahId: Value(ayahId),
      surah: Value(surah),
      ayah: Value(ayah),
      textUthmani: Value(textUthmani),
      bismillah: bismillah == null && nullToAbsent
          ? const Value.absent()
          : Value(bismillah),
      juz: Value(juz),
      hizbQuarter: Value(hizbQuarter),
      manzil: Value(manzil),
      ruku: Value(ruku),
      page: Value(page),
      sajdah: sajdah == null && nullToAbsent
          ? const Value.absent()
          : Value(sajdah),
      textSourceId: Value(textSourceId),
      metaSourceId: Value(metaSourceId),
    );
  }

  factory AyahData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahData(
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      surah: serializer.fromJson<int>(json['surah']),
      ayah: serializer.fromJson<int>(json['ayah']),
      textUthmani: serializer.fromJson<String>(json['text_uthmani']),
      bismillah: serializer.fromJson<String?>(json['bismillah']),
      juz: serializer.fromJson<int>(json['juz']),
      hizbQuarter: serializer.fromJson<int>(json['hizb_quarter']),
      manzil: serializer.fromJson<int>(json['manzil']),
      ruku: serializer.fromJson<int>(json['ruku']),
      page: serializer.fromJson<int>(json['page']),
      sajdah: serializer.fromJson<String?>(json['sajdah']),
      textSourceId: serializer.fromJson<String>(json['text_source_id']),
      metaSourceId: serializer.fromJson<String>(json['meta_source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ayah_id': serializer.toJson<int>(ayahId),
      'surah': serializer.toJson<int>(surah),
      'ayah': serializer.toJson<int>(ayah),
      'text_uthmani': serializer.toJson<String>(textUthmani),
      'bismillah': serializer.toJson<String?>(bismillah),
      'juz': serializer.toJson<int>(juz),
      'hizb_quarter': serializer.toJson<int>(hizbQuarter),
      'manzil': serializer.toJson<int>(manzil),
      'ruku': serializer.toJson<int>(ruku),
      'page': serializer.toJson<int>(page),
      'sajdah': serializer.toJson<String?>(sajdah),
      'text_source_id': serializer.toJson<String>(textSourceId),
      'meta_source_id': serializer.toJson<String>(metaSourceId),
    };
  }

  AyahData copyWith({
    int? ayahId,
    int? surah,
    int? ayah,
    String? textUthmani,
    Value<String?> bismillah = const Value.absent(),
    int? juz,
    int? hizbQuarter,
    int? manzil,
    int? ruku,
    int? page,
    Value<String?> sajdah = const Value.absent(),
    String? textSourceId,
    String? metaSourceId,
  }) => AyahData(
    ayahId: ayahId ?? this.ayahId,
    surah: surah ?? this.surah,
    ayah: ayah ?? this.ayah,
    textUthmani: textUthmani ?? this.textUthmani,
    bismillah: bismillah.present ? bismillah.value : this.bismillah,
    juz: juz ?? this.juz,
    hizbQuarter: hizbQuarter ?? this.hizbQuarter,
    manzil: manzil ?? this.manzil,
    ruku: ruku ?? this.ruku,
    page: page ?? this.page,
    sajdah: sajdah.present ? sajdah.value : this.sajdah,
    textSourceId: textSourceId ?? this.textSourceId,
    metaSourceId: metaSourceId ?? this.metaSourceId,
  );
  AyahData copyWithCompanion(AyahCompanion data) {
    return AyahData(
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      surah: data.surah.present ? data.surah.value : this.surah,
      ayah: data.ayah.present ? data.ayah.value : this.ayah,
      textUthmani: data.textUthmani.present
          ? data.textUthmani.value
          : this.textUthmani,
      bismillah: data.bismillah.present ? data.bismillah.value : this.bismillah,
      juz: data.juz.present ? data.juz.value : this.juz,
      hizbQuarter: data.hizbQuarter.present
          ? data.hizbQuarter.value
          : this.hizbQuarter,
      manzil: data.manzil.present ? data.manzil.value : this.manzil,
      ruku: data.ruku.present ? data.ruku.value : this.ruku,
      page: data.page.present ? data.page.value : this.page,
      sajdah: data.sajdah.present ? data.sajdah.value : this.sajdah,
      textSourceId: data.textSourceId.present
          ? data.textSourceId.value
          : this.textSourceId,
      metaSourceId: data.metaSourceId.present
          ? data.metaSourceId.value
          : this.metaSourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahData(')
          ..write('ayahId: $ayahId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('bismillah: $bismillah, ')
          ..write('juz: $juz, ')
          ..write('hizbQuarter: $hizbQuarter, ')
          ..write('manzil: $manzil, ')
          ..write('ruku: $ruku, ')
          ..write('page: $page, ')
          ..write('sajdah: $sajdah, ')
          ..write('textSourceId: $textSourceId, ')
          ..write('metaSourceId: $metaSourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ayahId,
    surah,
    ayah,
    textUthmani,
    bismillah,
    juz,
    hizbQuarter,
    manzil,
    ruku,
    page,
    sajdah,
    textSourceId,
    metaSourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahData &&
          other.ayahId == this.ayahId &&
          other.surah == this.surah &&
          other.ayah == this.ayah &&
          other.textUthmani == this.textUthmani &&
          other.bismillah == this.bismillah &&
          other.juz == this.juz &&
          other.hizbQuarter == this.hizbQuarter &&
          other.manzil == this.manzil &&
          other.ruku == this.ruku &&
          other.page == this.page &&
          other.sajdah == this.sajdah &&
          other.textSourceId == this.textSourceId &&
          other.metaSourceId == this.metaSourceId);
}

class AyahCompanion extends UpdateCompanion<AyahData> {
  final Value<int> ayahId;
  final Value<int> surah;
  final Value<int> ayah;
  final Value<String> textUthmani;
  final Value<String?> bismillah;
  final Value<int> juz;
  final Value<int> hizbQuarter;
  final Value<int> manzil;
  final Value<int> ruku;
  final Value<int> page;
  final Value<String?> sajdah;
  final Value<String> textSourceId;
  final Value<String> metaSourceId;
  const AyahCompanion({
    this.ayahId = const Value.absent(),
    this.surah = const Value.absent(),
    this.ayah = const Value.absent(),
    this.textUthmani = const Value.absent(),
    this.bismillah = const Value.absent(),
    this.juz = const Value.absent(),
    this.hizbQuarter = const Value.absent(),
    this.manzil = const Value.absent(),
    this.ruku = const Value.absent(),
    this.page = const Value.absent(),
    this.sajdah = const Value.absent(),
    this.textSourceId = const Value.absent(),
    this.metaSourceId = const Value.absent(),
  });
  AyahCompanion.insert({
    this.ayahId = const Value.absent(),
    required int surah,
    required int ayah,
    required String textUthmani,
    this.bismillah = const Value.absent(),
    required int juz,
    required int hizbQuarter,
    required int manzil,
    required int ruku,
    required int page,
    this.sajdah = const Value.absent(),
    required String textSourceId,
    required String metaSourceId,
  }) : surah = Value(surah),
       ayah = Value(ayah),
       textUthmani = Value(textUthmani),
       juz = Value(juz),
       hizbQuarter = Value(hizbQuarter),
       manzil = Value(manzil),
       ruku = Value(ruku),
       page = Value(page),
       textSourceId = Value(textSourceId),
       metaSourceId = Value(metaSourceId);
  static Insertable<AyahData> custom({
    Expression<int>? ayahId,
    Expression<int>? surah,
    Expression<int>? ayah,
    Expression<String>? textUthmani,
    Expression<String>? bismillah,
    Expression<int>? juz,
    Expression<int>? hizbQuarter,
    Expression<int>? manzil,
    Expression<int>? ruku,
    Expression<int>? page,
    Expression<String>? sajdah,
    Expression<String>? textSourceId,
    Expression<String>? metaSourceId,
  }) {
    return RawValuesInsertable({
      if (ayahId != null) 'ayah_id': ayahId,
      if (surah != null) 'surah': surah,
      if (ayah != null) 'ayah': ayah,
      if (textUthmani != null) 'text_uthmani': textUthmani,
      if (bismillah != null) 'bismillah': bismillah,
      if (juz != null) 'juz': juz,
      if (hizbQuarter != null) 'hizb_quarter': hizbQuarter,
      if (manzil != null) 'manzil': manzil,
      if (ruku != null) 'ruku': ruku,
      if (page != null) 'page': page,
      if (sajdah != null) 'sajdah': sajdah,
      if (textSourceId != null) 'text_source_id': textSourceId,
      if (metaSourceId != null) 'meta_source_id': metaSourceId,
    });
  }

  AyahCompanion copyWith({
    Value<int>? ayahId,
    Value<int>? surah,
    Value<int>? ayah,
    Value<String>? textUthmani,
    Value<String?>? bismillah,
    Value<int>? juz,
    Value<int>? hizbQuarter,
    Value<int>? manzil,
    Value<int>? ruku,
    Value<int>? page,
    Value<String?>? sajdah,
    Value<String>? textSourceId,
    Value<String>? metaSourceId,
  }) {
    return AyahCompanion(
      ayahId: ayahId ?? this.ayahId,
      surah: surah ?? this.surah,
      ayah: ayah ?? this.ayah,
      textUthmani: textUthmani ?? this.textUthmani,
      bismillah: bismillah ?? this.bismillah,
      juz: juz ?? this.juz,
      hizbQuarter: hizbQuarter ?? this.hizbQuarter,
      manzil: manzil ?? this.manzil,
      ruku: ruku ?? this.ruku,
      page: page ?? this.page,
      sajdah: sajdah ?? this.sajdah,
      textSourceId: textSourceId ?? this.textSourceId,
      metaSourceId: metaSourceId ?? this.metaSourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (surah.present) {
      map['surah'] = Variable<int>(surah.value);
    }
    if (ayah.present) {
      map['ayah'] = Variable<int>(ayah.value);
    }
    if (textUthmani.present) {
      map['text_uthmani'] = Variable<String>(textUthmani.value);
    }
    if (bismillah.present) {
      map['bismillah'] = Variable<String>(bismillah.value);
    }
    if (juz.present) {
      map['juz'] = Variable<int>(juz.value);
    }
    if (hizbQuarter.present) {
      map['hizb_quarter'] = Variable<int>(hizbQuarter.value);
    }
    if (manzil.present) {
      map['manzil'] = Variable<int>(manzil.value);
    }
    if (ruku.present) {
      map['ruku'] = Variable<int>(ruku.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (sajdah.present) {
      map['sajdah'] = Variable<String>(sajdah.value);
    }
    if (textSourceId.present) {
      map['text_source_id'] = Variable<String>(textSourceId.value);
    }
    if (metaSourceId.present) {
      map['meta_source_id'] = Variable<String>(metaSourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahCompanion(')
          ..write('ayahId: $ayahId, ')
          ..write('surah: $surah, ')
          ..write('ayah: $ayah, ')
          ..write('textUthmani: $textUthmani, ')
          ..write('bismillah: $bismillah, ')
          ..write('juz: $juz, ')
          ..write('hizbQuarter: $hizbQuarter, ')
          ..write('manzil: $manzil, ')
          ..write('ruku: $ruku, ')
          ..write('page: $page, ')
          ..write('sajdah: $sajdah, ')
          ..write('textSourceId: $textSourceId, ')
          ..write('metaSourceId: $metaSourceId')
          ..write(')'))
        .toString();
  }
}

class Translation extends Table with TableInfo<Translation, TranslationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Translation(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _translationIdMeta = const VerificationMeta(
    'translationId',
  );
  late final GeneratedColumn<String> translationId = GeneratedColumn<String>(
    'translation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _textRawMeta = const VerificationMeta(
    'textRaw',
  );
  late final GeneratedColumn<String> textRaw = GeneratedColumn<String>(
    'text_raw',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _textPlainMeta = const VerificationMeta(
    'textPlain',
  );
  late final GeneratedColumn<String> textPlain = GeneratedColumn<String>(
    'text_plain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _footnotesMeta = const VerificationMeta(
    'footnotes',
  );
  late final GeneratedColumn<String> footnotes = GeneratedColumn<String>(
    'footnotes',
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
    translationId,
    ayahId,
    textRaw,
    textPlain,
    footnotes,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'translation';
  @override
  VerificationContext validateIntegrity(
    Insertable<TranslationData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('translation_id')) {
      context.handle(
        _translationIdMeta,
        translationId.isAcceptableOrUnknown(
          data['translation_id']!,
          _translationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('text_raw')) {
      context.handle(
        _textRawMeta,
        textRaw.isAcceptableOrUnknown(data['text_raw']!, _textRawMeta),
      );
    } else if (isInserting) {
      context.missing(_textRawMeta);
    }
    if (data.containsKey('text_plain')) {
      context.handle(
        _textPlainMeta,
        textPlain.isAcceptableOrUnknown(data['text_plain']!, _textPlainMeta),
      );
    } else if (isInserting) {
      context.missing(_textPlainMeta);
    }
    if (data.containsKey('footnotes')) {
      context.handle(
        _footnotesMeta,
        footnotes.isAcceptableOrUnknown(data['footnotes']!, _footnotesMeta),
      );
    } else if (isInserting) {
      context.missing(_footnotesMeta);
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
  Set<GeneratedColumn> get $primaryKey => {translationId, ayahId};
  @override
  TranslationData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TranslationData(
      translationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      textRaw: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_raw'],
      )!,
      textPlain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_plain'],
      )!,
      footnotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}footnotes'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Translation createAlias(String alias) {
    return Translation(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(translation_id, ayah_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TranslationData extends DataClass implements Insertable<TranslationData> {
  final String translationId;
  final int ayahId;
  final String textRaw;
  final String textPlain;
  final String footnotes;
  final String sourceId;
  const TranslationData({
    required this.translationId,
    required this.ayahId,
    required this.textRaw,
    required this.textPlain,
    required this.footnotes,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['translation_id'] = Variable<String>(translationId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['text_raw'] = Variable<String>(textRaw);
    map['text_plain'] = Variable<String>(textPlain);
    map['footnotes'] = Variable<String>(footnotes);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  TranslationCompanion toCompanion(bool nullToAbsent) {
    return TranslationCompanion(
      translationId: Value(translationId),
      ayahId: Value(ayahId),
      textRaw: Value(textRaw),
      textPlain: Value(textPlain),
      footnotes: Value(footnotes),
      sourceId: Value(sourceId),
    );
  }

  factory TranslationData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TranslationData(
      translationId: serializer.fromJson<String>(json['translation_id']),
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      textRaw: serializer.fromJson<String>(json['text_raw']),
      textPlain: serializer.fromJson<String>(json['text_plain']),
      footnotes: serializer.fromJson<String>(json['footnotes']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'translation_id': serializer.toJson<String>(translationId),
      'ayah_id': serializer.toJson<int>(ayahId),
      'text_raw': serializer.toJson<String>(textRaw),
      'text_plain': serializer.toJson<String>(textPlain),
      'footnotes': serializer.toJson<String>(footnotes),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  TranslationData copyWith({
    String? translationId,
    int? ayahId,
    String? textRaw,
    String? textPlain,
    String? footnotes,
    String? sourceId,
  }) => TranslationData(
    translationId: translationId ?? this.translationId,
    ayahId: ayahId ?? this.ayahId,
    textRaw: textRaw ?? this.textRaw,
    textPlain: textPlain ?? this.textPlain,
    footnotes: footnotes ?? this.footnotes,
    sourceId: sourceId ?? this.sourceId,
  );
  TranslationData copyWithCompanion(TranslationCompanion data) {
    return TranslationData(
      translationId: data.translationId.present
          ? data.translationId.value
          : this.translationId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      textRaw: data.textRaw.present ? data.textRaw.value : this.textRaw,
      textPlain: data.textPlain.present ? data.textPlain.value : this.textPlain,
      footnotes: data.footnotes.present ? data.footnotes.value : this.footnotes,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TranslationData(')
          ..write('translationId: $translationId, ')
          ..write('ayahId: $ayahId, ')
          ..write('textRaw: $textRaw, ')
          ..write('textPlain: $textPlain, ')
          ..write('footnotes: $footnotes, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    translationId,
    ayahId,
    textRaw,
    textPlain,
    footnotes,
    sourceId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TranslationData &&
          other.translationId == this.translationId &&
          other.ayahId == this.ayahId &&
          other.textRaw == this.textRaw &&
          other.textPlain == this.textPlain &&
          other.footnotes == this.footnotes &&
          other.sourceId == this.sourceId);
}

class TranslationCompanion extends UpdateCompanion<TranslationData> {
  final Value<String> translationId;
  final Value<int> ayahId;
  final Value<String> textRaw;
  final Value<String> textPlain;
  final Value<String> footnotes;
  final Value<String> sourceId;
  const TranslationCompanion({
    this.translationId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.textRaw = const Value.absent(),
    this.textPlain = const Value.absent(),
    this.footnotes = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  TranslationCompanion.insert({
    required String translationId,
    required int ayahId,
    required String textRaw,
    required String textPlain,
    required String footnotes,
    required String sourceId,
  }) : translationId = Value(translationId),
       ayahId = Value(ayahId),
       textRaw = Value(textRaw),
       textPlain = Value(textPlain),
       footnotes = Value(footnotes),
       sourceId = Value(sourceId);
  static Insertable<TranslationData> custom({
    Expression<String>? translationId,
    Expression<int>? ayahId,
    Expression<String>? textRaw,
    Expression<String>? textPlain,
    Expression<String>? footnotes,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (translationId != null) 'translation_id': translationId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (textRaw != null) 'text_raw': textRaw,
      if (textPlain != null) 'text_plain': textPlain,
      if (footnotes != null) 'footnotes': footnotes,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  TranslationCompanion copyWith({
    Value<String>? translationId,
    Value<int>? ayahId,
    Value<String>? textRaw,
    Value<String>? textPlain,
    Value<String>? footnotes,
    Value<String>? sourceId,
  }) {
    return TranslationCompanion(
      translationId: translationId ?? this.translationId,
      ayahId: ayahId ?? this.ayahId,
      textRaw: textRaw ?? this.textRaw,
      textPlain: textPlain ?? this.textPlain,
      footnotes: footnotes ?? this.footnotes,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (translationId.present) {
      map['translation_id'] = Variable<String>(translationId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (textRaw.present) {
      map['text_raw'] = Variable<String>(textRaw.value);
    }
    if (textPlain.present) {
      map['text_plain'] = Variable<String>(textPlain.value);
    }
    if (footnotes.present) {
      map['footnotes'] = Variable<String>(footnotes.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TranslationCompanion(')
          ..write('translationId: $translationId, ')
          ..write('ayahId: $ayahId, ')
          ..write('textRaw: $textRaw, ')
          ..write('textPlain: $textPlain, ')
          ..write('footnotes: $footnotes, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class Recitation extends Table with TableInfo<Recitation, RecitationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Recitation(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _reciterIdMeta = const VerificationMeta(
    'reciterId',
  );
  late final GeneratedColumn<String> reciterId = GeneratedColumn<String>(
    'reciter_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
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
    reciterId,
    ayahId,
    url,
    durationMs,
    sourceId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recitation';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecitationData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('reciter_id')) {
      context.handle(
        _reciterIdMeta,
        reciterId.isAcceptableOrUnknown(data['reciter_id']!, _reciterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reciterIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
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
  Set<GeneratedColumn> get $primaryKey => {reciterId, ayahId};
  @override
  RecitationData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecitationData(
      reciterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reciter_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Recitation createAlias(String alias) {
    return Recitation(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(reciter_id, ayah_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class RecitationData extends DataClass implements Insertable<RecitationData> {
  final String reciterId;
  final int ayahId;
  final String url;
  final int durationMs;
  final String sourceId;
  const RecitationData({
    required this.reciterId,
    required this.ayahId,
    required this.url,
    required this.durationMs,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['reciter_id'] = Variable<String>(reciterId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['url'] = Variable<String>(url);
    map['duration_ms'] = Variable<int>(durationMs);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  RecitationCompanion toCompanion(bool nullToAbsent) {
    return RecitationCompanion(
      reciterId: Value(reciterId),
      ayahId: Value(ayahId),
      url: Value(url),
      durationMs: Value(durationMs),
      sourceId: Value(sourceId),
    );
  }

  factory RecitationData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecitationData(
      reciterId: serializer.fromJson<String>(json['reciter_id']),
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      url: serializer.fromJson<String>(json['url']),
      durationMs: serializer.fromJson<int>(json['duration_ms']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'reciter_id': serializer.toJson<String>(reciterId),
      'ayah_id': serializer.toJson<int>(ayahId),
      'url': serializer.toJson<String>(url),
      'duration_ms': serializer.toJson<int>(durationMs),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  RecitationData copyWith({
    String? reciterId,
    int? ayahId,
    String? url,
    int? durationMs,
    String? sourceId,
  }) => RecitationData(
    reciterId: reciterId ?? this.reciterId,
    ayahId: ayahId ?? this.ayahId,
    url: url ?? this.url,
    durationMs: durationMs ?? this.durationMs,
    sourceId: sourceId ?? this.sourceId,
  );
  RecitationData copyWithCompanion(RecitationCompanion data) {
    return RecitationData(
      reciterId: data.reciterId.present ? data.reciterId.value : this.reciterId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      url: data.url.present ? data.url.value : this.url,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecitationData(')
          ..write('reciterId: $reciterId, ')
          ..write('ayahId: $ayahId, ')
          ..write('url: $url, ')
          ..write('durationMs: $durationMs, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(reciterId, ayahId, url, durationMs, sourceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecitationData &&
          other.reciterId == this.reciterId &&
          other.ayahId == this.ayahId &&
          other.url == this.url &&
          other.durationMs == this.durationMs &&
          other.sourceId == this.sourceId);
}

class RecitationCompanion extends UpdateCompanion<RecitationData> {
  final Value<String> reciterId;
  final Value<int> ayahId;
  final Value<String> url;
  final Value<int> durationMs;
  final Value<String> sourceId;
  const RecitationCompanion({
    this.reciterId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.url = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  RecitationCompanion.insert({
    required String reciterId,
    required int ayahId,
    required String url,
    required int durationMs,
    required String sourceId,
  }) : reciterId = Value(reciterId),
       ayahId = Value(ayahId),
       url = Value(url),
       durationMs = Value(durationMs),
       sourceId = Value(sourceId);
  static Insertable<RecitationData> custom({
    Expression<String>? reciterId,
    Expression<int>? ayahId,
    Expression<String>? url,
    Expression<int>? durationMs,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (reciterId != null) 'reciter_id': reciterId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (url != null) 'url': url,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  RecitationCompanion copyWith({
    Value<String>? reciterId,
    Value<int>? ayahId,
    Value<String>? url,
    Value<int>? durationMs,
    Value<String>? sourceId,
  }) {
    return RecitationCompanion(
      reciterId: reciterId ?? this.reciterId,
      ayahId: ayahId ?? this.ayahId,
      url: url ?? this.url,
      durationMs: durationMs ?? this.durationMs,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (reciterId.present) {
      map['reciter_id'] = Variable<String>(reciterId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecitationCompanion(')
          ..write('reciterId: $reciterId, ')
          ..write('ayahId: $ayahId, ')
          ..write('url: $url, ')
          ..write('durationMs: $durationMs, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class Transliteration extends Table
    with TableInfo<Transliteration, TransliterationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Transliteration(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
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
  List<GeneratedColumn> get $columns => [ayahId, text$, sourceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transliteration';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransliterationData> instance, {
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
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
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
  Set<GeneratedColumn> get $primaryKey => {ayahId};
  @override
  TransliterationData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransliterationData(
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Transliteration createAlias(String alias) {
    return Transliteration(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TransliterationData extends DataClass
    implements Insertable<TransliterationData> {
  final int ayahId;
  final String text$;
  final String sourceId;
  const TransliterationData({
    required this.ayahId,
    required this.text$,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ayah_id'] = Variable<int>(ayahId);
    map['text'] = Variable<String>(text$);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  TransliterationCompanion toCompanion(bool nullToAbsent) {
    return TransliterationCompanion(
      ayahId: Value(ayahId),
      text$: Value(text$),
      sourceId: Value(sourceId),
    );
  }

  factory TransliterationData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransliterationData(
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      text$: serializer.fromJson<String>(json['text']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ayah_id': serializer.toJson<int>(ayahId),
      'text': serializer.toJson<String>(text$),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  TransliterationData copyWith({
    int? ayahId,
    String? text$,
    String? sourceId,
  }) => TransliterationData(
    ayahId: ayahId ?? this.ayahId,
    text$: text$ ?? this.text$,
    sourceId: sourceId ?? this.sourceId,
  );
  TransliterationData copyWithCompanion(TransliterationCompanion data) {
    return TransliterationData(
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      text$: data.text$.present ? data.text$.value : this.text$,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransliterationData(')
          ..write('ayahId: $ayahId, ')
          ..write('text\$: ${text$}, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ayahId, text$, sourceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransliterationData &&
          other.ayahId == this.ayahId &&
          other.text$ == this.text$ &&
          other.sourceId == this.sourceId);
}

class TransliterationCompanion extends UpdateCompanion<TransliterationData> {
  final Value<int> ayahId;
  final Value<String> text$;
  final Value<String> sourceId;
  const TransliterationCompanion({
    this.ayahId = const Value.absent(),
    this.text$ = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  TransliterationCompanion.insert({
    this.ayahId = const Value.absent(),
    required String text$,
    required String sourceId,
  }) : text$ = Value(text$),
       sourceId = Value(sourceId);
  static Insertable<TransliterationData> custom({
    Expression<int>? ayahId,
    Expression<String>? text$,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (ayahId != null) 'ayah_id': ayahId,
      if (text$ != null) 'text': text$,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  TransliterationCompanion copyWith({
    Value<int>? ayahId,
    Value<String>? text$,
    Value<String>? sourceId,
  }) {
    return TransliterationCompanion(
      ayahId: ayahId ?? this.ayahId,
      text$: text$ ?? this.text$,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransliterationCompanion(')
          ..write('ayahId: $ayahId, ')
          ..write('text\$: ${text$}, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class WordTransliteration extends Table
    with TableInfo<WordTransliteration, WordTransliterationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  WordTransliteration(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [ayahId, position, text$];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'word_transliteration';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordTransliterationData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ayahId, position};
  @override
  WordTransliterationData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordTransliterationData(
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  WordTransliteration createAlias(String alias) {
    return WordTransliteration(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(ayah_id, position)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class WordTransliterationData extends DataClass
    implements Insertable<WordTransliterationData> {
  final int ayahId;
  final int position;
  final String text$;
  const WordTransliterationData({
    required this.ayahId,
    required this.position,
    required this.text$,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ayah_id'] = Variable<int>(ayahId);
    map['position'] = Variable<int>(position);
    map['text'] = Variable<String>(text$);
    return map;
  }

  WordTransliterationCompanion toCompanion(bool nullToAbsent) {
    return WordTransliterationCompanion(
      ayahId: Value(ayahId),
      position: Value(position),
      text$: Value(text$),
    );
  }

  factory WordTransliterationData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordTransliterationData(
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      position: serializer.fromJson<int>(json['position']),
      text$: serializer.fromJson<String>(json['text']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ayah_id': serializer.toJson<int>(ayahId),
      'position': serializer.toJson<int>(position),
      'text': serializer.toJson<String>(text$),
    };
  }

  WordTransliterationData copyWith({
    int? ayahId,
    int? position,
    String? text$,
  }) => WordTransliterationData(
    ayahId: ayahId ?? this.ayahId,
    position: position ?? this.position,
    text$: text$ ?? this.text$,
  );
  WordTransliterationData copyWithCompanion(WordTransliterationCompanion data) {
    return WordTransliterationData(
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      position: data.position.present ? data.position.value : this.position,
      text$: data.text$.present ? data.text$.value : this.text$,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordTransliterationData(')
          ..write('ayahId: $ayahId, ')
          ..write('position: $position, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ayahId, position, text$);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordTransliterationData &&
          other.ayahId == this.ayahId &&
          other.position == this.position &&
          other.text$ == this.text$);
}

class WordTransliterationCompanion
    extends UpdateCompanion<WordTransliterationData> {
  final Value<int> ayahId;
  final Value<int> position;
  final Value<String> text$;
  const WordTransliterationCompanion({
    this.ayahId = const Value.absent(),
    this.position = const Value.absent(),
    this.text$ = const Value.absent(),
  });
  WordTransliterationCompanion.insert({
    required int ayahId,
    required int position,
    required String text$,
  }) : ayahId = Value(ayahId),
       position = Value(position),
       text$ = Value(text$);
  static Insertable<WordTransliterationData> custom({
    Expression<int>? ayahId,
    Expression<int>? position,
    Expression<String>? text$,
  }) {
    return RawValuesInsertable({
      if (ayahId != null) 'ayah_id': ayahId,
      if (position != null) 'position': position,
      if (text$ != null) 'text': text$,
    });
  }

  WordTransliterationCompanion copyWith({
    Value<int>? ayahId,
    Value<int>? position,
    Value<String>? text$,
  }) {
    return WordTransliterationCompanion(
      ayahId: ayahId ?? this.ayahId,
      position: position ?? this.position,
      text$: text$ ?? this.text$,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordTransliterationCompanion(')
          ..write('ayahId: $ayahId, ')
          ..write('position: $position, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }
}

class TajweedRule extends Table with TableInfo<TajweedRule, TajweedRuleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TajweedRule(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  late final GeneratedColumn<int> ruleId = GeneratedColumn<int>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL PRIMARY KEY',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [ruleId, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tajweed_rule';
  @override
  VerificationContext validateIntegrity(
    Insertable<TajweedRuleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruleId};
  @override
  TajweedRuleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TajweedRuleData(
      ruleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rule_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  TajweedRule createAlias(String alias) {
    return TajweedRule(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class TajweedRuleData extends DataClass implements Insertable<TajweedRuleData> {
  final int ruleId;
  final String name;
  const TajweedRuleData({required this.ruleId, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['rule_id'] = Variable<int>(ruleId);
    map['name'] = Variable<String>(name);
    return map;
  }

  TajweedRuleCompanion toCompanion(bool nullToAbsent) {
    return TajweedRuleCompanion(ruleId: Value(ruleId), name: Value(name));
  }

  factory TajweedRuleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TajweedRuleData(
      ruleId: serializer.fromJson<int>(json['rule_id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rule_id': serializer.toJson<int>(ruleId),
      'name': serializer.toJson<String>(name),
    };
  }

  TajweedRuleData copyWith({int? ruleId, String? name}) =>
      TajweedRuleData(ruleId: ruleId ?? this.ruleId, name: name ?? this.name);
  TajweedRuleData copyWithCompanion(TajweedRuleCompanion data) {
    return TajweedRuleData(
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TajweedRuleData(')
          ..write('ruleId: $ruleId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(ruleId, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TajweedRuleData &&
          other.ruleId == this.ruleId &&
          other.name == this.name);
}

class TajweedRuleCompanion extends UpdateCompanion<TajweedRuleData> {
  final Value<int> ruleId;
  final Value<String> name;
  const TajweedRuleCompanion({
    this.ruleId = const Value.absent(),
    this.name = const Value.absent(),
  });
  TajweedRuleCompanion.insert({
    this.ruleId = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<TajweedRuleData> custom({
    Expression<int>? ruleId,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (ruleId != null) 'rule_id': ruleId,
      if (name != null) 'name': name,
    });
  }

  TajweedRuleCompanion copyWith({Value<int>? ruleId, Value<String>? name}) {
    return TajweedRuleCompanion(
      ruleId: ruleId ?? this.ruleId,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruleId.present) {
      map['rule_id'] = Variable<int>(ruleId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TajweedRuleCompanion(')
          ..write('ruleId: $ruleId, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class Tajweed extends Table with TableInfo<Tajweed, TajweedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tajweed(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scriptIdMeta = const VerificationMeta(
    'scriptId',
  );
  late final GeneratedColumn<String> scriptId = GeneratedColumn<String>(
    'script_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _spansMeta = const VerificationMeta('spans');
  late final GeneratedColumn<String> spans = GeneratedColumn<String>(
    'spans',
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
  List<GeneratedColumn> get $columns => [scriptId, ayahId, spans, sourceId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tajweed';
  @override
  VerificationContext validateIntegrity(
    Insertable<TajweedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('script_id')) {
      context.handle(
        _scriptIdMeta,
        scriptId.isAcceptableOrUnknown(data['script_id']!, _scriptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scriptIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('spans')) {
      context.handle(
        _spansMeta,
        spans.isAcceptableOrUnknown(data['spans']!, _spansMeta),
      );
    } else if (isInserting) {
      context.missing(_spansMeta);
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
  Set<GeneratedColumn> get $primaryKey => {scriptId, ayahId};
  @override
  TajweedData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TajweedData(
      scriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}script_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      spans: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spans'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
    );
  }

  @override
  Tajweed createAlias(String alias) {
    return Tajweed(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(script_id, ayah_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class TajweedData extends DataClass implements Insertable<TajweedData> {
  final String scriptId;
  final int ayahId;
  final String spans;
  final String sourceId;
  const TajweedData({
    required this.scriptId,
    required this.ayahId,
    required this.spans,
    required this.sourceId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['script_id'] = Variable<String>(scriptId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['spans'] = Variable<String>(spans);
    map['source_id'] = Variable<String>(sourceId);
    return map;
  }

  TajweedCompanion toCompanion(bool nullToAbsent) {
    return TajweedCompanion(
      scriptId: Value(scriptId),
      ayahId: Value(ayahId),
      spans: Value(spans),
      sourceId: Value(sourceId),
    );
  }

  factory TajweedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TajweedData(
      scriptId: serializer.fromJson<String>(json['script_id']),
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      spans: serializer.fromJson<String>(json['spans']),
      sourceId: serializer.fromJson<String>(json['source_id']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'script_id': serializer.toJson<String>(scriptId),
      'ayah_id': serializer.toJson<int>(ayahId),
      'spans': serializer.toJson<String>(spans),
      'source_id': serializer.toJson<String>(sourceId),
    };
  }

  TajweedData copyWith({
    String? scriptId,
    int? ayahId,
    String? spans,
    String? sourceId,
  }) => TajweedData(
    scriptId: scriptId ?? this.scriptId,
    ayahId: ayahId ?? this.ayahId,
    spans: spans ?? this.spans,
    sourceId: sourceId ?? this.sourceId,
  );
  TajweedData copyWithCompanion(TajweedCompanion data) {
    return TajweedData(
      scriptId: data.scriptId.present ? data.scriptId.value : this.scriptId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      spans: data.spans.present ? data.spans.value : this.spans,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TajweedData(')
          ..write('scriptId: $scriptId, ')
          ..write('ayahId: $ayahId, ')
          ..write('spans: $spans, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scriptId, ayahId, spans, sourceId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TajweedData &&
          other.scriptId == this.scriptId &&
          other.ayahId == this.ayahId &&
          other.spans == this.spans &&
          other.sourceId == this.sourceId);
}

class TajweedCompanion extends UpdateCompanion<TajweedData> {
  final Value<String> scriptId;
  final Value<int> ayahId;
  final Value<String> spans;
  final Value<String> sourceId;
  const TajweedCompanion({
    this.scriptId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.spans = const Value.absent(),
    this.sourceId = const Value.absent(),
  });
  TajweedCompanion.insert({
    required String scriptId,
    required int ayahId,
    required String spans,
    required String sourceId,
  }) : scriptId = Value(scriptId),
       ayahId = Value(ayahId),
       spans = Value(spans),
       sourceId = Value(sourceId);
  static Insertable<TajweedData> custom({
    Expression<String>? scriptId,
    Expression<int>? ayahId,
    Expression<String>? spans,
    Expression<String>? sourceId,
  }) {
    return RawValuesInsertable({
      if (scriptId != null) 'script_id': scriptId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (spans != null) 'spans': spans,
      if (sourceId != null) 'source_id': sourceId,
    });
  }

  TajweedCompanion copyWith({
    Value<String>? scriptId,
    Value<int>? ayahId,
    Value<String>? spans,
    Value<String>? sourceId,
  }) {
    return TajweedCompanion(
      scriptId: scriptId ?? this.scriptId,
      ayahId: ayahId ?? this.ayahId,
      spans: spans ?? this.spans,
      sourceId: sourceId ?? this.sourceId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scriptId.present) {
      map['script_id'] = Variable<String>(scriptId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (spans.present) {
      map['spans'] = Variable<String>(spans.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TajweedCompanion(')
          ..write('scriptId: $scriptId, ')
          ..write('ayahId: $ayahId, ')
          ..write('spans: $spans, ')
          ..write('sourceId: $sourceId')
          ..write(')'))
        .toString();
  }
}

class AyahText extends Table with TableInfo<AyahText, AyahTextData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  AyahText(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _scriptIdMeta = const VerificationMeta(
    'scriptId',
  );
  late final GeneratedColumn<String> scriptId = GeneratedColumn<String>(
    'script_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _bismillahMeta = const VerificationMeta(
    'bismillah',
  );
  late final GeneratedColumn<String> bismillah = GeneratedColumn<String>(
    'bismillah',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: '',
  );
  @override
  List<GeneratedColumn> get $columns => [scriptId, ayahId, text$, bismillah];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayah_text';
  @override
  VerificationContext validateIntegrity(
    Insertable<AyahTextData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('script_id')) {
      context.handle(
        _scriptIdMeta,
        scriptId.isAcceptableOrUnknown(data['script_id']!, _scriptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_scriptIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    if (data.containsKey('bismillah')) {
      context.handle(
        _bismillahMeta,
        bismillah.isAcceptableOrUnknown(data['bismillah']!, _bismillahMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {scriptId, ayahId};
  @override
  AyahTextData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AyahTextData(
      scriptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}script_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      bismillah: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bismillah'],
      ),
    );
  }

  @override
  AyahText createAlias(String alias) {
    return AyahText(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(script_id, ayah_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class AyahTextData extends DataClass implements Insertable<AyahTextData> {
  final String scriptId;
  final int ayahId;
  final String text$;
  final String? bismillah;
  const AyahTextData({
    required this.scriptId,
    required this.ayahId,
    required this.text$,
    this.bismillah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['script_id'] = Variable<String>(scriptId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['text'] = Variable<String>(text$);
    if (!nullToAbsent || bismillah != null) {
      map['bismillah'] = Variable<String>(bismillah);
    }
    return map;
  }

  AyahTextCompanion toCompanion(bool nullToAbsent) {
    return AyahTextCompanion(
      scriptId: Value(scriptId),
      ayahId: Value(ayahId),
      text$: Value(text$),
      bismillah: bismillah == null && nullToAbsent
          ? const Value.absent()
          : Value(bismillah),
    );
  }

  factory AyahTextData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AyahTextData(
      scriptId: serializer.fromJson<String>(json['script_id']),
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      text$: serializer.fromJson<String>(json['text']),
      bismillah: serializer.fromJson<String?>(json['bismillah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'script_id': serializer.toJson<String>(scriptId),
      'ayah_id': serializer.toJson<int>(ayahId),
      'text': serializer.toJson<String>(text$),
      'bismillah': serializer.toJson<String?>(bismillah),
    };
  }

  AyahTextData copyWith({
    String? scriptId,
    int? ayahId,
    String? text$,
    Value<String?> bismillah = const Value.absent(),
  }) => AyahTextData(
    scriptId: scriptId ?? this.scriptId,
    ayahId: ayahId ?? this.ayahId,
    text$: text$ ?? this.text$,
    bismillah: bismillah.present ? bismillah.value : this.bismillah,
  );
  AyahTextData copyWithCompanion(AyahTextCompanion data) {
    return AyahTextData(
      scriptId: data.scriptId.present ? data.scriptId.value : this.scriptId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      text$: data.text$.present ? data.text$.value : this.text$,
      bismillah: data.bismillah.present ? data.bismillah.value : this.bismillah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AyahTextData(')
          ..write('scriptId: $scriptId, ')
          ..write('ayahId: $ayahId, ')
          ..write('text\$: ${text$}, ')
          ..write('bismillah: $bismillah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(scriptId, ayahId, text$, bismillah);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AyahTextData &&
          other.scriptId == this.scriptId &&
          other.ayahId == this.ayahId &&
          other.text$ == this.text$ &&
          other.bismillah == this.bismillah);
}

class AyahTextCompanion extends UpdateCompanion<AyahTextData> {
  final Value<String> scriptId;
  final Value<int> ayahId;
  final Value<String> text$;
  final Value<String?> bismillah;
  const AyahTextCompanion({
    this.scriptId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.text$ = const Value.absent(),
    this.bismillah = const Value.absent(),
  });
  AyahTextCompanion.insert({
    required String scriptId,
    required int ayahId,
    required String text$,
    this.bismillah = const Value.absent(),
  }) : scriptId = Value(scriptId),
       ayahId = Value(ayahId),
       text$ = Value(text$);
  static Insertable<AyahTextData> custom({
    Expression<String>? scriptId,
    Expression<int>? ayahId,
    Expression<String>? text$,
    Expression<String>? bismillah,
  }) {
    return RawValuesInsertable({
      if (scriptId != null) 'script_id': scriptId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (text$ != null) 'text': text$,
      if (bismillah != null) 'bismillah': bismillah,
    });
  }

  AyahTextCompanion copyWith({
    Value<String>? scriptId,
    Value<int>? ayahId,
    Value<String>? text$,
    Value<String?>? bismillah,
  }) {
    return AyahTextCompanion(
      scriptId: scriptId ?? this.scriptId,
      ayahId: ayahId ?? this.ayahId,
      text$: text$ ?? this.text$,
      bismillah: bismillah ?? this.bismillah,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (scriptId.present) {
      map['script_id'] = Variable<String>(scriptId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (bismillah.present) {
      map['bismillah'] = Variable<String>(bismillah.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyahTextCompanion(')
          ..write('scriptId: $scriptId, ')
          ..write('ayahId: $ayahId, ')
          ..write('text\$: ${text$}, ')
          ..write('bismillah: $bismillah')
          ..write(')'))
        .toString();
  }
}

class MushafLine extends Table with TableInfo<MushafLine, MushafLineData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MushafLine(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mushafIdMeta = const VerificationMeta(
    'mushafId',
  );
  late final GeneratedColumn<String> mushafId = GeneratedColumn<String>(
    'mushaf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  late final GeneratedColumn<int> line = GeneratedColumn<int>(
    'line',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [mushafId, page, line, text$];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mushaf_line';
  @override
  VerificationContext validateIntegrity(
    Insertable<MushafLineData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mushaf_id')) {
      context.handle(
        _mushafIdMeta,
        mushafId.isAcceptableOrUnknown(data['mushaf_id']!, _mushafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mushafIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mushafId, page, line};
  @override
  MushafLineData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MushafLineData(
      mushafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mushaf_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
    );
  }

  @override
  MushafLine createAlias(String alias) {
    return MushafLine(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(mushaf_id, page, line)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class MushafLineData extends DataClass implements Insertable<MushafLineData> {
  final String mushafId;
  final int page;
  final int line;
  final String text$;
  const MushafLineData({
    required this.mushafId,
    required this.page,
    required this.line,
    required this.text$,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mushaf_id'] = Variable<String>(mushafId);
    map['page'] = Variable<int>(page);
    map['line'] = Variable<int>(line);
    map['text'] = Variable<String>(text$);
    return map;
  }

  MushafLineCompanion toCompanion(bool nullToAbsent) {
    return MushafLineCompanion(
      mushafId: Value(mushafId),
      page: Value(page),
      line: Value(line),
      text$: Value(text$),
    );
  }

  factory MushafLineData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MushafLineData(
      mushafId: serializer.fromJson<String>(json['mushaf_id']),
      page: serializer.fromJson<int>(json['page']),
      line: serializer.fromJson<int>(json['line']),
      text$: serializer.fromJson<String>(json['text']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mushaf_id': serializer.toJson<String>(mushafId),
      'page': serializer.toJson<int>(page),
      'line': serializer.toJson<int>(line),
      'text': serializer.toJson<String>(text$),
    };
  }

  MushafLineData copyWith({
    String? mushafId,
    int? page,
    int? line,
    String? text$,
  }) => MushafLineData(
    mushafId: mushafId ?? this.mushafId,
    page: page ?? this.page,
    line: line ?? this.line,
    text$: text$ ?? this.text$,
  );
  MushafLineData copyWithCompanion(MushafLineCompanion data) {
    return MushafLineData(
      mushafId: data.mushafId.present ? data.mushafId.value : this.mushafId,
      page: data.page.present ? data.page.value : this.page,
      line: data.line.present ? data.line.value : this.line,
      text$: data.text$.present ? data.text$.value : this.text$,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MushafLineData(')
          ..write('mushafId: $mushafId, ')
          ..write('page: $page, ')
          ..write('line: $line, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mushafId, page, line, text$);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MushafLineData &&
          other.mushafId == this.mushafId &&
          other.page == this.page &&
          other.line == this.line &&
          other.text$ == this.text$);
}

class MushafLineCompanion extends UpdateCompanion<MushafLineData> {
  final Value<String> mushafId;
  final Value<int> page;
  final Value<int> line;
  final Value<String> text$;
  const MushafLineCompanion({
    this.mushafId = const Value.absent(),
    this.page = const Value.absent(),
    this.line = const Value.absent(),
    this.text$ = const Value.absent(),
  });
  MushafLineCompanion.insert({
    required String mushafId,
    required int page,
    required int line,
    required String text$,
  }) : mushafId = Value(mushafId),
       page = Value(page),
       line = Value(line),
       text$ = Value(text$);
  static Insertable<MushafLineData> custom({
    Expression<String>? mushafId,
    Expression<int>? page,
    Expression<int>? line,
    Expression<String>? text$,
  }) {
    return RawValuesInsertable({
      if (mushafId != null) 'mushaf_id': mushafId,
      if (page != null) 'page': page,
      if (line != null) 'line': line,
      if (text$ != null) 'text': text$,
    });
  }

  MushafLineCompanion copyWith({
    Value<String>? mushafId,
    Value<int>? page,
    Value<int>? line,
    Value<String>? text$,
  }) {
    return MushafLineCompanion(
      mushafId: mushafId ?? this.mushafId,
      page: page ?? this.page,
      line: line ?? this.line,
      text$: text$ ?? this.text$,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mushafId.present) {
      map['mushaf_id'] = Variable<String>(mushafId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (line.present) {
      map['line'] = Variable<int>(line.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MushafLineCompanion(')
          ..write('mushafId: $mushafId, ')
          ..write('page: $page, ')
          ..write('line: $line, ')
          ..write('text\$: ${text$}')
          ..write(')'))
        .toString();
  }
}

class MushafAyah extends Table with TableInfo<MushafAyah, MushafAyahData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MushafAyah(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mushafIdMeta = const VerificationMeta(
    'mushafId',
  );
  late final GeneratedColumn<String> mushafId = GeneratedColumn<String>(
    'mushaf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  late final GeneratedColumn<int> line = GeneratedColumn<int>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [mushafId, ayahId, page, line];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mushaf_ayah';
  @override
  VerificationContext validateIntegrity(
    Insertable<MushafAyahData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mushaf_id')) {
      context.handle(
        _mushafIdMeta,
        mushafId.isAcceptableOrUnknown(data['mushaf_id']!, _mushafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mushafIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mushafId, ayahId};
  @override
  MushafAyahData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MushafAyahData(
      mushafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mushaf_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line'],
      )!,
    );
  }

  @override
  MushafAyah createAlias(String alias) {
    return MushafAyah(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(mushaf_id, ayah_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class MushafAyahData extends DataClass implements Insertable<MushafAyahData> {
  final String mushafId;
  final int ayahId;
  final int page;
  final int line;
  const MushafAyahData({
    required this.mushafId,
    required this.ayahId,
    required this.page,
    required this.line,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mushaf_id'] = Variable<String>(mushafId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['page'] = Variable<int>(page);
    map['line'] = Variable<int>(line);
    return map;
  }

  MushafAyahCompanion toCompanion(bool nullToAbsent) {
    return MushafAyahCompanion(
      mushafId: Value(mushafId),
      ayahId: Value(ayahId),
      page: Value(page),
      line: Value(line),
    );
  }

  factory MushafAyahData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MushafAyahData(
      mushafId: serializer.fromJson<String>(json['mushaf_id']),
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      page: serializer.fromJson<int>(json['page']),
      line: serializer.fromJson<int>(json['line']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mushaf_id': serializer.toJson<String>(mushafId),
      'ayah_id': serializer.toJson<int>(ayahId),
      'page': serializer.toJson<int>(page),
      'line': serializer.toJson<int>(line),
    };
  }

  MushafAyahData copyWith({
    String? mushafId,
    int? ayahId,
    int? page,
    int? line,
  }) => MushafAyahData(
    mushafId: mushafId ?? this.mushafId,
    ayahId: ayahId ?? this.ayahId,
    page: page ?? this.page,
    line: line ?? this.line,
  );
  MushafAyahData copyWithCompanion(MushafAyahCompanion data) {
    return MushafAyahData(
      mushafId: data.mushafId.present ? data.mushafId.value : this.mushafId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      page: data.page.present ? data.page.value : this.page,
      line: data.line.present ? data.line.value : this.line,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MushafAyahData(')
          ..write('mushafId: $mushafId, ')
          ..write('ayahId: $ayahId, ')
          ..write('page: $page, ')
          ..write('line: $line')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(mushafId, ayahId, page, line);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MushafAyahData &&
          other.mushafId == this.mushafId &&
          other.ayahId == this.ayahId &&
          other.page == this.page &&
          other.line == this.line);
}

class MushafAyahCompanion extends UpdateCompanion<MushafAyahData> {
  final Value<String> mushafId;
  final Value<int> ayahId;
  final Value<int> page;
  final Value<int> line;
  const MushafAyahCompanion({
    this.mushafId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.page = const Value.absent(),
    this.line = const Value.absent(),
  });
  MushafAyahCompanion.insert({
    required String mushafId,
    required int ayahId,
    required int page,
    required int line,
  }) : mushafId = Value(mushafId),
       ayahId = Value(ayahId),
       page = Value(page),
       line = Value(line);
  static Insertable<MushafAyahData> custom({
    Expression<String>? mushafId,
    Expression<int>? ayahId,
    Expression<int>? page,
    Expression<int>? line,
  }) {
    return RawValuesInsertable({
      if (mushafId != null) 'mushaf_id': mushafId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (page != null) 'page': page,
      if (line != null) 'line': line,
    });
  }

  MushafAyahCompanion copyWith({
    Value<String>? mushafId,
    Value<int>? ayahId,
    Value<int>? page,
    Value<int>? line,
  }) {
    return MushafAyahCompanion(
      mushafId: mushafId ?? this.mushafId,
      ayahId: ayahId ?? this.ayahId,
      page: page ?? this.page,
      line: line ?? this.line,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mushafId.present) {
      map['mushaf_id'] = Variable<String>(mushafId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (line.present) {
      map['line'] = Variable<int>(line.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MushafAyahCompanion(')
          ..write('mushafId: $mushafId, ')
          ..write('ayahId: $ayahId, ')
          ..write('page: $page, ')
          ..write('line: $line')
          ..write(')'))
        .toString();
  }
}

class MushafWord extends Table with TableInfo<MushafWord, MushafWordData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  MushafWord(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mushafIdMeta = const VerificationMeta(
    'mushafId',
  );
  late final GeneratedColumn<String> mushafId = GeneratedColumn<String>(
    'mushaf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _wordIdMeta = const VerificationMeta('wordId');
  late final GeneratedColumn<int> wordId = GeneratedColumn<int>(
    'word_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _ayahIdMeta = const VerificationMeta('ayahId');
  late final GeneratedColumn<int> ayahId = GeneratedColumn<int>(
    'ayah_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _charTypeMeta = const VerificationMeta(
    'charType',
  );
  late final GeneratedColumn<String> charType = GeneratedColumn<String>(
    'char_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _text$Meta = const VerificationMeta('text\$');
  late final GeneratedColumn<String> text$ = GeneratedColumn<String>(
    'text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _glyphMeta = const VerificationMeta('glyph');
  late final GeneratedColumn<String> glyph = GeneratedColumn<String>(
    'glyph',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _lineMeta = const VerificationMeta('line');
  late final GeneratedColumn<int> line = GeneratedColumn<int>(
    'line',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  static const VerificationMeta _positionInLineMeta = const VerificationMeta(
    'positionInLine',
  );
  late final GeneratedColumn<int> positionInLine = GeneratedColumn<int>(
    'position_in_line',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints: 'NOT NULL',
  );
  @override
  List<GeneratedColumn> get $columns => [
    mushafId,
    wordId,
    ayahId,
    position,
    charType,
    text$,
    glyph,
    page,
    line,
    positionInLine,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mushaf_word';
  @override
  VerificationContext validateIntegrity(
    Insertable<MushafWordData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mushaf_id')) {
      context.handle(
        _mushafIdMeta,
        mushafId.isAcceptableOrUnknown(data['mushaf_id']!, _mushafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mushafIdMeta);
    }
    if (data.containsKey('word_id')) {
      context.handle(
        _wordIdMeta,
        wordId.isAcceptableOrUnknown(data['word_id']!, _wordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wordIdMeta);
    }
    if (data.containsKey('ayah_id')) {
      context.handle(
        _ayahIdMeta,
        ayahId.isAcceptableOrUnknown(data['ayah_id']!, _ayahIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ayahIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('char_type')) {
      context.handle(
        _charTypeMeta,
        charType.isAcceptableOrUnknown(data['char_type']!, _charTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_charTypeMeta);
    }
    if (data.containsKey('text')) {
      context.handle(
        _text$Meta,
        text$.isAcceptableOrUnknown(data['text']!, _text$Meta),
      );
    } else if (isInserting) {
      context.missing(_text$Meta);
    }
    if (data.containsKey('glyph')) {
      context.handle(
        _glyphMeta,
        glyph.isAcceptableOrUnknown(data['glyph']!, _glyphMeta),
      );
    } else if (isInserting) {
      context.missing(_glyphMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('line')) {
      context.handle(
        _lineMeta,
        line.isAcceptableOrUnknown(data['line']!, _lineMeta),
      );
    } else if (isInserting) {
      context.missing(_lineMeta);
    }
    if (data.containsKey('position_in_line')) {
      context.handle(
        _positionInLineMeta,
        positionInLine.isAcceptableOrUnknown(
          data['position_in_line']!,
          _positionInLineMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_positionInLineMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {mushafId, wordId};
  @override
  MushafWordData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MushafWordData(
      mushafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mushaf_id'],
      )!,
      wordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_id'],
      )!,
      ayahId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ayah_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      charType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}char_type'],
      )!,
      text$: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text'],
      )!,
      glyph: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glyph'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      line: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}line'],
      )!,
      positionInLine: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_in_line'],
      )!,
    );
  }

  @override
  MushafWord createAlias(String alias) {
    return MushafWord(attachedDatabase, alias);
  }

  @override
  bool get withoutRowId => true;
  @override
  List<String> get customConstraints => const [
    'PRIMARY KEY(mushaf_id, word_id)',
  ];
  @override
  bool get dontWriteConstraints => true;
}

class MushafWordData extends DataClass implements Insertable<MushafWordData> {
  final String mushafId;
  final int wordId;
  final int ayahId;
  final int position;
  final String charType;
  final String text$;
  final String glyph;
  final int page;
  final int line;
  final int positionInLine;
  const MushafWordData({
    required this.mushafId,
    required this.wordId,
    required this.ayahId,
    required this.position,
    required this.charType,
    required this.text$,
    required this.glyph,
    required this.page,
    required this.line,
    required this.positionInLine,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mushaf_id'] = Variable<String>(mushafId);
    map['word_id'] = Variable<int>(wordId);
    map['ayah_id'] = Variable<int>(ayahId);
    map['position'] = Variable<int>(position);
    map['char_type'] = Variable<String>(charType);
    map['text'] = Variable<String>(text$);
    map['glyph'] = Variable<String>(glyph);
    map['page'] = Variable<int>(page);
    map['line'] = Variable<int>(line);
    map['position_in_line'] = Variable<int>(positionInLine);
    return map;
  }

  MushafWordCompanion toCompanion(bool nullToAbsent) {
    return MushafWordCompanion(
      mushafId: Value(mushafId),
      wordId: Value(wordId),
      ayahId: Value(ayahId),
      position: Value(position),
      charType: Value(charType),
      text$: Value(text$),
      glyph: Value(glyph),
      page: Value(page),
      line: Value(line),
      positionInLine: Value(positionInLine),
    );
  }

  factory MushafWordData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MushafWordData(
      mushafId: serializer.fromJson<String>(json['mushaf_id']),
      wordId: serializer.fromJson<int>(json['word_id']),
      ayahId: serializer.fromJson<int>(json['ayah_id']),
      position: serializer.fromJson<int>(json['position']),
      charType: serializer.fromJson<String>(json['char_type']),
      text$: serializer.fromJson<String>(json['text']),
      glyph: serializer.fromJson<String>(json['glyph']),
      page: serializer.fromJson<int>(json['page']),
      line: serializer.fromJson<int>(json['line']),
      positionInLine: serializer.fromJson<int>(json['position_in_line']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mushaf_id': serializer.toJson<String>(mushafId),
      'word_id': serializer.toJson<int>(wordId),
      'ayah_id': serializer.toJson<int>(ayahId),
      'position': serializer.toJson<int>(position),
      'char_type': serializer.toJson<String>(charType),
      'text': serializer.toJson<String>(text$),
      'glyph': serializer.toJson<String>(glyph),
      'page': serializer.toJson<int>(page),
      'line': serializer.toJson<int>(line),
      'position_in_line': serializer.toJson<int>(positionInLine),
    };
  }

  MushafWordData copyWith({
    String? mushafId,
    int? wordId,
    int? ayahId,
    int? position,
    String? charType,
    String? text$,
    String? glyph,
    int? page,
    int? line,
    int? positionInLine,
  }) => MushafWordData(
    mushafId: mushafId ?? this.mushafId,
    wordId: wordId ?? this.wordId,
    ayahId: ayahId ?? this.ayahId,
    position: position ?? this.position,
    charType: charType ?? this.charType,
    text$: text$ ?? this.text$,
    glyph: glyph ?? this.glyph,
    page: page ?? this.page,
    line: line ?? this.line,
    positionInLine: positionInLine ?? this.positionInLine,
  );
  MushafWordData copyWithCompanion(MushafWordCompanion data) {
    return MushafWordData(
      mushafId: data.mushafId.present ? data.mushafId.value : this.mushafId,
      wordId: data.wordId.present ? data.wordId.value : this.wordId,
      ayahId: data.ayahId.present ? data.ayahId.value : this.ayahId,
      position: data.position.present ? data.position.value : this.position,
      charType: data.charType.present ? data.charType.value : this.charType,
      text$: data.text$.present ? data.text$.value : this.text$,
      glyph: data.glyph.present ? data.glyph.value : this.glyph,
      page: data.page.present ? data.page.value : this.page,
      line: data.line.present ? data.line.value : this.line,
      positionInLine: data.positionInLine.present
          ? data.positionInLine.value
          : this.positionInLine,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MushafWordData(')
          ..write('mushafId: $mushafId, ')
          ..write('wordId: $wordId, ')
          ..write('ayahId: $ayahId, ')
          ..write('position: $position, ')
          ..write('charType: $charType, ')
          ..write('text\$: ${text$}, ')
          ..write('glyph: $glyph, ')
          ..write('page: $page, ')
          ..write('line: $line, ')
          ..write('positionInLine: $positionInLine')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    mushafId,
    wordId,
    ayahId,
    position,
    charType,
    text$,
    glyph,
    page,
    line,
    positionInLine,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MushafWordData &&
          other.mushafId == this.mushafId &&
          other.wordId == this.wordId &&
          other.ayahId == this.ayahId &&
          other.position == this.position &&
          other.charType == this.charType &&
          other.text$ == this.text$ &&
          other.glyph == this.glyph &&
          other.page == this.page &&
          other.line == this.line &&
          other.positionInLine == this.positionInLine);
}

class MushafWordCompanion extends UpdateCompanion<MushafWordData> {
  final Value<String> mushafId;
  final Value<int> wordId;
  final Value<int> ayahId;
  final Value<int> position;
  final Value<String> charType;
  final Value<String> text$;
  final Value<String> glyph;
  final Value<int> page;
  final Value<int> line;
  final Value<int> positionInLine;
  const MushafWordCompanion({
    this.mushafId = const Value.absent(),
    this.wordId = const Value.absent(),
    this.ayahId = const Value.absent(),
    this.position = const Value.absent(),
    this.charType = const Value.absent(),
    this.text$ = const Value.absent(),
    this.glyph = const Value.absent(),
    this.page = const Value.absent(),
    this.line = const Value.absent(),
    this.positionInLine = const Value.absent(),
  });
  MushafWordCompanion.insert({
    required String mushafId,
    required int wordId,
    required int ayahId,
    required int position,
    required String charType,
    required String text$,
    required String glyph,
    required int page,
    required int line,
    required int positionInLine,
  }) : mushafId = Value(mushafId),
       wordId = Value(wordId),
       ayahId = Value(ayahId),
       position = Value(position),
       charType = Value(charType),
       text$ = Value(text$),
       glyph = Value(glyph),
       page = Value(page),
       line = Value(line),
       positionInLine = Value(positionInLine);
  static Insertable<MushafWordData> custom({
    Expression<String>? mushafId,
    Expression<int>? wordId,
    Expression<int>? ayahId,
    Expression<int>? position,
    Expression<String>? charType,
    Expression<String>? text$,
    Expression<String>? glyph,
    Expression<int>? page,
    Expression<int>? line,
    Expression<int>? positionInLine,
  }) {
    return RawValuesInsertable({
      if (mushafId != null) 'mushaf_id': mushafId,
      if (wordId != null) 'word_id': wordId,
      if (ayahId != null) 'ayah_id': ayahId,
      if (position != null) 'position': position,
      if (charType != null) 'char_type': charType,
      if (text$ != null) 'text': text$,
      if (glyph != null) 'glyph': glyph,
      if (page != null) 'page': page,
      if (line != null) 'line': line,
      if (positionInLine != null) 'position_in_line': positionInLine,
    });
  }

  MushafWordCompanion copyWith({
    Value<String>? mushafId,
    Value<int>? wordId,
    Value<int>? ayahId,
    Value<int>? position,
    Value<String>? charType,
    Value<String>? text$,
    Value<String>? glyph,
    Value<int>? page,
    Value<int>? line,
    Value<int>? positionInLine,
  }) {
    return MushafWordCompanion(
      mushafId: mushafId ?? this.mushafId,
      wordId: wordId ?? this.wordId,
      ayahId: ayahId ?? this.ayahId,
      position: position ?? this.position,
      charType: charType ?? this.charType,
      text$: text$ ?? this.text$,
      glyph: glyph ?? this.glyph,
      page: page ?? this.page,
      line: line ?? this.line,
      positionInLine: positionInLine ?? this.positionInLine,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mushafId.present) {
      map['mushaf_id'] = Variable<String>(mushafId.value);
    }
    if (wordId.present) {
      map['word_id'] = Variable<int>(wordId.value);
    }
    if (ayahId.present) {
      map['ayah_id'] = Variable<int>(ayahId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (charType.present) {
      map['char_type'] = Variable<String>(charType.value);
    }
    if (text$.present) {
      map['text'] = Variable<String>(text$.value);
    }
    if (glyph.present) {
      map['glyph'] = Variable<String>(glyph.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (line.present) {
      map['line'] = Variable<int>(line.value);
    }
    if (positionInLine.present) {
      map['position_in_line'] = Variable<int>(positionInLine.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MushafWordCompanion(')
          ..write('mushafId: $mushafId, ')
          ..write('wordId: $wordId, ')
          ..write('ayahId: $ayahId, ')
          ..write('position: $position, ')
          ..write('charType: $charType, ')
          ..write('text\$: ${text$}, ')
          ..write('glyph: $glyph, ')
          ..write('page: $page, ')
          ..write('line: $line, ')
          ..write('positionInLine: $positionInLine')
          ..write(')'))
        .toString();
  }
}

abstract class _$QuranPackDb extends GeneratedDatabase {
  _$QuranPackDb(QueryExecutor e) : super(e);
  $QuranPackDbManager get managers => $QuranPackDbManager(this);
  late final PackMeta packMeta = PackMeta(this);
  late final Source source = Source(this);
  late final Surah surah = Surah(this);
  late final Ayah ayah = Ayah(this);
  late final Translation translation = Translation(this);
  late final Recitation recitation = Recitation(this);
  late final Transliteration transliteration = Transliteration(this);
  late final WordTransliteration wordTransliteration = WordTransliteration(
    this,
  );
  late final TajweedRule tajweedRule = TajweedRule(this);
  late final Tajweed tajweed = Tajweed(this);
  late final AyahText ayahText = AyahText(this);
  late final MushafLine mushafLine = MushafLine(this);
  late final MushafAyah mushafAyah = MushafAyah(this);
  late final MushafWord mushafWord = MushafWord(this);
  Selectable<TransliterationOfSurahResult> transliterationOfSurah(int surah) {
    return customSelect(
      'SELECT t.ayah_id, t.text FROM transliteration AS t JOIN ayah AS a ON a.ayah_id = t.ayah_id WHERE a.surah = ?1',
      variables: [Variable<int>(surah)],
      readsFrom: {this.transliteration, this.ayah},
    ).map(
      (QueryRow row) => TransliterationOfSurahResult(
        ayahId: row.read<int>('ayah_id'),
        text: row.read<String>('text'),
      ),
    );
  }

  Selectable<SurahData> surahs() {
    return customSelect(
      'SELECT * FROM surah ORDER BY surah',
      variables: [],
      readsFrom: {this.surah},
    ).asyncMap(this.surah.mapFromRow);
  }

  Selectable<AyatOfSurahResult> ayatOfSurah(String translation, int surah) {
    return customSelect(
      'SELECT"a"."ayah_id" AS "nested_0.ayah_id", "a"."surah" AS "nested_0.surah", "a"."ayah" AS "nested_0.ayah", "a"."text_uthmani" AS "nested_0.text_uthmani", "a"."bismillah" AS "nested_0.bismillah", "a"."juz" AS "nested_0.juz", "a"."hizb_quarter" AS "nested_0.hizb_quarter", "a"."manzil" AS "nested_0.manzil", "a"."ruku" AS "nested_0.ruku", "a"."page" AS "nested_0.page", "a"."sajdah" AS "nested_0.sajdah", "a"."text_source_id" AS "nested_0.text_source_id", "a"."meta_source_id" AS "nested_0.meta_source_id", t.text_plain AS translation FROM ayah AS a LEFT JOIN translation AS t ON t.ayah_id = a.ayah_id AND t.translation_id = ?1 WHERE a.surah = ?2 ORDER BY a.ayah',
      variables: [Variable<String>(translation), Variable<int>(surah)],
      readsFrom: {this.translation, this.ayah},
    ).asyncMap(
      (QueryRow row) async => AyatOfSurahResult(
        a: await this.ayah.mapFromRow(row, tablePrefix: 'nested_0'),
        translation: row.readNullable<String>('translation'),
      ),
    );
  }

  Selectable<TajweedRuleData> tajweedRules() {
    return customSelect(
      'SELECT * FROM tajweed_rule',
      variables: [],
      readsFrom: {this.tajweedRule},
    ).asyncMap(this.tajweedRule.mapFromRow);
  }

  Selectable<TajweedOfSurahResult> tajweedOfSurah(String script, int surah) {
    return customSelect(
      'SELECT j.ayah_id, j.spans FROM tajweed AS j JOIN ayah AS a ON a.ayah_id = j.ayah_id WHERE j.script_id = ?1 AND a.surah = ?2',
      variables: [Variable<String>(script), Variable<int>(surah)],
      readsFrom: {this.tajweed, this.ayah},
    ).map(
      (QueryRow row) => TajweedOfSurahResult(
        ayahId: row.read<int>('ayah_id'),
        spans: row.read<String>('spans'),
      ),
    );
  }

  Selectable<ScriptTextsResult> scriptTexts(String script) {
    return customSelect(
      'SELECT ayah_id, text FROM ayah_text WHERE script_id = ?1',
      variables: [Variable<String>(script)],
      readsFrom: {this.ayahText},
    ).map(
      (QueryRow row) => ScriptTextsResult(
        ayahId: row.read<int>('ayah_id'),
        text: row.read<String>('text'),
      ),
    );
  }

  Selectable<AyahData> ayahRef(int id) {
    return customSelect(
      'SELECT * FROM ayah WHERE ayah_id = ?1',
      variables: [Variable<int>(id)],
      readsFrom: {this.ayah},
    ).asyncMap(this.ayah.mapFromRow);
  }

  Selectable<AyahData> ayahAt(int surah, int ayah) {
    return customSelect(
      'SELECT * FROM ayah WHERE surah = ?1 AND ayah = ?2',
      variables: [Variable<int>(surah), Variable<int>(ayah)],
      readsFrom: {this.ayah},
    ).asyncMap(this.ayah.mapFromRow);
  }

  Selectable<AyahData> juzStarts() {
    return customSelect(
      'SELECT * FROM ayah WHERE ayah_id IN (SELECT MIN(ayah_id) FROM ayah GROUP BY juz) ORDER BY ayah_id',
      variables: [],
      readsFrom: {this.ayah},
    ).asyncMap(this.ayah.mapFromRow);
  }

  Selectable<AyahData> pageStarts() {
    return customSelect(
      'SELECT * FROM ayah WHERE ayah_id IN (SELECT MIN(ayah_id) FROM ayah GROUP BY page) ORDER BY ayah_id',
      variables: [],
      readsFrom: {this.ayah},
    ).asyncMap(this.ayah.mapFromRow);
  }

  Selectable<RecitationsOfSurahResult> recitationsOfSurah(
    String reciter,
    int surah,
  ) {
    return customSelect(
      'SELECT r.ayah_id, r.url, r.duration_ms FROM recitation AS r JOIN ayah AS a ON a.ayah_id = r.ayah_id WHERE r.reciter_id = ?1 AND a.surah = ?2 ORDER BY a.ayah',
      variables: [Variable<String>(reciter), Variable<int>(surah)],
      readsFrom: {this.recitation, this.ayah},
    ).map(
      (QueryRow row) => RecitationsOfSurahResult(
        ayahId: row.read<int>('ayah_id'),
        url: row.read<String>('url'),
        durationMs: row.read<int>('duration_ms'),
      ),
    );
  }

  Selectable<String> mushafLines(int page) {
    return customSelect(
      'SELECT text FROM mushaf_line WHERE mushaf_id = \'dk-1441\' AND page = ?1 ORDER BY line',
      variables: [Variable<int>(page)],
      readsFrom: {this.mushafLine},
    ).map((QueryRow row) => row.read<String>('text'));
  }

  Selectable<AyahPagesOfSurahResult> ayahPagesOfSurah(int surah) {
    return customSelect(
      'SELECT a.surah, a.ayah, m.page, m.line FROM ayah AS a JOIN mushaf_ayah AS m ON m.ayah_id = a.ayah_id AND m.mushaf_id = \'dk-1441\' WHERE a.surah = ?1 OR(a.surah = ?1 + 1 AND a.ayah = 1)ORDER BY a.ayah_id',
      variables: [Variable<int>(surah)],
      readsFrom: {this.ayah, this.mushafAyah},
    ).map(
      (QueryRow row) => AyahPagesOfSurahResult(
        surah: row.read<int>('surah'),
        ayah: row.read<int>('ayah'),
        page: row.read<int>('page'),
        line: row.read<int>('line'),
      ),
    );
  }

  Selectable<int> mushafPageOf(int ayah) {
    return customSelect(
      'SELECT page FROM mushaf_ayah WHERE mushaf_id = \'dk-1441\' AND ayah_id = ?1',
      variables: [Variable<int>(ayah)],
      readsFrom: {this.mushafAyah},
    ).map((QueryRow row) => row.read<int>('page'));
  }

  Selectable<AyahData> mushafTopAyah(int page) {
    return customSelect(
      'SELECT a.* FROM ayah AS a WHERE a.ayah_id = COALESCE((SELECT MIN(ayah_id) FROM mushaf_ayah WHERE mushaf_id = \'dk-1441\' AND page = ?1 AND line <= 2), (SELECT MAX(ayah_id) FROM mushaf_ayah WHERE mushaf_id = \'dk-1441\' AND page <= ?1))',
      variables: [Variable<int>(page)],
      readsFrom: {this.ayah, this.mushafAyah},
    ).asyncMap(this.ayah.mapFromRow);
  }

  Selectable<WordsOfAyatResult> wordsOfAyat(int from, int to) {
    return customSelect(
      'SELECT ayah_id, position, char_type, text FROM mushaf_word WHERE mushaf_id = \'qcf-v1\' AND ayah_id BETWEEN ?1 AND ?2 ORDER BY ayah_id, position',
      variables: [Variable<int>(from), Variable<int>(to)],
      readsFrom: {this.mushafWord},
    ).map(
      (QueryRow row) => WordsOfAyatResult(
        ayahId: row.read<int>('ayah_id'),
        position: row.read<int>('position'),
        charType: row.read<String>('char_type'),
        text: row.read<String>('text'),
      ),
    );
  }

  Selectable<SearchCorpusResult> searchCorpus() {
    return customSelect(
      'SELECT a.ayah_id, a.surah, a.ayah, a.text_uthmani, c.text AS clean, t.text_plain AS translation FROM ayah AS a JOIN ayah_text AS c ON c.ayah_id = a.ayah_id AND c.script_id = \'clean\' LEFT JOIN translation AS t ON t.ayah_id = a.ayah_id AND t.translation_id = \'saheeh\' ORDER BY a.ayah_id',
      variables: [],
      readsFrom: {this.ayah, this.ayahText, this.translation},
    ).map(
      (QueryRow row) => SearchCorpusResult(
        ayahId: row.read<int>('ayah_id'),
        surah: row.read<int>('surah'),
        ayah: row.read<int>('ayah'),
        textUthmani: row.read<String>('text_uthmani'),
        clean: row.read<String>('clean'),
        translation: row.readNullable<String>('translation'),
      ),
    );
  }

  Selectable<int> mushafLastSurah(int page) {
    return customSelect(
      'SELECT a.surah FROM ayah AS a WHERE a.ayah_id = (SELECT MAX(ayah_id) FROM mushaf_ayah WHERE mushaf_id = \'dk-1441\' AND page <= ?1)',
      variables: [Variable<int>(page)],
      readsFrom: {this.ayah, this.mushafAyah},
    ).map((QueryRow row) => row.read<int>('surah'));
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    packMeta,
    source,
    surah,
    ayah,
    translation,
    recitation,
    transliteration,
    wordTransliteration,
    tajweedRule,
    tajweed,
    ayahText,
    mushafLine,
    mushafAyah,
    mushafWord,
  ];
}

typedef $PackMetaCreateCompanionBuilder = PackMetaCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $PackMetaUpdateCompanionBuilder = PackMetaCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $PackMetaFilterComposer extends Composer<_$QuranPackDb, PackMeta> {
  $PackMetaFilterComposer({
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

class $PackMetaOrderingComposer extends Composer<_$QuranPackDb, PackMeta> {
  $PackMetaOrderingComposer({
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

class $PackMetaAnnotationComposer extends Composer<_$QuranPackDb, PackMeta> {
  $PackMetaAnnotationComposer({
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

class $PackMetaTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          PackMeta,
          PackMetaData,
          $PackMetaFilterComposer,
          $PackMetaOrderingComposer,
          $PackMetaAnnotationComposer,
          $PackMetaCreateCompanionBuilder,
          $PackMetaUpdateCompanionBuilder,
          (PackMetaData, BaseReferences<_$QuranPackDb, PackMeta, PackMetaData>),
          PackMetaData,
          PrefetchHooks Function()
        > {
  $PackMetaTableManager(_$QuranPackDb db, PackMeta table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PackMetaFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PackMetaOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PackMetaAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => PackMetaCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => PackMetaCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<PackMeta, PackMetaData>(table),
                  BaseReferences<_$QuranPackDb, PackMeta, PackMetaData>(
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

typedef $PackMetaProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      PackMeta,
      PackMetaData,
      $PackMetaFilterComposer,
      $PackMetaOrderingComposer,
      $PackMetaAnnotationComposer,
      $PackMetaCreateCompanionBuilder,
      $PackMetaUpdateCompanionBuilder,
      (PackMetaData, BaseReferences<_$QuranPackDb, PackMeta, PackMetaData>),
      PackMetaData,
      PrefetchHooks Function()
    >;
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

class $SourceFilterComposer extends Composer<_$QuranPackDb, Source> {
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

class $SourceOrderingComposer extends Composer<_$QuranPackDb, Source> {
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

class $SourceAnnotationComposer extends Composer<_$QuranPackDb, Source> {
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
          _$QuranPackDb,
          Source,
          SourceData,
          $SourceFilterComposer,
          $SourceOrderingComposer,
          $SourceAnnotationComposer,
          $SourceCreateCompanionBuilder,
          $SourceUpdateCompanionBuilder,
          (SourceData, BaseReferences<_$QuranPackDb, Source, SourceData>),
          SourceData,
          PrefetchHooks Function()
        > {
  $SourceTableManager(_$QuranPackDb db, Source table)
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
                  BaseReferences<_$QuranPackDb, Source, SourceData>(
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
      _$QuranPackDb,
      Source,
      SourceData,
      $SourceFilterComposer,
      $SourceOrderingComposer,
      $SourceAnnotationComposer,
      $SourceCreateCompanionBuilder,
      $SourceUpdateCompanionBuilder,
      (SourceData, BaseReferences<_$QuranPackDb, Source, SourceData>),
      SourceData,
      PrefetchHooks Function()
    >;
typedef $SurahCreateCompanionBuilder = SurahCompanion Function({
  Value<int> surah,
  required String nameAr,
  required String nameTranslit,
  required String nameEn,
  required String revelationPlace,
  required int revelationOrder,
  required int ayahCount,
  required String sourceId,
});
typedef $SurahUpdateCompanionBuilder = SurahCompanion Function({
  Value<int> surah,
  Value<String> nameAr,
  Value<String> nameTranslit,
  Value<String> nameEn,
  Value<String> revelationPlace,
  Value<int> revelationOrder,
  Value<int> ayahCount,
  Value<String> sourceId,
});

class $SurahFilterComposer extends Composer<_$QuranPackDb, Surah> {
  $SurahFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTranslit => $composableBuilder(
    column: $table.nameTranslit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get revelationPlace => $composableBuilder(
    column: $table.revelationPlace,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $SurahOrderingComposer extends Composer<_$QuranPackDb, Surah> {
  $SurahOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTranslit => $composableBuilder(
    column: $table.nameTranslit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get revelationPlace => $composableBuilder(
    column: $table.revelationPlace,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahCount => $composableBuilder(
    column: $table.ayahCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $SurahAnnotationComposer extends Composer<_$QuranPackDb, Surah> {
  $SurahAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameTranslit => $composableBuilder(
    column: $table.nameTranslit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get revelationPlace => $composableBuilder(
    column: $table.revelationPlace,
    builder: (column) => column,
  );

  GeneratedColumn<int> get revelationOrder => $composableBuilder(
    column: $table.revelationOrder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahCount =>
      $composableBuilder(column: $table.ayahCount, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $SurahTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          Surah,
          SurahData,
          $SurahFilterComposer,
          $SurahOrderingComposer,
          $SurahAnnotationComposer,
          $SurahCreateCompanionBuilder,
          $SurahUpdateCompanionBuilder,
          (SurahData, BaseReferences<_$QuranPackDb, Surah, SurahData>),
          SurahData,
          PrefetchHooks Function()
        > {
  $SurahTableManager(_$QuranPackDb db, Surah table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SurahFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SurahOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SurahAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String> nameTranslit = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> revelationPlace = const Value.absent(),
                Value<int> revelationOrder = const Value.absent(),
                Value<int> ayahCount = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => SurahCompanion(
                surah: surah,
                nameAr: nameAr,
                nameTranslit: nameTranslit,
                nameEn: nameEn,
                revelationPlace: revelationPlace,
                revelationOrder: revelationOrder,
                ayahCount: ayahCount,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                Value<int> surah = const Value.absent(),
                required String nameAr,
                required String nameTranslit,
                required String nameEn,
                required String revelationPlace,
                required int revelationOrder,
                required int ayahCount,
                required String sourceId,
              }) => SurahCompanion.insert(
                surah: surah,
                nameAr: nameAr,
                nameTranslit: nameTranslit,
                nameEn: nameEn,
                revelationPlace: revelationPlace,
                revelationOrder: revelationOrder,
                ayahCount: ayahCount,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Surah, SurahData>(table),
                  BaseReferences<_$QuranPackDb, Surah, SurahData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $SurahProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      Surah,
      SurahData,
      $SurahFilterComposer,
      $SurahOrderingComposer,
      $SurahAnnotationComposer,
      $SurahCreateCompanionBuilder,
      $SurahUpdateCompanionBuilder,
      (SurahData, BaseReferences<_$QuranPackDb, Surah, SurahData>),
      SurahData,
      PrefetchHooks Function()
    >;
typedef $AyahCreateCompanionBuilder = AyahCompanion Function({
  Value<int> ayahId,
  required int surah,
  required int ayah,
  required String textUthmani,
  Value<String?> bismillah,
  required int juz,
  required int hizbQuarter,
  required int manzil,
  required int ruku,
  required int page,
  Value<String?> sajdah,
  required String textSourceId,
  required String metaSourceId,
});
typedef $AyahUpdateCompanionBuilder = AyahCompanion Function({
  Value<int> ayahId,
  Value<int> surah,
  Value<int> ayah,
  Value<String> textUthmani,
  Value<String?> bismillah,
  Value<int> juz,
  Value<int> hizbQuarter,
  Value<int> manzil,
  Value<int> ruku,
  Value<int> page,
  Value<String?> sajdah,
  Value<String> textSourceId,
  Value<String> metaSourceId,
});

class $AyahFilterComposer extends Composer<_$QuranPackDb, Ayah> {
  $AyahFilterComposer({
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

  ColumnFilters<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bismillah => $composableBuilder(
    column: $table.bismillah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get juz => $composableBuilder(
    column: $table.juz,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hizbQuarter => $composableBuilder(
    column: $table.hizbQuarter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get manzil => $composableBuilder(
    column: $table.manzil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ruku => $composableBuilder(
    column: $table.ruku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sajdah => $composableBuilder(
    column: $table.sajdah,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textSourceId => $composableBuilder(
    column: $table.textSourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metaSourceId => $composableBuilder(
    column: $table.metaSourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $AyahOrderingComposer extends Composer<_$QuranPackDb, Ayah> {
  $AyahOrderingComposer({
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

  ColumnOrderings<int> get surah => $composableBuilder(
    column: $table.surah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayah => $composableBuilder(
    column: $table.ayah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bismillah => $composableBuilder(
    column: $table.bismillah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get juz => $composableBuilder(
    column: $table.juz,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hizbQuarter => $composableBuilder(
    column: $table.hizbQuarter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get manzil => $composableBuilder(
    column: $table.manzil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ruku => $composableBuilder(
    column: $table.ruku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sajdah => $composableBuilder(
    column: $table.sajdah,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textSourceId => $composableBuilder(
    column: $table.textSourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metaSourceId => $composableBuilder(
    column: $table.metaSourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AyahAnnotationComposer extends Composer<_$QuranPackDb, Ayah> {
  $AyahAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get surah =>
      $composableBuilder(column: $table.surah, builder: (column) => column);

  GeneratedColumn<int> get ayah =>
      $composableBuilder(column: $table.ayah, builder: (column) => column);

  GeneratedColumn<String> get textUthmani => $composableBuilder(
    column: $table.textUthmani,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bismillah =>
      $composableBuilder(column: $table.bismillah, builder: (column) => column);

  GeneratedColumn<int> get juz =>
      $composableBuilder(column: $table.juz, builder: (column) => column);

  GeneratedColumn<int> get hizbQuarter => $composableBuilder(
    column: $table.hizbQuarter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get manzil =>
      $composableBuilder(column: $table.manzil, builder: (column) => column);

  GeneratedColumn<int> get ruku =>
      $composableBuilder(column: $table.ruku, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get sajdah =>
      $composableBuilder(column: $table.sajdah, builder: (column) => column);

  GeneratedColumn<String> get textSourceId => $composableBuilder(
    column: $table.textSourceId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metaSourceId => $composableBuilder(
    column: $table.metaSourceId,
    builder: (column) => column,
  );
}

class $AyahTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          Ayah,
          AyahData,
          $AyahFilterComposer,
          $AyahOrderingComposer,
          $AyahAnnotationComposer,
          $AyahCreateCompanionBuilder,
          $AyahUpdateCompanionBuilder,
          (AyahData, BaseReferences<_$QuranPackDb, Ayah, AyahData>),
          AyahData,
          PrefetchHooks Function()
        > {
  $AyahTableManager(_$QuranPackDb db, Ayah table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AyahFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AyahOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AyahAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                Value<int> surah = const Value.absent(),
                Value<int> ayah = const Value.absent(),
                Value<String> textUthmani = const Value.absent(),
                Value<String?> bismillah = const Value.absent(),
                Value<int> juz = const Value.absent(),
                Value<int> hizbQuarter = const Value.absent(),
                Value<int> manzil = const Value.absent(),
                Value<int> ruku = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String?> sajdah = const Value.absent(),
                Value<String> textSourceId = const Value.absent(),
                Value<String> metaSourceId = const Value.absent(),
              }) => AyahCompanion(
                ayahId: ayahId,
                surah: surah,
                ayah: ayah,
                textUthmani: textUthmani,
                bismillah: bismillah,
                juz: juz,
                hizbQuarter: hizbQuarter,
                manzil: manzil,
                ruku: ruku,
                page: page,
                sajdah: sajdah,
                textSourceId: textSourceId,
                metaSourceId: metaSourceId,
              ),
          createCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                required int surah,
                required int ayah,
                required String textUthmani,
                Value<String?> bismillah = const Value.absent(),
                required int juz,
                required int hizbQuarter,
                required int manzil,
                required int ruku,
                required int page,
                Value<String?> sajdah = const Value.absent(),
                required String textSourceId,
                required String metaSourceId,
              }) => AyahCompanion.insert(
                ayahId: ayahId,
                surah: surah,
                ayah: ayah,
                textUthmani: textUthmani,
                bismillah: bismillah,
                juz: juz,
                hizbQuarter: hizbQuarter,
                manzil: manzil,
                ruku: ruku,
                page: page,
                sajdah: sajdah,
                textSourceId: textSourceId,
                metaSourceId: metaSourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Ayah, AyahData>(table),
                  BaseReferences<_$QuranPackDb, Ayah, AyahData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $AyahProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      Ayah,
      AyahData,
      $AyahFilterComposer,
      $AyahOrderingComposer,
      $AyahAnnotationComposer,
      $AyahCreateCompanionBuilder,
      $AyahUpdateCompanionBuilder,
      (AyahData, BaseReferences<_$QuranPackDb, Ayah, AyahData>),
      AyahData,
      PrefetchHooks Function()
    >;
typedef $TranslationCreateCompanionBuilder = TranslationCompanion Function({
  required String translationId,
  required int ayahId,
  required String textRaw,
  required String textPlain,
  required String footnotes,
  required String sourceId,
});
typedef $TranslationUpdateCompanionBuilder = TranslationCompanion Function({
  Value<String> translationId,
  Value<int> ayahId,
  Value<String> textRaw,
  Value<String> textPlain,
  Value<String> footnotes,
  Value<String> sourceId,
});

class $TranslationFilterComposer extends Composer<_$QuranPackDb, Translation> {
  $TranslationFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textRaw => $composableBuilder(
    column: $table.textRaw,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textPlain => $composableBuilder(
    column: $table.textPlain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get footnotes => $composableBuilder(
    column: $table.footnotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TranslationOrderingComposer
    extends Composer<_$QuranPackDb, Translation> {
  $TranslationOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textRaw => $composableBuilder(
    column: $table.textRaw,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textPlain => $composableBuilder(
    column: $table.textPlain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get footnotes => $composableBuilder(
    column: $table.footnotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TranslationAnnotationComposer
    extends Composer<_$QuranPackDb, Translation> {
  $TranslationAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get translationId => $composableBuilder(
    column: $table.translationId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get textRaw =>
      $composableBuilder(column: $table.textRaw, builder: (column) => column);

  GeneratedColumn<String> get textPlain =>
      $composableBuilder(column: $table.textPlain, builder: (column) => column);

  GeneratedColumn<String> get footnotes =>
      $composableBuilder(column: $table.footnotes, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $TranslationTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          Translation,
          TranslationData,
          $TranslationFilterComposer,
          $TranslationOrderingComposer,
          $TranslationAnnotationComposer,
          $TranslationCreateCompanionBuilder,
          $TranslationUpdateCompanionBuilder,
          (
            TranslationData,
            BaseReferences<_$QuranPackDb, Translation, TranslationData>,
          ),
          TranslationData,
          PrefetchHooks Function()
        > {
  $TranslationTableManager(_$QuranPackDb db, Translation table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TranslationFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TranslationOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TranslationAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> translationId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<String> textRaw = const Value.absent(),
                Value<String> textPlain = const Value.absent(),
                Value<String> footnotes = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => TranslationCompanion(
                translationId: translationId,
                ayahId: ayahId,
                textRaw: textRaw,
                textPlain: textPlain,
                footnotes: footnotes,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                required String translationId,
                required int ayahId,
                required String textRaw,
                required String textPlain,
                required String footnotes,
                required String sourceId,
              }) => TranslationCompanion.insert(
                translationId: translationId,
                ayahId: ayahId,
                textRaw: textRaw,
                textPlain: textPlain,
                footnotes: footnotes,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Translation, TranslationData>(table),
                  BaseReferences<_$QuranPackDb, Translation, TranslationData>(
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

typedef $TranslationProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      Translation,
      TranslationData,
      $TranslationFilterComposer,
      $TranslationOrderingComposer,
      $TranslationAnnotationComposer,
      $TranslationCreateCompanionBuilder,
      $TranslationUpdateCompanionBuilder,
      (
        TranslationData,
        BaseReferences<_$QuranPackDb, Translation, TranslationData>,
      ),
      TranslationData,
      PrefetchHooks Function()
    >;
typedef $RecitationCreateCompanionBuilder = RecitationCompanion Function({
  required String reciterId,
  required int ayahId,
  required String url,
  required int durationMs,
  required String sourceId,
});
typedef $RecitationUpdateCompanionBuilder = RecitationCompanion Function({
  Value<String> reciterId,
  Value<int> ayahId,
  Value<String> url,
  Value<int> durationMs,
  Value<String> sourceId,
});

class $RecitationFilterComposer extends Composer<_$QuranPackDb, Recitation> {
  $RecitationFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $RecitationOrderingComposer extends Composer<_$QuranPackDb, Recitation> {
  $RecitationOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get reciterId => $composableBuilder(
    column: $table.reciterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $RecitationAnnotationComposer
    extends Composer<_$QuranPackDb, Recitation> {
  $RecitationAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get reciterId =>
      $composableBuilder(column: $table.reciterId, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $RecitationTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          Recitation,
          RecitationData,
          $RecitationFilterComposer,
          $RecitationOrderingComposer,
          $RecitationAnnotationComposer,
          $RecitationCreateCompanionBuilder,
          $RecitationUpdateCompanionBuilder,
          (
            RecitationData,
            BaseReferences<_$QuranPackDb, Recitation, RecitationData>,
          ),
          RecitationData,
          PrefetchHooks Function()
        > {
  $RecitationTableManager(_$QuranPackDb db, Recitation table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $RecitationFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $RecitationOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $RecitationAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> reciterId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => RecitationCompanion(
                reciterId: reciterId,
                ayahId: ayahId,
                url: url,
                durationMs: durationMs,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                required String reciterId,
                required int ayahId,
                required String url,
                required int durationMs,
                required String sourceId,
              }) => RecitationCompanion.insert(
                reciterId: reciterId,
                ayahId: ayahId,
                url: url,
                durationMs: durationMs,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Recitation, RecitationData>(table),
                  BaseReferences<_$QuranPackDb, Recitation, RecitationData>(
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

typedef $RecitationProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      Recitation,
      RecitationData,
      $RecitationFilterComposer,
      $RecitationOrderingComposer,
      $RecitationAnnotationComposer,
      $RecitationCreateCompanionBuilder,
      $RecitationUpdateCompanionBuilder,
      (
        RecitationData,
        BaseReferences<_$QuranPackDb, Recitation, RecitationData>,
      ),
      RecitationData,
      PrefetchHooks Function()
    >;
typedef $TransliterationCreateCompanionBuilder =
    TransliterationCompanion Function({
      Value<int> ayahId,
      required String text$,
      required String sourceId,
    });
typedef $TransliterationUpdateCompanionBuilder =
    TransliterationCompanion Function({
      Value<int> ayahId,
      Value<String> text$,
      Value<String> sourceId,
    });

class $TransliterationFilterComposer
    extends Composer<_$QuranPackDb, Transliteration> {
  $TransliterationFilterComposer({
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

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TransliterationOrderingComposer
    extends Composer<_$QuranPackDb, Transliteration> {
  $TransliterationOrderingComposer({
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

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TransliterationAnnotationComposer
    extends Composer<_$QuranPackDb, Transliteration> {
  $TransliterationAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $TransliterationTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          Transliteration,
          TransliterationData,
          $TransliterationFilterComposer,
          $TransliterationOrderingComposer,
          $TransliterationAnnotationComposer,
          $TransliterationCreateCompanionBuilder,
          $TransliterationUpdateCompanionBuilder,
          (
            TransliterationData,
            BaseReferences<_$QuranPackDb, Transliteration, TransliterationData>,
          ),
          TransliterationData,
          PrefetchHooks Function()
        > {
  $TransliterationTableManager(_$QuranPackDb db, Transliteration table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TransliterationFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TransliterationOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TransliterationAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                Value<String> text$ = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => TransliterationCompanion(
                ayahId: ayahId,
                text$: text$,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                required String text$,
                required String sourceId,
              }) => TransliterationCompanion.insert(
                ayahId: ayahId,
                text$: text$,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Transliteration, TransliterationData>(table),
                  BaseReferences<
                    _$QuranPackDb,
                    Transliteration,
                    TransliterationData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $TransliterationProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      Transliteration,
      TransliterationData,
      $TransliterationFilterComposer,
      $TransliterationOrderingComposer,
      $TransliterationAnnotationComposer,
      $TransliterationCreateCompanionBuilder,
      $TransliterationUpdateCompanionBuilder,
      (
        TransliterationData,
        BaseReferences<_$QuranPackDb, Transliteration, TransliterationData>,
      ),
      TransliterationData,
      PrefetchHooks Function()
    >;
typedef $WordTransliterationCreateCompanionBuilder =
    WordTransliterationCompanion Function({
      required int ayahId,
      required int position,
      required String text$,
    });
typedef $WordTransliterationUpdateCompanionBuilder =
    WordTransliterationCompanion Function({
      Value<int> ayahId,
      Value<int> position,
      Value<String> text$,
    });

class $WordTransliterationFilterComposer
    extends Composer<_$QuranPackDb, WordTransliteration> {
  $WordTransliterationFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );
}

class $WordTransliterationOrderingComposer
    extends Composer<_$QuranPackDb, WordTransliteration> {
  $WordTransliterationOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );
}

class $WordTransliterationAnnotationComposer
    extends Composer<_$QuranPackDb, WordTransliteration> {
  $WordTransliterationAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);
}

class $WordTransliterationTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          WordTransliteration,
          WordTransliterationData,
          $WordTransliterationFilterComposer,
          $WordTransliterationOrderingComposer,
          $WordTransliterationAnnotationComposer,
          $WordTransliterationCreateCompanionBuilder,
          $WordTransliterationUpdateCompanionBuilder,
          (
            WordTransliterationData,
            BaseReferences<
              _$QuranPackDb,
              WordTransliteration,
              WordTransliterationData
            >,
          ),
          WordTransliterationData,
          PrefetchHooks Function()
        > {
  $WordTransliterationTableManager(_$QuranPackDb db, WordTransliteration table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $WordTransliterationFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $WordTransliterationOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $WordTransliterationAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> ayahId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> text$ = const Value.absent(),
              }) => WordTransliterationCompanion(
                ayahId: ayahId,
                position: position,
                text$: text$,
              ),
          createCompanionCallback:
              ({
                required int ayahId,
                required int position,
                required String text$,
              }) => WordTransliterationCompanion.insert(
                ayahId: ayahId,
                position: position,
                text$: text$,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<WordTransliteration, WordTransliterationData>(
                    table,
                  ),
                  BaseReferences<
                    _$QuranPackDb,
                    WordTransliteration,
                    WordTransliterationData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $WordTransliterationProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      WordTransliteration,
      WordTransliterationData,
      $WordTransliterationFilterComposer,
      $WordTransliterationOrderingComposer,
      $WordTransliterationAnnotationComposer,
      $WordTransliterationCreateCompanionBuilder,
      $WordTransliterationUpdateCompanionBuilder,
      (
        WordTransliterationData,
        BaseReferences<
          _$QuranPackDb,
          WordTransliteration,
          WordTransliterationData
        >,
      ),
      WordTransliterationData,
      PrefetchHooks Function()
    >;
typedef $TajweedRuleCreateCompanionBuilder = TajweedRuleCompanion Function({
  Value<int> ruleId,
  required String name,
});
typedef $TajweedRuleUpdateCompanionBuilder = TajweedRuleCompanion Function({
  Value<int> ruleId,
  Value<String> name,
});

class $TajweedRuleFilterComposer extends Composer<_$QuranPackDb, TajweedRule> {
  $TajweedRuleFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $TajweedRuleOrderingComposer
    extends Composer<_$QuranPackDb, TajweedRule> {
  $TajweedRuleOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TajweedRuleAnnotationComposer
    extends Composer<_$QuranPackDb, TajweedRule> {
  $TajweedRuleAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get ruleId =>
      $composableBuilder(column: $table.ruleId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $TajweedRuleTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          TajweedRule,
          TajweedRuleData,
          $TajweedRuleFilterComposer,
          $TajweedRuleOrderingComposer,
          $TajweedRuleAnnotationComposer,
          $TajweedRuleCreateCompanionBuilder,
          $TajweedRuleUpdateCompanionBuilder,
          (
            TajweedRuleData,
            BaseReferences<_$QuranPackDb, TajweedRule, TajweedRuleData>,
          ),
          TajweedRuleData,
          PrefetchHooks Function()
        > {
  $TajweedRuleTableManager(_$QuranPackDb db, TajweedRule table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TajweedRuleFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TajweedRuleOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TajweedRuleAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> ruleId = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) => TajweedRuleCompanion(ruleId: ruleId, name: name),
          createCompanionCallback: ({
            Value<int> ruleId = const Value.absent(),
            required String name,
          }) => TajweedRuleCompanion.insert(ruleId: ruleId, name: name),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<TajweedRule, TajweedRuleData>(table),
                  BaseReferences<_$QuranPackDb, TajweedRule, TajweedRuleData>(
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

typedef $TajweedRuleProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      TajweedRule,
      TajweedRuleData,
      $TajweedRuleFilterComposer,
      $TajweedRuleOrderingComposer,
      $TajweedRuleAnnotationComposer,
      $TajweedRuleCreateCompanionBuilder,
      $TajweedRuleUpdateCompanionBuilder,
      (
        TajweedRuleData,
        BaseReferences<_$QuranPackDb, TajweedRule, TajweedRuleData>,
      ),
      TajweedRuleData,
      PrefetchHooks Function()
    >;
typedef $TajweedCreateCompanionBuilder = TajweedCompanion Function({
  required String scriptId,
  required int ayahId,
  required String spans,
  required String sourceId,
});
typedef $TajweedUpdateCompanionBuilder = TajweedCompanion Function({
  Value<String> scriptId,
  Value<int> ayahId,
  Value<String> spans,
  Value<String> sourceId,
});

class $TajweedFilterComposer extends Composer<_$QuranPackDb, Tajweed> {
  $TajweedFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scriptId => $composableBuilder(
    column: $table.scriptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get spans => $composableBuilder(
    column: $table.spans,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );
}

class $TajweedOrderingComposer extends Composer<_$QuranPackDb, Tajweed> {
  $TajweedOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scriptId => $composableBuilder(
    column: $table.scriptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get spans => $composableBuilder(
    column: $table.spans,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $TajweedAnnotationComposer extends Composer<_$QuranPackDb, Tajweed> {
  $TajweedAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scriptId =>
      $composableBuilder(column: $table.scriptId, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get spans =>
      $composableBuilder(column: $table.spans, builder: (column) => column);

  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);
}

class $TajweedTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          Tajweed,
          TajweedData,
          $TajweedFilterComposer,
          $TajweedOrderingComposer,
          $TajweedAnnotationComposer,
          $TajweedCreateCompanionBuilder,
          $TajweedUpdateCompanionBuilder,
          (TajweedData, BaseReferences<_$QuranPackDb, Tajweed, TajweedData>),
          TajweedData,
          PrefetchHooks Function()
        > {
  $TajweedTableManager(_$QuranPackDb db, Tajweed table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TajweedFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TajweedOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TajweedAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scriptId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<String> spans = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
              }) => TajweedCompanion(
                scriptId: scriptId,
                ayahId: ayahId,
                spans: spans,
                sourceId: sourceId,
              ),
          createCompanionCallback:
              ({
                required String scriptId,
                required int ayahId,
                required String spans,
                required String sourceId,
              }) => TajweedCompanion.insert(
                scriptId: scriptId,
                ayahId: ayahId,
                spans: spans,
                sourceId: sourceId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<Tajweed, TajweedData>(table),
                  BaseReferences<_$QuranPackDb, Tajweed, TajweedData>(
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

typedef $TajweedProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      Tajweed,
      TajweedData,
      $TajweedFilterComposer,
      $TajweedOrderingComposer,
      $TajweedAnnotationComposer,
      $TajweedCreateCompanionBuilder,
      $TajweedUpdateCompanionBuilder,
      (TajweedData, BaseReferences<_$QuranPackDb, Tajweed, TajweedData>),
      TajweedData,
      PrefetchHooks Function()
    >;
typedef $AyahTextCreateCompanionBuilder = AyahTextCompanion Function({
  required String scriptId,
  required int ayahId,
  required String text$,
  Value<String?> bismillah,
});
typedef $AyahTextUpdateCompanionBuilder = AyahTextCompanion Function({
  Value<String> scriptId,
  Value<int> ayahId,
  Value<String> text$,
  Value<String?> bismillah,
});

class $AyahTextFilterComposer extends Composer<_$QuranPackDb, AyahText> {
  $AyahTextFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get scriptId => $composableBuilder(
    column: $table.scriptId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bismillah => $composableBuilder(
    column: $table.bismillah,
    builder: (column) => ColumnFilters(column),
  );
}

class $AyahTextOrderingComposer extends Composer<_$QuranPackDb, AyahText> {
  $AyahTextOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get scriptId => $composableBuilder(
    column: $table.scriptId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bismillah => $composableBuilder(
    column: $table.bismillah,
    builder: (column) => ColumnOrderings(column),
  );
}

class $AyahTextAnnotationComposer extends Composer<_$QuranPackDb, AyahText> {
  $AyahTextAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get scriptId =>
      $composableBuilder(column: $table.scriptId, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<String> get bismillah =>
      $composableBuilder(column: $table.bismillah, builder: (column) => column);
}

class $AyahTextTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          AyahText,
          AyahTextData,
          $AyahTextFilterComposer,
          $AyahTextOrderingComposer,
          $AyahTextAnnotationComposer,
          $AyahTextCreateCompanionBuilder,
          $AyahTextUpdateCompanionBuilder,
          (AyahTextData, BaseReferences<_$QuranPackDb, AyahText, AyahTextData>),
          AyahTextData,
          PrefetchHooks Function()
        > {
  $AyahTextTableManager(_$QuranPackDb db, AyahText table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AyahTextFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AyahTextOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AyahTextAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> scriptId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<String> text$ = const Value.absent(),
                Value<String?> bismillah = const Value.absent(),
              }) => AyahTextCompanion(
                scriptId: scriptId,
                ayahId: ayahId,
                text$: text$,
                bismillah: bismillah,
              ),
          createCompanionCallback:
              ({
                required String scriptId,
                required int ayahId,
                required String text$,
                Value<String?> bismillah = const Value.absent(),
              }) => AyahTextCompanion.insert(
                scriptId: scriptId,
                ayahId: ayahId,
                text$: text$,
                bismillah: bismillah,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<AyahText, AyahTextData>(table),
                  BaseReferences<_$QuranPackDb, AyahText, AyahTextData>(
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

typedef $AyahTextProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      AyahText,
      AyahTextData,
      $AyahTextFilterComposer,
      $AyahTextOrderingComposer,
      $AyahTextAnnotationComposer,
      $AyahTextCreateCompanionBuilder,
      $AyahTextUpdateCompanionBuilder,
      (AyahTextData, BaseReferences<_$QuranPackDb, AyahText, AyahTextData>),
      AyahTextData,
      PrefetchHooks Function()
    >;
typedef $MushafLineCreateCompanionBuilder = MushafLineCompanion Function({
  required String mushafId,
  required int page,
  required int line,
  required String text$,
});
typedef $MushafLineUpdateCompanionBuilder = MushafLineCompanion Function({
  Value<String> mushafId,
  Value<int> page,
  Value<int> line,
  Value<String> text$,
});

class $MushafLineFilterComposer extends Composer<_$QuranPackDb, MushafLine> {
  $MushafLineFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mushafId => $composableBuilder(
    column: $table.mushafId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );
}

class $MushafLineOrderingComposer extends Composer<_$QuranPackDb, MushafLine> {
  $MushafLineOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mushafId => $composableBuilder(
    column: $table.mushafId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MushafLineAnnotationComposer
    extends Composer<_$QuranPackDb, MushafLine> {
  $MushafLineAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mushafId =>
      $composableBuilder(column: $table.mushafId, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);
}

class $MushafLineTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          MushafLine,
          MushafLineData,
          $MushafLineFilterComposer,
          $MushafLineOrderingComposer,
          $MushafLineAnnotationComposer,
          $MushafLineCreateCompanionBuilder,
          $MushafLineUpdateCompanionBuilder,
          (
            MushafLineData,
            BaseReferences<_$QuranPackDb, MushafLine, MushafLineData>,
          ),
          MushafLineData,
          PrefetchHooks Function()
        > {
  $MushafLineTableManager(_$QuranPackDb db, MushafLine table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MushafLineFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MushafLineOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MushafLineAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mushafId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> line = const Value.absent(),
                Value<String> text$ = const Value.absent(),
              }) => MushafLineCompanion(
                mushafId: mushafId,
                page: page,
                line: line,
                text$: text$,
              ),
          createCompanionCallback:
              ({
                required String mushafId,
                required int page,
                required int line,
                required String text$,
              }) => MushafLineCompanion.insert(
                mushafId: mushafId,
                page: page,
                line: line,
                text$: text$,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MushafLine, MushafLineData>(table),
                  BaseReferences<_$QuranPackDb, MushafLine, MushafLineData>(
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

typedef $MushafLineProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      MushafLine,
      MushafLineData,
      $MushafLineFilterComposer,
      $MushafLineOrderingComposer,
      $MushafLineAnnotationComposer,
      $MushafLineCreateCompanionBuilder,
      $MushafLineUpdateCompanionBuilder,
      (
        MushafLineData,
        BaseReferences<_$QuranPackDb, MushafLine, MushafLineData>,
      ),
      MushafLineData,
      PrefetchHooks Function()
    >;
typedef $MushafAyahCreateCompanionBuilder = MushafAyahCompanion Function({
  required String mushafId,
  required int ayahId,
  required int page,
  required int line,
});
typedef $MushafAyahUpdateCompanionBuilder = MushafAyahCompanion Function({
  Value<String> mushafId,
  Value<int> ayahId,
  Value<int> page,
  Value<int> line,
});

class $MushafAyahFilterComposer extends Composer<_$QuranPackDb, MushafAyah> {
  $MushafAyahFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mushafId => $composableBuilder(
    column: $table.mushafId,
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

  ColumnFilters<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );
}

class $MushafAyahOrderingComposer extends Composer<_$QuranPackDb, MushafAyah> {
  $MushafAyahOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mushafId => $composableBuilder(
    column: $table.mushafId,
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

  ColumnOrderings<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MushafAyahAnnotationComposer
    extends Composer<_$QuranPackDb, MushafAyah> {
  $MushafAyahAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mushafId =>
      $composableBuilder(column: $table.mushafId, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);
}

class $MushafAyahTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          MushafAyah,
          MushafAyahData,
          $MushafAyahFilterComposer,
          $MushafAyahOrderingComposer,
          $MushafAyahAnnotationComposer,
          $MushafAyahCreateCompanionBuilder,
          $MushafAyahUpdateCompanionBuilder,
          (
            MushafAyahData,
            BaseReferences<_$QuranPackDb, MushafAyah, MushafAyahData>,
          ),
          MushafAyahData,
          PrefetchHooks Function()
        > {
  $MushafAyahTableManager(_$QuranPackDb db, MushafAyah table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MushafAyahFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MushafAyahOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MushafAyahAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mushafId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> line = const Value.absent(),
              }) => MushafAyahCompanion(
                mushafId: mushafId,
                ayahId: ayahId,
                page: page,
                line: line,
              ),
          createCompanionCallback:
              ({
                required String mushafId,
                required int ayahId,
                required int page,
                required int line,
              }) => MushafAyahCompanion.insert(
                mushafId: mushafId,
                ayahId: ayahId,
                page: page,
                line: line,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MushafAyah, MushafAyahData>(table),
                  BaseReferences<_$QuranPackDb, MushafAyah, MushafAyahData>(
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

typedef $MushafAyahProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      MushafAyah,
      MushafAyahData,
      $MushafAyahFilterComposer,
      $MushafAyahOrderingComposer,
      $MushafAyahAnnotationComposer,
      $MushafAyahCreateCompanionBuilder,
      $MushafAyahUpdateCompanionBuilder,
      (
        MushafAyahData,
        BaseReferences<_$QuranPackDb, MushafAyah, MushafAyahData>,
      ),
      MushafAyahData,
      PrefetchHooks Function()
    >;
typedef $MushafWordCreateCompanionBuilder = MushafWordCompanion Function({
  required String mushafId,
  required int wordId,
  required int ayahId,
  required int position,
  required String charType,
  required String text$,
  required String glyph,
  required int page,
  required int line,
  required int positionInLine,
});
typedef $MushafWordUpdateCompanionBuilder = MushafWordCompanion Function({
  Value<String> mushafId,
  Value<int> wordId,
  Value<int> ayahId,
  Value<int> position,
  Value<String> charType,
  Value<String> text$,
  Value<String> glyph,
  Value<int> page,
  Value<int> line,
  Value<int> positionInLine,
});

class $MushafWordFilterComposer extends Composer<_$QuranPackDb, MushafWord> {
  $MushafWordFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mushafId => $composableBuilder(
    column: $table.mushafId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get charType => $composableBuilder(
    column: $table.charType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glyph => $composableBuilder(
    column: $table.glyph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionInLine => $composableBuilder(
    column: $table.positionInLine,
    builder: (column) => ColumnFilters(column),
  );
}

class $MushafWordOrderingComposer extends Composer<_$QuranPackDb, MushafWord> {
  $MushafWordOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mushafId => $composableBuilder(
    column: $table.mushafId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordId => $composableBuilder(
    column: $table.wordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ayahId => $composableBuilder(
    column: $table.ayahId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get charType => $composableBuilder(
    column: $table.charType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get text$ => $composableBuilder(
    column: $table.text$,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glyph => $composableBuilder(
    column: $table.glyph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get line => $composableBuilder(
    column: $table.line,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionInLine => $composableBuilder(
    column: $table.positionInLine,
    builder: (column) => ColumnOrderings(column),
  );
}

class $MushafWordAnnotationComposer
    extends Composer<_$QuranPackDb, MushafWord> {
  $MushafWordAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mushafId =>
      $composableBuilder(column: $table.mushafId, builder: (column) => column);

  GeneratedColumn<int> get wordId =>
      $composableBuilder(column: $table.wordId, builder: (column) => column);

  GeneratedColumn<int> get ayahId =>
      $composableBuilder(column: $table.ayahId, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get charType =>
      $composableBuilder(column: $table.charType, builder: (column) => column);

  GeneratedColumn<String> get text$ =>
      $composableBuilder(column: $table.text$, builder: (column) => column);

  GeneratedColumn<String> get glyph =>
      $composableBuilder(column: $table.glyph, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<int> get line =>
      $composableBuilder(column: $table.line, builder: (column) => column);

  GeneratedColumn<int> get positionInLine => $composableBuilder(
    column: $table.positionInLine,
    builder: (column) => column,
  );
}

class $MushafWordTableManager
    extends
        RootTableManager<
          _$QuranPackDb,
          MushafWord,
          MushafWordData,
          $MushafWordFilterComposer,
          $MushafWordOrderingComposer,
          $MushafWordAnnotationComposer,
          $MushafWordCreateCompanionBuilder,
          $MushafWordUpdateCompanionBuilder,
          (
            MushafWordData,
            BaseReferences<_$QuranPackDb, MushafWord, MushafWordData>,
          ),
          MushafWordData,
          PrefetchHooks Function()
        > {
  $MushafWordTableManager(_$QuranPackDb db, MushafWord table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $MushafWordFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $MushafWordOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $MushafWordAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mushafId = const Value.absent(),
                Value<int> wordId = const Value.absent(),
                Value<int> ayahId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> charType = const Value.absent(),
                Value<String> text$ = const Value.absent(),
                Value<String> glyph = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<int> line = const Value.absent(),
                Value<int> positionInLine = const Value.absent(),
              }) => MushafWordCompanion(
                mushafId: mushafId,
                wordId: wordId,
                ayahId: ayahId,
                position: position,
                charType: charType,
                text$: text$,
                glyph: glyph,
                page: page,
                line: line,
                positionInLine: positionInLine,
              ),
          createCompanionCallback:
              ({
                required String mushafId,
                required int wordId,
                required int ayahId,
                required int position,
                required String charType,
                required String text$,
                required String glyph,
                required int page,
                required int line,
                required int positionInLine,
              }) => MushafWordCompanion.insert(
                mushafId: mushafId,
                wordId: wordId,
                ayahId: ayahId,
                position: position,
                charType: charType,
                text$: text$,
                glyph: glyph,
                page: page,
                line: line,
                positionInLine: positionInLine,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<MushafWord, MushafWordData>(table),
                  BaseReferences<_$QuranPackDb, MushafWord, MushafWordData>(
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

typedef $MushafWordProcessedTableManager =
    ProcessedTableManager<
      _$QuranPackDb,
      MushafWord,
      MushafWordData,
      $MushafWordFilterComposer,
      $MushafWordOrderingComposer,
      $MushafWordAnnotationComposer,
      $MushafWordCreateCompanionBuilder,
      $MushafWordUpdateCompanionBuilder,
      (
        MushafWordData,
        BaseReferences<_$QuranPackDb, MushafWord, MushafWordData>,
      ),
      MushafWordData,
      PrefetchHooks Function()
    >;

class $QuranPackDbManager {
  final _$QuranPackDb _db;
  $QuranPackDbManager(this._db);
  $PackMetaTableManager get packMeta =>
      $PackMetaTableManager(_db, _db.packMeta);
  $SourceTableManager get source => $SourceTableManager(_db, _db.source);
  $SurahTableManager get surah => $SurahTableManager(_db, _db.surah);
  $AyahTableManager get ayah => $AyahTableManager(_db, _db.ayah);
  $TranslationTableManager get translation =>
      $TranslationTableManager(_db, _db.translation);
  $RecitationTableManager get recitation =>
      $RecitationTableManager(_db, _db.recitation);
  $TransliterationTableManager get transliteration =>
      $TransliterationTableManager(_db, _db.transliteration);
  $WordTransliterationTableManager get wordTransliteration =>
      $WordTransliterationTableManager(_db, _db.wordTransliteration);
  $TajweedRuleTableManager get tajweedRule =>
      $TajweedRuleTableManager(_db, _db.tajweedRule);
  $TajweedTableManager get tajweed => $TajweedTableManager(_db, _db.tajweed);
  $AyahTextTableManager get ayahText =>
      $AyahTextTableManager(_db, _db.ayahText);
  $MushafLineTableManager get mushafLine =>
      $MushafLineTableManager(_db, _db.mushafLine);
  $MushafAyahTableManager get mushafAyah =>
      $MushafAyahTableManager(_db, _db.mushafAyah);
  $MushafWordTableManager get mushafWord =>
      $MushafWordTableManager(_db, _db.mushafWord);
}

class TransliterationOfSurahResult {
  final int ayahId;
  final String text;
  TransliterationOfSurahResult({required this.ayahId, required this.text});
}

class AyatOfSurahResult {
  final AyahData a;
  final String? translation;
  AyatOfSurahResult({required this.a, this.translation});
}

class TajweedOfSurahResult {
  final int ayahId;
  final String spans;
  TajweedOfSurahResult({required this.ayahId, required this.spans});
}

class ScriptTextsResult {
  final int ayahId;
  final String text;
  ScriptTextsResult({required this.ayahId, required this.text});
}

class RecitationsOfSurahResult {
  final int ayahId;
  final String url;
  final int durationMs;
  RecitationsOfSurahResult({
    required this.ayahId,
    required this.url,
    required this.durationMs,
  });
}

class AyahPagesOfSurahResult {
  final int surah;
  final int ayah;
  final int page;
  final int line;
  AyahPagesOfSurahResult({
    required this.surah,
    required this.ayah,
    required this.page,
    required this.line,
  });
}

class WordsOfAyatResult {
  final int ayahId;
  final int position;
  final String charType;
  final String text;
  WordsOfAyatResult({
    required this.ayahId,
    required this.position,
    required this.charType,
    required this.text,
  });
}

class SearchCorpusResult {
  final int ayahId;
  final int surah;
  final int ayah;
  final String textUthmani;
  final String clean;
  final String? translation;
  SearchCorpusResult({
    required this.ayahId,
    required this.surah,
    required this.ayah,
    required this.textUthmani,
    required this.clean,
    this.translation,
  });
}
