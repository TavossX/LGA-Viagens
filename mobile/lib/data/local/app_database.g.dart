// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DownloadedTripsTable extends DownloadedTrips
    with TableInfo<$DownloadedTripsTable, DownloadedTripRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadedTripsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _remoteIdMeta = const VerificationMeta(
    'remoteId',
  );
  @override
  late final GeneratedColumn<String> remoteId = GeneratedColumn<String>(
    'remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverVersionMeta = const VerificationMeta(
    'serverVersion',
  );
  @override
  late final GeneratedColumn<int> serverVersion = GeneratedColumn<int>(
    'server_version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _destinationMeta = const VerificationMeta(
    'destination',
  );
  @override
  late final GeneratedColumn<String> destination = GeneratedColumn<String>(
    'destination',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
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
  static const VerificationMeta _coverImageUrlMeta = const VerificationMeta(
    'coverImageUrl',
  );
  @override
  late final GeneratedColumn<String> coverImageUrl = GeneratedColumn<String>(
    'cover_image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSyncedAtMeta = const VerificationMeta(
    'lastSyncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastSyncedAt = GeneratedColumn<DateTime>(
    'last_synced_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  @override
  List<GeneratedColumn> get $columns => [
    remoteId,
    serverVersion,
    etag,
    title,
    destination,
    country,
    startDate,
    endDate,
    status,
    coverImageUrl,
    expiresAt,
    downloadedAt,
    lastSyncedAt,
    payloadJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloaded_trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadedTripRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('remote_id')) {
      context.handle(
        _remoteIdMeta,
        remoteId.isAcceptableOrUnknown(data['remote_id']!, _remoteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_remoteIdMeta);
    }
    if (data.containsKey('server_version')) {
      context.handle(
        _serverVersionMeta,
        serverVersion.isAcceptableOrUnknown(
          data['server_version']!,
          _serverVersionMeta,
        ),
      );
    }
    if (data.containsKey('etag')) {
      context.handle(
        _etagMeta,
        etag.isAcceptableOrUnknown(data['etag']!, _etagMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('destination')) {
      context.handle(
        _destinationMeta,
        destination.isAcceptableOrUnknown(
          data['destination']!,
          _destinationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_destinationMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    } else if (isInserting) {
      context.missing(_endDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('cover_image_url')) {
      context.handle(
        _coverImageUrlMeta,
        coverImageUrl.isAcceptableOrUnknown(
          data['cover_image_url']!,
          _coverImageUrlMeta,
        ),
      );
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    if (data.containsKey('last_synced_at')) {
      context.handle(
        _lastSyncedAtMeta,
        lastSyncedAt.isAcceptableOrUnknown(
          data['last_synced_at']!,
          _lastSyncedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastSyncedAtMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {remoteId};
  @override
  DownloadedTripRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadedTripRow(
      remoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_id'],
      )!,
      serverVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_version'],
      )!,
      etag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etag'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      destination: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      coverImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_image_url'],
      ),
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      ),
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      )!,
      lastSyncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_synced_at'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
    );
  }

  @override
  $DownloadedTripsTable createAlias(String alias) {
    return $DownloadedTripsTable(attachedDatabase, alias);
  }
}

class DownloadedTripRow extends DataClass
    implements Insertable<DownloadedTripRow> {
  final String remoteId;
  final int serverVersion;
  final String etag;
  final String title;
  final String destination;
  final String country;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final String? coverImageUrl;
  final DateTime? expiresAt;
  final DateTime downloadedAt;
  final DateTime lastSyncedAt;
  final String payloadJson;
  const DownloadedTripRow({
    required this.remoteId,
    required this.serverVersion,
    required this.etag,
    required this.title,
    required this.destination,
    required this.country,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.coverImageUrl,
    this.expiresAt,
    required this.downloadedAt,
    required this.lastSyncedAt,
    required this.payloadJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['remote_id'] = Variable<String>(remoteId);
    map['server_version'] = Variable<int>(serverVersion);
    map['etag'] = Variable<String>(etag);
    map['title'] = Variable<String>(title);
    map['destination'] = Variable<String>(destination);
    map['country'] = Variable<String>(country);
    map['start_date'] = Variable<DateTime>(startDate);
    map['end_date'] = Variable<DateTime>(endDate);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || coverImageUrl != null) {
      map['cover_image_url'] = Variable<String>(coverImageUrl);
    }
    if (!nullToAbsent || expiresAt != null) {
      map['expires_at'] = Variable<DateTime>(expiresAt);
    }
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    map['last_synced_at'] = Variable<DateTime>(lastSyncedAt);
    map['payload_json'] = Variable<String>(payloadJson);
    return map;
  }

  DownloadedTripsCompanion toCompanion(bool nullToAbsent) {
    return DownloadedTripsCompanion(
      remoteId: Value(remoteId),
      serverVersion: Value(serverVersion),
      etag: Value(etag),
      title: Value(title),
      destination: Value(destination),
      country: Value(country),
      startDate: Value(startDate),
      endDate: Value(endDate),
      status: Value(status),
      coverImageUrl: coverImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverImageUrl),
      expiresAt: expiresAt == null && nullToAbsent
          ? const Value.absent()
          : Value(expiresAt),
      downloadedAt: Value(downloadedAt),
      lastSyncedAt: Value(lastSyncedAt),
      payloadJson: Value(payloadJson),
    );
  }

  factory DownloadedTripRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadedTripRow(
      remoteId: serializer.fromJson<String>(json['remoteId']),
      serverVersion: serializer.fromJson<int>(json['serverVersion']),
      etag: serializer.fromJson<String>(json['etag']),
      title: serializer.fromJson<String>(json['title']),
      destination: serializer.fromJson<String>(json['destination']),
      country: serializer.fromJson<String>(json['country']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      endDate: serializer.fromJson<DateTime>(json['endDate']),
      status: serializer.fromJson<String>(json['status']),
      coverImageUrl: serializer.fromJson<String?>(json['coverImageUrl']),
      expiresAt: serializer.fromJson<DateTime?>(json['expiresAt']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
      lastSyncedAt: serializer.fromJson<DateTime>(json['lastSyncedAt']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'remoteId': serializer.toJson<String>(remoteId),
      'serverVersion': serializer.toJson<int>(serverVersion),
      'etag': serializer.toJson<String>(etag),
      'title': serializer.toJson<String>(title),
      'destination': serializer.toJson<String>(destination),
      'country': serializer.toJson<String>(country),
      'startDate': serializer.toJson<DateTime>(startDate),
      'endDate': serializer.toJson<DateTime>(endDate),
      'status': serializer.toJson<String>(status),
      'coverImageUrl': serializer.toJson<String?>(coverImageUrl),
      'expiresAt': serializer.toJson<DateTime?>(expiresAt),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
      'lastSyncedAt': serializer.toJson<DateTime>(lastSyncedAt),
      'payloadJson': serializer.toJson<String>(payloadJson),
    };
  }

  DownloadedTripRow copyWith({
    String? remoteId,
    int? serverVersion,
    String? etag,
    String? title,
    String? destination,
    String? country,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    Value<String?> coverImageUrl = const Value.absent(),
    Value<DateTime?> expiresAt = const Value.absent(),
    DateTime? downloadedAt,
    DateTime? lastSyncedAt,
    String? payloadJson,
  }) => DownloadedTripRow(
    remoteId: remoteId ?? this.remoteId,
    serverVersion: serverVersion ?? this.serverVersion,
    etag: etag ?? this.etag,
    title: title ?? this.title,
    destination: destination ?? this.destination,
    country: country ?? this.country,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    status: status ?? this.status,
    coverImageUrl: coverImageUrl.present
        ? coverImageUrl.value
        : this.coverImageUrl,
    expiresAt: expiresAt.present ? expiresAt.value : this.expiresAt,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    payloadJson: payloadJson ?? this.payloadJson,
  );
  DownloadedTripRow copyWithCompanion(DownloadedTripsCompanion data) {
    return DownloadedTripRow(
      remoteId: data.remoteId.present ? data.remoteId.value : this.remoteId,
      serverVersion: data.serverVersion.present
          ? data.serverVersion.value
          : this.serverVersion,
      etag: data.etag.present ? data.etag.value : this.etag,
      title: data.title.present ? data.title.value : this.title,
      destination: data.destination.present
          ? data.destination.value
          : this.destination,
      country: data.country.present ? data.country.value : this.country,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      status: data.status.present ? data.status.value : this.status,
      coverImageUrl: data.coverImageUrl.present
          ? data.coverImageUrl.value
          : this.coverImageUrl,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
      lastSyncedAt: data.lastSyncedAt.present
          ? data.lastSyncedAt.value
          : this.lastSyncedAt,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedTripRow(')
          ..write('remoteId: $remoteId, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('etag: $etag, ')
          ..write('title: $title, ')
          ..write('destination: $destination, ')
          ..write('country: $country, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('coverImageUrl: $coverImageUrl, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('payloadJson: $payloadJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    remoteId,
    serverVersion,
    etag,
    title,
    destination,
    country,
    startDate,
    endDate,
    status,
    coverImageUrl,
    expiresAt,
    downloadedAt,
    lastSyncedAt,
    payloadJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadedTripRow &&
          other.remoteId == this.remoteId &&
          other.serverVersion == this.serverVersion &&
          other.etag == this.etag &&
          other.title == this.title &&
          other.destination == this.destination &&
          other.country == this.country &&
          other.startDate == this.startDate &&
          other.endDate == this.endDate &&
          other.status == this.status &&
          other.coverImageUrl == this.coverImageUrl &&
          other.expiresAt == this.expiresAt &&
          other.downloadedAt == this.downloadedAt &&
          other.lastSyncedAt == this.lastSyncedAt &&
          other.payloadJson == this.payloadJson);
}

class DownloadedTripsCompanion extends UpdateCompanion<DownloadedTripRow> {
  final Value<String> remoteId;
  final Value<int> serverVersion;
  final Value<String> etag;
  final Value<String> title;
  final Value<String> destination;
  final Value<String> country;
  final Value<DateTime> startDate;
  final Value<DateTime> endDate;
  final Value<String> status;
  final Value<String?> coverImageUrl;
  final Value<DateTime?> expiresAt;
  final Value<DateTime> downloadedAt;
  final Value<DateTime> lastSyncedAt;
  final Value<String> payloadJson;
  final Value<int> rowid;
  const DownloadedTripsCompanion({
    this.remoteId = const Value.absent(),
    this.serverVersion = const Value.absent(),
    this.etag = const Value.absent(),
    this.title = const Value.absent(),
    this.destination = const Value.absent(),
    this.country = const Value.absent(),
    this.startDate = const Value.absent(),
    this.endDate = const Value.absent(),
    this.status = const Value.absent(),
    this.coverImageUrl = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.lastSyncedAt = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadedTripsCompanion.insert({
    required String remoteId,
    this.serverVersion = const Value.absent(),
    this.etag = const Value.absent(),
    required String title,
    required String destination,
    required String country,
    required DateTime startDate,
    required DateTime endDate,
    required String status,
    this.coverImageUrl = const Value.absent(),
    this.expiresAt = const Value.absent(),
    required DateTime downloadedAt,
    required DateTime lastSyncedAt,
    required String payloadJson,
    this.rowid = const Value.absent(),
  }) : remoteId = Value(remoteId),
       title = Value(title),
       destination = Value(destination),
       country = Value(country),
       startDate = Value(startDate),
       endDate = Value(endDate),
       status = Value(status),
       downloadedAt = Value(downloadedAt),
       lastSyncedAt = Value(lastSyncedAt),
       payloadJson = Value(payloadJson);
  static Insertable<DownloadedTripRow> custom({
    Expression<String>? remoteId,
    Expression<int>? serverVersion,
    Expression<String>? etag,
    Expression<String>? title,
    Expression<String>? destination,
    Expression<String>? country,
    Expression<DateTime>? startDate,
    Expression<DateTime>? endDate,
    Expression<String>? status,
    Expression<String>? coverImageUrl,
    Expression<DateTime>? expiresAt,
    Expression<DateTime>? downloadedAt,
    Expression<DateTime>? lastSyncedAt,
    Expression<String>? payloadJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (remoteId != null) 'remote_id': remoteId,
      if (serverVersion != null) 'server_version': serverVersion,
      if (etag != null) 'etag': etag,
      if (title != null) 'title': title,
      if (destination != null) 'destination': destination,
      if (country != null) 'country': country,
      if (startDate != null) 'start_date': startDate,
      if (endDate != null) 'end_date': endDate,
      if (status != null) 'status': status,
      if (coverImageUrl != null) 'cover_image_url': coverImageUrl,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (lastSyncedAt != null) 'last_synced_at': lastSyncedAt,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadedTripsCompanion copyWith({
    Value<String>? remoteId,
    Value<int>? serverVersion,
    Value<String>? etag,
    Value<String>? title,
    Value<String>? destination,
    Value<String>? country,
    Value<DateTime>? startDate,
    Value<DateTime>? endDate,
    Value<String>? status,
    Value<String?>? coverImageUrl,
    Value<DateTime?>? expiresAt,
    Value<DateTime>? downloadedAt,
    Value<DateTime>? lastSyncedAt,
    Value<String>? payloadJson,
    Value<int>? rowid,
  }) {
    return DownloadedTripsCompanion(
      remoteId: remoteId ?? this.remoteId,
      serverVersion: serverVersion ?? this.serverVersion,
      etag: etag ?? this.etag,
      title: title ?? this.title,
      destination: destination ?? this.destination,
      country: country ?? this.country,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      expiresAt: expiresAt ?? this.expiresAt,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      payloadJson: payloadJson ?? this.payloadJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (remoteId.present) {
      map['remote_id'] = Variable<String>(remoteId.value);
    }
    if (serverVersion.present) {
      map['server_version'] = Variable<int>(serverVersion.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (destination.present) {
      map['destination'] = Variable<String>(destination.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (coverImageUrl.present) {
      map['cover_image_url'] = Variable<String>(coverImageUrl.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (lastSyncedAt.present) {
      map['last_synced_at'] = Variable<DateTime>(lastSyncedAt.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedTripsCompanion(')
          ..write('remoteId: $remoteId, ')
          ..write('serverVersion: $serverVersion, ')
          ..write('etag: $etag, ')
          ..write('title: $title, ')
          ..write('destination: $destination, ')
          ..write('country: $country, ')
          ..write('startDate: $startDate, ')
          ..write('endDate: $endDate, ')
          ..write('status: $status, ')
          ..write('coverImageUrl: $coverImageUrl, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('lastSyncedAt: $lastSyncedAt, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DownloadedFilesTable extends DownloadedFiles
    with TableInfo<$DownloadedFilesTable, DownloadedFileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DownloadedFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageRemoteIdMeta = const VerificationMeta(
    'packageRemoteId',
  );
  @override
  late final GeneratedColumn<String> packageRemoteId = GeneratedColumn<String>(
    'package_remote_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileKeyMeta = const VerificationMeta(
    'fileKey',
  );
  @override
  late final GeneratedColumn<String> fileKey = GeneratedColumn<String>(
    'file_key',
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
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _downloadedAtMeta = const VerificationMeta(
    'downloadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> downloadedAt = GeneratedColumn<DateTime>(
    'downloaded_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageRemoteId,
    fileKey,
    kind,
    localPath,
    mimeType,
    sizeBytes,
    downloadedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'downloaded_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<DownloadedFileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_remote_id')) {
      context.handle(
        _packageRemoteIdMeta,
        packageRemoteId.isAcceptableOrUnknown(
          data['package_remote_id']!,
          _packageRemoteIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageRemoteIdMeta);
    }
    if (data.containsKey('file_key')) {
      context.handle(
        _fileKeyMeta,
        fileKey.isAcceptableOrUnknown(data['file_key']!, _fileKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_fileKeyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('downloaded_at')) {
      context.handle(
        _downloadedAtMeta,
        downloadedAt.isAcceptableOrUnknown(
          data['downloaded_at']!,
          _downloadedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_downloadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageRemoteId, fileKey};
  @override
  DownloadedFileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DownloadedFileRow(
      packageRemoteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_remote_id'],
      )!,
      fileKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      downloadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}downloaded_at'],
      )!,
    );
  }

  @override
  $DownloadedFilesTable createAlias(String alias) {
    return $DownloadedFilesTable(attachedDatabase, alias);
  }
}

class DownloadedFileRow extends DataClass
    implements Insertable<DownloadedFileRow> {
  final String packageRemoteId;
  final String fileKey;
  final String kind;
  final String localPath;
  final String? mimeType;
  final int sizeBytes;
  final DateTime downloadedAt;
  const DownloadedFileRow({
    required this.packageRemoteId,
    required this.fileKey,
    required this.kind,
    required this.localPath,
    this.mimeType,
    required this.sizeBytes,
    required this.downloadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_remote_id'] = Variable<String>(packageRemoteId);
    map['file_key'] = Variable<String>(fileKey);
    map['kind'] = Variable<String>(kind);
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || mimeType != null) {
      map['mime_type'] = Variable<String>(mimeType);
    }
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['downloaded_at'] = Variable<DateTime>(downloadedAt);
    return map;
  }

  DownloadedFilesCompanion toCompanion(bool nullToAbsent) {
    return DownloadedFilesCompanion(
      packageRemoteId: Value(packageRemoteId),
      fileKey: Value(fileKey),
      kind: Value(kind),
      localPath: Value(localPath),
      mimeType: mimeType == null && nullToAbsent
          ? const Value.absent()
          : Value(mimeType),
      sizeBytes: Value(sizeBytes),
      downloadedAt: Value(downloadedAt),
    );
  }

  factory DownloadedFileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DownloadedFileRow(
      packageRemoteId: serializer.fromJson<String>(json['packageRemoteId']),
      fileKey: serializer.fromJson<String>(json['fileKey']),
      kind: serializer.fromJson<String>(json['kind']),
      localPath: serializer.fromJson<String>(json['localPath']),
      mimeType: serializer.fromJson<String?>(json['mimeType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      downloadedAt: serializer.fromJson<DateTime>(json['downloadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packageRemoteId': serializer.toJson<String>(packageRemoteId),
      'fileKey': serializer.toJson<String>(fileKey),
      'kind': serializer.toJson<String>(kind),
      'localPath': serializer.toJson<String>(localPath),
      'mimeType': serializer.toJson<String?>(mimeType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'downloadedAt': serializer.toJson<DateTime>(downloadedAt),
    };
  }

  DownloadedFileRow copyWith({
    String? packageRemoteId,
    String? fileKey,
    String? kind,
    String? localPath,
    Value<String?> mimeType = const Value.absent(),
    int? sizeBytes,
    DateTime? downloadedAt,
  }) => DownloadedFileRow(
    packageRemoteId: packageRemoteId ?? this.packageRemoteId,
    fileKey: fileKey ?? this.fileKey,
    kind: kind ?? this.kind,
    localPath: localPath ?? this.localPath,
    mimeType: mimeType.present ? mimeType.value : this.mimeType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    downloadedAt: downloadedAt ?? this.downloadedAt,
  );
  DownloadedFileRow copyWithCompanion(DownloadedFilesCompanion data) {
    return DownloadedFileRow(
      packageRemoteId: data.packageRemoteId.present
          ? data.packageRemoteId.value
          : this.packageRemoteId,
      fileKey: data.fileKey.present ? data.fileKey.value : this.fileKey,
      kind: data.kind.present ? data.kind.value : this.kind,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      downloadedAt: data.downloadedAt.present
          ? data.downloadedAt.value
          : this.downloadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedFileRow(')
          ..write('packageRemoteId: $packageRemoteId, ')
          ..write('fileKey: $fileKey, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageRemoteId,
    fileKey,
    kind,
    localPath,
    mimeType,
    sizeBytes,
    downloadedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DownloadedFileRow &&
          other.packageRemoteId == this.packageRemoteId &&
          other.fileKey == this.fileKey &&
          other.kind == this.kind &&
          other.localPath == this.localPath &&
          other.mimeType == this.mimeType &&
          other.sizeBytes == this.sizeBytes &&
          other.downloadedAt == this.downloadedAt);
}

class DownloadedFilesCompanion extends UpdateCompanion<DownloadedFileRow> {
  final Value<String> packageRemoteId;
  final Value<String> fileKey;
  final Value<String> kind;
  final Value<String> localPath;
  final Value<String?> mimeType;
  final Value<int> sizeBytes;
  final Value<DateTime> downloadedAt;
  final Value<int> rowid;
  const DownloadedFilesCompanion({
    this.packageRemoteId = const Value.absent(),
    this.fileKey = const Value.absent(),
    this.kind = const Value.absent(),
    this.localPath = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.downloadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DownloadedFilesCompanion.insert({
    required String packageRemoteId,
    required String fileKey,
    required String kind,
    required String localPath,
    this.mimeType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required DateTime downloadedAt,
    this.rowid = const Value.absent(),
  }) : packageRemoteId = Value(packageRemoteId),
       fileKey = Value(fileKey),
       kind = Value(kind),
       localPath = Value(localPath),
       downloadedAt = Value(downloadedAt);
  static Insertable<DownloadedFileRow> custom({
    Expression<String>? packageRemoteId,
    Expression<String>? fileKey,
    Expression<String>? kind,
    Expression<String>? localPath,
    Expression<String>? mimeType,
    Expression<int>? sizeBytes,
    Expression<DateTime>? downloadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageRemoteId != null) 'package_remote_id': packageRemoteId,
      if (fileKey != null) 'file_key': fileKey,
      if (kind != null) 'kind': kind,
      if (localPath != null) 'local_path': localPath,
      if (mimeType != null) 'mime_type': mimeType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (downloadedAt != null) 'downloaded_at': downloadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DownloadedFilesCompanion copyWith({
    Value<String>? packageRemoteId,
    Value<String>? fileKey,
    Value<String>? kind,
    Value<String>? localPath,
    Value<String?>? mimeType,
    Value<int>? sizeBytes,
    Value<DateTime>? downloadedAt,
    Value<int>? rowid,
  }) {
    return DownloadedFilesCompanion(
      packageRemoteId: packageRemoteId ?? this.packageRemoteId,
      fileKey: fileKey ?? this.fileKey,
      kind: kind ?? this.kind,
      localPath: localPath ?? this.localPath,
      mimeType: mimeType ?? this.mimeType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      downloadedAt: downloadedAt ?? this.downloadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageRemoteId.present) {
      map['package_remote_id'] = Variable<String>(packageRemoteId.value);
    }
    if (fileKey.present) {
      map['file_key'] = Variable<String>(fileKey.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (downloadedAt.present) {
      map['downloaded_at'] = Variable<DateTime>(downloadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DownloadedFilesCompanion(')
          ..write('packageRemoteId: $packageRemoteId, ')
          ..write('fileKey: $fileKey, ')
          ..write('kind: $kind, ')
          ..write('localPath: $localPath, ')
          ..write('mimeType: $mimeType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('downloadedAt: $downloadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DownloadedTripsTable downloadedTrips = $DownloadedTripsTable(
    this,
  );
  late final $DownloadedFilesTable downloadedFiles = $DownloadedFilesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    downloadedTrips,
    downloadedFiles,
  ];
}

typedef $$DownloadedTripsTableCreateCompanionBuilder =
    DownloadedTripsCompanion Function({
      required String remoteId,
      Value<int> serverVersion,
      Value<String> etag,
      required String title,
      required String destination,
      required String country,
      required DateTime startDate,
      required DateTime endDate,
      required String status,
      Value<String?> coverImageUrl,
      Value<DateTime?> expiresAt,
      required DateTime downloadedAt,
      required DateTime lastSyncedAt,
      required String payloadJson,
      Value<int> rowid,
    });
typedef $$DownloadedTripsTableUpdateCompanionBuilder =
    DownloadedTripsCompanion Function({
      Value<String> remoteId,
      Value<int> serverVersion,
      Value<String> etag,
      Value<String> title,
      Value<String> destination,
      Value<String> country,
      Value<DateTime> startDate,
      Value<DateTime> endDate,
      Value<String> status,
      Value<String?> coverImageUrl,
      Value<DateTime?> expiresAt,
      Value<DateTime> downloadedAt,
      Value<DateTime> lastSyncedAt,
      Value<String> payloadJson,
      Value<int> rowid,
    });

class $$DownloadedTripsTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadedTripsTable> {
  $$DownloadedTripsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverImageUrl => $composableBuilder(
    column: $table.coverImageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadedTripsTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadedTripsTable> {
  $$DownloadedTripsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get remoteId => $composableBuilder(
    column: $table.remoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etag => $composableBuilder(
    column: $table.etag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverImageUrl => $composableBuilder(
    column: $table.coverImageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadedTripsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadedTripsTable> {
  $$DownloadedTripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get remoteId =>
      $composableBuilder(column: $table.remoteId, builder: (column) => column);

  GeneratedColumn<int> get serverVersion => $composableBuilder(
    column: $table.serverVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get destination => $composableBuilder(
    column: $table.destination,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get coverImageUrl => $composableBuilder(
    column: $table.coverImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSyncedAt => $composableBuilder(
    column: $table.lastSyncedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );
}

class $$DownloadedTripsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadedTripsTable,
          DownloadedTripRow,
          $$DownloadedTripsTableFilterComposer,
          $$DownloadedTripsTableOrderingComposer,
          $$DownloadedTripsTableAnnotationComposer,
          $$DownloadedTripsTableCreateCompanionBuilder,
          $$DownloadedTripsTableUpdateCompanionBuilder,
          (
            DownloadedTripRow,
            BaseReferences<
              _$AppDatabase,
              $DownloadedTripsTable,
              DownloadedTripRow
            >,
          ),
          DownloadedTripRow,
          PrefetchHooks Function()
        > {
  $$DownloadedTripsTableTableManager(
    _$AppDatabase db,
    $DownloadedTripsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadedTripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadedTripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadedTripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> remoteId = const Value.absent(),
                Value<int> serverVersion = const Value.absent(),
                Value<String> etag = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> destination = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> endDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> coverImageUrl = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
                Value<DateTime> lastSyncedAt = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadedTripsCompanion(
                remoteId: remoteId,
                serverVersion: serverVersion,
                etag: etag,
                title: title,
                destination: destination,
                country: country,
                startDate: startDate,
                endDate: endDate,
                status: status,
                coverImageUrl: coverImageUrl,
                expiresAt: expiresAt,
                downloadedAt: downloadedAt,
                lastSyncedAt: lastSyncedAt,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String remoteId,
                Value<int> serverVersion = const Value.absent(),
                Value<String> etag = const Value.absent(),
                required String title,
                required String destination,
                required String country,
                required DateTime startDate,
                required DateTime endDate,
                required String status,
                Value<String?> coverImageUrl = const Value.absent(),
                Value<DateTime?> expiresAt = const Value.absent(),
                required DateTime downloadedAt,
                required DateTime lastSyncedAt,
                required String payloadJson,
                Value<int> rowid = const Value.absent(),
              }) => DownloadedTripsCompanion.insert(
                remoteId: remoteId,
                serverVersion: serverVersion,
                etag: etag,
                title: title,
                destination: destination,
                country: country,
                startDate: startDate,
                endDate: endDate,
                status: status,
                coverImageUrl: coverImageUrl,
                expiresAt: expiresAt,
                downloadedAt: downloadedAt,
                lastSyncedAt: lastSyncedAt,
                payloadJson: payloadJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadedTripsTable, DownloadedTripRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadedTripsTable,
                    DownloadedTripRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadedTripsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadedTripsTable,
      DownloadedTripRow,
      $$DownloadedTripsTableFilterComposer,
      $$DownloadedTripsTableOrderingComposer,
      $$DownloadedTripsTableAnnotationComposer,
      $$DownloadedTripsTableCreateCompanionBuilder,
      $$DownloadedTripsTableUpdateCompanionBuilder,
      (
        DownloadedTripRow,
        BaseReferences<_$AppDatabase, $DownloadedTripsTable, DownloadedTripRow>,
      ),
      DownloadedTripRow,
      PrefetchHooks Function()
    >;
typedef $$DownloadedFilesTableCreateCompanionBuilder =
    DownloadedFilesCompanion Function({
      required String packageRemoteId,
      required String fileKey,
      required String kind,
      required String localPath,
      Value<String?> mimeType,
      Value<int> sizeBytes,
      required DateTime downloadedAt,
      Value<int> rowid,
    });
typedef $$DownloadedFilesTableUpdateCompanionBuilder =
    DownloadedFilesCompanion Function({
      Value<String> packageRemoteId,
      Value<String> fileKey,
      Value<String> kind,
      Value<String> localPath,
      Value<String?> mimeType,
      Value<int> sizeBytes,
      Value<DateTime> downloadedAt,
      Value<int> rowid,
    });

class $$DownloadedFilesTableFilterComposer
    extends Composer<_$AppDatabase, $DownloadedFilesTable> {
  $$DownloadedFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageRemoteId => $composableBuilder(
    column: $table.packageRemoteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileKey => $composableBuilder(
    column: $table.fileKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DownloadedFilesTableOrderingComposer
    extends Composer<_$AppDatabase, $DownloadedFilesTable> {
  $$DownloadedFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageRemoteId => $composableBuilder(
    column: $table.packageRemoteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileKey => $composableBuilder(
    column: $table.fileKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DownloadedFilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DownloadedFilesTable> {
  $$DownloadedFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageRemoteId => $composableBuilder(
    column: $table.packageRemoteId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fileKey =>
      $composableBuilder(column: $table.fileKey, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get downloadedAt => $composableBuilder(
    column: $table.downloadedAt,
    builder: (column) => column,
  );
}

class $$DownloadedFilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DownloadedFilesTable,
          DownloadedFileRow,
          $$DownloadedFilesTableFilterComposer,
          $$DownloadedFilesTableOrderingComposer,
          $$DownloadedFilesTableAnnotationComposer,
          $$DownloadedFilesTableCreateCompanionBuilder,
          $$DownloadedFilesTableUpdateCompanionBuilder,
          (
            DownloadedFileRow,
            BaseReferences<
              _$AppDatabase,
              $DownloadedFilesTable,
              DownloadedFileRow
            >,
          ),
          DownloadedFileRow,
          PrefetchHooks Function()
        > {
  $$DownloadedFilesTableTableManager(
    _$AppDatabase db,
    $DownloadedFilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DownloadedFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DownloadedFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DownloadedFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageRemoteId = const Value.absent(),
                Value<String> fileKey = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String?> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> downloadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DownloadedFilesCompanion(
                packageRemoteId: packageRemoteId,
                fileKey: fileKey,
                kind: kind,
                localPath: localPath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageRemoteId,
                required String fileKey,
                required String kind,
                required String localPath,
                Value<String?> mimeType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                required DateTime downloadedAt,
                Value<int> rowid = const Value.absent(),
              }) => DownloadedFilesCompanion.insert(
                packageRemoteId: packageRemoteId,
                fileKey: fileKey,
                kind: kind,
                localPath: localPath,
                mimeType: mimeType,
                sizeBytes: sizeBytes,
                downloadedAt: downloadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DownloadedFilesTable, DownloadedFileRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DownloadedFilesTable,
                    DownloadedFileRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DownloadedFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DownloadedFilesTable,
      DownloadedFileRow,
      $$DownloadedFilesTableFilterComposer,
      $$DownloadedFilesTableOrderingComposer,
      $$DownloadedFilesTableAnnotationComposer,
      $$DownloadedFilesTableCreateCompanionBuilder,
      $$DownloadedFilesTableUpdateCompanionBuilder,
      (
        DownloadedFileRow,
        BaseReferences<_$AppDatabase, $DownloadedFilesTable, DownloadedFileRow>,
      ),
      DownloadedFileRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DownloadedTripsTableTableManager get downloadedTrips =>
      $$DownloadedTripsTableTableManager(_db, _db.downloadedTrips);
  $$DownloadedFilesTableTableManager get downloadedFiles =>
      $$DownloadedFilesTableTableManager(_db, _db.downloadedFiles);
}
