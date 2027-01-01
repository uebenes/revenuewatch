// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $RcProjectsTable extends RcProjects with TableInfo<$RcProjectsTable, RcProjectRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcProjectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _iconUrlMeta = const VerificationMeta('iconUrl');
  @override
  late final GeneratedColumn<String> iconUrl = GeneratedColumn<String>(
    'icon_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconUrlLargeMeta = const VerificationMeta('iconUrlLarge');
  @override
  late final GeneratedColumn<String> iconUrlLarge = GeneratedColumn<String>(
    'icon_url_large',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maskedKeyMeta = const VerificationMeta('maskedKey');
  @override
  late final GeneratedColumn<String> maskedKey = GeneratedColumn<String>(
    'masked_key',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastListedAtMeta = const VerificationMeta('lastListedAt');
  @override
  late final GeneratedColumn<int> lastListedAt = GeneratedColumn<int>(
    'last_listed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, iconUrl, iconUrlLarge, maskedKey, status, lastListedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_projects';
  @override
  VerificationContext validateIntegrity(Insertable<RcProjectRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_url')) {
      context.handle(_iconUrlMeta, iconUrl.isAcceptableOrUnknown(data['icon_url']!, _iconUrlMeta));
    }
    if (data.containsKey('icon_url_large')) {
      context.handle(_iconUrlLargeMeta, iconUrlLarge.isAcceptableOrUnknown(data['icon_url_large']!, _iconUrlLargeMeta));
    }
    if (data.containsKey('masked_key')) {
      context.handle(_maskedKeyMeta, maskedKey.isAcceptableOrUnknown(data['masked_key']!, _maskedKeyMeta));
    } else if (isInserting) {
      context.missing(_maskedKeyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('last_listed_at')) {
      context.handle(_lastListedAtMeta, lastListedAt.isAcceptableOrUnknown(data['last_listed_at']!, _lastListedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RcProjectRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcProjectRow(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      iconUrl: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon_url']),
      iconUrlLarge: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}icon_url_large']),
      maskedKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}masked_key'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      lastListedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_listed_at']),
    );
  }

  @override
  $RcProjectsTable createAlias(String alias) {
    return $RcProjectsTable(attachedDatabase, alias);
  }
}

class RcProjectRow extends DataClass implements Insertable<RcProjectRow> {
  final String id;
  final String name;
  final String? iconUrl;
  final String? iconUrlLarge;

  /// Maskierter Key für die Anzeige (`maskKey`), nie der Key selbst.
  final String maskedKey;

  /// connected|reauthRequired|historical
  final String status;

  /// Letzter erfolgreicher Abruf von Name und Icon-URL (ms).
  final int? lastListedAt;
  const RcProjectRow({
    required this.id,
    required this.name,
    this.iconUrl,
    this.iconUrlLarge,
    required this.maskedKey,
    required this.status,
    this.lastListedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || iconUrl != null) {
      map['icon_url'] = Variable<String>(iconUrl);
    }
    if (!nullToAbsent || iconUrlLarge != null) {
      map['icon_url_large'] = Variable<String>(iconUrlLarge);
    }
    map['masked_key'] = Variable<String>(maskedKey);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastListedAt != null) {
      map['last_listed_at'] = Variable<int>(lastListedAt);
    }
    return map;
  }

  RcProjectsCompanion toCompanion(bool nullToAbsent) {
    return RcProjectsCompanion(
      id: Value(id),
      name: Value(name),
      iconUrl: iconUrl == null && nullToAbsent ? const Value.absent() : Value(iconUrl),
      iconUrlLarge: iconUrlLarge == null && nullToAbsent ? const Value.absent() : Value(iconUrlLarge),
      maskedKey: Value(maskedKey),
      status: Value(status),
      lastListedAt: lastListedAt == null && nullToAbsent ? const Value.absent() : Value(lastListedAt),
    );
  }

  factory RcProjectRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcProjectRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconUrl: serializer.fromJson<String?>(json['iconUrl']),
      iconUrlLarge: serializer.fromJson<String?>(json['iconUrlLarge']),
      maskedKey: serializer.fromJson<String>(json['maskedKey']),
      status: serializer.fromJson<String>(json['status']),
      lastListedAt: serializer.fromJson<int?>(json['lastListedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'iconUrl': serializer.toJson<String?>(iconUrl),
      'iconUrlLarge': serializer.toJson<String?>(iconUrlLarge),
      'maskedKey': serializer.toJson<String>(maskedKey),
      'status': serializer.toJson<String>(status),
      'lastListedAt': serializer.toJson<int?>(lastListedAt),
    };
  }

  RcProjectRow copyWith({
    String? id,
    String? name,
    Value<String?> iconUrl = const Value.absent(),
    Value<String?> iconUrlLarge = const Value.absent(),
    String? maskedKey,
    String? status,
    Value<int?> lastListedAt = const Value.absent(),
  }) => RcProjectRow(
    id: id ?? this.id,
    name: name ?? this.name,
    iconUrl: iconUrl.present ? iconUrl.value : this.iconUrl,
    iconUrlLarge: iconUrlLarge.present ? iconUrlLarge.value : this.iconUrlLarge,
    maskedKey: maskedKey ?? this.maskedKey,
    status: status ?? this.status,
    lastListedAt: lastListedAt.present ? lastListedAt.value : this.lastListedAt,
  );
  RcProjectRow copyWithCompanion(RcProjectsCompanion data) {
    return RcProjectRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconUrl: data.iconUrl.present ? data.iconUrl.value : this.iconUrl,
      iconUrlLarge: data.iconUrlLarge.present ? data.iconUrlLarge.value : this.iconUrlLarge,
      maskedKey: data.maskedKey.present ? data.maskedKey.value : this.maskedKey,
      status: data.status.present ? data.status.value : this.status,
      lastListedAt: data.lastListedAt.present ? data.lastListedAt.value : this.lastListedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcProjectRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconUrl: $iconUrl, ')
          ..write('iconUrlLarge: $iconUrlLarge, ')
          ..write('maskedKey: $maskedKey, ')
          ..write('status: $status, ')
          ..write('lastListedAt: $lastListedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, iconUrl, iconUrlLarge, maskedKey, status, lastListedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcProjectRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconUrl == this.iconUrl &&
          other.iconUrlLarge == this.iconUrlLarge &&
          other.maskedKey == this.maskedKey &&
          other.status == this.status &&
          other.lastListedAt == this.lastListedAt);
}

class RcProjectsCompanion extends UpdateCompanion<RcProjectRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> iconUrl;
  final Value<String?> iconUrlLarge;
  final Value<String> maskedKey;
  final Value<String> status;
  final Value<int?> lastListedAt;
  final Value<int> rowid;
  const RcProjectsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconUrl = const Value.absent(),
    this.iconUrlLarge = const Value.absent(),
    this.maskedKey = const Value.absent(),
    this.status = const Value.absent(),
    this.lastListedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcProjectsCompanion.insert({
    required String id,
    required String name,
    this.iconUrl = const Value.absent(),
    this.iconUrlLarge = const Value.absent(),
    required String maskedKey,
    required String status,
    this.lastListedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       maskedKey = Value(maskedKey),
       status = Value(status);
  static Insertable<RcProjectRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? iconUrl,
    Expression<String>? iconUrlLarge,
    Expression<String>? maskedKey,
    Expression<String>? status,
    Expression<int>? lastListedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconUrl != null) 'icon_url': iconUrl,
      if (iconUrlLarge != null) 'icon_url_large': iconUrlLarge,
      if (maskedKey != null) 'masked_key': maskedKey,
      if (status != null) 'status': status,
      if (lastListedAt != null) 'last_listed_at': lastListedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcProjectsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? iconUrl,
    Value<String?>? iconUrlLarge,
    Value<String>? maskedKey,
    Value<String>? status,
    Value<int?>? lastListedAt,
    Value<int>? rowid,
  }) {
    return RcProjectsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconUrl: iconUrl ?? this.iconUrl,
      iconUrlLarge: iconUrlLarge ?? this.iconUrlLarge,
      maskedKey: maskedKey ?? this.maskedKey,
      status: status ?? this.status,
      lastListedAt: lastListedAt ?? this.lastListedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconUrl.present) {
      map['icon_url'] = Variable<String>(iconUrl.value);
    }
    if (iconUrlLarge.present) {
      map['icon_url_large'] = Variable<String>(iconUrlLarge.value);
    }
    if (maskedKey.present) {
      map['masked_key'] = Variable<String>(maskedKey.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastListedAt.present) {
      map['last_listed_at'] = Variable<int>(lastListedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcProjectsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconUrl: $iconUrl, ')
          ..write('iconUrlLarge: $iconUrlLarge, ')
          ..write('maskedKey: $maskedKey, ')
          ..write('status: $status, ')
          ..write('lastListedAt: $lastListedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcChartPointsTable extends RcChartPoints with TableInfo<$RcChartPointsTable, RcChartPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcChartPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chartMeta = const VerificationMeta('chart');
  @override
  late final GeneratedColumn<String> chart = GeneratedColumn<String>(
    'chart',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionMeta = const VerificationMeta('resolution');
  @override
  late final GeneratedColumn<String> resolution = GeneratedColumn<String>(
    'resolution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incompleteMeta = const VerificationMeta('incomplete');
  @override
  late final GeneratedColumn<bool> incomplete = GeneratedColumn<bool>(
    'incomplete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("incomplete" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filterKeyMeta = const VerificationMeta('filterKey');
  @override
  late final GeneratedColumn<String> filterKey = GeneratedColumn<String>(
    'filter_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    chart,
    resolution,
    currency,
    date,
    value,
    incomplete,
    fetchedAt,
    filterKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_chart_points';
  @override
  VerificationContext validateIntegrity(Insertable<RcChartPoint> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('chart')) {
      context.handle(_chartMeta, chart.isAcceptableOrUnknown(data['chart']!, _chartMeta));
    } else if (isInserting) {
      context.missing(_chartMeta);
    }
    if (data.containsKey('resolution')) {
      context.handle(_resolutionMeta, resolution.isAcceptableOrUnknown(data['resolution']!, _resolutionMeta));
    } else if (isInserting) {
      context.missing(_resolutionMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    }
    if (data.containsKey('incomplete')) {
      context.handle(_incompleteMeta, incomplete.isAcceptableOrUnknown(data['incomplete']!, _incompleteMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('filter_key')) {
      context.handle(_filterKeyMeta, filterKey.isAcceptableOrUnknown(data['filter_key']!, _filterKeyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, chart, resolution, currency, filterKey, date};
  @override
  RcChartPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcChartPoint(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      chart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}chart'])!,
      resolution: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}resolution'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}value']),
      incomplete: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}incomplete'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
      filterKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}filter_key'])!,
    );
  }

  @override
  $RcChartPointsTable createAlias(String alias) {
    return $RcChartPointsTable(attachedDatabase, alias);
  }
}

class RcChartPoint extends DataClass implements Insertable<RcChartPoint> {
  final String project;
  final String chart;
  final String resolution;
  final String currency;
  final String date;
  final double? value;
  final bool incomplete;
  final int fetchedAt;

  /// Filter als kanonisch sortiertes JSON; '' = ungefiltert (Schema v2).
  final String filterKey;
  const RcChartPoint({
    required this.project,
    required this.chart,
    required this.resolution,
    required this.currency,
    required this.date,
    this.value,
    required this.incomplete,
    required this.fetchedAt,
    required this.filterKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['chart'] = Variable<String>(chart);
    map['resolution'] = Variable<String>(resolution);
    map['currency'] = Variable<String>(currency);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<double>(value);
    }
    map['incomplete'] = Variable<bool>(incomplete);
    map['fetched_at'] = Variable<int>(fetchedAt);
    map['filter_key'] = Variable<String>(filterKey);
    return map;
  }

  RcChartPointsCompanion toCompanion(bool nullToAbsent) {
    return RcChartPointsCompanion(
      project: Value(project),
      chart: Value(chart),
      resolution: Value(resolution),
      currency: Value(currency),
      date: Value(date),
      value: value == null && nullToAbsent ? const Value.absent() : Value(value),
      incomplete: Value(incomplete),
      fetchedAt: Value(fetchedAt),
      filterKey: Value(filterKey),
    );
  }

  factory RcChartPoint.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcChartPoint(
      project: serializer.fromJson<String>(json['project']),
      chart: serializer.fromJson<String>(json['chart']),
      resolution: serializer.fromJson<String>(json['resolution']),
      currency: serializer.fromJson<String>(json['currency']),
      date: serializer.fromJson<String>(json['date']),
      value: serializer.fromJson<double?>(json['value']),
      incomplete: serializer.fromJson<bool>(json['incomplete']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
      filterKey: serializer.fromJson<String>(json['filterKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'chart': serializer.toJson<String>(chart),
      'resolution': serializer.toJson<String>(resolution),
      'currency': serializer.toJson<String>(currency),
      'date': serializer.toJson<String>(date),
      'value': serializer.toJson<double?>(value),
      'incomplete': serializer.toJson<bool>(incomplete),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
      'filterKey': serializer.toJson<String>(filterKey),
    };
  }

  RcChartPoint copyWith({
    String? project,
    String? chart,
    String? resolution,
    String? currency,
    String? date,
    Value<double?> value = const Value.absent(),
    bool? incomplete,
    int? fetchedAt,
    String? filterKey,
  }) => RcChartPoint(
    project: project ?? this.project,
    chart: chart ?? this.chart,
    resolution: resolution ?? this.resolution,
    currency: currency ?? this.currency,
    date: date ?? this.date,
    value: value.present ? value.value : this.value,
    incomplete: incomplete ?? this.incomplete,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    filterKey: filterKey ?? this.filterKey,
  );
  RcChartPoint copyWithCompanion(RcChartPointsCompanion data) {
    return RcChartPoint(
      project: data.project.present ? data.project.value : this.project,
      chart: data.chart.present ? data.chart.value : this.chart,
      resolution: data.resolution.present ? data.resolution.value : this.resolution,
      currency: data.currency.present ? data.currency.value : this.currency,
      date: data.date.present ? data.date.value : this.date,
      value: data.value.present ? data.value.value : this.value,
      incomplete: data.incomplete.present ? data.incomplete.value : this.incomplete,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      filterKey: data.filterKey.present ? data.filterKey.value : this.filterKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcChartPoint(')
          ..write('project: $project, ')
          ..write('chart: $chart, ')
          ..write('resolution: $resolution, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('incomplete: $incomplete, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('filterKey: $filterKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(project, chart, resolution, currency, date, value, incomplete, fetchedAt, filterKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcChartPoint &&
          other.project == this.project &&
          other.chart == this.chart &&
          other.resolution == this.resolution &&
          other.currency == this.currency &&
          other.date == this.date &&
          other.value == this.value &&
          other.incomplete == this.incomplete &&
          other.fetchedAt == this.fetchedAt &&
          other.filterKey == this.filterKey);
}

class RcChartPointsCompanion extends UpdateCompanion<RcChartPoint> {
  final Value<String> project;
  final Value<String> chart;
  final Value<String> resolution;
  final Value<String> currency;
  final Value<String> date;
  final Value<double?> value;
  final Value<bool> incomplete;
  final Value<int> fetchedAt;
  final Value<String> filterKey;
  final Value<int> rowid;
  const RcChartPointsCompanion({
    this.project = const Value.absent(),
    this.chart = const Value.absent(),
    this.resolution = const Value.absent(),
    this.currency = const Value.absent(),
    this.date = const Value.absent(),
    this.value = const Value.absent(),
    this.incomplete = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.filterKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcChartPointsCompanion.insert({
    required String project,
    required String chart,
    required String resolution,
    required String currency,
    required String date,
    this.value = const Value.absent(),
    this.incomplete = const Value.absent(),
    required int fetchedAt,
    this.filterKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       chart = Value(chart),
       resolution = Value(resolution),
       currency = Value(currency),
       date = Value(date),
       fetchedAt = Value(fetchedAt);
  static Insertable<RcChartPoint> custom({
    Expression<String>? project,
    Expression<String>? chart,
    Expression<String>? resolution,
    Expression<String>? currency,
    Expression<String>? date,
    Expression<double>? value,
    Expression<bool>? incomplete,
    Expression<int>? fetchedAt,
    Expression<String>? filterKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (chart != null) 'chart': chart,
      if (resolution != null) 'resolution': resolution,
      if (currency != null) 'currency': currency,
      if (date != null) 'date': date,
      if (value != null) 'value': value,
      if (incomplete != null) 'incomplete': incomplete,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (filterKey != null) 'filter_key': filterKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcChartPointsCompanion copyWith({
    Value<String>? project,
    Value<String>? chart,
    Value<String>? resolution,
    Value<String>? currency,
    Value<String>? date,
    Value<double?>? value,
    Value<bool>? incomplete,
    Value<int>? fetchedAt,
    Value<String>? filterKey,
    Value<int>? rowid,
  }) {
    return RcChartPointsCompanion(
      project: project ?? this.project,
      chart: chart ?? this.chart,
      resolution: resolution ?? this.resolution,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      value: value ?? this.value,
      incomplete: incomplete ?? this.incomplete,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      filterKey: filterKey ?? this.filterKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (chart.present) {
      map['chart'] = Variable<String>(chart.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(resolution.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (incomplete.present) {
      map['incomplete'] = Variable<bool>(incomplete.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (filterKey.present) {
      map['filter_key'] = Variable<String>(filterKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcChartPointsCompanion(')
          ..write('project: $project, ')
          ..write('chart: $chart, ')
          ..write('resolution: $resolution, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('incomplete: $incomplete, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('filterKey: $filterKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcChartFetchesTable extends RcChartFetches with TableInfo<$RcChartFetchesTable, RcChartFetche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcChartFetchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chartMeta = const VerificationMeta('chart');
  @override
  late final GeneratedColumn<String> chart = GeneratedColumn<String>(
    'chart',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutionMeta = const VerificationMeta('resolution');
  @override
  late final GeneratedColumn<String> resolution = GeneratedColumn<String>(
    'resolution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeStartMeta = const VerificationMeta('rangeStart');
  @override
  late final GeneratedColumn<String> rangeStart = GeneratedColumn<String>(
    'range_start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rangeEndMeta = const VerificationMeta('rangeEnd');
  @override
  late final GeneratedColumn<String> rangeEnd = GeneratedColumn<String>(
    'range_end',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excludedMeta = const VerificationMeta('excluded');
  @override
  late final GeneratedColumn<int> excluded = GeneratedColumn<int>(
    'excluded',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filterKeyMeta = const VerificationMeta('filterKey');
  @override
  late final GeneratedColumn<String> filterKey = GeneratedColumn<String>(
    'filter_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    chart,
    resolution,
    currency,
    rangeStart,
    rangeEnd,
    excluded,
    fetchedAt,
    filterKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_chart_fetches';
  @override
  VerificationContext validateIntegrity(Insertable<RcChartFetche> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('chart')) {
      context.handle(_chartMeta, chart.isAcceptableOrUnknown(data['chart']!, _chartMeta));
    } else if (isInserting) {
      context.missing(_chartMeta);
    }
    if (data.containsKey('resolution')) {
      context.handle(_resolutionMeta, resolution.isAcceptableOrUnknown(data['resolution']!, _resolutionMeta));
    } else if (isInserting) {
      context.missing(_resolutionMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('range_start')) {
      context.handle(_rangeStartMeta, rangeStart.isAcceptableOrUnknown(data['range_start']!, _rangeStartMeta));
    } else if (isInserting) {
      context.missing(_rangeStartMeta);
    }
    if (data.containsKey('range_end')) {
      context.handle(_rangeEndMeta, rangeEnd.isAcceptableOrUnknown(data['range_end']!, _rangeEndMeta));
    } else if (isInserting) {
      context.missing(_rangeEndMeta);
    }
    if (data.containsKey('excluded')) {
      context.handle(_excludedMeta, excluded.isAcceptableOrUnknown(data['excluded']!, _excludedMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    if (data.containsKey('filter_key')) {
      context.handle(_filterKeyMeta, filterKey.isAcceptableOrUnknown(data['filter_key']!, _filterKeyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, chart, resolution, currency, filterKey, rangeStart, rangeEnd};
  @override
  RcChartFetche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcChartFetche(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      chart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}chart'])!,
      resolution: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}resolution'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      rangeStart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}range_start'])!,
      rangeEnd: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}range_end'])!,
      excluded: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}excluded'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
      filterKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}filter_key'])!,
    );
  }

  @override
  $RcChartFetchesTable createAlias(String alias) {
    return $RcChartFetchesTable(attachedDatabase, alias);
  }
}

class RcChartFetche extends DataClass implements Insertable<RcChartFetche> {
  final String project;
  final String chart;
  final String resolution;
  final String currency;
  final String rangeStart;
  final String rangeEnd;
  final int excluded;
  final int fetchedAt;
  final String filterKey;
  const RcChartFetche({
    required this.project,
    required this.chart,
    required this.resolution,
    required this.currency,
    required this.rangeStart,
    required this.rangeEnd,
    required this.excluded,
    required this.fetchedAt,
    required this.filterKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['chart'] = Variable<String>(chart);
    map['resolution'] = Variable<String>(resolution);
    map['currency'] = Variable<String>(currency);
    map['range_start'] = Variable<String>(rangeStart);
    map['range_end'] = Variable<String>(rangeEnd);
    map['excluded'] = Variable<int>(excluded);
    map['fetched_at'] = Variable<int>(fetchedAt);
    map['filter_key'] = Variable<String>(filterKey);
    return map;
  }

  RcChartFetchesCompanion toCompanion(bool nullToAbsent) {
    return RcChartFetchesCompanion(
      project: Value(project),
      chart: Value(chart),
      resolution: Value(resolution),
      currency: Value(currency),
      rangeStart: Value(rangeStart),
      rangeEnd: Value(rangeEnd),
      excluded: Value(excluded),
      fetchedAt: Value(fetchedAt),
      filterKey: Value(filterKey),
    );
  }

  factory RcChartFetche.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcChartFetche(
      project: serializer.fromJson<String>(json['project']),
      chart: serializer.fromJson<String>(json['chart']),
      resolution: serializer.fromJson<String>(json['resolution']),
      currency: serializer.fromJson<String>(json['currency']),
      rangeStart: serializer.fromJson<String>(json['rangeStart']),
      rangeEnd: serializer.fromJson<String>(json['rangeEnd']),
      excluded: serializer.fromJson<int>(json['excluded']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
      filterKey: serializer.fromJson<String>(json['filterKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'chart': serializer.toJson<String>(chart),
      'resolution': serializer.toJson<String>(resolution),
      'currency': serializer.toJson<String>(currency),
      'rangeStart': serializer.toJson<String>(rangeStart),
      'rangeEnd': serializer.toJson<String>(rangeEnd),
      'excluded': serializer.toJson<int>(excluded),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
      'filterKey': serializer.toJson<String>(filterKey),
    };
  }

  RcChartFetche copyWith({
    String? project,
    String? chart,
    String? resolution,
    String? currency,
    String? rangeStart,
    String? rangeEnd,
    int? excluded,
    int? fetchedAt,
    String? filterKey,
  }) => RcChartFetche(
    project: project ?? this.project,
    chart: chart ?? this.chart,
    resolution: resolution ?? this.resolution,
    currency: currency ?? this.currency,
    rangeStart: rangeStart ?? this.rangeStart,
    rangeEnd: rangeEnd ?? this.rangeEnd,
    excluded: excluded ?? this.excluded,
    fetchedAt: fetchedAt ?? this.fetchedAt,
    filterKey: filterKey ?? this.filterKey,
  );
  RcChartFetche copyWithCompanion(RcChartFetchesCompanion data) {
    return RcChartFetche(
      project: data.project.present ? data.project.value : this.project,
      chart: data.chart.present ? data.chart.value : this.chart,
      resolution: data.resolution.present ? data.resolution.value : this.resolution,
      currency: data.currency.present ? data.currency.value : this.currency,
      rangeStart: data.rangeStart.present ? data.rangeStart.value : this.rangeStart,
      rangeEnd: data.rangeEnd.present ? data.rangeEnd.value : this.rangeEnd,
      excluded: data.excluded.present ? data.excluded.value : this.excluded,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
      filterKey: data.filterKey.present ? data.filterKey.value : this.filterKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcChartFetche(')
          ..write('project: $project, ')
          ..write('chart: $chart, ')
          ..write('resolution: $resolution, ')
          ..write('currency: $currency, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('excluded: $excluded, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('filterKey: $filterKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(project, chart, resolution, currency, rangeStart, rangeEnd, excluded, fetchedAt, filterKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcChartFetche &&
          other.project == this.project &&
          other.chart == this.chart &&
          other.resolution == this.resolution &&
          other.currency == this.currency &&
          other.rangeStart == this.rangeStart &&
          other.rangeEnd == this.rangeEnd &&
          other.excluded == this.excluded &&
          other.fetchedAt == this.fetchedAt &&
          other.filterKey == this.filterKey);
}

class RcChartFetchesCompanion extends UpdateCompanion<RcChartFetche> {
  final Value<String> project;
  final Value<String> chart;
  final Value<String> resolution;
  final Value<String> currency;
  final Value<String> rangeStart;
  final Value<String> rangeEnd;
  final Value<int> excluded;
  final Value<int> fetchedAt;
  final Value<String> filterKey;
  final Value<int> rowid;
  const RcChartFetchesCompanion({
    this.project = const Value.absent(),
    this.chart = const Value.absent(),
    this.resolution = const Value.absent(),
    this.currency = const Value.absent(),
    this.rangeStart = const Value.absent(),
    this.rangeEnd = const Value.absent(),
    this.excluded = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.filterKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcChartFetchesCompanion.insert({
    required String project,
    required String chart,
    required String resolution,
    required String currency,
    required String rangeStart,
    required String rangeEnd,
    this.excluded = const Value.absent(),
    required int fetchedAt,
    this.filterKey = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       chart = Value(chart),
       resolution = Value(resolution),
       currency = Value(currency),
       rangeStart = Value(rangeStart),
       rangeEnd = Value(rangeEnd),
       fetchedAt = Value(fetchedAt);
  static Insertable<RcChartFetche> custom({
    Expression<String>? project,
    Expression<String>? chart,
    Expression<String>? resolution,
    Expression<String>? currency,
    Expression<String>? rangeStart,
    Expression<String>? rangeEnd,
    Expression<int>? excluded,
    Expression<int>? fetchedAt,
    Expression<String>? filterKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (chart != null) 'chart': chart,
      if (resolution != null) 'resolution': resolution,
      if (currency != null) 'currency': currency,
      if (rangeStart != null) 'range_start': rangeStart,
      if (rangeEnd != null) 'range_end': rangeEnd,
      if (excluded != null) 'excluded': excluded,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (filterKey != null) 'filter_key': filterKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcChartFetchesCompanion copyWith({
    Value<String>? project,
    Value<String>? chart,
    Value<String>? resolution,
    Value<String>? currency,
    Value<String>? rangeStart,
    Value<String>? rangeEnd,
    Value<int>? excluded,
    Value<int>? fetchedAt,
    Value<String>? filterKey,
    Value<int>? rowid,
  }) {
    return RcChartFetchesCompanion(
      project: project ?? this.project,
      chart: chart ?? this.chart,
      resolution: resolution ?? this.resolution,
      currency: currency ?? this.currency,
      rangeStart: rangeStart ?? this.rangeStart,
      rangeEnd: rangeEnd ?? this.rangeEnd,
      excluded: excluded ?? this.excluded,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      filterKey: filterKey ?? this.filterKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (chart.present) {
      map['chart'] = Variable<String>(chart.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(resolution.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rangeStart.present) {
      map['range_start'] = Variable<String>(rangeStart.value);
    }
    if (rangeEnd.present) {
      map['range_end'] = Variable<String>(rangeEnd.value);
    }
    if (excluded.present) {
      map['excluded'] = Variable<int>(excluded.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (filterKey.present) {
      map['filter_key'] = Variable<String>(filterKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcChartFetchesCompanion(')
          ..write('project: $project, ')
          ..write('chart: $chart, ')
          ..write('resolution: $resolution, ')
          ..write('currency: $currency, ')
          ..write('rangeStart: $rangeStart, ')
          ..write('rangeEnd: $rangeEnd, ')
          ..write('excluded: $excluded, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('filterKey: $filterKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcOverviewTable extends RcOverview with TableInfo<$RcOverviewTable, RcOverviewData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcOverviewTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mrrMeta = const VerificationMeta('mrr');
  @override
  late final GeneratedColumn<double> mrr = GeneratedColumn<double>(
    'mrr',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeSubscriptionsMeta = const VerificationMeta('activeSubscriptions');
  @override
  late final GeneratedColumn<double> activeSubscriptions = GeneratedColumn<double>(
    'active_subscriptions',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeCustomers28dMeta = const VerificationMeta('activeCustomers28d');
  @override
  late final GeneratedColumn<double> activeCustomers28d = GeneratedColumn<double>(
    'active_customers28d',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeTrialsMeta = const VerificationMeta('activeTrials');
  @override
  late final GeneratedColumn<double> activeTrials = GeneratedColumn<double>(
    'active_trials',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revenue28dMeta = const VerificationMeta('revenue28d');
  @override
  late final GeneratedColumn<double> revenue28d = GeneratedColumn<double>(
    'revenue28d',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    currency,
    mrr,
    activeSubscriptions,
    activeCustomers28d,
    activeTrials,
    revenue28d,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_overview';
  @override
  VerificationContext validateIntegrity(Insertable<RcOverviewData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('mrr')) {
      context.handle(_mrrMeta, mrr.isAcceptableOrUnknown(data['mrr']!, _mrrMeta));
    }
    if (data.containsKey('active_subscriptions')) {
      context.handle(
        _activeSubscriptionsMeta,
        activeSubscriptions.isAcceptableOrUnknown(data['active_subscriptions']!, _activeSubscriptionsMeta),
      );
    }
    if (data.containsKey('active_customers28d')) {
      context.handle(
        _activeCustomers28dMeta,
        activeCustomers28d.isAcceptableOrUnknown(data['active_customers28d']!, _activeCustomers28dMeta),
      );
    }
    if (data.containsKey('active_trials')) {
      context.handle(_activeTrialsMeta, activeTrials.isAcceptableOrUnknown(data['active_trials']!, _activeTrialsMeta));
    }
    if (data.containsKey('revenue28d')) {
      context.handle(_revenue28dMeta, revenue28d.isAcceptableOrUnknown(data['revenue28d']!, _revenue28dMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, currency};
  @override
  RcOverviewData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcOverviewData(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      mrr: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}mrr']),
      activeSubscriptions: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}active_subscriptions'],
      ),
      activeCustomers28d: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}active_customers28d'],
      ),
      activeTrials: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}active_trials']),
      revenue28d: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}revenue28d']),
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $RcOverviewTable createAlias(String alias) {
    return $RcOverviewTable(attachedDatabase, alias);
  }
}

class RcOverviewData extends DataClass implements Insertable<RcOverviewData> {
  final String project;
  final String currency;
  final double? mrr;
  final double? activeSubscriptions;
  final double? activeCustomers28d;
  final double? activeTrials;
  final double? revenue28d;
  final int fetchedAt;
  const RcOverviewData({
    required this.project,
    required this.currency,
    this.mrr,
    this.activeSubscriptions,
    this.activeCustomers28d,
    this.activeTrials,
    this.revenue28d,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || mrr != null) {
      map['mrr'] = Variable<double>(mrr);
    }
    if (!nullToAbsent || activeSubscriptions != null) {
      map['active_subscriptions'] = Variable<double>(activeSubscriptions);
    }
    if (!nullToAbsent || activeCustomers28d != null) {
      map['active_customers28d'] = Variable<double>(activeCustomers28d);
    }
    if (!nullToAbsent || activeTrials != null) {
      map['active_trials'] = Variable<double>(activeTrials);
    }
    if (!nullToAbsent || revenue28d != null) {
      map['revenue28d'] = Variable<double>(revenue28d);
    }
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  RcOverviewCompanion toCompanion(bool nullToAbsent) {
    return RcOverviewCompanion(
      project: Value(project),
      currency: Value(currency),
      mrr: mrr == null && nullToAbsent ? const Value.absent() : Value(mrr),
      activeSubscriptions: activeSubscriptions == null && nullToAbsent
          ? const Value.absent()
          : Value(activeSubscriptions),
      activeCustomers28d: activeCustomers28d == null && nullToAbsent ? const Value.absent() : Value(activeCustomers28d),
      activeTrials: activeTrials == null && nullToAbsent ? const Value.absent() : Value(activeTrials),
      revenue28d: revenue28d == null && nullToAbsent ? const Value.absent() : Value(revenue28d),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RcOverviewData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcOverviewData(
      project: serializer.fromJson<String>(json['project']),
      currency: serializer.fromJson<String>(json['currency']),
      mrr: serializer.fromJson<double?>(json['mrr']),
      activeSubscriptions: serializer.fromJson<double?>(json['activeSubscriptions']),
      activeCustomers28d: serializer.fromJson<double?>(json['activeCustomers28d']),
      activeTrials: serializer.fromJson<double?>(json['activeTrials']),
      revenue28d: serializer.fromJson<double?>(json['revenue28d']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'currency': serializer.toJson<String>(currency),
      'mrr': serializer.toJson<double?>(mrr),
      'activeSubscriptions': serializer.toJson<double?>(activeSubscriptions),
      'activeCustomers28d': serializer.toJson<double?>(activeCustomers28d),
      'activeTrials': serializer.toJson<double?>(activeTrials),
      'revenue28d': serializer.toJson<double?>(revenue28d),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  RcOverviewData copyWith({
    String? project,
    String? currency,
    Value<double?> mrr = const Value.absent(),
    Value<double?> activeSubscriptions = const Value.absent(),
    Value<double?> activeCustomers28d = const Value.absent(),
    Value<double?> activeTrials = const Value.absent(),
    Value<double?> revenue28d = const Value.absent(),
    int? fetchedAt,
  }) => RcOverviewData(
    project: project ?? this.project,
    currency: currency ?? this.currency,
    mrr: mrr.present ? mrr.value : this.mrr,
    activeSubscriptions: activeSubscriptions.present ? activeSubscriptions.value : this.activeSubscriptions,
    activeCustomers28d: activeCustomers28d.present ? activeCustomers28d.value : this.activeCustomers28d,
    activeTrials: activeTrials.present ? activeTrials.value : this.activeTrials,
    revenue28d: revenue28d.present ? revenue28d.value : this.revenue28d,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RcOverviewData copyWithCompanion(RcOverviewCompanion data) {
    return RcOverviewData(
      project: data.project.present ? data.project.value : this.project,
      currency: data.currency.present ? data.currency.value : this.currency,
      mrr: data.mrr.present ? data.mrr.value : this.mrr,
      activeSubscriptions: data.activeSubscriptions.present ? data.activeSubscriptions.value : this.activeSubscriptions,
      activeCustomers28d: data.activeCustomers28d.present ? data.activeCustomers28d.value : this.activeCustomers28d,
      activeTrials: data.activeTrials.present ? data.activeTrials.value : this.activeTrials,
      revenue28d: data.revenue28d.present ? data.revenue28d.value : this.revenue28d,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcOverviewData(')
          ..write('project: $project, ')
          ..write('currency: $currency, ')
          ..write('mrr: $mrr, ')
          ..write('activeSubscriptions: $activeSubscriptions, ')
          ..write('activeCustomers28d: $activeCustomers28d, ')
          ..write('activeTrials: $activeTrials, ')
          ..write('revenue28d: $revenue28d, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(project, currency, mrr, activeSubscriptions, activeCustomers28d, activeTrials, revenue28d, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcOverviewData &&
          other.project == this.project &&
          other.currency == this.currency &&
          other.mrr == this.mrr &&
          other.activeSubscriptions == this.activeSubscriptions &&
          other.activeCustomers28d == this.activeCustomers28d &&
          other.activeTrials == this.activeTrials &&
          other.revenue28d == this.revenue28d &&
          other.fetchedAt == this.fetchedAt);
}

class RcOverviewCompanion extends UpdateCompanion<RcOverviewData> {
  final Value<String> project;
  final Value<String> currency;
  final Value<double?> mrr;
  final Value<double?> activeSubscriptions;
  final Value<double?> activeCustomers28d;
  final Value<double?> activeTrials;
  final Value<double?> revenue28d;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const RcOverviewCompanion({
    this.project = const Value.absent(),
    this.currency = const Value.absent(),
    this.mrr = const Value.absent(),
    this.activeSubscriptions = const Value.absent(),
    this.activeCustomers28d = const Value.absent(),
    this.activeTrials = const Value.absent(),
    this.revenue28d = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcOverviewCompanion.insert({
    required String project,
    required String currency,
    this.mrr = const Value.absent(),
    this.activeSubscriptions = const Value.absent(),
    this.activeCustomers28d = const Value.absent(),
    this.activeTrials = const Value.absent(),
    this.revenue28d = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       currency = Value(currency),
       fetchedAt = Value(fetchedAt);
  static Insertable<RcOverviewData> custom({
    Expression<String>? project,
    Expression<String>? currency,
    Expression<double>? mrr,
    Expression<double>? activeSubscriptions,
    Expression<double>? activeCustomers28d,
    Expression<double>? activeTrials,
    Expression<double>? revenue28d,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (currency != null) 'currency': currency,
      if (mrr != null) 'mrr': mrr,
      if (activeSubscriptions != null) 'active_subscriptions': activeSubscriptions,
      if (activeCustomers28d != null) 'active_customers28d': activeCustomers28d,
      if (activeTrials != null) 'active_trials': activeTrials,
      if (revenue28d != null) 'revenue28d': revenue28d,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcOverviewCompanion copyWith({
    Value<String>? project,
    Value<String>? currency,
    Value<double?>? mrr,
    Value<double?>? activeSubscriptions,
    Value<double?>? activeCustomers28d,
    Value<double?>? activeTrials,
    Value<double?>? revenue28d,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return RcOverviewCompanion(
      project: project ?? this.project,
      currency: currency ?? this.currency,
      mrr: mrr ?? this.mrr,
      activeSubscriptions: activeSubscriptions ?? this.activeSubscriptions,
      activeCustomers28d: activeCustomers28d ?? this.activeCustomers28d,
      activeTrials: activeTrials ?? this.activeTrials,
      revenue28d: revenue28d ?? this.revenue28d,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (mrr.present) {
      map['mrr'] = Variable<double>(mrr.value);
    }
    if (activeSubscriptions.present) {
      map['active_subscriptions'] = Variable<double>(activeSubscriptions.value);
    }
    if (activeCustomers28d.present) {
      map['active_customers28d'] = Variable<double>(activeCustomers28d.value);
    }
    if (activeTrials.present) {
      map['active_trials'] = Variable<double>(activeTrials.value);
    }
    if (revenue28d.present) {
      map['revenue28d'] = Variable<double>(revenue28d.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcOverviewCompanion(')
          ..write('project: $project, ')
          ..write('currency: $currency, ')
          ..write('mrr: $mrr, ')
          ..write('activeSubscriptions: $activeSubscriptions, ')
          ..write('activeCustomers28d: $activeCustomers28d, ')
          ..write('activeTrials: $activeTrials, ')
          ..write('revenue28d: $revenue28d, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcTodayTable extends RcToday with TableInfo<$RcTodayTable, RcTodayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcTodayTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [project, currency, date, value, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_today';
  @override
  VerificationContext validateIntegrity(Insertable<RcTodayRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, currency};
  @override
  RcTodayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcTodayRow(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}value']),
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $RcTodayTable createAlias(String alias) {
    return $RcTodayTable(attachedDatabase, alias);
  }
}

class RcTodayRow extends DataClass implements Insertable<RcTodayRow> {
  final String project;
  final String currency;
  final String date;
  final double? value;
  final int fetchedAt;
  const RcTodayRow({
    required this.project,
    required this.currency,
    required this.date,
    this.value,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['currency'] = Variable<String>(currency);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<double>(value);
    }
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  RcTodayCompanion toCompanion(bool nullToAbsent) {
    return RcTodayCompanion(
      project: Value(project),
      currency: Value(currency),
      date: Value(date),
      value: value == null && nullToAbsent ? const Value.absent() : Value(value),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RcTodayRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcTodayRow(
      project: serializer.fromJson<String>(json['project']),
      currency: serializer.fromJson<String>(json['currency']),
      date: serializer.fromJson<String>(json['date']),
      value: serializer.fromJson<double?>(json['value']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'currency': serializer.toJson<String>(currency),
      'date': serializer.toJson<String>(date),
      'value': serializer.toJson<double?>(value),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  RcTodayRow copyWith({
    String? project,
    String? currency,
    String? date,
    Value<double?> value = const Value.absent(),
    int? fetchedAt,
  }) => RcTodayRow(
    project: project ?? this.project,
    currency: currency ?? this.currency,
    date: date ?? this.date,
    value: value.present ? value.value : this.value,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RcTodayRow copyWithCompanion(RcTodayCompanion data) {
    return RcTodayRow(
      project: data.project.present ? data.project.value : this.project,
      currency: data.currency.present ? data.currency.value : this.currency,
      date: data.date.present ? data.date.value : this.date,
      value: data.value.present ? data.value.value : this.value,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcTodayRow(')
          ..write('project: $project, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(project, currency, date, value, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcTodayRow &&
          other.project == this.project &&
          other.currency == this.currency &&
          other.date == this.date &&
          other.value == this.value &&
          other.fetchedAt == this.fetchedAt);
}

class RcTodayCompanion extends UpdateCompanion<RcTodayRow> {
  final Value<String> project;
  final Value<String> currency;
  final Value<String> date;
  final Value<double?> value;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const RcTodayCompanion({
    this.project = const Value.absent(),
    this.currency = const Value.absent(),
    this.date = const Value.absent(),
    this.value = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcTodayCompanion.insert({
    required String project,
    required String currency,
    required String date,
    this.value = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       currency = Value(currency),
       date = Value(date),
       fetchedAt = Value(fetchedAt);
  static Insertable<RcTodayRow> custom({
    Expression<String>? project,
    Expression<String>? currency,
    Expression<String>? date,
    Expression<double>? value,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (currency != null) 'currency': currency,
      if (date != null) 'date': date,
      if (value != null) 'value': value,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcTodayCompanion copyWith({
    Value<String>? project,
    Value<String>? currency,
    Value<String>? date,
    Value<double?>? value,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return RcTodayCompanion(
      project: project ?? this.project,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      value: value ?? this.value,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcTodayCompanion(')
          ..write('project: $project, ')
          ..write('currency: $currency, ')
          ..write('date: $date, ')
          ..write('value: $value, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcChartOptionsTable extends RcChartOptions with TableInfo<$RcChartOptionsTable, RcChartOption> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcChartOptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chartMeta = const VerificationMeta('chart');
  @override
  late final GeneratedColumn<String> chart = GeneratedColumn<String>(
    'chart',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [project, chart, json, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_chart_options';
  @override
  VerificationContext validateIntegrity(Insertable<RcChartOption> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('chart')) {
      context.handle(_chartMeta, chart.isAcceptableOrUnknown(data['chart']!, _chartMeta));
    } else if (isInserting) {
      context.missing(_chartMeta);
    }
    if (data.containsKey('json')) {
      context.handle(_jsonMeta, json.isAcceptableOrUnknown(data['json']!, _jsonMeta));
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, chart};
  @override
  RcChartOption map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcChartOption(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      chart: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}chart'])!,
      json: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}json'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $RcChartOptionsTable createAlias(String alias) {
    return $RcChartOptionsTable(attachedDatabase, alias);
  }
}

class RcChartOption extends DataClass implements Insertable<RcChartOption> {
  final String project;
  final String chart;
  final String json;
  final int fetchedAt;
  const RcChartOption({required this.project, required this.chart, required this.json, required this.fetchedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['chart'] = Variable<String>(chart);
    map['json'] = Variable<String>(json);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  RcChartOptionsCompanion toCompanion(bool nullToAbsent) {
    return RcChartOptionsCompanion(
      project: Value(project),
      chart: Value(chart),
      json: Value(json),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RcChartOption.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcChartOption(
      project: serializer.fromJson<String>(json['project']),
      chart: serializer.fromJson<String>(json['chart']),
      json: serializer.fromJson<String>(json['json']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'chart': serializer.toJson<String>(chart),
      'json': serializer.toJson<String>(json),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  RcChartOption copyWith({String? project, String? chart, String? json, int? fetchedAt}) => RcChartOption(
    project: project ?? this.project,
    chart: chart ?? this.chart,
    json: json ?? this.json,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RcChartOption copyWithCompanion(RcChartOptionsCompanion data) {
    return RcChartOption(
      project: data.project.present ? data.project.value : this.project,
      chart: data.chart.present ? data.chart.value : this.chart,
      json: data.json.present ? data.json.value : this.json,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcChartOption(')
          ..write('project: $project, ')
          ..write('chart: $chart, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(project, chart, json, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcChartOption &&
          other.project == this.project &&
          other.chart == this.chart &&
          other.json == this.json &&
          other.fetchedAt == this.fetchedAt);
}

class RcChartOptionsCompanion extends UpdateCompanion<RcChartOption> {
  final Value<String> project;
  final Value<String> chart;
  final Value<String> json;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const RcChartOptionsCompanion({
    this.project = const Value.absent(),
    this.chart = const Value.absent(),
    this.json = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcChartOptionsCompanion.insert({
    required String project,
    required String chart,
    required String json,
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       chart = Value(chart),
       json = Value(json),
       fetchedAt = Value(fetchedAt);
  static Insertable<RcChartOption> custom({
    Expression<String>? project,
    Expression<String>? chart,
    Expression<String>? json,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (chart != null) 'chart': chart,
      if (json != null) 'json': json,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcChartOptionsCompanion copyWith({
    Value<String>? project,
    Value<String>? chart,
    Value<String>? json,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return RcChartOptionsCompanion(
      project: project ?? this.project,
      chart: chart ?? this.chart,
      json: json ?? this.json,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (chart.present) {
      map['chart'] = Variable<String>(chart.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcChartOptionsCompanion(')
          ..write('project: $project, ')
          ..write('chart: $chart, ')
          ..write('json: $json, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcTransactionsTable extends RcTransactions with TableInfo<$RcTransactionsTable, RcTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeMeta = const VerificationMeta('store');
  @override
  late final GeneratedColumn<String> store = GeneratedColumn<String>(
    'store',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicIdMeta = const VerificationMeta('publicId');
  @override
  late final GeneratedColumn<String> publicId = GeneratedColumn<String>(
    'public_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerRefMeta = const VerificationMeta('customerRef');
  @override
  late final GeneratedColumn<String> customerRef = GeneratedColumn<String>(
    'customer_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productMeta = const VerificationMeta('product');
  @override
  late final GeneratedColumn<String> product = GeneratedColumn<String>(
    'product',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _purchasedAtMeta = const VerificationMeta('purchasedAt');
  @override
  late final GeneratedColumn<String> purchasedAt = GeneratedColumn<String>(
    'purchased_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountReportMeta = const VerificationMeta('amountReport');
  @override
  late final GeneratedColumn<double> amountReport = GeneratedColumn<double>(
    'amount_report',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reportCurrencyMeta = const VerificationMeta('reportCurrency');
  @override
  late final GeneratedColumn<String> reportCurrency = GeneratedColumn<String>(
    'report_currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta('subscriptionId');
  @override
  late final GeneratedColumn<String> subscriptionId = GeneratedColumn<String>(
    'subscription_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _expirationAtMeta = const VerificationMeta('expirationAt');
  @override
  late final GeneratedColumn<String> expirationAt = GeneratedColumn<String>(
    'expiration_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subscriptionJsonMeta = const VerificationMeta('subscriptionJson');
  @override
  late final GeneratedColumn<String> subscriptionJson = GeneratedColumn<String>(
    'subscription_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<String> updatedAt = GeneratedColumn<String>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    store,
    transactionId,
    publicId,
    customerRef,
    product,
    purchasedAt,
    date,
    type,
    country,
    amount,
    currency,
    amountReport,
    reportCurrency,
    status,
    subscriptionId,
    expirationAt,
    subscriptionJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_transactions';
  @override
  VerificationContext validateIntegrity(Insertable<RcTransaction> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('store')) {
      context.handle(_storeMeta, store.isAcceptableOrUnknown(data['store']!, _storeMeta));
    } else if (isInserting) {
      context.missing(_storeMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(data['transaction_id']!, _transactionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('public_id')) {
      context.handle(_publicIdMeta, publicId.isAcceptableOrUnknown(data['public_id']!, _publicIdMeta));
    } else if (isInserting) {
      context.missing(_publicIdMeta);
    }
    if (data.containsKey('customer_ref')) {
      context.handle(_customerRefMeta, customerRef.isAcceptableOrUnknown(data['customer_ref']!, _customerRefMeta));
    } else if (isInserting) {
      context.missing(_customerRefMeta);
    }
    if (data.containsKey('product')) {
      context.handle(_productMeta, product.isAcceptableOrUnknown(data['product']!, _productMeta));
    }
    if (data.containsKey('purchased_at')) {
      context.handle(_purchasedAtMeta, purchasedAt.isAcceptableOrUnknown(data['purchased_at']!, _purchasedAtMeta));
    } else if (isInserting) {
      context.missing(_purchasedAtMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta, amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('amount_report')) {
      context.handle(_amountReportMeta, amountReport.isAcceptableOrUnknown(data['amount_report']!, _amountReportMeta));
    }
    if (data.containsKey('report_currency')) {
      context.handle(
        _reportCurrencyMeta,
        reportCurrency.isAcceptableOrUnknown(data['report_currency']!, _reportCurrencyMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(data['subscription_id']!, _subscriptionIdMeta),
      );
    }
    if (data.containsKey('expiration_at')) {
      context.handle(_expirationAtMeta, expirationAt.isAcceptableOrUnknown(data['expiration_at']!, _expirationAtMeta));
    }
    if (data.containsKey('subscription_json')) {
      context.handle(
        _subscriptionJsonMeta,
        subscriptionJson.isAcceptableOrUnknown(data['subscription_json']!, _subscriptionJsonMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta, updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, store, transactionId};
  @override
  RcTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcTransaction(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      store: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}store'])!,
      transactionId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      publicId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}public_id'])!,
      customerRef: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_ref'])!,
      product: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}product'])!,
      purchasedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}purchased_at'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country']),
      amount: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}amount']),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency']),
      amountReport: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}amount_report']),
      reportCurrency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}report_currency']),
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_id'],
      )!,
      expirationAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}expiration_at']),
      subscriptionJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subscription_json'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $RcTransactionsTable createAlias(String alias) {
    return $RcTransactionsTable(attachedDatabase, alias);
  }
}

class RcTransaction extends DataClass implements Insertable<RcTransaction> {
  final String project;
  final String store;
  final String transactionId;
  final String publicId;
  final String customerRef;
  final String product;
  final String purchasedAt;
  final String date;
  final String type;
  final String? country;
  final double? amount;
  final String? currency;
  final double? amountReport;
  final String? reportCurrency;
  final String status;
  final String subscriptionId;
  final String? expirationAt;
  final String? subscriptionJson;
  final String updatedAt;
  const RcTransaction({
    required this.project,
    required this.store,
    required this.transactionId,
    required this.publicId,
    required this.customerRef,
    required this.product,
    required this.purchasedAt,
    required this.date,
    required this.type,
    this.country,
    this.amount,
    this.currency,
    this.amountReport,
    this.reportCurrency,
    required this.status,
    required this.subscriptionId,
    this.expirationAt,
    this.subscriptionJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['store'] = Variable<String>(store);
    map['transaction_id'] = Variable<String>(transactionId);
    map['public_id'] = Variable<String>(publicId);
    map['customer_ref'] = Variable<String>(customerRef);
    map['product'] = Variable<String>(product);
    map['purchased_at'] = Variable<String>(purchasedAt);
    map['date'] = Variable<String>(date);
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || amountReport != null) {
      map['amount_report'] = Variable<double>(amountReport);
    }
    if (!nullToAbsent || reportCurrency != null) {
      map['report_currency'] = Variable<String>(reportCurrency);
    }
    map['status'] = Variable<String>(status);
    map['subscription_id'] = Variable<String>(subscriptionId);
    if (!nullToAbsent || expirationAt != null) {
      map['expiration_at'] = Variable<String>(expirationAt);
    }
    if (!nullToAbsent || subscriptionJson != null) {
      map['subscription_json'] = Variable<String>(subscriptionJson);
    }
    map['updated_at'] = Variable<String>(updatedAt);
    return map;
  }

  RcTransactionsCompanion toCompanion(bool nullToAbsent) {
    return RcTransactionsCompanion(
      project: Value(project),
      store: Value(store),
      transactionId: Value(transactionId),
      publicId: Value(publicId),
      customerRef: Value(customerRef),
      product: Value(product),
      purchasedAt: Value(purchasedAt),
      date: Value(date),
      type: Value(type),
      country: country == null && nullToAbsent ? const Value.absent() : Value(country),
      amount: amount == null && nullToAbsent ? const Value.absent() : Value(amount),
      currency: currency == null && nullToAbsent ? const Value.absent() : Value(currency),
      amountReport: amountReport == null && nullToAbsent ? const Value.absent() : Value(amountReport),
      reportCurrency: reportCurrency == null && nullToAbsent ? const Value.absent() : Value(reportCurrency),
      status: Value(status),
      subscriptionId: Value(subscriptionId),
      expirationAt: expirationAt == null && nullToAbsent ? const Value.absent() : Value(expirationAt),
      subscriptionJson: subscriptionJson == null && nullToAbsent ? const Value.absent() : Value(subscriptionJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory RcTransaction.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcTransaction(
      project: serializer.fromJson<String>(json['project']),
      store: serializer.fromJson<String>(json['store']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      publicId: serializer.fromJson<String>(json['publicId']),
      customerRef: serializer.fromJson<String>(json['customerRef']),
      product: serializer.fromJson<String>(json['product']),
      purchasedAt: serializer.fromJson<String>(json['purchasedAt']),
      date: serializer.fromJson<String>(json['date']),
      type: serializer.fromJson<String>(json['type']),
      country: serializer.fromJson<String?>(json['country']),
      amount: serializer.fromJson<double?>(json['amount']),
      currency: serializer.fromJson<String?>(json['currency']),
      amountReport: serializer.fromJson<double?>(json['amountReport']),
      reportCurrency: serializer.fromJson<String?>(json['reportCurrency']),
      status: serializer.fromJson<String>(json['status']),
      subscriptionId: serializer.fromJson<String>(json['subscriptionId']),
      expirationAt: serializer.fromJson<String?>(json['expirationAt']),
      subscriptionJson: serializer.fromJson<String?>(json['subscriptionJson']),
      updatedAt: serializer.fromJson<String>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'store': serializer.toJson<String>(store),
      'transactionId': serializer.toJson<String>(transactionId),
      'publicId': serializer.toJson<String>(publicId),
      'customerRef': serializer.toJson<String>(customerRef),
      'product': serializer.toJson<String>(product),
      'purchasedAt': serializer.toJson<String>(purchasedAt),
      'date': serializer.toJson<String>(date),
      'type': serializer.toJson<String>(type),
      'country': serializer.toJson<String?>(country),
      'amount': serializer.toJson<double?>(amount),
      'currency': serializer.toJson<String?>(currency),
      'amountReport': serializer.toJson<double?>(amountReport),
      'reportCurrency': serializer.toJson<String?>(reportCurrency),
      'status': serializer.toJson<String>(status),
      'subscriptionId': serializer.toJson<String>(subscriptionId),
      'expirationAt': serializer.toJson<String?>(expirationAt),
      'subscriptionJson': serializer.toJson<String?>(subscriptionJson),
      'updatedAt': serializer.toJson<String>(updatedAt),
    };
  }

  RcTransaction copyWith({
    String? project,
    String? store,
    String? transactionId,
    String? publicId,
    String? customerRef,
    String? product,
    String? purchasedAt,
    String? date,
    String? type,
    Value<String?> country = const Value.absent(),
    Value<double?> amount = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<double?> amountReport = const Value.absent(),
    Value<String?> reportCurrency = const Value.absent(),
    String? status,
    String? subscriptionId,
    Value<String?> expirationAt = const Value.absent(),
    Value<String?> subscriptionJson = const Value.absent(),
    String? updatedAt,
  }) => RcTransaction(
    project: project ?? this.project,
    store: store ?? this.store,
    transactionId: transactionId ?? this.transactionId,
    publicId: publicId ?? this.publicId,
    customerRef: customerRef ?? this.customerRef,
    product: product ?? this.product,
    purchasedAt: purchasedAt ?? this.purchasedAt,
    date: date ?? this.date,
    type: type ?? this.type,
    country: country.present ? country.value : this.country,
    amount: amount.present ? amount.value : this.amount,
    currency: currency.present ? currency.value : this.currency,
    amountReport: amountReport.present ? amountReport.value : this.amountReport,
    reportCurrency: reportCurrency.present ? reportCurrency.value : this.reportCurrency,
    status: status ?? this.status,
    subscriptionId: subscriptionId ?? this.subscriptionId,
    expirationAt: expirationAt.present ? expirationAt.value : this.expirationAt,
    subscriptionJson: subscriptionJson.present ? subscriptionJson.value : this.subscriptionJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  RcTransaction copyWithCompanion(RcTransactionsCompanion data) {
    return RcTransaction(
      project: data.project.present ? data.project.value : this.project,
      store: data.store.present ? data.store.value : this.store,
      transactionId: data.transactionId.present ? data.transactionId.value : this.transactionId,
      publicId: data.publicId.present ? data.publicId.value : this.publicId,
      customerRef: data.customerRef.present ? data.customerRef.value : this.customerRef,
      product: data.product.present ? data.product.value : this.product,
      purchasedAt: data.purchasedAt.present ? data.purchasedAt.value : this.purchasedAt,
      date: data.date.present ? data.date.value : this.date,
      type: data.type.present ? data.type.value : this.type,
      country: data.country.present ? data.country.value : this.country,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      amountReport: data.amountReport.present ? data.amountReport.value : this.amountReport,
      reportCurrency: data.reportCurrency.present ? data.reportCurrency.value : this.reportCurrency,
      status: data.status.present ? data.status.value : this.status,
      subscriptionId: data.subscriptionId.present ? data.subscriptionId.value : this.subscriptionId,
      expirationAt: data.expirationAt.present ? data.expirationAt.value : this.expirationAt,
      subscriptionJson: data.subscriptionJson.present ? data.subscriptionJson.value : this.subscriptionJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcTransaction(')
          ..write('project: $project, ')
          ..write('store: $store, ')
          ..write('transactionId: $transactionId, ')
          ..write('publicId: $publicId, ')
          ..write('customerRef: $customerRef, ')
          ..write('product: $product, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('country: $country, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('amountReport: $amountReport, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('status: $status, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('expirationAt: $expirationAt, ')
          ..write('subscriptionJson: $subscriptionJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    project,
    store,
    transactionId,
    publicId,
    customerRef,
    product,
    purchasedAt,
    date,
    type,
    country,
    amount,
    currency,
    amountReport,
    reportCurrency,
    status,
    subscriptionId,
    expirationAt,
    subscriptionJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcTransaction &&
          other.project == this.project &&
          other.store == this.store &&
          other.transactionId == this.transactionId &&
          other.publicId == this.publicId &&
          other.customerRef == this.customerRef &&
          other.product == this.product &&
          other.purchasedAt == this.purchasedAt &&
          other.date == this.date &&
          other.type == this.type &&
          other.country == this.country &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.amountReport == this.amountReport &&
          other.reportCurrency == this.reportCurrency &&
          other.status == this.status &&
          other.subscriptionId == this.subscriptionId &&
          other.expirationAt == this.expirationAt &&
          other.subscriptionJson == this.subscriptionJson &&
          other.updatedAt == this.updatedAt);
}

class RcTransactionsCompanion extends UpdateCompanion<RcTransaction> {
  final Value<String> project;
  final Value<String> store;
  final Value<String> transactionId;
  final Value<String> publicId;
  final Value<String> customerRef;
  final Value<String> product;
  final Value<String> purchasedAt;
  final Value<String> date;
  final Value<String> type;
  final Value<String?> country;
  final Value<double?> amount;
  final Value<String?> currency;
  final Value<double?> amountReport;
  final Value<String?> reportCurrency;
  final Value<String> status;
  final Value<String> subscriptionId;
  final Value<String?> expirationAt;
  final Value<String?> subscriptionJson;
  final Value<String> updatedAt;
  final Value<int> rowid;
  const RcTransactionsCompanion({
    this.project = const Value.absent(),
    this.store = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.publicId = const Value.absent(),
    this.customerRef = const Value.absent(),
    this.product = const Value.absent(),
    this.purchasedAt = const Value.absent(),
    this.date = const Value.absent(),
    this.type = const Value.absent(),
    this.country = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountReport = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    this.status = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.expirationAt = const Value.absent(),
    this.subscriptionJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcTransactionsCompanion.insert({
    required String project,
    required String store,
    required String transactionId,
    required String publicId,
    required String customerRef,
    this.product = const Value.absent(),
    required String purchasedAt,
    required String date,
    required String type,
    this.country = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.amountReport = const Value.absent(),
    this.reportCurrency = const Value.absent(),
    required String status,
    this.subscriptionId = const Value.absent(),
    this.expirationAt = const Value.absent(),
    this.subscriptionJson = const Value.absent(),
    required String updatedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       store = Value(store),
       transactionId = Value(transactionId),
       publicId = Value(publicId),
       customerRef = Value(customerRef),
       purchasedAt = Value(purchasedAt),
       date = Value(date),
       type = Value(type),
       status = Value(status),
       updatedAt = Value(updatedAt);
  static Insertable<RcTransaction> custom({
    Expression<String>? project,
    Expression<String>? store,
    Expression<String>? transactionId,
    Expression<String>? publicId,
    Expression<String>? customerRef,
    Expression<String>? product,
    Expression<String>? purchasedAt,
    Expression<String>? date,
    Expression<String>? type,
    Expression<String>? country,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<double>? amountReport,
    Expression<String>? reportCurrency,
    Expression<String>? status,
    Expression<String>? subscriptionId,
    Expression<String>? expirationAt,
    Expression<String>? subscriptionJson,
    Expression<String>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (store != null) 'store': store,
      if (transactionId != null) 'transaction_id': transactionId,
      if (publicId != null) 'public_id': publicId,
      if (customerRef != null) 'customer_ref': customerRef,
      if (product != null) 'product': product,
      if (purchasedAt != null) 'purchased_at': purchasedAt,
      if (date != null) 'date': date,
      if (type != null) 'type': type,
      if (country != null) 'country': country,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (amountReport != null) 'amount_report': amountReport,
      if (reportCurrency != null) 'report_currency': reportCurrency,
      if (status != null) 'status': status,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (expirationAt != null) 'expiration_at': expirationAt,
      if (subscriptionJson != null) 'subscription_json': subscriptionJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcTransactionsCompanion copyWith({
    Value<String>? project,
    Value<String>? store,
    Value<String>? transactionId,
    Value<String>? publicId,
    Value<String>? customerRef,
    Value<String>? product,
    Value<String>? purchasedAt,
    Value<String>? date,
    Value<String>? type,
    Value<String?>? country,
    Value<double?>? amount,
    Value<String?>? currency,
    Value<double?>? amountReport,
    Value<String?>? reportCurrency,
    Value<String>? status,
    Value<String>? subscriptionId,
    Value<String?>? expirationAt,
    Value<String?>? subscriptionJson,
    Value<String>? updatedAt,
    Value<int>? rowid,
  }) {
    return RcTransactionsCompanion(
      project: project ?? this.project,
      store: store ?? this.store,
      transactionId: transactionId ?? this.transactionId,
      publicId: publicId ?? this.publicId,
      customerRef: customerRef ?? this.customerRef,
      product: product ?? this.product,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      date: date ?? this.date,
      type: type ?? this.type,
      country: country ?? this.country,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      amountReport: amountReport ?? this.amountReport,
      reportCurrency: reportCurrency ?? this.reportCurrency,
      status: status ?? this.status,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      expirationAt: expirationAt ?? this.expirationAt,
      subscriptionJson: subscriptionJson ?? this.subscriptionJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (store.present) {
      map['store'] = Variable<String>(store.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (publicId.present) {
      map['public_id'] = Variable<String>(publicId.value);
    }
    if (customerRef.present) {
      map['customer_ref'] = Variable<String>(customerRef.value);
    }
    if (product.present) {
      map['product'] = Variable<String>(product.value);
    }
    if (purchasedAt.present) {
      map['purchased_at'] = Variable<String>(purchasedAt.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (amountReport.present) {
      map['amount_report'] = Variable<double>(amountReport.value);
    }
    if (reportCurrency.present) {
      map['report_currency'] = Variable<String>(reportCurrency.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<String>(subscriptionId.value);
    }
    if (expirationAt.present) {
      map['expiration_at'] = Variable<String>(expirationAt.value);
    }
    if (subscriptionJson.present) {
      map['subscription_json'] = Variable<String>(subscriptionJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<String>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcTransactionsCompanion(')
          ..write('project: $project, ')
          ..write('store: $store, ')
          ..write('transactionId: $transactionId, ')
          ..write('publicId: $publicId, ')
          ..write('customerRef: $customerRef, ')
          ..write('product: $product, ')
          ..write('purchasedAt: $purchasedAt, ')
          ..write('date: $date, ')
          ..write('type: $type, ')
          ..write('country: $country, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('amountReport: $amountReport, ')
          ..write('reportCurrency: $reportCurrency, ')
          ..write('status: $status, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('expirationAt: $expirationAt, ')
          ..write('subscriptionJson: $subscriptionJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcTxDetailsTable extends RcTxDetails with TableInfo<$RcTxDetailsTable, RcTxDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcTxDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeMeta = const VerificationMeta('store');
  @override
  late final GeneratedColumn<String> store = GeneratedColumn<String>(
    'store',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transactionIdMeta = const VerificationMeta('transactionId');
  @override
  late final GeneratedColumn<String> transactionId = GeneratedColumn<String>(
    'transaction_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grossMeta = const VerificationMeta('gross');
  @override
  late final GeneratedColumn<double> gross = GeneratedColumn<double>(
    'gross',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxMeta = const VerificationMeta('tax');
  @override
  late final GeneratedColumn<double> tax = GeneratedColumn<double>(
    'tax',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commissionMeta = const VerificationMeta('commission');
  @override
  late final GeneratedColumn<double> commission = GeneratedColumn<double>(
    'commission',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proceedsMeta = const VerificationMeta('proceeds');
  @override
  late final GeneratedColumn<double> proceeds = GeneratedColumn<double>(
    'proceeds',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _eventJsonMeta = const VerificationMeta('eventJson');
  @override
  late final GeneratedColumn<String> eventJson = GeneratedColumn<String>(
    'event_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveExpirationAtMeta = const VerificationMeta('effectiveExpirationAt');
  @override
  late final GeneratedColumn<String> effectiveExpirationAt = GeneratedColumn<String>(
    'effective_expiration_at',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    store,
    transactionId,
    currency,
    gross,
    tax,
    commission,
    proceeds,
    eventJson,
    effectiveExpirationAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_tx_details';
  @override
  VerificationContext validateIntegrity(Insertable<RcTxDetail> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('store')) {
      context.handle(_storeMeta, store.isAcceptableOrUnknown(data['store']!, _storeMeta));
    } else if (isInserting) {
      context.missing(_storeMeta);
    }
    if (data.containsKey('transaction_id')) {
      context.handle(
        _transactionIdMeta,
        transactionId.isAcceptableOrUnknown(data['transaction_id']!, _transactionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_transactionIdMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('gross')) {
      context.handle(_grossMeta, gross.isAcceptableOrUnknown(data['gross']!, _grossMeta));
    }
    if (data.containsKey('tax')) {
      context.handle(_taxMeta, tax.isAcceptableOrUnknown(data['tax']!, _taxMeta));
    }
    if (data.containsKey('commission')) {
      context.handle(_commissionMeta, commission.isAcceptableOrUnknown(data['commission']!, _commissionMeta));
    }
    if (data.containsKey('proceeds')) {
      context.handle(_proceedsMeta, proceeds.isAcceptableOrUnknown(data['proceeds']!, _proceedsMeta));
    }
    if (data.containsKey('event_json')) {
      context.handle(_eventJsonMeta, eventJson.isAcceptableOrUnknown(data['event_json']!, _eventJsonMeta));
    }
    if (data.containsKey('effective_expiration_at')) {
      context.handle(
        _effectiveExpirationAtMeta,
        effectiveExpirationAt.isAcceptableOrUnknown(data['effective_expiration_at']!, _effectiveExpirationAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, store, transactionId};
  @override
  RcTxDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcTxDetail(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      store: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}store'])!,
      transactionId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}transaction_id'])!,
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency']),
      gross: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}gross']),
      tax: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}tax']),
      commission: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}commission']),
      proceeds: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}proceeds']),
      eventJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}event_json']),
      effectiveExpirationAt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_expiration_at'],
      ),
    );
  }

  @override
  $RcTxDetailsTable createAlias(String alias) {
    return $RcTxDetailsTable(attachedDatabase, alias);
  }
}

class RcTxDetail extends DataClass implements Insertable<RcTxDetail> {
  final String project;
  final String store;
  final String transactionId;
  final String? currency;
  final double? gross;
  final double? tax;
  final double? commission;
  final double? proceeds;
  final String? eventJson;
  final String? effectiveExpirationAt;
  const RcTxDetail({
    required this.project,
    required this.store,
    required this.transactionId,
    this.currency,
    this.gross,
    this.tax,
    this.commission,
    this.proceeds,
    this.eventJson,
    this.effectiveExpirationAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['store'] = Variable<String>(store);
    map['transaction_id'] = Variable<String>(transactionId);
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || gross != null) {
      map['gross'] = Variable<double>(gross);
    }
    if (!nullToAbsent || tax != null) {
      map['tax'] = Variable<double>(tax);
    }
    if (!nullToAbsent || commission != null) {
      map['commission'] = Variable<double>(commission);
    }
    if (!nullToAbsent || proceeds != null) {
      map['proceeds'] = Variable<double>(proceeds);
    }
    if (!nullToAbsent || eventJson != null) {
      map['event_json'] = Variable<String>(eventJson);
    }
    if (!nullToAbsent || effectiveExpirationAt != null) {
      map['effective_expiration_at'] = Variable<String>(effectiveExpirationAt);
    }
    return map;
  }

  RcTxDetailsCompanion toCompanion(bool nullToAbsent) {
    return RcTxDetailsCompanion(
      project: Value(project),
      store: Value(store),
      transactionId: Value(transactionId),
      currency: currency == null && nullToAbsent ? const Value.absent() : Value(currency),
      gross: gross == null && nullToAbsent ? const Value.absent() : Value(gross),
      tax: tax == null && nullToAbsent ? const Value.absent() : Value(tax),
      commission: commission == null && nullToAbsent ? const Value.absent() : Value(commission),
      proceeds: proceeds == null && nullToAbsent ? const Value.absent() : Value(proceeds),
      eventJson: eventJson == null && nullToAbsent ? const Value.absent() : Value(eventJson),
      effectiveExpirationAt: effectiveExpirationAt == null && nullToAbsent
          ? const Value.absent()
          : Value(effectiveExpirationAt),
    );
  }

  factory RcTxDetail.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcTxDetail(
      project: serializer.fromJson<String>(json['project']),
      store: serializer.fromJson<String>(json['store']),
      transactionId: serializer.fromJson<String>(json['transactionId']),
      currency: serializer.fromJson<String?>(json['currency']),
      gross: serializer.fromJson<double?>(json['gross']),
      tax: serializer.fromJson<double?>(json['tax']),
      commission: serializer.fromJson<double?>(json['commission']),
      proceeds: serializer.fromJson<double?>(json['proceeds']),
      eventJson: serializer.fromJson<String?>(json['eventJson']),
      effectiveExpirationAt: serializer.fromJson<String?>(json['effectiveExpirationAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'store': serializer.toJson<String>(store),
      'transactionId': serializer.toJson<String>(transactionId),
      'currency': serializer.toJson<String?>(currency),
      'gross': serializer.toJson<double?>(gross),
      'tax': serializer.toJson<double?>(tax),
      'commission': serializer.toJson<double?>(commission),
      'proceeds': serializer.toJson<double?>(proceeds),
      'eventJson': serializer.toJson<String?>(eventJson),
      'effectiveExpirationAt': serializer.toJson<String?>(effectiveExpirationAt),
    };
  }

  RcTxDetail copyWith({
    String? project,
    String? store,
    String? transactionId,
    Value<String?> currency = const Value.absent(),
    Value<double?> gross = const Value.absent(),
    Value<double?> tax = const Value.absent(),
    Value<double?> commission = const Value.absent(),
    Value<double?> proceeds = const Value.absent(),
    Value<String?> eventJson = const Value.absent(),
    Value<String?> effectiveExpirationAt = const Value.absent(),
  }) => RcTxDetail(
    project: project ?? this.project,
    store: store ?? this.store,
    transactionId: transactionId ?? this.transactionId,
    currency: currency.present ? currency.value : this.currency,
    gross: gross.present ? gross.value : this.gross,
    tax: tax.present ? tax.value : this.tax,
    commission: commission.present ? commission.value : this.commission,
    proceeds: proceeds.present ? proceeds.value : this.proceeds,
    eventJson: eventJson.present ? eventJson.value : this.eventJson,
    effectiveExpirationAt: effectiveExpirationAt.present ? effectiveExpirationAt.value : this.effectiveExpirationAt,
  );
  RcTxDetail copyWithCompanion(RcTxDetailsCompanion data) {
    return RcTxDetail(
      project: data.project.present ? data.project.value : this.project,
      store: data.store.present ? data.store.value : this.store,
      transactionId: data.transactionId.present ? data.transactionId.value : this.transactionId,
      currency: data.currency.present ? data.currency.value : this.currency,
      gross: data.gross.present ? data.gross.value : this.gross,
      tax: data.tax.present ? data.tax.value : this.tax,
      commission: data.commission.present ? data.commission.value : this.commission,
      proceeds: data.proceeds.present ? data.proceeds.value : this.proceeds,
      eventJson: data.eventJson.present ? data.eventJson.value : this.eventJson,
      effectiveExpirationAt: data.effectiveExpirationAt.present
          ? data.effectiveExpirationAt.value
          : this.effectiveExpirationAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcTxDetail(')
          ..write('project: $project, ')
          ..write('store: $store, ')
          ..write('transactionId: $transactionId, ')
          ..write('currency: $currency, ')
          ..write('gross: $gross, ')
          ..write('tax: $tax, ')
          ..write('commission: $commission, ')
          ..write('proceeds: $proceeds, ')
          ..write('eventJson: $eventJson, ')
          ..write('effectiveExpirationAt: $effectiveExpirationAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    project,
    store,
    transactionId,
    currency,
    gross,
    tax,
    commission,
    proceeds,
    eventJson,
    effectiveExpirationAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcTxDetail &&
          other.project == this.project &&
          other.store == this.store &&
          other.transactionId == this.transactionId &&
          other.currency == this.currency &&
          other.gross == this.gross &&
          other.tax == this.tax &&
          other.commission == this.commission &&
          other.proceeds == this.proceeds &&
          other.eventJson == this.eventJson &&
          other.effectiveExpirationAt == this.effectiveExpirationAt);
}

class RcTxDetailsCompanion extends UpdateCompanion<RcTxDetail> {
  final Value<String> project;
  final Value<String> store;
  final Value<String> transactionId;
  final Value<String?> currency;
  final Value<double?> gross;
  final Value<double?> tax;
  final Value<double?> commission;
  final Value<double?> proceeds;
  final Value<String?> eventJson;
  final Value<String?> effectiveExpirationAt;
  final Value<int> rowid;
  const RcTxDetailsCompanion({
    this.project = const Value.absent(),
    this.store = const Value.absent(),
    this.transactionId = const Value.absent(),
    this.currency = const Value.absent(),
    this.gross = const Value.absent(),
    this.tax = const Value.absent(),
    this.commission = const Value.absent(),
    this.proceeds = const Value.absent(),
    this.eventJson = const Value.absent(),
    this.effectiveExpirationAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcTxDetailsCompanion.insert({
    required String project,
    required String store,
    required String transactionId,
    this.currency = const Value.absent(),
    this.gross = const Value.absent(),
    this.tax = const Value.absent(),
    this.commission = const Value.absent(),
    this.proceeds = const Value.absent(),
    this.eventJson = const Value.absent(),
    this.effectiveExpirationAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       store = Value(store),
       transactionId = Value(transactionId);
  static Insertable<RcTxDetail> custom({
    Expression<String>? project,
    Expression<String>? store,
    Expression<String>? transactionId,
    Expression<String>? currency,
    Expression<double>? gross,
    Expression<double>? tax,
    Expression<double>? commission,
    Expression<double>? proceeds,
    Expression<String>? eventJson,
    Expression<String>? effectiveExpirationAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (store != null) 'store': store,
      if (transactionId != null) 'transaction_id': transactionId,
      if (currency != null) 'currency': currency,
      if (gross != null) 'gross': gross,
      if (tax != null) 'tax': tax,
      if (commission != null) 'commission': commission,
      if (proceeds != null) 'proceeds': proceeds,
      if (eventJson != null) 'event_json': eventJson,
      if (effectiveExpirationAt != null) 'effective_expiration_at': effectiveExpirationAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcTxDetailsCompanion copyWith({
    Value<String>? project,
    Value<String>? store,
    Value<String>? transactionId,
    Value<String?>? currency,
    Value<double?>? gross,
    Value<double?>? tax,
    Value<double?>? commission,
    Value<double?>? proceeds,
    Value<String?>? eventJson,
    Value<String?>? effectiveExpirationAt,
    Value<int>? rowid,
  }) {
    return RcTxDetailsCompanion(
      project: project ?? this.project,
      store: store ?? this.store,
      transactionId: transactionId ?? this.transactionId,
      currency: currency ?? this.currency,
      gross: gross ?? this.gross,
      tax: tax ?? this.tax,
      commission: commission ?? this.commission,
      proceeds: proceeds ?? this.proceeds,
      eventJson: eventJson ?? this.eventJson,
      effectiveExpirationAt: effectiveExpirationAt ?? this.effectiveExpirationAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (store.present) {
      map['store'] = Variable<String>(store.value);
    }
    if (transactionId.present) {
      map['transaction_id'] = Variable<String>(transactionId.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (gross.present) {
      map['gross'] = Variable<double>(gross.value);
    }
    if (tax.present) {
      map['tax'] = Variable<double>(tax.value);
    }
    if (commission.present) {
      map['commission'] = Variable<double>(commission.value);
    }
    if (proceeds.present) {
      map['proceeds'] = Variable<double>(proceeds.value);
    }
    if (eventJson.present) {
      map['event_json'] = Variable<String>(eventJson.value);
    }
    if (effectiveExpirationAt.present) {
      map['effective_expiration_at'] = Variable<String>(effectiveExpirationAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcTxDetailsCompanion(')
          ..write('project: $project, ')
          ..write('store: $store, ')
          ..write('transactionId: $transactionId, ')
          ..write('currency: $currency, ')
          ..write('gross: $gross, ')
          ..write('tax: $tax, ')
          ..write('commission: $commission, ')
          ..write('proceeds: $proceeds, ')
          ..write('eventJson: $eventJson, ')
          ..write('effectiveExpirationAt: $effectiveExpirationAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcSyncStateTable extends RcSyncState with TableInfo<$RcSyncStateTable, RcSyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcSyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _checkpointJsonMeta = const VerificationMeta('checkpointJson');
  @override
  late final GeneratedColumn<String> checkpointJson = GeneratedColumn<String>(
    'checkpoint_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _progressDoneMeta = const VerificationMeta('progressDone');
  @override
  late final GeneratedColumn<int> progressDone = GeneratedColumn<int>(
    'progress_done',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _progressTotalMeta = const VerificationMeta('progressTotal');
  @override
  late final GeneratedColumn<int> progressTotal = GeneratedColumn<int>(
    'progress_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _coverageCompleteMeta = const VerificationMeta('coverageComplete');
  @override
  late final GeneratedColumn<bool> coverageComplete = GeneratedColumn<bool>(
    'coverage_complete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("coverage_complete" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastOkMeta = const VerificationMeta('lastOk');
  @override
  late final GeneratedColumn<int> lastOk = GeneratedColumn<int>(
    'last_ok',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorAtMeta = const VerificationMeta('lastErrorAt');
  @override
  late final GeneratedColumn<int> lastErrorAt = GeneratedColumn<int>(
    'last_error_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockOwnerMeta = const VerificationMeta('lockOwner');
  @override
  late final GeneratedColumn<String> lockOwner = GeneratedColumn<String>(
    'lock_owner',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockUntilMeta = const VerificationMeta('lockUntil');
  @override
  late final GeneratedColumn<int> lockUntil = GeneratedColumn<int>(
    'lock_until',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    mode,
    checkpointJson,
    progressDone,
    progressTotal,
    coverageComplete,
    lastOk,
    lastError,
    lastErrorAt,
    lockOwner,
    lockUntil,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<RcSyncStateData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(_modeMeta, mode.isAcceptableOrUnknown(data['mode']!, _modeMeta));
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('checkpoint_json')) {
      context.handle(
        _checkpointJsonMeta,
        checkpointJson.isAcceptableOrUnknown(data['checkpoint_json']!, _checkpointJsonMeta),
      );
    }
    if (data.containsKey('progress_done')) {
      context.handle(_progressDoneMeta, progressDone.isAcceptableOrUnknown(data['progress_done']!, _progressDoneMeta));
    }
    if (data.containsKey('progress_total')) {
      context.handle(
        _progressTotalMeta,
        progressTotal.isAcceptableOrUnknown(data['progress_total']!, _progressTotalMeta),
      );
    }
    if (data.containsKey('coverage_complete')) {
      context.handle(
        _coverageCompleteMeta,
        coverageComplete.isAcceptableOrUnknown(data['coverage_complete']!, _coverageCompleteMeta),
      );
    }
    if (data.containsKey('last_ok')) {
      context.handle(_lastOkMeta, lastOk.isAcceptableOrUnknown(data['last_ok']!, _lastOkMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta, lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('last_error_at')) {
      context.handle(_lastErrorAtMeta, lastErrorAt.isAcceptableOrUnknown(data['last_error_at']!, _lastErrorAtMeta));
    }
    if (data.containsKey('lock_owner')) {
      context.handle(_lockOwnerMeta, lockOwner.isAcceptableOrUnknown(data['lock_owner']!, _lockOwnerMeta));
    }
    if (data.containsKey('lock_until')) {
      context.handle(_lockUntilMeta, lockUntil.isAcceptableOrUnknown(data['lock_until']!, _lockUntilMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, mode};
  @override
  RcSyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcSyncStateData(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      mode: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}mode'])!,
      checkpointJson: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}checkpoint_json']),
      progressDone: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}progress_done'])!,
      progressTotal: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}progress_total'])!,
      coverageComplete: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}coverage_complete'],
      )!,
      lastOk: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_ok']),
      lastError: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      lastErrorAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_error_at']),
      lockOwner: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}lock_owner']),
      lockUntil: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}lock_until']),
    );
  }

  @override
  $RcSyncStateTable createAlias(String alias) {
    return $RcSyncStateTable(attachedDatabase, alias);
  }
}

class RcSyncStateData extends DataClass implements Insertable<RcSyncStateData> {
  final String project;
  final String mode;
  final String? checkpointJson;
  final int progressDone;
  final int progressTotal;
  final bool coverageComplete;
  final int? lastOk;
  final String? lastError;
  final int? lastErrorAt;
  final String? lockOwner;
  final int? lockUntil;
  const RcSyncStateData({
    required this.project,
    required this.mode,
    this.checkpointJson,
    required this.progressDone,
    required this.progressTotal,
    required this.coverageComplete,
    this.lastOk,
    this.lastError,
    this.lastErrorAt,
    this.lockOwner,
    this.lockUntil,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['mode'] = Variable<String>(mode);
    if (!nullToAbsent || checkpointJson != null) {
      map['checkpoint_json'] = Variable<String>(checkpointJson);
    }
    map['progress_done'] = Variable<int>(progressDone);
    map['progress_total'] = Variable<int>(progressTotal);
    map['coverage_complete'] = Variable<bool>(coverageComplete);
    if (!nullToAbsent || lastOk != null) {
      map['last_ok'] = Variable<int>(lastOk);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || lastErrorAt != null) {
      map['last_error_at'] = Variable<int>(lastErrorAt);
    }
    if (!nullToAbsent || lockOwner != null) {
      map['lock_owner'] = Variable<String>(lockOwner);
    }
    if (!nullToAbsent || lockUntil != null) {
      map['lock_until'] = Variable<int>(lockUntil);
    }
    return map;
  }

  RcSyncStateCompanion toCompanion(bool nullToAbsent) {
    return RcSyncStateCompanion(
      project: Value(project),
      mode: Value(mode),
      checkpointJson: checkpointJson == null && nullToAbsent ? const Value.absent() : Value(checkpointJson),
      progressDone: Value(progressDone),
      progressTotal: Value(progressTotal),
      coverageComplete: Value(coverageComplete),
      lastOk: lastOk == null && nullToAbsent ? const Value.absent() : Value(lastOk),
      lastError: lastError == null && nullToAbsent ? const Value.absent() : Value(lastError),
      lastErrorAt: lastErrorAt == null && nullToAbsent ? const Value.absent() : Value(lastErrorAt),
      lockOwner: lockOwner == null && nullToAbsent ? const Value.absent() : Value(lockOwner),
      lockUntil: lockUntil == null && nullToAbsent ? const Value.absent() : Value(lockUntil),
    );
  }

  factory RcSyncStateData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcSyncStateData(
      project: serializer.fromJson<String>(json['project']),
      mode: serializer.fromJson<String>(json['mode']),
      checkpointJson: serializer.fromJson<String?>(json['checkpointJson']),
      progressDone: serializer.fromJson<int>(json['progressDone']),
      progressTotal: serializer.fromJson<int>(json['progressTotal']),
      coverageComplete: serializer.fromJson<bool>(json['coverageComplete']),
      lastOk: serializer.fromJson<int?>(json['lastOk']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      lastErrorAt: serializer.fromJson<int?>(json['lastErrorAt']),
      lockOwner: serializer.fromJson<String?>(json['lockOwner']),
      lockUntil: serializer.fromJson<int?>(json['lockUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'mode': serializer.toJson<String>(mode),
      'checkpointJson': serializer.toJson<String?>(checkpointJson),
      'progressDone': serializer.toJson<int>(progressDone),
      'progressTotal': serializer.toJson<int>(progressTotal),
      'coverageComplete': serializer.toJson<bool>(coverageComplete),
      'lastOk': serializer.toJson<int?>(lastOk),
      'lastError': serializer.toJson<String?>(lastError),
      'lastErrorAt': serializer.toJson<int?>(lastErrorAt),
      'lockOwner': serializer.toJson<String?>(lockOwner),
      'lockUntil': serializer.toJson<int?>(lockUntil),
    };
  }

  RcSyncStateData copyWith({
    String? project,
    String? mode,
    Value<String?> checkpointJson = const Value.absent(),
    int? progressDone,
    int? progressTotal,
    bool? coverageComplete,
    Value<int?> lastOk = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<int?> lastErrorAt = const Value.absent(),
    Value<String?> lockOwner = const Value.absent(),
    Value<int?> lockUntil = const Value.absent(),
  }) => RcSyncStateData(
    project: project ?? this.project,
    mode: mode ?? this.mode,
    checkpointJson: checkpointJson.present ? checkpointJson.value : this.checkpointJson,
    progressDone: progressDone ?? this.progressDone,
    progressTotal: progressTotal ?? this.progressTotal,
    coverageComplete: coverageComplete ?? this.coverageComplete,
    lastOk: lastOk.present ? lastOk.value : this.lastOk,
    lastError: lastError.present ? lastError.value : this.lastError,
    lastErrorAt: lastErrorAt.present ? lastErrorAt.value : this.lastErrorAt,
    lockOwner: lockOwner.present ? lockOwner.value : this.lockOwner,
    lockUntil: lockUntil.present ? lockUntil.value : this.lockUntil,
  );
  RcSyncStateData copyWithCompanion(RcSyncStateCompanion data) {
    return RcSyncStateData(
      project: data.project.present ? data.project.value : this.project,
      mode: data.mode.present ? data.mode.value : this.mode,
      checkpointJson: data.checkpointJson.present ? data.checkpointJson.value : this.checkpointJson,
      progressDone: data.progressDone.present ? data.progressDone.value : this.progressDone,
      progressTotal: data.progressTotal.present ? data.progressTotal.value : this.progressTotal,
      coverageComplete: data.coverageComplete.present ? data.coverageComplete.value : this.coverageComplete,
      lastOk: data.lastOk.present ? data.lastOk.value : this.lastOk,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      lastErrorAt: data.lastErrorAt.present ? data.lastErrorAt.value : this.lastErrorAt,
      lockOwner: data.lockOwner.present ? data.lockOwner.value : this.lockOwner,
      lockUntil: data.lockUntil.present ? data.lockUntil.value : this.lockUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcSyncStateData(')
          ..write('project: $project, ')
          ..write('mode: $mode, ')
          ..write('checkpointJson: $checkpointJson, ')
          ..write('progressDone: $progressDone, ')
          ..write('progressTotal: $progressTotal, ')
          ..write('coverageComplete: $coverageComplete, ')
          ..write('lastOk: $lastOk, ')
          ..write('lastError: $lastError, ')
          ..write('lastErrorAt: $lastErrorAt, ')
          ..write('lockOwner: $lockOwner, ')
          ..write('lockUntil: $lockUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    project,
    mode,
    checkpointJson,
    progressDone,
    progressTotal,
    coverageComplete,
    lastOk,
    lastError,
    lastErrorAt,
    lockOwner,
    lockUntil,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcSyncStateData &&
          other.project == this.project &&
          other.mode == this.mode &&
          other.checkpointJson == this.checkpointJson &&
          other.progressDone == this.progressDone &&
          other.progressTotal == this.progressTotal &&
          other.coverageComplete == this.coverageComplete &&
          other.lastOk == this.lastOk &&
          other.lastError == this.lastError &&
          other.lastErrorAt == this.lastErrorAt &&
          other.lockOwner == this.lockOwner &&
          other.lockUntil == this.lockUntil);
}

class RcSyncStateCompanion extends UpdateCompanion<RcSyncStateData> {
  final Value<String> project;
  final Value<String> mode;
  final Value<String?> checkpointJson;
  final Value<int> progressDone;
  final Value<int> progressTotal;
  final Value<bool> coverageComplete;
  final Value<int?> lastOk;
  final Value<String?> lastError;
  final Value<int?> lastErrorAt;
  final Value<String?> lockOwner;
  final Value<int?> lockUntil;
  final Value<int> rowid;
  const RcSyncStateCompanion({
    this.project = const Value.absent(),
    this.mode = const Value.absent(),
    this.checkpointJson = const Value.absent(),
    this.progressDone = const Value.absent(),
    this.progressTotal = const Value.absent(),
    this.coverageComplete = const Value.absent(),
    this.lastOk = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.lockOwner = const Value.absent(),
    this.lockUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcSyncStateCompanion.insert({
    required String project,
    required String mode,
    this.checkpointJson = const Value.absent(),
    this.progressDone = const Value.absent(),
    this.progressTotal = const Value.absent(),
    this.coverageComplete = const Value.absent(),
    this.lastOk = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.lockOwner = const Value.absent(),
    this.lockUntil = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       mode = Value(mode);
  static Insertable<RcSyncStateData> custom({
    Expression<String>? project,
    Expression<String>? mode,
    Expression<String>? checkpointJson,
    Expression<int>? progressDone,
    Expression<int>? progressTotal,
    Expression<bool>? coverageComplete,
    Expression<int>? lastOk,
    Expression<String>? lastError,
    Expression<int>? lastErrorAt,
    Expression<String>? lockOwner,
    Expression<int>? lockUntil,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (mode != null) 'mode': mode,
      if (checkpointJson != null) 'checkpoint_json': checkpointJson,
      if (progressDone != null) 'progress_done': progressDone,
      if (progressTotal != null) 'progress_total': progressTotal,
      if (coverageComplete != null) 'coverage_complete': coverageComplete,
      if (lastOk != null) 'last_ok': lastOk,
      if (lastError != null) 'last_error': lastError,
      if (lastErrorAt != null) 'last_error_at': lastErrorAt,
      if (lockOwner != null) 'lock_owner': lockOwner,
      if (lockUntil != null) 'lock_until': lockUntil,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcSyncStateCompanion copyWith({
    Value<String>? project,
    Value<String>? mode,
    Value<String?>? checkpointJson,
    Value<int>? progressDone,
    Value<int>? progressTotal,
    Value<bool>? coverageComplete,
    Value<int?>? lastOk,
    Value<String?>? lastError,
    Value<int?>? lastErrorAt,
    Value<String?>? lockOwner,
    Value<int?>? lockUntil,
    Value<int>? rowid,
  }) {
    return RcSyncStateCompanion(
      project: project ?? this.project,
      mode: mode ?? this.mode,
      checkpointJson: checkpointJson ?? this.checkpointJson,
      progressDone: progressDone ?? this.progressDone,
      progressTotal: progressTotal ?? this.progressTotal,
      coverageComplete: coverageComplete ?? this.coverageComplete,
      lastOk: lastOk ?? this.lastOk,
      lastError: lastError ?? this.lastError,
      lastErrorAt: lastErrorAt ?? this.lastErrorAt,
      lockOwner: lockOwner ?? this.lockOwner,
      lockUntil: lockUntil ?? this.lockUntil,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (checkpointJson.present) {
      map['checkpoint_json'] = Variable<String>(checkpointJson.value);
    }
    if (progressDone.present) {
      map['progress_done'] = Variable<int>(progressDone.value);
    }
    if (progressTotal.present) {
      map['progress_total'] = Variable<int>(progressTotal.value);
    }
    if (coverageComplete.present) {
      map['coverage_complete'] = Variable<bool>(coverageComplete.value);
    }
    if (lastOk.present) {
      map['last_ok'] = Variable<int>(lastOk.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (lastErrorAt.present) {
      map['last_error_at'] = Variable<int>(lastErrorAt.value);
    }
    if (lockOwner.present) {
      map['lock_owner'] = Variable<String>(lockOwner.value);
    }
    if (lockUntil.present) {
      map['lock_until'] = Variable<int>(lockUntil.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcSyncStateCompanion(')
          ..write('project: $project, ')
          ..write('mode: $mode, ')
          ..write('checkpointJson: $checkpointJson, ')
          ..write('progressDone: $progressDone, ')
          ..write('progressTotal: $progressTotal, ')
          ..write('coverageComplete: $coverageComplete, ')
          ..write('lastOk: $lastOk, ')
          ..write('lastError: $lastError, ')
          ..write('lastErrorAt: $lastErrorAt, ')
          ..write('lockOwner: $lockOwner, ')
          ..write('lockUntil: $lockUntil, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcPayersTable extends RcPayers with TableInfo<$RcPayersTable, RcPayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcPayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastPurchaseAtMeta = const VerificationMeta('lastPurchaseAt');
  @override
  late final GeneratedColumn<int> lastPurchaseAt = GeneratedColumn<int>(
    'last_purchase_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalSpentMeta = const VerificationMeta('totalSpent');
  @override
  late final GeneratedColumn<double> totalSpent = GeneratedColumn<double>(
    'total_spent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta('checkedAt');
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPayerMeta = const VerificationMeta('isPayer');
  @override
  late final GeneratedColumn<bool> isPayer = GeneratedColumn<bool>(
    'is_payer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("is_payer" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    customerId,
    lastPurchaseAt,
    status,
    totalSpent,
    currency,
    checkedAt,
    isPayer,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_payers';
  @override
  VerificationContext validateIntegrity(Insertable<RcPayer> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('last_purchase_at')) {
      context.handle(
        _lastPurchaseAtMeta,
        lastPurchaseAt.isAcceptableOrUnknown(data['last_purchase_at']!, _lastPurchaseAtMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('total_spent')) {
      context.handle(_totalSpentMeta, totalSpent.isAcceptableOrUnknown(data['total_spent']!, _totalSpentMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('checked_at')) {
      context.handle(_checkedAtMeta, checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta));
    }
    if (data.containsKey('is_payer')) {
      context.handle(_isPayerMeta, isPayer.isAcceptableOrUnknown(data['is_payer']!, _isPayerMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, customerId};
  @override
  RcPayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcPayer(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      lastPurchaseAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_purchase_at'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status']),
      totalSpent: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}total_spent']),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency']),
      checkedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}checked_at']),
      isPayer: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}is_payer'])!,
    );
  }

  @override
  $RcPayersTable createAlias(String alias) {
    return $RcPayersTable(attachedDatabase, alias);
  }
}

class RcPayer extends DataClass implements Insertable<RcPayer> {
  final String project;
  final String customerId;

  /// Letzter Kauf (ms); 0 = unbekannt.
  final int lastPurchaseAt;

  /// Werte der Audience-Abfrage bei der letzten erfolgreichen Detailprüfung.
  final String? status;
  final double? totalSpent;
  final String? currency;

  /// Letzte erfolgreiche Detailprüfung (ms); null = nie bzw. vor v3.
  final int? checkedAt;

  /// false: laut Audience-Abfrage Zahler, laut Detailprüfung ohne
  /// berücksichtigten Kauf (z. B. nur promotional). Bleibt gespeichert, damit
  /// jeder Durchlauf ihn nicht als neu ansieht.
  final bool isPayer;
  const RcPayer({
    required this.project,
    required this.customerId,
    required this.lastPurchaseAt,
    this.status,
    this.totalSpent,
    this.currency,
    this.checkedAt,
    required this.isPayer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['customer_id'] = Variable<String>(customerId);
    map['last_purchase_at'] = Variable<int>(lastPurchaseAt);
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || totalSpent != null) {
      map['total_spent'] = Variable<double>(totalSpent);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || checkedAt != null) {
      map['checked_at'] = Variable<int>(checkedAt);
    }
    map['is_payer'] = Variable<bool>(isPayer);
    return map;
  }

  RcPayersCompanion toCompanion(bool nullToAbsent) {
    return RcPayersCompanion(
      project: Value(project),
      customerId: Value(customerId),
      lastPurchaseAt: Value(lastPurchaseAt),
      status: status == null && nullToAbsent ? const Value.absent() : Value(status),
      totalSpent: totalSpent == null && nullToAbsent ? const Value.absent() : Value(totalSpent),
      currency: currency == null && nullToAbsent ? const Value.absent() : Value(currency),
      checkedAt: checkedAt == null && nullToAbsent ? const Value.absent() : Value(checkedAt),
      isPayer: Value(isPayer),
    );
  }

  factory RcPayer.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcPayer(
      project: serializer.fromJson<String>(json['project']),
      customerId: serializer.fromJson<String>(json['customerId']),
      lastPurchaseAt: serializer.fromJson<int>(json['lastPurchaseAt']),
      status: serializer.fromJson<String?>(json['status']),
      totalSpent: serializer.fromJson<double?>(json['totalSpent']),
      currency: serializer.fromJson<String?>(json['currency']),
      checkedAt: serializer.fromJson<int?>(json['checkedAt']),
      isPayer: serializer.fromJson<bool>(json['isPayer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'customerId': serializer.toJson<String>(customerId),
      'lastPurchaseAt': serializer.toJson<int>(lastPurchaseAt),
      'status': serializer.toJson<String?>(status),
      'totalSpent': serializer.toJson<double?>(totalSpent),
      'currency': serializer.toJson<String?>(currency),
      'checkedAt': serializer.toJson<int?>(checkedAt),
      'isPayer': serializer.toJson<bool>(isPayer),
    };
  }

  RcPayer copyWith({
    String? project,
    String? customerId,
    int? lastPurchaseAt,
    Value<String?> status = const Value.absent(),
    Value<double?> totalSpent = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<int?> checkedAt = const Value.absent(),
    bool? isPayer,
  }) => RcPayer(
    project: project ?? this.project,
    customerId: customerId ?? this.customerId,
    lastPurchaseAt: lastPurchaseAt ?? this.lastPurchaseAt,
    status: status.present ? status.value : this.status,
    totalSpent: totalSpent.present ? totalSpent.value : this.totalSpent,
    currency: currency.present ? currency.value : this.currency,
    checkedAt: checkedAt.present ? checkedAt.value : this.checkedAt,
    isPayer: isPayer ?? this.isPayer,
  );
  RcPayer copyWithCompanion(RcPayersCompanion data) {
    return RcPayer(
      project: data.project.present ? data.project.value : this.project,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      lastPurchaseAt: data.lastPurchaseAt.present ? data.lastPurchaseAt.value : this.lastPurchaseAt,
      status: data.status.present ? data.status.value : this.status,
      totalSpent: data.totalSpent.present ? data.totalSpent.value : this.totalSpent,
      currency: data.currency.present ? data.currency.value : this.currency,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      isPayer: data.isPayer.present ? data.isPayer.value : this.isPayer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcPayer(')
          ..write('project: $project, ')
          ..write('customerId: $customerId, ')
          ..write('lastPurchaseAt: $lastPurchaseAt, ')
          ..write('status: $status, ')
          ..write('totalSpent: $totalSpent, ')
          ..write('currency: $currency, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('isPayer: $isPayer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(project, customerId, lastPurchaseAt, status, totalSpent, currency, checkedAt, isPayer);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcPayer &&
          other.project == this.project &&
          other.customerId == this.customerId &&
          other.lastPurchaseAt == this.lastPurchaseAt &&
          other.status == this.status &&
          other.totalSpent == this.totalSpent &&
          other.currency == this.currency &&
          other.checkedAt == this.checkedAt &&
          other.isPayer == this.isPayer);
}

class RcPayersCompanion extends UpdateCompanion<RcPayer> {
  final Value<String> project;
  final Value<String> customerId;
  final Value<int> lastPurchaseAt;
  final Value<String?> status;
  final Value<double?> totalSpent;
  final Value<String?> currency;
  final Value<int?> checkedAt;
  final Value<bool> isPayer;
  final Value<int> rowid;
  const RcPayersCompanion({
    this.project = const Value.absent(),
    this.customerId = const Value.absent(),
    this.lastPurchaseAt = const Value.absent(),
    this.status = const Value.absent(),
    this.totalSpent = const Value.absent(),
    this.currency = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.isPayer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcPayersCompanion.insert({
    required String project,
    required String customerId,
    this.lastPurchaseAt = const Value.absent(),
    this.status = const Value.absent(),
    this.totalSpent = const Value.absent(),
    this.currency = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.isPayer = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       customerId = Value(customerId);
  static Insertable<RcPayer> custom({
    Expression<String>? project,
    Expression<String>? customerId,
    Expression<int>? lastPurchaseAt,
    Expression<String>? status,
    Expression<double>? totalSpent,
    Expression<String>? currency,
    Expression<int>? checkedAt,
    Expression<bool>? isPayer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (customerId != null) 'customer_id': customerId,
      if (lastPurchaseAt != null) 'last_purchase_at': lastPurchaseAt,
      if (status != null) 'status': status,
      if (totalSpent != null) 'total_spent': totalSpent,
      if (currency != null) 'currency': currency,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (isPayer != null) 'is_payer': isPayer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcPayersCompanion copyWith({
    Value<String>? project,
    Value<String>? customerId,
    Value<int>? lastPurchaseAt,
    Value<String?>? status,
    Value<double?>? totalSpent,
    Value<String?>? currency,
    Value<int?>? checkedAt,
    Value<bool>? isPayer,
    Value<int>? rowid,
  }) {
    return RcPayersCompanion(
      project: project ?? this.project,
      customerId: customerId ?? this.customerId,
      lastPurchaseAt: lastPurchaseAt ?? this.lastPurchaseAt,
      status: status ?? this.status,
      totalSpent: totalSpent ?? this.totalSpent,
      currency: currency ?? this.currency,
      checkedAt: checkedAt ?? this.checkedAt,
      isPayer: isPayer ?? this.isPayer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (lastPurchaseAt.present) {
      map['last_purchase_at'] = Variable<int>(lastPurchaseAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (totalSpent.present) {
      map['total_spent'] = Variable<double>(totalSpent.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (isPayer.present) {
      map['is_payer'] = Variable<bool>(isPayer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcPayersCompanion(')
          ..write('project: $project, ')
          ..write('customerId: $customerId, ')
          ..write('lastPurchaseAt: $lastPurchaseAt, ')
          ..write('status: $status, ')
          ..write('totalSpent: $totalSpent, ')
          ..write('currency: $currency, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('isPayer: $isPayer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcPayerDetailsTable extends RcPayerDetails with TableInfo<$RcPayerDetailsTable, RcPayerDetail> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcPayerDetailsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta('customerId');
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateKeyMeta = const VerificationMeta('stateKey');
  @override
  late final GeneratedColumn<String> stateKey = GeneratedColumn<String>(
    'state_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sinceMeta = const VerificationMeta('since');
  @override
  late final GeneratedColumn<int> since = GeneratedColumn<int>(
    'since',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _loadedAtMeta = const VerificationMeta('loadedAt');
  @override
  late final GeneratedColumn<int> loadedAt = GeneratedColumn<int>(
    'loaded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [project, customerId, stateKey, since, loadedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_payer_details';
  @override
  VerificationContext validateIntegrity(Insertable<RcPayerDetail> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(_customerIdMeta, customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta));
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('state_key')) {
      context.handle(_stateKeyMeta, stateKey.isAcceptableOrUnknown(data['state_key']!, _stateKeyMeta));
    } else if (isInserting) {
      context.missing(_stateKeyMeta);
    }
    if (data.containsKey('since')) {
      context.handle(_sinceMeta, since.isAcceptableOrUnknown(data['since']!, _sinceMeta));
    } else if (isInserting) {
      context.missing(_sinceMeta);
    }
    if (data.containsKey('loaded_at')) {
      context.handle(_loadedAtMeta, loadedAt.isAcceptableOrUnknown(data['loaded_at']!, _loadedAtMeta));
    } else if (isInserting) {
      context.missing(_loadedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, customerId};
  @override
  RcPayerDetail map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcPayerDetail(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      customerId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_id'])!,
      stateKey: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state_key'])!,
      since: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}since'])!,
      loadedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}loaded_at'])!,
    );
  }

  @override
  $RcPayerDetailsTable createAlias(String alias) {
    return $RcPayerDetailsTable(attachedDatabase, alias);
  }
}

class RcPayerDetail extends DataClass implements Insertable<RcPayerDetail> {
  final String project;
  final String customerId;

  /// Fingerabdruck der Abos und Käufe beim Laden (siehe `TxSync`).
  final String stateKey;

  /// Seit wann (ms) dieser Fingerabdruck gilt.
  final int since;

  /// Letztes Laden (ms).
  final int loadedAt;
  const RcPayerDetail({
    required this.project,
    required this.customerId,
    required this.stateKey,
    required this.since,
    required this.loadedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['customer_id'] = Variable<String>(customerId);
    map['state_key'] = Variable<String>(stateKey);
    map['since'] = Variable<int>(since);
    map['loaded_at'] = Variable<int>(loadedAt);
    return map;
  }

  RcPayerDetailsCompanion toCompanion(bool nullToAbsent) {
    return RcPayerDetailsCompanion(
      project: Value(project),
      customerId: Value(customerId),
      stateKey: Value(stateKey),
      since: Value(since),
      loadedAt: Value(loadedAt),
    );
  }

  factory RcPayerDetail.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcPayerDetail(
      project: serializer.fromJson<String>(json['project']),
      customerId: serializer.fromJson<String>(json['customerId']),
      stateKey: serializer.fromJson<String>(json['stateKey']),
      since: serializer.fromJson<int>(json['since']),
      loadedAt: serializer.fromJson<int>(json['loadedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'customerId': serializer.toJson<String>(customerId),
      'stateKey': serializer.toJson<String>(stateKey),
      'since': serializer.toJson<int>(since),
      'loadedAt': serializer.toJson<int>(loadedAt),
    };
  }

  RcPayerDetail copyWith({String? project, String? customerId, String? stateKey, int? since, int? loadedAt}) =>
      RcPayerDetail(
        project: project ?? this.project,
        customerId: customerId ?? this.customerId,
        stateKey: stateKey ?? this.stateKey,
        since: since ?? this.since,
        loadedAt: loadedAt ?? this.loadedAt,
      );
  RcPayerDetail copyWithCompanion(RcPayerDetailsCompanion data) {
    return RcPayerDetail(
      project: data.project.present ? data.project.value : this.project,
      customerId: data.customerId.present ? data.customerId.value : this.customerId,
      stateKey: data.stateKey.present ? data.stateKey.value : this.stateKey,
      since: data.since.present ? data.since.value : this.since,
      loadedAt: data.loadedAt.present ? data.loadedAt.value : this.loadedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcPayerDetail(')
          ..write('project: $project, ')
          ..write('customerId: $customerId, ')
          ..write('stateKey: $stateKey, ')
          ..write('since: $since, ')
          ..write('loadedAt: $loadedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(project, customerId, stateKey, since, loadedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcPayerDetail &&
          other.project == this.project &&
          other.customerId == this.customerId &&
          other.stateKey == this.stateKey &&
          other.since == this.since &&
          other.loadedAt == this.loadedAt);
}

class RcPayerDetailsCompanion extends UpdateCompanion<RcPayerDetail> {
  final Value<String> project;
  final Value<String> customerId;
  final Value<String> stateKey;
  final Value<int> since;
  final Value<int> loadedAt;
  final Value<int> rowid;
  const RcPayerDetailsCompanion({
    this.project = const Value.absent(),
    this.customerId = const Value.absent(),
    this.stateKey = const Value.absent(),
    this.since = const Value.absent(),
    this.loadedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcPayerDetailsCompanion.insert({
    required String project,
    required String customerId,
    required String stateKey,
    required int since,
    required int loadedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       customerId = Value(customerId),
       stateKey = Value(stateKey),
       since = Value(since),
       loadedAt = Value(loadedAt);
  static Insertable<RcPayerDetail> custom({
    Expression<String>? project,
    Expression<String>? customerId,
    Expression<String>? stateKey,
    Expression<int>? since,
    Expression<int>? loadedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (customerId != null) 'customer_id': customerId,
      if (stateKey != null) 'state_key': stateKey,
      if (since != null) 'since': since,
      if (loadedAt != null) 'loaded_at': loadedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcPayerDetailsCompanion copyWith({
    Value<String>? project,
    Value<String>? customerId,
    Value<String>? stateKey,
    Value<int>? since,
    Value<int>? loadedAt,
    Value<int>? rowid,
  }) {
    return RcPayerDetailsCompanion(
      project: project ?? this.project,
      customerId: customerId ?? this.customerId,
      stateKey: stateKey ?? this.stateKey,
      since: since ?? this.since,
      loadedAt: loadedAt ?? this.loadedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (stateKey.present) {
      map['state_key'] = Variable<String>(stateKey.value);
    }
    if (since.present) {
      map['since'] = Variable<int>(since.value);
    }
    if (loadedAt.present) {
      map['loaded_at'] = Variable<int>(loadedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcPayerDetailsCompanion(')
          ..write('project: $project, ')
          ..write('customerId: $customerId, ')
          ..write('stateKey: $stateKey, ')
          ..write('since: $since, ')
          ..write('loadedAt: $loadedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcAudienceStateTable extends RcAudienceState with TableInfo<$RcAudienceStateTable, RcAudienceStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcAudienceStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta('checkedAt');
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resultMeta = const VerificationMeta('result');
  @override
  late final GeneratedColumn<String> result = GeneratedColumn<String>(
    'result',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyFingerprintMeta = const VerificationMeta('keyFingerprint');
  @override
  late final GeneratedColumn<String> keyFingerprint = GeneratedColumn<String>(
    'key_fingerprint',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastRunAtMeta = const VerificationMeta('lastRunAt');
  @override
  late final GeneratedColumn<int> lastRunAt = GeneratedColumn<int>(
    'last_run_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _incompleteMeta = const VerificationMeta('incomplete');
  @override
  late final GeneratedColumn<bool> incomplete = GeneratedColumn<bool>(
    'incomplete',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("incomplete" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastFallbackScanMeta = const VerificationMeta('lastFallbackScan');
  @override
  late final GeneratedColumn<int> lastFallbackScan = GeneratedColumn<int>(
    'last_fallback_scan',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    checkedAt,
    result,
    keyFingerprint,
    lastRunAt,
    incomplete,
    lastFallbackScan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_audience_state';
  @override
  VerificationContext validateIntegrity(Insertable<RcAudienceStateData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(_checkedAtMeta, checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta));
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    if (data.containsKey('result')) {
      context.handle(_resultMeta, result.isAcceptableOrUnknown(data['result']!, _resultMeta));
    } else if (isInserting) {
      context.missing(_resultMeta);
    }
    if (data.containsKey('key_fingerprint')) {
      context.handle(
        _keyFingerprintMeta,
        keyFingerprint.isAcceptableOrUnknown(data['key_fingerprint']!, _keyFingerprintMeta),
      );
    }
    if (data.containsKey('last_run_at')) {
      context.handle(_lastRunAtMeta, lastRunAt.isAcceptableOrUnknown(data['last_run_at']!, _lastRunAtMeta));
    }
    if (data.containsKey('incomplete')) {
      context.handle(_incompleteMeta, incomplete.isAcceptableOrUnknown(data['incomplete']!, _incompleteMeta));
    }
    if (data.containsKey('last_fallback_scan')) {
      context.handle(
        _lastFallbackScanMeta,
        lastFallbackScan.isAcceptableOrUnknown(data['last_fallback_scan']!, _lastFallbackScanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project};
  @override
  RcAudienceStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcAudienceStateData(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      checkedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}checked_at'])!,
      result: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}result'])!,
      keyFingerprint: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key_fingerprint']),
      lastRunAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_run_at']),
      incomplete: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}incomplete'])!,
      lastFallbackScan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_fallback_scan'],
      ),
    );
  }

  @override
  $RcAudienceStateTable createAlias(String alias) {
    return $RcAudienceStateTable(attachedDatabase, alias);
  }
}

class RcAudienceStateData extends DataClass implements Insertable<RcAudienceStateData> {
  final String project;

  /// Zeitpunkt der letzten Prüfung (ms).
  final int checkedAt;

  /// available | forbidden | missing | invalid
  final String result;

  /// Fingerprint des Keys, mit dem geprüft wurde (kein Key-Material).
  final String? keyFingerprint;

  /// Start des letzten beendeten Audience-Durchlaufs (ms), auch mit Fehlern.
  final int? lastRunAt;

  /// Der letzte beendete Durchlauf hatte nicht vollständig aufzählbare Fenster (D2).
  final bool incomplete;

  /// Letzter Rückfall-Scan wegen nicht vollständig aufzählbarer Fenster (D2).
  final int? lastFallbackScan;
  const RcAudienceStateData({
    required this.project,
    required this.checkedAt,
    required this.result,
    this.keyFingerprint,
    this.lastRunAt,
    required this.incomplete,
    this.lastFallbackScan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['checked_at'] = Variable<int>(checkedAt);
    map['result'] = Variable<String>(result);
    if (!nullToAbsent || keyFingerprint != null) {
      map['key_fingerprint'] = Variable<String>(keyFingerprint);
    }
    if (!nullToAbsent || lastRunAt != null) {
      map['last_run_at'] = Variable<int>(lastRunAt);
    }
    map['incomplete'] = Variable<bool>(incomplete);
    if (!nullToAbsent || lastFallbackScan != null) {
      map['last_fallback_scan'] = Variable<int>(lastFallbackScan);
    }
    return map;
  }

  RcAudienceStateCompanion toCompanion(bool nullToAbsent) {
    return RcAudienceStateCompanion(
      project: Value(project),
      checkedAt: Value(checkedAt),
      result: Value(result),
      keyFingerprint: keyFingerprint == null && nullToAbsent ? const Value.absent() : Value(keyFingerprint),
      lastRunAt: lastRunAt == null && nullToAbsent ? const Value.absent() : Value(lastRunAt),
      incomplete: Value(incomplete),
      lastFallbackScan: lastFallbackScan == null && nullToAbsent ? const Value.absent() : Value(lastFallbackScan),
    );
  }

  factory RcAudienceStateData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcAudienceStateData(
      project: serializer.fromJson<String>(json['project']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
      result: serializer.fromJson<String>(json['result']),
      keyFingerprint: serializer.fromJson<String?>(json['keyFingerprint']),
      lastRunAt: serializer.fromJson<int?>(json['lastRunAt']),
      incomplete: serializer.fromJson<bool>(json['incomplete']),
      lastFallbackScan: serializer.fromJson<int?>(json['lastFallbackScan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'checkedAt': serializer.toJson<int>(checkedAt),
      'result': serializer.toJson<String>(result),
      'keyFingerprint': serializer.toJson<String?>(keyFingerprint),
      'lastRunAt': serializer.toJson<int?>(lastRunAt),
      'incomplete': serializer.toJson<bool>(incomplete),
      'lastFallbackScan': serializer.toJson<int?>(lastFallbackScan),
    };
  }

  RcAudienceStateData copyWith({
    String? project,
    int? checkedAt,
    String? result,
    Value<String?> keyFingerprint = const Value.absent(),
    Value<int?> lastRunAt = const Value.absent(),
    bool? incomplete,
    Value<int?> lastFallbackScan = const Value.absent(),
  }) => RcAudienceStateData(
    project: project ?? this.project,
    checkedAt: checkedAt ?? this.checkedAt,
    result: result ?? this.result,
    keyFingerprint: keyFingerprint.present ? keyFingerprint.value : this.keyFingerprint,
    lastRunAt: lastRunAt.present ? lastRunAt.value : this.lastRunAt,
    incomplete: incomplete ?? this.incomplete,
    lastFallbackScan: lastFallbackScan.present ? lastFallbackScan.value : this.lastFallbackScan,
  );
  RcAudienceStateData copyWithCompanion(RcAudienceStateCompanion data) {
    return RcAudienceStateData(
      project: data.project.present ? data.project.value : this.project,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
      result: data.result.present ? data.result.value : this.result,
      keyFingerprint: data.keyFingerprint.present ? data.keyFingerprint.value : this.keyFingerprint,
      lastRunAt: data.lastRunAt.present ? data.lastRunAt.value : this.lastRunAt,
      incomplete: data.incomplete.present ? data.incomplete.value : this.incomplete,
      lastFallbackScan: data.lastFallbackScan.present ? data.lastFallbackScan.value : this.lastFallbackScan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcAudienceStateData(')
          ..write('project: $project, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('result: $result, ')
          ..write('keyFingerprint: $keyFingerprint, ')
          ..write('lastRunAt: $lastRunAt, ')
          ..write('incomplete: $incomplete, ')
          ..write('lastFallbackScan: $lastFallbackScan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(project, checkedAt, result, keyFingerprint, lastRunAt, incomplete, lastFallbackScan);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcAudienceStateData &&
          other.project == this.project &&
          other.checkedAt == this.checkedAt &&
          other.result == this.result &&
          other.keyFingerprint == this.keyFingerprint &&
          other.lastRunAt == this.lastRunAt &&
          other.incomplete == this.incomplete &&
          other.lastFallbackScan == this.lastFallbackScan);
}

class RcAudienceStateCompanion extends UpdateCompanion<RcAudienceStateData> {
  final Value<String> project;
  final Value<int> checkedAt;
  final Value<String> result;
  final Value<String?> keyFingerprint;
  final Value<int?> lastRunAt;
  final Value<bool> incomplete;
  final Value<int?> lastFallbackScan;
  final Value<int> rowid;
  const RcAudienceStateCompanion({
    this.project = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.result = const Value.absent(),
    this.keyFingerprint = const Value.absent(),
    this.lastRunAt = const Value.absent(),
    this.incomplete = const Value.absent(),
    this.lastFallbackScan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcAudienceStateCompanion.insert({
    required String project,
    required int checkedAt,
    required String result,
    this.keyFingerprint = const Value.absent(),
    this.lastRunAt = const Value.absent(),
    this.incomplete = const Value.absent(),
    this.lastFallbackScan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       checkedAt = Value(checkedAt),
       result = Value(result);
  static Insertable<RcAudienceStateData> custom({
    Expression<String>? project,
    Expression<int>? checkedAt,
    Expression<String>? result,
    Expression<String>? keyFingerprint,
    Expression<int>? lastRunAt,
    Expression<bool>? incomplete,
    Expression<int>? lastFallbackScan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (result != null) 'result': result,
      if (keyFingerprint != null) 'key_fingerprint': keyFingerprint,
      if (lastRunAt != null) 'last_run_at': lastRunAt,
      if (incomplete != null) 'incomplete': incomplete,
      if (lastFallbackScan != null) 'last_fallback_scan': lastFallbackScan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcAudienceStateCompanion copyWith({
    Value<String>? project,
    Value<int>? checkedAt,
    Value<String>? result,
    Value<String?>? keyFingerprint,
    Value<int?>? lastRunAt,
    Value<bool>? incomplete,
    Value<int?>? lastFallbackScan,
    Value<int>? rowid,
  }) {
    return RcAudienceStateCompanion(
      project: project ?? this.project,
      checkedAt: checkedAt ?? this.checkedAt,
      result: result ?? this.result,
      keyFingerprint: keyFingerprint ?? this.keyFingerprint,
      lastRunAt: lastRunAt ?? this.lastRunAt,
      incomplete: incomplete ?? this.incomplete,
      lastFallbackScan: lastFallbackScan ?? this.lastFallbackScan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (result.present) {
      map['result'] = Variable<String>(result.value);
    }
    if (keyFingerprint.present) {
      map['key_fingerprint'] = Variable<String>(keyFingerprint.value);
    }
    if (lastRunAt.present) {
      map['last_run_at'] = Variable<int>(lastRunAt.value);
    }
    if (incomplete.present) {
      map['incomplete'] = Variable<bool>(incomplete.value);
    }
    if (lastFallbackScan.present) {
      map['last_fallback_scan'] = Variable<int>(lastFallbackScan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcAudienceStateCompanion(')
          ..write('project: $project, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('result: $result, ')
          ..write('keyFingerprint: $keyFingerprint, ')
          ..write('lastRunAt: $lastRunAt, ')
          ..write('incomplete: $incomplete, ')
          ..write('lastFallbackScan: $lastFallbackScan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcCustomersTable extends RcCustomers with TableInfo<$RcCustomersTable, RcCustomer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcCustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appUserIdMeta = const VerificationMeta('appUserId');
  @override
  late final GeneratedColumn<String> appUserId = GeneratedColumn<String>(
    'app_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerRefMeta = const VerificationMeta('customerRef');
  @override
  late final GeneratedColumn<String> customerRef = GeneratedColumn<String>(
    'customer_ref',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trialMeta = const VerificationMeta('trial');
  @override
  late final GeneratedColumn<bool> trial = GeneratedColumn<bool>(
    'trial',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("trial" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _billingWithAccessMeta = const VerificationMeta('billingWithAccess');
  @override
  late final GeneratedColumn<bool> billingWithAccess = GeneratedColumn<bool>(
    'billing_with_access',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("billing_with_access" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _productMeta = const VerificationMeta('product');
  @override
  late final GeneratedColumn<String> product = GeneratedColumn<String>(
    'product',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _storeMeta = const VerificationMeta('store');
  @override
  late final GeneratedColumn<String> store = GeneratedColumn<String>(
    'store',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelledAtMeta = const VerificationMeta('cancelledAt');
  @override
  late final GeneratedColumn<int> cancelledAt = GeneratedColumn<int>(
    'cancelled_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelReasonMeta = const VerificationMeta('cancelReason');
  @override
  late final GeneratedColumn<String> cancelReason = GeneratedColumn<String>(
    'cancel_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryReasonMeta = const VerificationMeta('expiryReason');
  @override
  late final GeneratedColumn<String> expiryReason = GeneratedColumn<String>(
    'expiry_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstStartMeta = const VerificationMeta('firstStart');
  @override
  late final GeneratedColumn<int> firstStart = GeneratedColumn<int>(
    'first_start',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<int> endsAt = GeneratedColumn<int>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeDaysMeta = const VerificationMeta('activeDays');
  @override
  late final GeneratedColumn<int> activeDays = GeneratedColumn<int>(
    'active_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _subscriptionCountMeta = const VerificationMeta('subscriptionCount');
  @override
  late final GeneratedColumn<int> subscriptionCount = GeneratedColumn<int>(
    'subscription_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _revenueReportMeta = const VerificationMeta('revenueReport');
  @override
  late final GeneratedColumn<double> revenueReport = GeneratedColumn<double>(
    'revenue_report',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPurchaseAtMeta = const VerificationMeta('lastPurchaseAt');
  @override
  late final GeneratedColumn<int> lastPurchaseAt = GeneratedColumn<int>(
    'last_purchase_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta('checkedAt');
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    appUserId,
    customerRef,
    state,
    trial,
    billingWithAccess,
    product,
    store,
    cancelledAt,
    cancelReason,
    expiryReason,
    firstStart,
    endsAt,
    activeDays,
    subscriptionCount,
    revenueReport,
    lastPurchaseAt,
    checkedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_customers';
  @override
  VerificationContext validateIntegrity(Insertable<RcCustomer> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('app_user_id')) {
      context.handle(_appUserIdMeta, appUserId.isAcceptableOrUnknown(data['app_user_id']!, _appUserIdMeta));
    } else if (isInserting) {
      context.missing(_appUserIdMeta);
    }
    if (data.containsKey('customer_ref')) {
      context.handle(_customerRefMeta, customerRef.isAcceptableOrUnknown(data['customer_ref']!, _customerRefMeta));
    } else if (isInserting) {
      context.missing(_customerRefMeta);
    }
    if (data.containsKey('state')) {
      context.handle(_stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('trial')) {
      context.handle(_trialMeta, trial.isAcceptableOrUnknown(data['trial']!, _trialMeta));
    }
    if (data.containsKey('billing_with_access')) {
      context.handle(
        _billingWithAccessMeta,
        billingWithAccess.isAcceptableOrUnknown(data['billing_with_access']!, _billingWithAccessMeta),
      );
    }
    if (data.containsKey('product')) {
      context.handle(_productMeta, product.isAcceptableOrUnknown(data['product']!, _productMeta));
    }
    if (data.containsKey('store')) {
      context.handle(_storeMeta, store.isAcceptableOrUnknown(data['store']!, _storeMeta));
    }
    if (data.containsKey('cancelled_at')) {
      context.handle(_cancelledAtMeta, cancelledAt.isAcceptableOrUnknown(data['cancelled_at']!, _cancelledAtMeta));
    }
    if (data.containsKey('cancel_reason')) {
      context.handle(_cancelReasonMeta, cancelReason.isAcceptableOrUnknown(data['cancel_reason']!, _cancelReasonMeta));
    }
    if (data.containsKey('expiry_reason')) {
      context.handle(_expiryReasonMeta, expiryReason.isAcceptableOrUnknown(data['expiry_reason']!, _expiryReasonMeta));
    }
    if (data.containsKey('first_start')) {
      context.handle(_firstStartMeta, firstStart.isAcceptableOrUnknown(data['first_start']!, _firstStartMeta));
    }
    if (data.containsKey('ends_at')) {
      context.handle(_endsAtMeta, endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta));
    }
    if (data.containsKey('active_days')) {
      context.handle(_activeDaysMeta, activeDays.isAcceptableOrUnknown(data['active_days']!, _activeDaysMeta));
    }
    if (data.containsKey('subscription_count')) {
      context.handle(
        _subscriptionCountMeta,
        subscriptionCount.isAcceptableOrUnknown(data['subscription_count']!, _subscriptionCountMeta),
      );
    }
    if (data.containsKey('revenue_report')) {
      context.handle(
        _revenueReportMeta,
        revenueReport.isAcceptableOrUnknown(data['revenue_report']!, _revenueReportMeta),
      );
    }
    if (data.containsKey('last_purchase_at')) {
      context.handle(
        _lastPurchaseAtMeta,
        lastPurchaseAt.isAcceptableOrUnknown(data['last_purchase_at']!, _lastPurchaseAtMeta),
      );
    }
    if (data.containsKey('checked_at')) {
      context.handle(_checkedAtMeta, checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta));
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, appUserId};
  @override
  RcCustomer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcCustomer(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      appUserId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_user_id'])!,
      customerRef: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}customer_ref'])!,
      state: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      trial: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}trial'])!,
      billingWithAccess: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}billing_with_access'],
      )!,
      product: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}product']),
      store: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}store']),
      cancelledAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}cancelled_at']),
      cancelReason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cancel_reason']),
      expiryReason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}expiry_reason']),
      firstStart: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}first_start']),
      endsAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ends_at']),
      activeDays: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}active_days'])!,
      subscriptionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subscription_count'],
      )!,
      revenueReport: attachedDatabase.typeMapping.read(DriftSqlType.double, data['${effectivePrefix}revenue_report']),
      lastPurchaseAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_purchase_at']),
      checkedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}checked_at'])!,
    );
  }

  @override
  $RcCustomersTable createAlias(String alias) {
    return $RcCustomersTable(attachedDatabase, alias);
  }
}

class RcCustomer extends DataClass implements Insertable<RcCustomer> {
  final String project;
  final String appUserId;

  /// Derselbe Hash wie `rc_transactions.customer_ref`.
  final String customerRef;

  /// active|cancelled|billingIssue|paused|expired|oneTime
  final String state;
  final bool trial;
  final bool billingWithAccess;
  final String? product;
  final String? store;

  /// Zeitpunkte in ms.
  final int? cancelledAt;
  final String? cancelReason;

  /// voluntary|billingError|unknown, nur bei abgelaufenen Kunden.
  final String? expiryReason;
  final int? firstStart;
  final int? endsAt;
  final int activeDays;
  final int subscriptionCount;

  /// Aus dem Index beim Schreiben: Umsatz in Berichtswährung (nur explizit
  /// gelieferte Beträge, ohne Erstattungen) und letzter Kauf (ms), für die Sortierung.
  final double? revenueReport;
  final int? lastPurchaseAt;
  final int checkedAt;
  const RcCustomer({
    required this.project,
    required this.appUserId,
    required this.customerRef,
    required this.state,
    required this.trial,
    required this.billingWithAccess,
    this.product,
    this.store,
    this.cancelledAt,
    this.cancelReason,
    this.expiryReason,
    this.firstStart,
    this.endsAt,
    required this.activeDays,
    required this.subscriptionCount,
    this.revenueReport,
    this.lastPurchaseAt,
    required this.checkedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['app_user_id'] = Variable<String>(appUserId);
    map['customer_ref'] = Variable<String>(customerRef);
    map['state'] = Variable<String>(state);
    map['trial'] = Variable<bool>(trial);
    map['billing_with_access'] = Variable<bool>(billingWithAccess);
    if (!nullToAbsent || product != null) {
      map['product'] = Variable<String>(product);
    }
    if (!nullToAbsent || store != null) {
      map['store'] = Variable<String>(store);
    }
    if (!nullToAbsent || cancelledAt != null) {
      map['cancelled_at'] = Variable<int>(cancelledAt);
    }
    if (!nullToAbsent || cancelReason != null) {
      map['cancel_reason'] = Variable<String>(cancelReason);
    }
    if (!nullToAbsent || expiryReason != null) {
      map['expiry_reason'] = Variable<String>(expiryReason);
    }
    if (!nullToAbsent || firstStart != null) {
      map['first_start'] = Variable<int>(firstStart);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<int>(endsAt);
    }
    map['active_days'] = Variable<int>(activeDays);
    map['subscription_count'] = Variable<int>(subscriptionCount);
    if (!nullToAbsent || revenueReport != null) {
      map['revenue_report'] = Variable<double>(revenueReport);
    }
    if (!nullToAbsent || lastPurchaseAt != null) {
      map['last_purchase_at'] = Variable<int>(lastPurchaseAt);
    }
    map['checked_at'] = Variable<int>(checkedAt);
    return map;
  }

  RcCustomersCompanion toCompanion(bool nullToAbsent) {
    return RcCustomersCompanion(
      project: Value(project),
      appUserId: Value(appUserId),
      customerRef: Value(customerRef),
      state: Value(state),
      trial: Value(trial),
      billingWithAccess: Value(billingWithAccess),
      product: product == null && nullToAbsent ? const Value.absent() : Value(product),
      store: store == null && nullToAbsent ? const Value.absent() : Value(store),
      cancelledAt: cancelledAt == null && nullToAbsent ? const Value.absent() : Value(cancelledAt),
      cancelReason: cancelReason == null && nullToAbsent ? const Value.absent() : Value(cancelReason),
      expiryReason: expiryReason == null && nullToAbsent ? const Value.absent() : Value(expiryReason),
      firstStart: firstStart == null && nullToAbsent ? const Value.absent() : Value(firstStart),
      endsAt: endsAt == null && nullToAbsent ? const Value.absent() : Value(endsAt),
      activeDays: Value(activeDays),
      subscriptionCount: Value(subscriptionCount),
      revenueReport: revenueReport == null && nullToAbsent ? const Value.absent() : Value(revenueReport),
      lastPurchaseAt: lastPurchaseAt == null && nullToAbsent ? const Value.absent() : Value(lastPurchaseAt),
      checkedAt: Value(checkedAt),
    );
  }

  factory RcCustomer.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcCustomer(
      project: serializer.fromJson<String>(json['project']),
      appUserId: serializer.fromJson<String>(json['appUserId']),
      customerRef: serializer.fromJson<String>(json['customerRef']),
      state: serializer.fromJson<String>(json['state']),
      trial: serializer.fromJson<bool>(json['trial']),
      billingWithAccess: serializer.fromJson<bool>(json['billingWithAccess']),
      product: serializer.fromJson<String?>(json['product']),
      store: serializer.fromJson<String?>(json['store']),
      cancelledAt: serializer.fromJson<int?>(json['cancelledAt']),
      cancelReason: serializer.fromJson<String?>(json['cancelReason']),
      expiryReason: serializer.fromJson<String?>(json['expiryReason']),
      firstStart: serializer.fromJson<int?>(json['firstStart']),
      endsAt: serializer.fromJson<int?>(json['endsAt']),
      activeDays: serializer.fromJson<int>(json['activeDays']),
      subscriptionCount: serializer.fromJson<int>(json['subscriptionCount']),
      revenueReport: serializer.fromJson<double?>(json['revenueReport']),
      lastPurchaseAt: serializer.fromJson<int?>(json['lastPurchaseAt']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'appUserId': serializer.toJson<String>(appUserId),
      'customerRef': serializer.toJson<String>(customerRef),
      'state': serializer.toJson<String>(state),
      'trial': serializer.toJson<bool>(trial),
      'billingWithAccess': serializer.toJson<bool>(billingWithAccess),
      'product': serializer.toJson<String?>(product),
      'store': serializer.toJson<String?>(store),
      'cancelledAt': serializer.toJson<int?>(cancelledAt),
      'cancelReason': serializer.toJson<String?>(cancelReason),
      'expiryReason': serializer.toJson<String?>(expiryReason),
      'firstStart': serializer.toJson<int?>(firstStart),
      'endsAt': serializer.toJson<int?>(endsAt),
      'activeDays': serializer.toJson<int>(activeDays),
      'subscriptionCount': serializer.toJson<int>(subscriptionCount),
      'revenueReport': serializer.toJson<double?>(revenueReport),
      'lastPurchaseAt': serializer.toJson<int?>(lastPurchaseAt),
      'checkedAt': serializer.toJson<int>(checkedAt),
    };
  }

  RcCustomer copyWith({
    String? project,
    String? appUserId,
    String? customerRef,
    String? state,
    bool? trial,
    bool? billingWithAccess,
    Value<String?> product = const Value.absent(),
    Value<String?> store = const Value.absent(),
    Value<int?> cancelledAt = const Value.absent(),
    Value<String?> cancelReason = const Value.absent(),
    Value<String?> expiryReason = const Value.absent(),
    Value<int?> firstStart = const Value.absent(),
    Value<int?> endsAt = const Value.absent(),
    int? activeDays,
    int? subscriptionCount,
    Value<double?> revenueReport = const Value.absent(),
    Value<int?> lastPurchaseAt = const Value.absent(),
    int? checkedAt,
  }) => RcCustomer(
    project: project ?? this.project,
    appUserId: appUserId ?? this.appUserId,
    customerRef: customerRef ?? this.customerRef,
    state: state ?? this.state,
    trial: trial ?? this.trial,
    billingWithAccess: billingWithAccess ?? this.billingWithAccess,
    product: product.present ? product.value : this.product,
    store: store.present ? store.value : this.store,
    cancelledAt: cancelledAt.present ? cancelledAt.value : this.cancelledAt,
    cancelReason: cancelReason.present ? cancelReason.value : this.cancelReason,
    expiryReason: expiryReason.present ? expiryReason.value : this.expiryReason,
    firstStart: firstStart.present ? firstStart.value : this.firstStart,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    activeDays: activeDays ?? this.activeDays,
    subscriptionCount: subscriptionCount ?? this.subscriptionCount,
    revenueReport: revenueReport.present ? revenueReport.value : this.revenueReport,
    lastPurchaseAt: lastPurchaseAt.present ? lastPurchaseAt.value : this.lastPurchaseAt,
    checkedAt: checkedAt ?? this.checkedAt,
  );
  RcCustomer copyWithCompanion(RcCustomersCompanion data) {
    return RcCustomer(
      project: data.project.present ? data.project.value : this.project,
      appUserId: data.appUserId.present ? data.appUserId.value : this.appUserId,
      customerRef: data.customerRef.present ? data.customerRef.value : this.customerRef,
      state: data.state.present ? data.state.value : this.state,
      trial: data.trial.present ? data.trial.value : this.trial,
      billingWithAccess: data.billingWithAccess.present ? data.billingWithAccess.value : this.billingWithAccess,
      product: data.product.present ? data.product.value : this.product,
      store: data.store.present ? data.store.value : this.store,
      cancelledAt: data.cancelledAt.present ? data.cancelledAt.value : this.cancelledAt,
      cancelReason: data.cancelReason.present ? data.cancelReason.value : this.cancelReason,
      expiryReason: data.expiryReason.present ? data.expiryReason.value : this.expiryReason,
      firstStart: data.firstStart.present ? data.firstStart.value : this.firstStart,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      activeDays: data.activeDays.present ? data.activeDays.value : this.activeDays,
      subscriptionCount: data.subscriptionCount.present ? data.subscriptionCount.value : this.subscriptionCount,
      revenueReport: data.revenueReport.present ? data.revenueReport.value : this.revenueReport,
      lastPurchaseAt: data.lastPurchaseAt.present ? data.lastPurchaseAt.value : this.lastPurchaseAt,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcCustomer(')
          ..write('project: $project, ')
          ..write('appUserId: $appUserId, ')
          ..write('customerRef: $customerRef, ')
          ..write('state: $state, ')
          ..write('trial: $trial, ')
          ..write('billingWithAccess: $billingWithAccess, ')
          ..write('product: $product, ')
          ..write('store: $store, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('expiryReason: $expiryReason, ')
          ..write('firstStart: $firstStart, ')
          ..write('endsAt: $endsAt, ')
          ..write('activeDays: $activeDays, ')
          ..write('subscriptionCount: $subscriptionCount, ')
          ..write('revenueReport: $revenueReport, ')
          ..write('lastPurchaseAt: $lastPurchaseAt, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    project,
    appUserId,
    customerRef,
    state,
    trial,
    billingWithAccess,
    product,
    store,
    cancelledAt,
    cancelReason,
    expiryReason,
    firstStart,
    endsAt,
    activeDays,
    subscriptionCount,
    revenueReport,
    lastPurchaseAt,
    checkedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcCustomer &&
          other.project == this.project &&
          other.appUserId == this.appUserId &&
          other.customerRef == this.customerRef &&
          other.state == this.state &&
          other.trial == this.trial &&
          other.billingWithAccess == this.billingWithAccess &&
          other.product == this.product &&
          other.store == this.store &&
          other.cancelledAt == this.cancelledAt &&
          other.cancelReason == this.cancelReason &&
          other.expiryReason == this.expiryReason &&
          other.firstStart == this.firstStart &&
          other.endsAt == this.endsAt &&
          other.activeDays == this.activeDays &&
          other.subscriptionCount == this.subscriptionCount &&
          other.revenueReport == this.revenueReport &&
          other.lastPurchaseAt == this.lastPurchaseAt &&
          other.checkedAt == this.checkedAt);
}

class RcCustomersCompanion extends UpdateCompanion<RcCustomer> {
  final Value<String> project;
  final Value<String> appUserId;
  final Value<String> customerRef;
  final Value<String> state;
  final Value<bool> trial;
  final Value<bool> billingWithAccess;
  final Value<String?> product;
  final Value<String?> store;
  final Value<int?> cancelledAt;
  final Value<String?> cancelReason;
  final Value<String?> expiryReason;
  final Value<int?> firstStart;
  final Value<int?> endsAt;
  final Value<int> activeDays;
  final Value<int> subscriptionCount;
  final Value<double?> revenueReport;
  final Value<int?> lastPurchaseAt;
  final Value<int> checkedAt;
  final Value<int> rowid;
  const RcCustomersCompanion({
    this.project = const Value.absent(),
    this.appUserId = const Value.absent(),
    this.customerRef = const Value.absent(),
    this.state = const Value.absent(),
    this.trial = const Value.absent(),
    this.billingWithAccess = const Value.absent(),
    this.product = const Value.absent(),
    this.store = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.expiryReason = const Value.absent(),
    this.firstStart = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.activeDays = const Value.absent(),
    this.subscriptionCount = const Value.absent(),
    this.revenueReport = const Value.absent(),
    this.lastPurchaseAt = const Value.absent(),
    this.checkedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcCustomersCompanion.insert({
    required String project,
    required String appUserId,
    required String customerRef,
    required String state,
    this.trial = const Value.absent(),
    this.billingWithAccess = const Value.absent(),
    this.product = const Value.absent(),
    this.store = const Value.absent(),
    this.cancelledAt = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.expiryReason = const Value.absent(),
    this.firstStart = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.activeDays = const Value.absent(),
    this.subscriptionCount = const Value.absent(),
    this.revenueReport = const Value.absent(),
    this.lastPurchaseAt = const Value.absent(),
    required int checkedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       appUserId = Value(appUserId),
       customerRef = Value(customerRef),
       state = Value(state),
       checkedAt = Value(checkedAt);
  static Insertable<RcCustomer> custom({
    Expression<String>? project,
    Expression<String>? appUserId,
    Expression<String>? customerRef,
    Expression<String>? state,
    Expression<bool>? trial,
    Expression<bool>? billingWithAccess,
    Expression<String>? product,
    Expression<String>? store,
    Expression<int>? cancelledAt,
    Expression<String>? cancelReason,
    Expression<String>? expiryReason,
    Expression<int>? firstStart,
    Expression<int>? endsAt,
    Expression<int>? activeDays,
    Expression<int>? subscriptionCount,
    Expression<double>? revenueReport,
    Expression<int>? lastPurchaseAt,
    Expression<int>? checkedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (appUserId != null) 'app_user_id': appUserId,
      if (customerRef != null) 'customer_ref': customerRef,
      if (state != null) 'state': state,
      if (trial != null) 'trial': trial,
      if (billingWithAccess != null) 'billing_with_access': billingWithAccess,
      if (product != null) 'product': product,
      if (store != null) 'store': store,
      if (cancelledAt != null) 'cancelled_at': cancelledAt,
      if (cancelReason != null) 'cancel_reason': cancelReason,
      if (expiryReason != null) 'expiry_reason': expiryReason,
      if (firstStart != null) 'first_start': firstStart,
      if (endsAt != null) 'ends_at': endsAt,
      if (activeDays != null) 'active_days': activeDays,
      if (subscriptionCount != null) 'subscription_count': subscriptionCount,
      if (revenueReport != null) 'revenue_report': revenueReport,
      if (lastPurchaseAt != null) 'last_purchase_at': lastPurchaseAt,
      if (checkedAt != null) 'checked_at': checkedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcCustomersCompanion copyWith({
    Value<String>? project,
    Value<String>? appUserId,
    Value<String>? customerRef,
    Value<String>? state,
    Value<bool>? trial,
    Value<bool>? billingWithAccess,
    Value<String?>? product,
    Value<String?>? store,
    Value<int?>? cancelledAt,
    Value<String?>? cancelReason,
    Value<String?>? expiryReason,
    Value<int?>? firstStart,
    Value<int?>? endsAt,
    Value<int>? activeDays,
    Value<int>? subscriptionCount,
    Value<double?>? revenueReport,
    Value<int?>? lastPurchaseAt,
    Value<int>? checkedAt,
    Value<int>? rowid,
  }) {
    return RcCustomersCompanion(
      project: project ?? this.project,
      appUserId: appUserId ?? this.appUserId,
      customerRef: customerRef ?? this.customerRef,
      state: state ?? this.state,
      trial: trial ?? this.trial,
      billingWithAccess: billingWithAccess ?? this.billingWithAccess,
      product: product ?? this.product,
      store: store ?? this.store,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancelReason: cancelReason ?? this.cancelReason,
      expiryReason: expiryReason ?? this.expiryReason,
      firstStart: firstStart ?? this.firstStart,
      endsAt: endsAt ?? this.endsAt,
      activeDays: activeDays ?? this.activeDays,
      subscriptionCount: subscriptionCount ?? this.subscriptionCount,
      revenueReport: revenueReport ?? this.revenueReport,
      lastPurchaseAt: lastPurchaseAt ?? this.lastPurchaseAt,
      checkedAt: checkedAt ?? this.checkedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (appUserId.present) {
      map['app_user_id'] = Variable<String>(appUserId.value);
    }
    if (customerRef.present) {
      map['customer_ref'] = Variable<String>(customerRef.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (trial.present) {
      map['trial'] = Variable<bool>(trial.value);
    }
    if (billingWithAccess.present) {
      map['billing_with_access'] = Variable<bool>(billingWithAccess.value);
    }
    if (product.present) {
      map['product'] = Variable<String>(product.value);
    }
    if (store.present) {
      map['store'] = Variable<String>(store.value);
    }
    if (cancelledAt.present) {
      map['cancelled_at'] = Variable<int>(cancelledAt.value);
    }
    if (cancelReason.present) {
      map['cancel_reason'] = Variable<String>(cancelReason.value);
    }
    if (expiryReason.present) {
      map['expiry_reason'] = Variable<String>(expiryReason.value);
    }
    if (firstStart.present) {
      map['first_start'] = Variable<int>(firstStart.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<int>(endsAt.value);
    }
    if (activeDays.present) {
      map['active_days'] = Variable<int>(activeDays.value);
    }
    if (subscriptionCount.present) {
      map['subscription_count'] = Variable<int>(subscriptionCount.value);
    }
    if (revenueReport.present) {
      map['revenue_report'] = Variable<double>(revenueReport.value);
    }
    if (lastPurchaseAt.present) {
      map['last_purchase_at'] = Variable<int>(lastPurchaseAt.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcCustomersCompanion(')
          ..write('project: $project, ')
          ..write('appUserId: $appUserId, ')
          ..write('customerRef: $customerRef, ')
          ..write('state: $state, ')
          ..write('trial: $trial, ')
          ..write('billingWithAccess: $billingWithAccess, ')
          ..write('product: $product, ')
          ..write('store: $store, ')
          ..write('cancelledAt: $cancelledAt, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('expiryReason: $expiryReason, ')
          ..write('firstStart: $firstStart, ')
          ..write('endsAt: $endsAt, ')
          ..write('activeDays: $activeDays, ')
          ..write('subscriptionCount: $subscriptionCount, ')
          ..write('revenueReport: $revenueReport, ')
          ..write('lastPurchaseAt: $lastPurchaseAt, ')
          ..write('checkedAt: $checkedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcSubscriptionsTable extends RcSubscriptions with TableInfo<$RcSubscriptionsTable, RcSubscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcSubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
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
  static const VerificationMeta _appUserIdMeta = const VerificationMeta('appUserId');
  @override
  late final GeneratedColumn<String> appUserId = GeneratedColumn<String>(
    'app_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeSubscriptionIdMeta = const VerificationMeta('storeSubscriptionId');
  @override
  late final GeneratedColumn<String> storeSubscriptionId = GeneratedColumn<String>(
    'store_subscription_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storeMeta = const VerificationMeta('store');
  @override
  late final GeneratedColumn<String> store = GeneratedColumn<String>(
    'store',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autoRenewalStatusMeta = const VerificationMeta('autoRenewalStatus');
  @override
  late final GeneratedColumn<String> autoRenewalStatus = GeneratedColumn<String>(
    'auto_renewal_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _givesAccessMeta = const VerificationMeta('givesAccess');
  @override
  late final GeneratedColumn<bool> givesAccess = GeneratedColumn<bool>(
    'gives_access',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("gives_access" IN (0, 1))'),
  );
  static const VerificationMeta _startsAtMeta = const VerificationMeta('startsAt');
  @override
  late final GeneratedColumn<int> startsAt = GeneratedColumn<int>(
    'starts_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPeriodEndsAtMeta = const VerificationMeta('currentPeriodEndsAt');
  @override
  late final GeneratedColumn<int> currentPeriodEndsAt = GeneratedColumn<int>(
    'current_period_ends_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endsAtMeta = const VerificationMeta('endsAt');
  @override
  late final GeneratedColumn<int> endsAt = GeneratedColumn<int>(
    'ends_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _trialingMeta = const VerificationMeta('trialing');
  @override
  late final GeneratedColumn<bool> trialing = GeneratedColumn<bool>(
    'trialing',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("trialing" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _snapshotAtMeta = const VerificationMeta('snapshotAt');
  @override
  late final GeneratedColumn<int> snapshotAt = GeneratedColumn<int>(
    'snapshot_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    id,
    appUserId,
    storeSubscriptionId,
    productId,
    store,
    status,
    autoRenewalStatus,
    givesAccess,
    startsAt,
    currentPeriodEndsAt,
    endsAt,
    trialing,
    snapshotAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_subscriptions';
  @override
  VerificationContext validateIntegrity(Insertable<RcSubscription> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('app_user_id')) {
      context.handle(_appUserIdMeta, appUserId.isAcceptableOrUnknown(data['app_user_id']!, _appUserIdMeta));
    } else if (isInserting) {
      context.missing(_appUserIdMeta);
    }
    if (data.containsKey('store_subscription_id')) {
      context.handle(
        _storeSubscriptionIdMeta,
        storeSubscriptionId.isAcceptableOrUnknown(data['store_subscription_id']!, _storeSubscriptionIdMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta, productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('store')) {
      context.handle(_storeMeta, store.isAcceptableOrUnknown(data['store']!, _storeMeta));
    } else if (isInserting) {
      context.missing(_storeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta, status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('auto_renewal_status')) {
      context.handle(
        _autoRenewalStatusMeta,
        autoRenewalStatus.isAcceptableOrUnknown(data['auto_renewal_status']!, _autoRenewalStatusMeta),
      );
    }
    if (data.containsKey('gives_access')) {
      context.handle(_givesAccessMeta, givesAccess.isAcceptableOrUnknown(data['gives_access']!, _givesAccessMeta));
    }
    if (data.containsKey('starts_at')) {
      context.handle(_startsAtMeta, startsAt.isAcceptableOrUnknown(data['starts_at']!, _startsAtMeta));
    } else if (isInserting) {
      context.missing(_startsAtMeta);
    }
    if (data.containsKey('current_period_ends_at')) {
      context.handle(
        _currentPeriodEndsAtMeta,
        currentPeriodEndsAt.isAcceptableOrUnknown(data['current_period_ends_at']!, _currentPeriodEndsAtMeta),
      );
    }
    if (data.containsKey('ends_at')) {
      context.handle(_endsAtMeta, endsAt.isAcceptableOrUnknown(data['ends_at']!, _endsAtMeta));
    }
    if (data.containsKey('trialing')) {
      context.handle(_trialingMeta, trialing.isAcceptableOrUnknown(data['trialing']!, _trialingMeta));
    }
    if (data.containsKey('snapshot_at')) {
      context.handle(_snapshotAtMeta, snapshotAt.isAcceptableOrUnknown(data['snapshot_at']!, _snapshotAtMeta));
    } else if (isInserting) {
      context.missing(_snapshotAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, id};
  @override
  RcSubscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcSubscription(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      appUserId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_user_id'])!,
      storeSubscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}store_subscription_id'],
      ),
      productId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}product_id'])!,
      store: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}store'])!,
      status: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      autoRenewalStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_renewal_status'],
      ),
      givesAccess: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}gives_access']),
      startsAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}starts_at'])!,
      currentPeriodEndsAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_period_ends_at'],
      ),
      endsAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}ends_at']),
      trialing: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}trialing'])!,
      snapshotAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}snapshot_at'])!,
    );
  }

  @override
  $RcSubscriptionsTable createAlias(String alias) {
    return $RcSubscriptionsTable(attachedDatabase, alias);
  }
}

class RcSubscription extends DataClass implements Insertable<RcSubscription> {
  final String project;
  final String id;
  final String appUserId;
  final String? storeSubscriptionId;
  final String productId;
  final String store;
  final String status;
  final String? autoRenewalStatus;
  final bool? givesAccess;
  final int startsAt;
  final int? currentPeriodEndsAt;
  final int? endsAt;
  final bool trialing;
  final int snapshotAt;
  const RcSubscription({
    required this.project,
    required this.id,
    required this.appUserId,
    this.storeSubscriptionId,
    required this.productId,
    required this.store,
    required this.status,
    this.autoRenewalStatus,
    this.givesAccess,
    required this.startsAt,
    this.currentPeriodEndsAt,
    this.endsAt,
    required this.trialing,
    required this.snapshotAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['id'] = Variable<String>(id);
    map['app_user_id'] = Variable<String>(appUserId);
    if (!nullToAbsent || storeSubscriptionId != null) {
      map['store_subscription_id'] = Variable<String>(storeSubscriptionId);
    }
    map['product_id'] = Variable<String>(productId);
    map['store'] = Variable<String>(store);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || autoRenewalStatus != null) {
      map['auto_renewal_status'] = Variable<String>(autoRenewalStatus);
    }
    if (!nullToAbsent || givesAccess != null) {
      map['gives_access'] = Variable<bool>(givesAccess);
    }
    map['starts_at'] = Variable<int>(startsAt);
    if (!nullToAbsent || currentPeriodEndsAt != null) {
      map['current_period_ends_at'] = Variable<int>(currentPeriodEndsAt);
    }
    if (!nullToAbsent || endsAt != null) {
      map['ends_at'] = Variable<int>(endsAt);
    }
    map['trialing'] = Variable<bool>(trialing);
    map['snapshot_at'] = Variable<int>(snapshotAt);
    return map;
  }

  RcSubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return RcSubscriptionsCompanion(
      project: Value(project),
      id: Value(id),
      appUserId: Value(appUserId),
      storeSubscriptionId: storeSubscriptionId == null && nullToAbsent
          ? const Value.absent()
          : Value(storeSubscriptionId),
      productId: Value(productId),
      store: Value(store),
      status: Value(status),
      autoRenewalStatus: autoRenewalStatus == null && nullToAbsent ? const Value.absent() : Value(autoRenewalStatus),
      givesAccess: givesAccess == null && nullToAbsent ? const Value.absent() : Value(givesAccess),
      startsAt: Value(startsAt),
      currentPeriodEndsAt: currentPeriodEndsAt == null && nullToAbsent
          ? const Value.absent()
          : Value(currentPeriodEndsAt),
      endsAt: endsAt == null && nullToAbsent ? const Value.absent() : Value(endsAt),
      trialing: Value(trialing),
      snapshotAt: Value(snapshotAt),
    );
  }

  factory RcSubscription.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcSubscription(
      project: serializer.fromJson<String>(json['project']),
      id: serializer.fromJson<String>(json['id']),
      appUserId: serializer.fromJson<String>(json['appUserId']),
      storeSubscriptionId: serializer.fromJson<String?>(json['storeSubscriptionId']),
      productId: serializer.fromJson<String>(json['productId']),
      store: serializer.fromJson<String>(json['store']),
      status: serializer.fromJson<String>(json['status']),
      autoRenewalStatus: serializer.fromJson<String?>(json['autoRenewalStatus']),
      givesAccess: serializer.fromJson<bool?>(json['givesAccess']),
      startsAt: serializer.fromJson<int>(json['startsAt']),
      currentPeriodEndsAt: serializer.fromJson<int?>(json['currentPeriodEndsAt']),
      endsAt: serializer.fromJson<int?>(json['endsAt']),
      trialing: serializer.fromJson<bool>(json['trialing']),
      snapshotAt: serializer.fromJson<int>(json['snapshotAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'id': serializer.toJson<String>(id),
      'appUserId': serializer.toJson<String>(appUserId),
      'storeSubscriptionId': serializer.toJson<String?>(storeSubscriptionId),
      'productId': serializer.toJson<String>(productId),
      'store': serializer.toJson<String>(store),
      'status': serializer.toJson<String>(status),
      'autoRenewalStatus': serializer.toJson<String?>(autoRenewalStatus),
      'givesAccess': serializer.toJson<bool?>(givesAccess),
      'startsAt': serializer.toJson<int>(startsAt),
      'currentPeriodEndsAt': serializer.toJson<int?>(currentPeriodEndsAt),
      'endsAt': serializer.toJson<int?>(endsAt),
      'trialing': serializer.toJson<bool>(trialing),
      'snapshotAt': serializer.toJson<int>(snapshotAt),
    };
  }

  RcSubscription copyWith({
    String? project,
    String? id,
    String? appUserId,
    Value<String?> storeSubscriptionId = const Value.absent(),
    String? productId,
    String? store,
    String? status,
    Value<String?> autoRenewalStatus = const Value.absent(),
    Value<bool?> givesAccess = const Value.absent(),
    int? startsAt,
    Value<int?> currentPeriodEndsAt = const Value.absent(),
    Value<int?> endsAt = const Value.absent(),
    bool? trialing,
    int? snapshotAt,
  }) => RcSubscription(
    project: project ?? this.project,
    id: id ?? this.id,
    appUserId: appUserId ?? this.appUserId,
    storeSubscriptionId: storeSubscriptionId.present ? storeSubscriptionId.value : this.storeSubscriptionId,
    productId: productId ?? this.productId,
    store: store ?? this.store,
    status: status ?? this.status,
    autoRenewalStatus: autoRenewalStatus.present ? autoRenewalStatus.value : this.autoRenewalStatus,
    givesAccess: givesAccess.present ? givesAccess.value : this.givesAccess,
    startsAt: startsAt ?? this.startsAt,
    currentPeriodEndsAt: currentPeriodEndsAt.present ? currentPeriodEndsAt.value : this.currentPeriodEndsAt,
    endsAt: endsAt.present ? endsAt.value : this.endsAt,
    trialing: trialing ?? this.trialing,
    snapshotAt: snapshotAt ?? this.snapshotAt,
  );
  RcSubscription copyWithCompanion(RcSubscriptionsCompanion data) {
    return RcSubscription(
      project: data.project.present ? data.project.value : this.project,
      id: data.id.present ? data.id.value : this.id,
      appUserId: data.appUserId.present ? data.appUserId.value : this.appUserId,
      storeSubscriptionId: data.storeSubscriptionId.present ? data.storeSubscriptionId.value : this.storeSubscriptionId,
      productId: data.productId.present ? data.productId.value : this.productId,
      store: data.store.present ? data.store.value : this.store,
      status: data.status.present ? data.status.value : this.status,
      autoRenewalStatus: data.autoRenewalStatus.present ? data.autoRenewalStatus.value : this.autoRenewalStatus,
      givesAccess: data.givesAccess.present ? data.givesAccess.value : this.givesAccess,
      startsAt: data.startsAt.present ? data.startsAt.value : this.startsAt,
      currentPeriodEndsAt: data.currentPeriodEndsAt.present ? data.currentPeriodEndsAt.value : this.currentPeriodEndsAt,
      endsAt: data.endsAt.present ? data.endsAt.value : this.endsAt,
      trialing: data.trialing.present ? data.trialing.value : this.trialing,
      snapshotAt: data.snapshotAt.present ? data.snapshotAt.value : this.snapshotAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcSubscription(')
          ..write('project: $project, ')
          ..write('id: $id, ')
          ..write('appUserId: $appUserId, ')
          ..write('storeSubscriptionId: $storeSubscriptionId, ')
          ..write('productId: $productId, ')
          ..write('store: $store, ')
          ..write('status: $status, ')
          ..write('autoRenewalStatus: $autoRenewalStatus, ')
          ..write('givesAccess: $givesAccess, ')
          ..write('startsAt: $startsAt, ')
          ..write('currentPeriodEndsAt: $currentPeriodEndsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('trialing: $trialing, ')
          ..write('snapshotAt: $snapshotAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    project,
    id,
    appUserId,
    storeSubscriptionId,
    productId,
    store,
    status,
    autoRenewalStatus,
    givesAccess,
    startsAt,
    currentPeriodEndsAt,
    endsAt,
    trialing,
    snapshotAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcSubscription &&
          other.project == this.project &&
          other.id == this.id &&
          other.appUserId == this.appUserId &&
          other.storeSubscriptionId == this.storeSubscriptionId &&
          other.productId == this.productId &&
          other.store == this.store &&
          other.status == this.status &&
          other.autoRenewalStatus == this.autoRenewalStatus &&
          other.givesAccess == this.givesAccess &&
          other.startsAt == this.startsAt &&
          other.currentPeriodEndsAt == this.currentPeriodEndsAt &&
          other.endsAt == this.endsAt &&
          other.trialing == this.trialing &&
          other.snapshotAt == this.snapshotAt);
}

class RcSubscriptionsCompanion extends UpdateCompanion<RcSubscription> {
  final Value<String> project;
  final Value<String> id;
  final Value<String> appUserId;
  final Value<String?> storeSubscriptionId;
  final Value<String> productId;
  final Value<String> store;
  final Value<String> status;
  final Value<String?> autoRenewalStatus;
  final Value<bool?> givesAccess;
  final Value<int> startsAt;
  final Value<int?> currentPeriodEndsAt;
  final Value<int?> endsAt;
  final Value<bool> trialing;
  final Value<int> snapshotAt;
  final Value<int> rowid;
  const RcSubscriptionsCompanion({
    this.project = const Value.absent(),
    this.id = const Value.absent(),
    this.appUserId = const Value.absent(),
    this.storeSubscriptionId = const Value.absent(),
    this.productId = const Value.absent(),
    this.store = const Value.absent(),
    this.status = const Value.absent(),
    this.autoRenewalStatus = const Value.absent(),
    this.givesAccess = const Value.absent(),
    this.startsAt = const Value.absent(),
    this.currentPeriodEndsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.trialing = const Value.absent(),
    this.snapshotAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcSubscriptionsCompanion.insert({
    required String project,
    required String id,
    required String appUserId,
    this.storeSubscriptionId = const Value.absent(),
    required String productId,
    required String store,
    required String status,
    this.autoRenewalStatus = const Value.absent(),
    this.givesAccess = const Value.absent(),
    required int startsAt,
    this.currentPeriodEndsAt = const Value.absent(),
    this.endsAt = const Value.absent(),
    this.trialing = const Value.absent(),
    required int snapshotAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       id = Value(id),
       appUserId = Value(appUserId),
       productId = Value(productId),
       store = Value(store),
       status = Value(status),
       startsAt = Value(startsAt),
       snapshotAt = Value(snapshotAt);
  static Insertable<RcSubscription> custom({
    Expression<String>? project,
    Expression<String>? id,
    Expression<String>? appUserId,
    Expression<String>? storeSubscriptionId,
    Expression<String>? productId,
    Expression<String>? store,
    Expression<String>? status,
    Expression<String>? autoRenewalStatus,
    Expression<bool>? givesAccess,
    Expression<int>? startsAt,
    Expression<int>? currentPeriodEndsAt,
    Expression<int>? endsAt,
    Expression<bool>? trialing,
    Expression<int>? snapshotAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (id != null) 'id': id,
      if (appUserId != null) 'app_user_id': appUserId,
      if (storeSubscriptionId != null) 'store_subscription_id': storeSubscriptionId,
      if (productId != null) 'product_id': productId,
      if (store != null) 'store': store,
      if (status != null) 'status': status,
      if (autoRenewalStatus != null) 'auto_renewal_status': autoRenewalStatus,
      if (givesAccess != null) 'gives_access': givesAccess,
      if (startsAt != null) 'starts_at': startsAt,
      if (currentPeriodEndsAt != null) 'current_period_ends_at': currentPeriodEndsAt,
      if (endsAt != null) 'ends_at': endsAt,
      if (trialing != null) 'trialing': trialing,
      if (snapshotAt != null) 'snapshot_at': snapshotAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcSubscriptionsCompanion copyWith({
    Value<String>? project,
    Value<String>? id,
    Value<String>? appUserId,
    Value<String?>? storeSubscriptionId,
    Value<String>? productId,
    Value<String>? store,
    Value<String>? status,
    Value<String?>? autoRenewalStatus,
    Value<bool?>? givesAccess,
    Value<int>? startsAt,
    Value<int?>? currentPeriodEndsAt,
    Value<int?>? endsAt,
    Value<bool>? trialing,
    Value<int>? snapshotAt,
    Value<int>? rowid,
  }) {
    return RcSubscriptionsCompanion(
      project: project ?? this.project,
      id: id ?? this.id,
      appUserId: appUserId ?? this.appUserId,
      storeSubscriptionId: storeSubscriptionId ?? this.storeSubscriptionId,
      productId: productId ?? this.productId,
      store: store ?? this.store,
      status: status ?? this.status,
      autoRenewalStatus: autoRenewalStatus ?? this.autoRenewalStatus,
      givesAccess: givesAccess ?? this.givesAccess,
      startsAt: startsAt ?? this.startsAt,
      currentPeriodEndsAt: currentPeriodEndsAt ?? this.currentPeriodEndsAt,
      endsAt: endsAt ?? this.endsAt,
      trialing: trialing ?? this.trialing,
      snapshotAt: snapshotAt ?? this.snapshotAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (appUserId.present) {
      map['app_user_id'] = Variable<String>(appUserId.value);
    }
    if (storeSubscriptionId.present) {
      map['store_subscription_id'] = Variable<String>(storeSubscriptionId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (store.present) {
      map['store'] = Variable<String>(store.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (autoRenewalStatus.present) {
      map['auto_renewal_status'] = Variable<String>(autoRenewalStatus.value);
    }
    if (givesAccess.present) {
      map['gives_access'] = Variable<bool>(givesAccess.value);
    }
    if (startsAt.present) {
      map['starts_at'] = Variable<int>(startsAt.value);
    }
    if (currentPeriodEndsAt.present) {
      map['current_period_ends_at'] = Variable<int>(currentPeriodEndsAt.value);
    }
    if (endsAt.present) {
      map['ends_at'] = Variable<int>(endsAt.value);
    }
    if (trialing.present) {
      map['trialing'] = Variable<bool>(trialing.value);
    }
    if (snapshotAt.present) {
      map['snapshot_at'] = Variable<int>(snapshotAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcSubscriptionsCompanion(')
          ..write('project: $project, ')
          ..write('id: $id, ')
          ..write('appUserId: $appUserId, ')
          ..write('storeSubscriptionId: $storeSubscriptionId, ')
          ..write('productId: $productId, ')
          ..write('store: $store, ')
          ..write('status: $status, ')
          ..write('autoRenewalStatus: $autoRenewalStatus, ')
          ..write('givesAccess: $givesAccess, ')
          ..write('startsAt: $startsAt, ')
          ..write('currentPeriodEndsAt: $currentPeriodEndsAt, ')
          ..write('endsAt: $endsAt, ')
          ..write('trialing: $trialing, ')
          ..write('snapshotAt: $snapshotAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RcLifecycleEventsTable extends RcLifecycleEvents with TableInfo<$RcLifecycleEventsTable, RcLifecycleEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcLifecycleEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rowIdMeta = const VerificationMeta('rowId');
  @override
  late final GeneratedColumn<int> rowId = GeneratedColumn<int>(
    'row_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appUserIdMeta = const VerificationMeta('appUserId');
  @override
  late final GeneratedColumn<String> appUserId = GeneratedColumn<String>(
    'app_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta('subscriptionId');
  @override
  late final GeneratedColumn<String> subscriptionId = GeneratedColumn<String>(
    'subscription_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta('productId');
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newProductIdMeta = const VerificationMeta('newProductId');
  @override
  late final GeneratedColumn<String> newProductId = GeneratedColumn<String>(
    'new_product_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelReasonMeta = const VerificationMeta('cancelReason');
  @override
  late final GeneratedColumn<String> cancelReason = GeneratedColumn<String>(
    'cancel_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expirationReasonMeta = const VerificationMeta('expirationReason');
  @override
  late final GeneratedColumn<String> expirationReason = GeneratedColumn<String>(
    'expiration_reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    rowId,
    project,
    appUserId,
    type,
    at,
    subscriptionId,
    productId,
    newProductId,
    cancelReason,
    expirationReason,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_lifecycle_events';
  @override
  VerificationContext validateIntegrity(Insertable<RcLifecycleEvent> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('row_id')) {
      context.handle(_rowIdMeta, rowId.isAcceptableOrUnknown(data['row_id']!, _rowIdMeta));
    }
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('app_user_id')) {
      context.handle(_appUserIdMeta, appUserId.isAcceptableOrUnknown(data['app_user_id']!, _appUserIdMeta));
    } else if (isInserting) {
      context.missing(_appUserIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(_typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(data['subscription_id']!, _subscriptionIdMeta),
      );
    }
    if (data.containsKey('product_id')) {
      context.handle(_productIdMeta, productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta));
    }
    if (data.containsKey('new_product_id')) {
      context.handle(_newProductIdMeta, newProductId.isAcceptableOrUnknown(data['new_product_id']!, _newProductIdMeta));
    }
    if (data.containsKey('cancel_reason')) {
      context.handle(_cancelReasonMeta, cancelReason.isAcceptableOrUnknown(data['cancel_reason']!, _cancelReasonMeta));
    }
    if (data.containsKey('expiration_reason')) {
      context.handle(
        _expirationReasonMeta,
        expirationReason.isAcceptableOrUnknown(data['expiration_reason']!, _expirationReasonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {rowId};
  @override
  RcLifecycleEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcLifecycleEvent(
      rowId: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}row_id'])!,
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      appUserId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_user_id'])!,
      type: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      at: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}at'])!,
      subscriptionId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}subscription_id']),
      productId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}product_id']),
      newProductId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}new_product_id']),
      cancelReason: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}cancel_reason']),
      expirationReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expiration_reason'],
      ),
    );
  }

  @override
  $RcLifecycleEventsTable createAlias(String alias) {
    return $RcLifecycleEventsTable(attachedDatabase, alias);
  }
}

class RcLifecycleEvent extends DataClass implements Insertable<RcLifecycleEvent> {
  final int rowId;
  final String project;
  final String appUserId;
  final String type;
  final int at;
  final String? subscriptionId;
  final String? productId;
  final String? newProductId;
  final String? cancelReason;
  final String? expirationReason;
  const RcLifecycleEvent({
    required this.rowId,
    required this.project,
    required this.appUserId,
    required this.type,
    required this.at,
    this.subscriptionId,
    this.productId,
    this.newProductId,
    this.cancelReason,
    this.expirationReason,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['row_id'] = Variable<int>(rowId);
    map['project'] = Variable<String>(project);
    map['app_user_id'] = Variable<String>(appUserId);
    map['type'] = Variable<String>(type);
    map['at'] = Variable<int>(at);
    if (!nullToAbsent || subscriptionId != null) {
      map['subscription_id'] = Variable<String>(subscriptionId);
    }
    if (!nullToAbsent || productId != null) {
      map['product_id'] = Variable<String>(productId);
    }
    if (!nullToAbsent || newProductId != null) {
      map['new_product_id'] = Variable<String>(newProductId);
    }
    if (!nullToAbsent || cancelReason != null) {
      map['cancel_reason'] = Variable<String>(cancelReason);
    }
    if (!nullToAbsent || expirationReason != null) {
      map['expiration_reason'] = Variable<String>(expirationReason);
    }
    return map;
  }

  RcLifecycleEventsCompanion toCompanion(bool nullToAbsent) {
    return RcLifecycleEventsCompanion(
      rowId: Value(rowId),
      project: Value(project),
      appUserId: Value(appUserId),
      type: Value(type),
      at: Value(at),
      subscriptionId: subscriptionId == null && nullToAbsent ? const Value.absent() : Value(subscriptionId),
      productId: productId == null && nullToAbsent ? const Value.absent() : Value(productId),
      newProductId: newProductId == null && nullToAbsent ? const Value.absent() : Value(newProductId),
      cancelReason: cancelReason == null && nullToAbsent ? const Value.absent() : Value(cancelReason),
      expirationReason: expirationReason == null && nullToAbsent ? const Value.absent() : Value(expirationReason),
    );
  }

  factory RcLifecycleEvent.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcLifecycleEvent(
      rowId: serializer.fromJson<int>(json['rowId']),
      project: serializer.fromJson<String>(json['project']),
      appUserId: serializer.fromJson<String>(json['appUserId']),
      type: serializer.fromJson<String>(json['type']),
      at: serializer.fromJson<int>(json['at']),
      subscriptionId: serializer.fromJson<String?>(json['subscriptionId']),
      productId: serializer.fromJson<String?>(json['productId']),
      newProductId: serializer.fromJson<String?>(json['newProductId']),
      cancelReason: serializer.fromJson<String?>(json['cancelReason']),
      expirationReason: serializer.fromJson<String?>(json['expirationReason']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'rowId': serializer.toJson<int>(rowId),
      'project': serializer.toJson<String>(project),
      'appUserId': serializer.toJson<String>(appUserId),
      'type': serializer.toJson<String>(type),
      'at': serializer.toJson<int>(at),
      'subscriptionId': serializer.toJson<String?>(subscriptionId),
      'productId': serializer.toJson<String?>(productId),
      'newProductId': serializer.toJson<String?>(newProductId),
      'cancelReason': serializer.toJson<String?>(cancelReason),
      'expirationReason': serializer.toJson<String?>(expirationReason),
    };
  }

  RcLifecycleEvent copyWith({
    int? rowId,
    String? project,
    String? appUserId,
    String? type,
    int? at,
    Value<String?> subscriptionId = const Value.absent(),
    Value<String?> productId = const Value.absent(),
    Value<String?> newProductId = const Value.absent(),
    Value<String?> cancelReason = const Value.absent(),
    Value<String?> expirationReason = const Value.absent(),
  }) => RcLifecycleEvent(
    rowId: rowId ?? this.rowId,
    project: project ?? this.project,
    appUserId: appUserId ?? this.appUserId,
    type: type ?? this.type,
    at: at ?? this.at,
    subscriptionId: subscriptionId.present ? subscriptionId.value : this.subscriptionId,
    productId: productId.present ? productId.value : this.productId,
    newProductId: newProductId.present ? newProductId.value : this.newProductId,
    cancelReason: cancelReason.present ? cancelReason.value : this.cancelReason,
    expirationReason: expirationReason.present ? expirationReason.value : this.expirationReason,
  );
  RcLifecycleEvent copyWithCompanion(RcLifecycleEventsCompanion data) {
    return RcLifecycleEvent(
      rowId: data.rowId.present ? data.rowId.value : this.rowId,
      project: data.project.present ? data.project.value : this.project,
      appUserId: data.appUserId.present ? data.appUserId.value : this.appUserId,
      type: data.type.present ? data.type.value : this.type,
      at: data.at.present ? data.at.value : this.at,
      subscriptionId: data.subscriptionId.present ? data.subscriptionId.value : this.subscriptionId,
      productId: data.productId.present ? data.productId.value : this.productId,
      newProductId: data.newProductId.present ? data.newProductId.value : this.newProductId,
      cancelReason: data.cancelReason.present ? data.cancelReason.value : this.cancelReason,
      expirationReason: data.expirationReason.present ? data.expirationReason.value : this.expirationReason,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcLifecycleEvent(')
          ..write('rowId: $rowId, ')
          ..write('project: $project, ')
          ..write('appUserId: $appUserId, ')
          ..write('type: $type, ')
          ..write('at: $at, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('productId: $productId, ')
          ..write('newProductId: $newProductId, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('expirationReason: $expirationReason')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    rowId,
    project,
    appUserId,
    type,
    at,
    subscriptionId,
    productId,
    newProductId,
    cancelReason,
    expirationReason,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcLifecycleEvent &&
          other.rowId == this.rowId &&
          other.project == this.project &&
          other.appUserId == this.appUserId &&
          other.type == this.type &&
          other.at == this.at &&
          other.subscriptionId == this.subscriptionId &&
          other.productId == this.productId &&
          other.newProductId == this.newProductId &&
          other.cancelReason == this.cancelReason &&
          other.expirationReason == this.expirationReason);
}

class RcLifecycleEventsCompanion extends UpdateCompanion<RcLifecycleEvent> {
  final Value<int> rowId;
  final Value<String> project;
  final Value<String> appUserId;
  final Value<String> type;
  final Value<int> at;
  final Value<String?> subscriptionId;
  final Value<String?> productId;
  final Value<String?> newProductId;
  final Value<String?> cancelReason;
  final Value<String?> expirationReason;
  const RcLifecycleEventsCompanion({
    this.rowId = const Value.absent(),
    this.project = const Value.absent(),
    this.appUserId = const Value.absent(),
    this.type = const Value.absent(),
    this.at = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.productId = const Value.absent(),
    this.newProductId = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.expirationReason = const Value.absent(),
  });
  RcLifecycleEventsCompanion.insert({
    this.rowId = const Value.absent(),
    required String project,
    required String appUserId,
    required String type,
    required int at,
    this.subscriptionId = const Value.absent(),
    this.productId = const Value.absent(),
    this.newProductId = const Value.absent(),
    this.cancelReason = const Value.absent(),
    this.expirationReason = const Value.absent(),
  }) : project = Value(project),
       appUserId = Value(appUserId),
       type = Value(type),
       at = Value(at);
  static Insertable<RcLifecycleEvent> custom({
    Expression<int>? rowId,
    Expression<String>? project,
    Expression<String>? appUserId,
    Expression<String>? type,
    Expression<int>? at,
    Expression<String>? subscriptionId,
    Expression<String>? productId,
    Expression<String>? newProductId,
    Expression<String>? cancelReason,
    Expression<String>? expirationReason,
  }) {
    return RawValuesInsertable({
      if (rowId != null) 'row_id': rowId,
      if (project != null) 'project': project,
      if (appUserId != null) 'app_user_id': appUserId,
      if (type != null) 'type': type,
      if (at != null) 'at': at,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (productId != null) 'product_id': productId,
      if (newProductId != null) 'new_product_id': newProductId,
      if (cancelReason != null) 'cancel_reason': cancelReason,
      if (expirationReason != null) 'expiration_reason': expirationReason,
    });
  }

  RcLifecycleEventsCompanion copyWith({
    Value<int>? rowId,
    Value<String>? project,
    Value<String>? appUserId,
    Value<String>? type,
    Value<int>? at,
    Value<String?>? subscriptionId,
    Value<String?>? productId,
    Value<String?>? newProductId,
    Value<String?>? cancelReason,
    Value<String?>? expirationReason,
  }) {
    return RcLifecycleEventsCompanion(
      rowId: rowId ?? this.rowId,
      project: project ?? this.project,
      appUserId: appUserId ?? this.appUserId,
      type: type ?? this.type,
      at: at ?? this.at,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      productId: productId ?? this.productId,
      newProductId: newProductId ?? this.newProductId,
      cancelReason: cancelReason ?? this.cancelReason,
      expirationReason: expirationReason ?? this.expirationReason,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (rowId.present) {
      map['row_id'] = Variable<int>(rowId.value);
    }
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (appUserId.present) {
      map['app_user_id'] = Variable<String>(appUserId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<String>(subscriptionId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (newProductId.present) {
      map['new_product_id'] = Variable<String>(newProductId.value);
    }
    if (cancelReason.present) {
      map['cancel_reason'] = Variable<String>(cancelReason.value);
    }
    if (expirationReason.present) {
      map['expiration_reason'] = Variable<String>(expirationReason.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcLifecycleEventsCompanion(')
          ..write('rowId: $rowId, ')
          ..write('project: $project, ')
          ..write('appUserId: $appUserId, ')
          ..write('type: $type, ')
          ..write('at: $at, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('productId: $productId, ')
          ..write('newProductId: $newProductId, ')
          ..write('cancelReason: $cancelReason, ')
          ..write('expirationReason: $expirationReason')
          ..write(')'))
        .toString();
  }
}

class $RcCustomerUsageTable extends RcCustomerUsage with TableInfo<$RcCustomerUsageTable, RcCustomerUsageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RcCustomerUsageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _projectMeta = const VerificationMeta('project');
  @override
  late final GeneratedColumn<String> project = GeneratedColumn<String>(
    'project',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appUserIdMeta = const VerificationMeta('appUserId');
  @override
  late final GeneratedColumn<String> appUserId = GeneratedColumn<String>(
    'app_user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastSeenAtMeta = const VerificationMeta('lastSeenAt');
  @override
  late final GeneratedColumn<int> lastSeenAt = GeneratedColumn<int>(
    'last_seen_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta('country');
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _appVersionMeta = const VerificationMeta('appVersion');
  @override
  late final GeneratedColumn<String> appVersion = GeneratedColumn<String>(
    'app_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _platformVersionMeta = const VerificationMeta('platformVersion');
  @override
  late final GeneratedColumn<String> platformVersion = GeneratedColumn<String>(
    'platform_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    project,
    appUserId,
    lastSeenAt,
    country,
    appVersion,
    platform,
    platformVersion,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rc_customer_usage';
  @override
  VerificationContext validateIntegrity(Insertable<RcCustomerUsageRow> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('project')) {
      context.handle(_projectMeta, project.isAcceptableOrUnknown(data['project']!, _projectMeta));
    } else if (isInserting) {
      context.missing(_projectMeta);
    }
    if (data.containsKey('app_user_id')) {
      context.handle(_appUserIdMeta, appUserId.isAcceptableOrUnknown(data['app_user_id']!, _appUserIdMeta));
    } else if (isInserting) {
      context.missing(_appUserIdMeta);
    }
    if (data.containsKey('last_seen_at')) {
      context.handle(_lastSeenAtMeta, lastSeenAt.isAcceptableOrUnknown(data['last_seen_at']!, _lastSeenAtMeta));
    }
    if (data.containsKey('country')) {
      context.handle(_countryMeta, country.isAcceptableOrUnknown(data['country']!, _countryMeta));
    }
    if (data.containsKey('app_version')) {
      context.handle(_appVersionMeta, appVersion.isAcceptableOrUnknown(data['app_version']!, _appVersionMeta));
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta, platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    }
    if (data.containsKey('platform_version')) {
      context.handle(
        _platformVersionMeta,
        platformVersion.isAcceptableOrUnknown(data['platform_version']!, _platformVersionMeta),
      );
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {project, appUserId};
  @override
  RcCustomerUsageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RcCustomerUsageRow(
      project: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}project'])!,
      appUserId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_user_id'])!,
      lastSeenAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_seen_at']),
      country: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}country']),
      appVersion: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_version']),
      platform: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}platform']),
      platformVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_version'],
      ),
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $RcCustomerUsageTable createAlias(String alias) {
    return $RcCustomerUsageTable(attachedDatabase, alias);
  }
}

class RcCustomerUsageRow extends DataClass implements Insertable<RcCustomerUsageRow> {
  final String project;
  final String appUserId;

  /// Zeitpunkt des letzten Öffnens (ms).
  final int? lastSeenAt;
  final String? country;
  final String? appVersion;

  /// Plattform und Systemversion wie geliefert.
  final String? platform;
  final String? platformVersion;
  final int fetchedAt;
  const RcCustomerUsageRow({
    required this.project,
    required this.appUserId,
    this.lastSeenAt,
    this.country,
    this.appVersion,
    this.platform,
    this.platformVersion,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['project'] = Variable<String>(project);
    map['app_user_id'] = Variable<String>(appUserId);
    if (!nullToAbsent || lastSeenAt != null) {
      map['last_seen_at'] = Variable<int>(lastSeenAt);
    }
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || appVersion != null) {
      map['app_version'] = Variable<String>(appVersion);
    }
    if (!nullToAbsent || platform != null) {
      map['platform'] = Variable<String>(platform);
    }
    if (!nullToAbsent || platformVersion != null) {
      map['platform_version'] = Variable<String>(platformVersion);
    }
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  RcCustomerUsageCompanion toCompanion(bool nullToAbsent) {
    return RcCustomerUsageCompanion(
      project: Value(project),
      appUserId: Value(appUserId),
      lastSeenAt: lastSeenAt == null && nullToAbsent ? const Value.absent() : Value(lastSeenAt),
      country: country == null && nullToAbsent ? const Value.absent() : Value(country),
      appVersion: appVersion == null && nullToAbsent ? const Value.absent() : Value(appVersion),
      platform: platform == null && nullToAbsent ? const Value.absent() : Value(platform),
      platformVersion: platformVersion == null && nullToAbsent ? const Value.absent() : Value(platformVersion),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory RcCustomerUsageRow.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RcCustomerUsageRow(
      project: serializer.fromJson<String>(json['project']),
      appUserId: serializer.fromJson<String>(json['appUserId']),
      lastSeenAt: serializer.fromJson<int?>(json['lastSeenAt']),
      country: serializer.fromJson<String?>(json['country']),
      appVersion: serializer.fromJson<String?>(json['appVersion']),
      platform: serializer.fromJson<String?>(json['platform']),
      platformVersion: serializer.fromJson<String?>(json['platformVersion']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'project': serializer.toJson<String>(project),
      'appUserId': serializer.toJson<String>(appUserId),
      'lastSeenAt': serializer.toJson<int?>(lastSeenAt),
      'country': serializer.toJson<String?>(country),
      'appVersion': serializer.toJson<String?>(appVersion),
      'platform': serializer.toJson<String?>(platform),
      'platformVersion': serializer.toJson<String?>(platformVersion),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  RcCustomerUsageRow copyWith({
    String? project,
    String? appUserId,
    Value<int?> lastSeenAt = const Value.absent(),
    Value<String?> country = const Value.absent(),
    Value<String?> appVersion = const Value.absent(),
    Value<String?> platform = const Value.absent(),
    Value<String?> platformVersion = const Value.absent(),
    int? fetchedAt,
  }) => RcCustomerUsageRow(
    project: project ?? this.project,
    appUserId: appUserId ?? this.appUserId,
    lastSeenAt: lastSeenAt.present ? lastSeenAt.value : this.lastSeenAt,
    country: country.present ? country.value : this.country,
    appVersion: appVersion.present ? appVersion.value : this.appVersion,
    platform: platform.present ? platform.value : this.platform,
    platformVersion: platformVersion.present ? platformVersion.value : this.platformVersion,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  RcCustomerUsageRow copyWithCompanion(RcCustomerUsageCompanion data) {
    return RcCustomerUsageRow(
      project: data.project.present ? data.project.value : this.project,
      appUserId: data.appUserId.present ? data.appUserId.value : this.appUserId,
      lastSeenAt: data.lastSeenAt.present ? data.lastSeenAt.value : this.lastSeenAt,
      country: data.country.present ? data.country.value : this.country,
      appVersion: data.appVersion.present ? data.appVersion.value : this.appVersion,
      platform: data.platform.present ? data.platform.value : this.platform,
      platformVersion: data.platformVersion.present ? data.platformVersion.value : this.platformVersion,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RcCustomerUsageRow(')
          ..write('project: $project, ')
          ..write('appUserId: $appUserId, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('country: $country, ')
          ..write('appVersion: $appVersion, ')
          ..write('platform: $platform, ')
          ..write('platformVersion: $platformVersion, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(project, appUserId, lastSeenAt, country, appVersion, platform, platformVersion, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RcCustomerUsageRow &&
          other.project == this.project &&
          other.appUserId == this.appUserId &&
          other.lastSeenAt == this.lastSeenAt &&
          other.country == this.country &&
          other.appVersion == this.appVersion &&
          other.platform == this.platform &&
          other.platformVersion == this.platformVersion &&
          other.fetchedAt == this.fetchedAt);
}

class RcCustomerUsageCompanion extends UpdateCompanion<RcCustomerUsageRow> {
  final Value<String> project;
  final Value<String> appUserId;
  final Value<int?> lastSeenAt;
  final Value<String?> country;
  final Value<String?> appVersion;
  final Value<String?> platform;
  final Value<String?> platformVersion;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const RcCustomerUsageCompanion({
    this.project = const Value.absent(),
    this.appUserId = const Value.absent(),
    this.lastSeenAt = const Value.absent(),
    this.country = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.platform = const Value.absent(),
    this.platformVersion = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RcCustomerUsageCompanion.insert({
    required String project,
    required String appUserId,
    this.lastSeenAt = const Value.absent(),
    this.country = const Value.absent(),
    this.appVersion = const Value.absent(),
    this.platform = const Value.absent(),
    this.platformVersion = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : project = Value(project),
       appUserId = Value(appUserId),
       fetchedAt = Value(fetchedAt);
  static Insertable<RcCustomerUsageRow> custom({
    Expression<String>? project,
    Expression<String>? appUserId,
    Expression<int>? lastSeenAt,
    Expression<String>? country,
    Expression<String>? appVersion,
    Expression<String>? platform,
    Expression<String>? platformVersion,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (project != null) 'project': project,
      if (appUserId != null) 'app_user_id': appUserId,
      if (lastSeenAt != null) 'last_seen_at': lastSeenAt,
      if (country != null) 'country': country,
      if (appVersion != null) 'app_version': appVersion,
      if (platform != null) 'platform': platform,
      if (platformVersion != null) 'platform_version': platformVersion,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RcCustomerUsageCompanion copyWith({
    Value<String>? project,
    Value<String>? appUserId,
    Value<int?>? lastSeenAt,
    Value<String?>? country,
    Value<String?>? appVersion,
    Value<String?>? platform,
    Value<String?>? platformVersion,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return RcCustomerUsageCompanion(
      project: project ?? this.project,
      appUserId: appUserId ?? this.appUserId,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      country: country ?? this.country,
      appVersion: appVersion ?? this.appVersion,
      platform: platform ?? this.platform,
      platformVersion: platformVersion ?? this.platformVersion,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (project.present) {
      map['project'] = Variable<String>(project.value);
    }
    if (appUserId.present) {
      map['app_user_id'] = Variable<String>(appUserId.value);
    }
    if (lastSeenAt.present) {
      map['last_seen_at'] = Variable<int>(lastSeenAt.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (appVersion.present) {
      map['app_version'] = Variable<String>(appVersion.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (platformVersion.present) {
      map['platform_version'] = Variable<String>(platformVersion.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RcCustomerUsageCompanion(')
          ..write('project: $project, ')
          ..write('appUserId: $appUserId, ')
          ..write('lastSeenAt: $lastSeenAt, ')
          ..write('country: $country, ')
          ..write('appVersion: $appVersion, ')
          ..write('platform: $platform, ')
          ..write('platformVersion: $platformVersion, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdmobDailyTable extends AdmobDaily with TableInfo<$AdmobDailyTable, AdmobDailyData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdmobDailyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publisherMeta = const VerificationMeta('publisher');
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformMeta = const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _earningsMicrosMeta = const VerificationMeta('earningsMicros');
  @override
  late final GeneratedColumn<int> earningsMicros = GeneratedColumn<int>(
    'earnings_micros',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _impressionsMeta = const VerificationMeta('impressions');
  @override
  late final GeneratedColumn<int> impressions = GeneratedColumn<int>(
    'impressions',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _requestsMeta = const VerificationMeta('requests');
  @override
  late final GeneratedColumn<int> requests = GeneratedColumn<int>(
    'requests',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _matchedMeta = const VerificationMeta('matched');
  @override
  late final GeneratedColumn<int> matched = GeneratedColumn<int>(
    'matched',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clicksMeta = const VerificationMeta('clicks');
  @override
  late final GeneratedColumn<int> clicks = GeneratedColumn<int>(
    'clicks',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _provisionalMeta = const VerificationMeta('provisional');
  @override
  late final GeneratedColumn<bool> provisional = GeneratedColumn<bool>(
    'provisional',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("provisional" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta('fetchedAt');
  @override
  late final GeneratedColumn<int> fetchedAt = GeneratedColumn<int>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    publisher,
    appId,
    platform,
    date,
    earningsMicros,
    currency,
    impressions,
    requests,
    matched,
    clicks,
    provisional,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'admob_daily';
  @override
  VerificationContext validateIntegrity(Insertable<AdmobDailyData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('publisher')) {
      context.handle(_publisherMeta, publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta));
    } else if (isInserting) {
      context.missing(_publisherMeta);
    }
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta, platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('earnings_micros')) {
      context.handle(
        _earningsMicrosMeta,
        earningsMicros.isAcceptableOrUnknown(data['earnings_micros']!, _earningsMicrosMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('impressions')) {
      context.handle(_impressionsMeta, impressions.isAcceptableOrUnknown(data['impressions']!, _impressionsMeta));
    }
    if (data.containsKey('requests')) {
      context.handle(_requestsMeta, requests.isAcceptableOrUnknown(data['requests']!, _requestsMeta));
    }
    if (data.containsKey('matched')) {
      context.handle(_matchedMeta, matched.isAcceptableOrUnknown(data['matched']!, _matchedMeta));
    }
    if (data.containsKey('clicks')) {
      context.handle(_clicksMeta, clicks.isAcceptableOrUnknown(data['clicks']!, _clicksMeta));
    }
    if (data.containsKey('provisional')) {
      context.handle(_provisionalMeta, provisional.isAcceptableOrUnknown(data['provisional']!, _provisionalMeta));
    }
    if (data.containsKey('fetched_at')) {
      context.handle(_fetchedAtMeta, fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta));
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publisher, appId, platform, date};
  @override
  AdmobDailyData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdmobDailyData(
      publisher: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}publisher'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      platform: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      earningsMicros: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}earnings_micros']),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      impressions: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}impressions']),
      requests: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}requests']),
      matched: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}matched']),
      clicks: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}clicks']),
      provisional: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}provisional'])!,
      fetchedAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}fetched_at'])!,
    );
  }

  @override
  $AdmobDailyTable createAlias(String alias) {
    return $AdmobDailyTable(attachedDatabase, alias);
  }
}

class AdmobDailyData extends DataClass implements Insertable<AdmobDailyData> {
  final String publisher;
  final String appId;
  final String platform;
  final String date;
  final int? earningsMicros;
  final String currency;
  final int? impressions;
  final int? requests;
  final int? matched;
  final int? clicks;
  final bool provisional;
  final int fetchedAt;
  const AdmobDailyData({
    required this.publisher,
    required this.appId,
    required this.platform,
    required this.date,
    this.earningsMicros,
    required this.currency,
    this.impressions,
    this.requests,
    this.matched,
    this.clicks,
    required this.provisional,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['publisher'] = Variable<String>(publisher);
    map['app_id'] = Variable<String>(appId);
    map['platform'] = Variable<String>(platform);
    map['date'] = Variable<String>(date);
    if (!nullToAbsent || earningsMicros != null) {
      map['earnings_micros'] = Variable<int>(earningsMicros);
    }
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || impressions != null) {
      map['impressions'] = Variable<int>(impressions);
    }
    if (!nullToAbsent || requests != null) {
      map['requests'] = Variable<int>(requests);
    }
    if (!nullToAbsent || matched != null) {
      map['matched'] = Variable<int>(matched);
    }
    if (!nullToAbsent || clicks != null) {
      map['clicks'] = Variable<int>(clicks);
    }
    map['provisional'] = Variable<bool>(provisional);
    map['fetched_at'] = Variable<int>(fetchedAt);
    return map;
  }

  AdmobDailyCompanion toCompanion(bool nullToAbsent) {
    return AdmobDailyCompanion(
      publisher: Value(publisher),
      appId: Value(appId),
      platform: Value(platform),
      date: Value(date),
      earningsMicros: earningsMicros == null && nullToAbsent ? const Value.absent() : Value(earningsMicros),
      currency: Value(currency),
      impressions: impressions == null && nullToAbsent ? const Value.absent() : Value(impressions),
      requests: requests == null && nullToAbsent ? const Value.absent() : Value(requests),
      matched: matched == null && nullToAbsent ? const Value.absent() : Value(matched),
      clicks: clicks == null && nullToAbsent ? const Value.absent() : Value(clicks),
      provisional: Value(provisional),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory AdmobDailyData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdmobDailyData(
      publisher: serializer.fromJson<String>(json['publisher']),
      appId: serializer.fromJson<String>(json['appId']),
      platform: serializer.fromJson<String>(json['platform']),
      date: serializer.fromJson<String>(json['date']),
      earningsMicros: serializer.fromJson<int?>(json['earningsMicros']),
      currency: serializer.fromJson<String>(json['currency']),
      impressions: serializer.fromJson<int?>(json['impressions']),
      requests: serializer.fromJson<int?>(json['requests']),
      matched: serializer.fromJson<int?>(json['matched']),
      clicks: serializer.fromJson<int?>(json['clicks']),
      provisional: serializer.fromJson<bool>(json['provisional']),
      fetchedAt: serializer.fromJson<int>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publisher': serializer.toJson<String>(publisher),
      'appId': serializer.toJson<String>(appId),
      'platform': serializer.toJson<String>(platform),
      'date': serializer.toJson<String>(date),
      'earningsMicros': serializer.toJson<int?>(earningsMicros),
      'currency': serializer.toJson<String>(currency),
      'impressions': serializer.toJson<int?>(impressions),
      'requests': serializer.toJson<int?>(requests),
      'matched': serializer.toJson<int?>(matched),
      'clicks': serializer.toJson<int?>(clicks),
      'provisional': serializer.toJson<bool>(provisional),
      'fetchedAt': serializer.toJson<int>(fetchedAt),
    };
  }

  AdmobDailyData copyWith({
    String? publisher,
    String? appId,
    String? platform,
    String? date,
    Value<int?> earningsMicros = const Value.absent(),
    String? currency,
    Value<int?> impressions = const Value.absent(),
    Value<int?> requests = const Value.absent(),
    Value<int?> matched = const Value.absent(),
    Value<int?> clicks = const Value.absent(),
    bool? provisional,
    int? fetchedAt,
  }) => AdmobDailyData(
    publisher: publisher ?? this.publisher,
    appId: appId ?? this.appId,
    platform: platform ?? this.platform,
    date: date ?? this.date,
    earningsMicros: earningsMicros.present ? earningsMicros.value : this.earningsMicros,
    currency: currency ?? this.currency,
    impressions: impressions.present ? impressions.value : this.impressions,
    requests: requests.present ? requests.value : this.requests,
    matched: matched.present ? matched.value : this.matched,
    clicks: clicks.present ? clicks.value : this.clicks,
    provisional: provisional ?? this.provisional,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  AdmobDailyData copyWithCompanion(AdmobDailyCompanion data) {
    return AdmobDailyData(
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      appId: data.appId.present ? data.appId.value : this.appId,
      platform: data.platform.present ? data.platform.value : this.platform,
      date: data.date.present ? data.date.value : this.date,
      earningsMicros: data.earningsMicros.present ? data.earningsMicros.value : this.earningsMicros,
      currency: data.currency.present ? data.currency.value : this.currency,
      impressions: data.impressions.present ? data.impressions.value : this.impressions,
      requests: data.requests.present ? data.requests.value : this.requests,
      matched: data.matched.present ? data.matched.value : this.matched,
      clicks: data.clicks.present ? data.clicks.value : this.clicks,
      provisional: data.provisional.present ? data.provisional.value : this.provisional,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdmobDailyData(')
          ..write('publisher: $publisher, ')
          ..write('appId: $appId, ')
          ..write('platform: $platform, ')
          ..write('date: $date, ')
          ..write('earningsMicros: $earningsMicros, ')
          ..write('currency: $currency, ')
          ..write('impressions: $impressions, ')
          ..write('requests: $requests, ')
          ..write('matched: $matched, ')
          ..write('clicks: $clicks, ')
          ..write('provisional: $provisional, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    publisher,
    appId,
    platform,
    date,
    earningsMicros,
    currency,
    impressions,
    requests,
    matched,
    clicks,
    provisional,
    fetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdmobDailyData &&
          other.publisher == this.publisher &&
          other.appId == this.appId &&
          other.platform == this.platform &&
          other.date == this.date &&
          other.earningsMicros == this.earningsMicros &&
          other.currency == this.currency &&
          other.impressions == this.impressions &&
          other.requests == this.requests &&
          other.matched == this.matched &&
          other.clicks == this.clicks &&
          other.provisional == this.provisional &&
          other.fetchedAt == this.fetchedAt);
}

class AdmobDailyCompanion extends UpdateCompanion<AdmobDailyData> {
  final Value<String> publisher;
  final Value<String> appId;
  final Value<String> platform;
  final Value<String> date;
  final Value<int?> earningsMicros;
  final Value<String> currency;
  final Value<int?> impressions;
  final Value<int?> requests;
  final Value<int?> matched;
  final Value<int?> clicks;
  final Value<bool> provisional;
  final Value<int> fetchedAt;
  final Value<int> rowid;
  const AdmobDailyCompanion({
    this.publisher = const Value.absent(),
    this.appId = const Value.absent(),
    this.platform = const Value.absent(),
    this.date = const Value.absent(),
    this.earningsMicros = const Value.absent(),
    this.currency = const Value.absent(),
    this.impressions = const Value.absent(),
    this.requests = const Value.absent(),
    this.matched = const Value.absent(),
    this.clicks = const Value.absent(),
    this.provisional = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdmobDailyCompanion.insert({
    required String publisher,
    required String appId,
    required String platform,
    required String date,
    this.earningsMicros = const Value.absent(),
    required String currency,
    this.impressions = const Value.absent(),
    this.requests = const Value.absent(),
    this.matched = const Value.absent(),
    this.clicks = const Value.absent(),
    this.provisional = const Value.absent(),
    required int fetchedAt,
    this.rowid = const Value.absent(),
  }) : publisher = Value(publisher),
       appId = Value(appId),
       platform = Value(platform),
       date = Value(date),
       currency = Value(currency),
       fetchedAt = Value(fetchedAt);
  static Insertable<AdmobDailyData> custom({
    Expression<String>? publisher,
    Expression<String>? appId,
    Expression<String>? platform,
    Expression<String>? date,
    Expression<int>? earningsMicros,
    Expression<String>? currency,
    Expression<int>? impressions,
    Expression<int>? requests,
    Expression<int>? matched,
    Expression<int>? clicks,
    Expression<bool>? provisional,
    Expression<int>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publisher != null) 'publisher': publisher,
      if (appId != null) 'app_id': appId,
      if (platform != null) 'platform': platform,
      if (date != null) 'date': date,
      if (earningsMicros != null) 'earnings_micros': earningsMicros,
      if (currency != null) 'currency': currency,
      if (impressions != null) 'impressions': impressions,
      if (requests != null) 'requests': requests,
      if (matched != null) 'matched': matched,
      if (clicks != null) 'clicks': clicks,
      if (provisional != null) 'provisional': provisional,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdmobDailyCompanion copyWith({
    Value<String>? publisher,
    Value<String>? appId,
    Value<String>? platform,
    Value<String>? date,
    Value<int?>? earningsMicros,
    Value<String>? currency,
    Value<int?>? impressions,
    Value<int?>? requests,
    Value<int?>? matched,
    Value<int?>? clicks,
    Value<bool>? provisional,
    Value<int>? fetchedAt,
    Value<int>? rowid,
  }) {
    return AdmobDailyCompanion(
      publisher: publisher ?? this.publisher,
      appId: appId ?? this.appId,
      platform: platform ?? this.platform,
      date: date ?? this.date,
      earningsMicros: earningsMicros ?? this.earningsMicros,
      currency: currency ?? this.currency,
      impressions: impressions ?? this.impressions,
      requests: requests ?? this.requests,
      matched: matched ?? this.matched,
      clicks: clicks ?? this.clicks,
      provisional: provisional ?? this.provisional,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (earningsMicros.present) {
      map['earnings_micros'] = Variable<int>(earningsMicros.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (impressions.present) {
      map['impressions'] = Variable<int>(impressions.value);
    }
    if (requests.present) {
      map['requests'] = Variable<int>(requests.value);
    }
    if (matched.present) {
      map['matched'] = Variable<int>(matched.value);
    }
    if (clicks.present) {
      map['clicks'] = Variable<int>(clicks.value);
    }
    if (provisional.present) {
      map['provisional'] = Variable<bool>(provisional.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<int>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdmobDailyCompanion(')
          ..write('publisher: $publisher, ')
          ..write('appId: $appId, ')
          ..write('platform: $platform, ')
          ..write('date: $date, ')
          ..write('earningsMicros: $earningsMicros, ')
          ..write('currency: $currency, ')
          ..write('impressions: $impressions, ')
          ..write('requests: $requests, ')
          ..write('matched: $matched, ')
          ..write('clicks: $clicks, ')
          ..write('provisional: $provisional, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdmobCoverageTable extends AdmobCoverage with TableInfo<$AdmobCoverageTable, AdmobCoverageData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdmobCoverageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publisherMeta = const VerificationMeta('publisher');
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provisionalMeta = const VerificationMeta('provisional');
  @override
  late final GeneratedColumn<bool> provisional = GeneratedColumn<bool>(
    'provisional',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("provisional" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [publisher, date, provisional];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'admob_coverage';
  @override
  VerificationContext validateIntegrity(Insertable<AdmobCoverageData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('publisher')) {
      context.handle(_publisherMeta, publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta));
    } else if (isInserting) {
      context.missing(_publisherMeta);
    }
    if (data.containsKey('date')) {
      context.handle(_dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('provisional')) {
      context.handle(_provisionalMeta, provisional.isAcceptableOrUnknown(data['provisional']!, _provisionalMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publisher, date};
  @override
  AdmobCoverageData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdmobCoverageData(
      publisher: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}publisher'])!,
      date: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}date'])!,
      provisional: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}provisional'])!,
    );
  }

  @override
  $AdmobCoverageTable createAlias(String alias) {
    return $AdmobCoverageTable(attachedDatabase, alias);
  }
}

class AdmobCoverageData extends DataClass implements Insertable<AdmobCoverageData> {
  final String publisher;
  final String date;
  final bool provisional;
  const AdmobCoverageData({required this.publisher, required this.date, required this.provisional});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['publisher'] = Variable<String>(publisher);
    map['date'] = Variable<String>(date);
    map['provisional'] = Variable<bool>(provisional);
    return map;
  }

  AdmobCoverageCompanion toCompanion(bool nullToAbsent) {
    return AdmobCoverageCompanion(publisher: Value(publisher), date: Value(date), provisional: Value(provisional));
  }

  factory AdmobCoverageData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdmobCoverageData(
      publisher: serializer.fromJson<String>(json['publisher']),
      date: serializer.fromJson<String>(json['date']),
      provisional: serializer.fromJson<bool>(json['provisional']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publisher': serializer.toJson<String>(publisher),
      'date': serializer.toJson<String>(date),
      'provisional': serializer.toJson<bool>(provisional),
    };
  }

  AdmobCoverageData copyWith({String? publisher, String? date, bool? provisional}) => AdmobCoverageData(
    publisher: publisher ?? this.publisher,
    date: date ?? this.date,
    provisional: provisional ?? this.provisional,
  );
  AdmobCoverageData copyWithCompanion(AdmobCoverageCompanion data) {
    return AdmobCoverageData(
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      date: data.date.present ? data.date.value : this.date,
      provisional: data.provisional.present ? data.provisional.value : this.provisional,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdmobCoverageData(')
          ..write('publisher: $publisher, ')
          ..write('date: $date, ')
          ..write('provisional: $provisional')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(publisher, date, provisional);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdmobCoverageData &&
          other.publisher == this.publisher &&
          other.date == this.date &&
          other.provisional == this.provisional);
}

class AdmobCoverageCompanion extends UpdateCompanion<AdmobCoverageData> {
  final Value<String> publisher;
  final Value<String> date;
  final Value<bool> provisional;
  final Value<int> rowid;
  const AdmobCoverageCompanion({
    this.publisher = const Value.absent(),
    this.date = const Value.absent(),
    this.provisional = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdmobCoverageCompanion.insert({
    required String publisher,
    required String date,
    this.provisional = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publisher = Value(publisher),
       date = Value(date);
  static Insertable<AdmobCoverageData> custom({
    Expression<String>? publisher,
    Expression<String>? date,
    Expression<bool>? provisional,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publisher != null) 'publisher': publisher,
      if (date != null) 'date': date,
      if (provisional != null) 'provisional': provisional,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdmobCoverageCompanion copyWith({
    Value<String>? publisher,
    Value<String>? date,
    Value<bool>? provisional,
    Value<int>? rowid,
  }) {
    return AdmobCoverageCompanion(
      publisher: publisher ?? this.publisher,
      date: date ?? this.date,
      provisional: provisional ?? this.provisional,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (provisional.present) {
      map['provisional'] = Variable<bool>(provisional.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdmobCoverageCompanion(')
          ..write('publisher: $publisher, ')
          ..write('date: $date, ')
          ..write('provisional: $provisional, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdmobAppsTable extends AdmobApps with TableInfo<$AdmobAppsTable, AdmobApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdmobAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publisherMeta = const VerificationMeta('publisher');
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appIdMeta = const VerificationMeta('appId');
  @override
  late final GeneratedColumn<String> appId = GeneratedColumn<String>(
    'app_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _platformMeta = const VerificationMeta('platform');
  @override
  late final GeneratedColumn<String> platform = GeneratedColumn<String>(
    'platform',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _selectedMeta = const VerificationMeta('selected');
  @override
  late final GeneratedColumn<bool> selected = GeneratedColumn<bool>(
    'selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("selected" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _acknowledgedMeta = const VerificationMeta('acknowledged');
  @override
  late final GeneratedColumn<bool> acknowledged = GeneratedColumn<bool>(
    'acknowledged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("acknowledged" IN (0, 1))'),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [publisher, appId, name, platform, selected, acknowledged];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'admob_apps';
  @override
  VerificationContext validateIntegrity(Insertable<AdmobApp> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('publisher')) {
      context.handle(_publisherMeta, publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta));
    } else if (isInserting) {
      context.missing(_publisherMeta);
    }
    if (data.containsKey('app_id')) {
      context.handle(_appIdMeta, appId.isAcceptableOrUnknown(data['app_id']!, _appIdMeta));
    } else if (isInserting) {
      context.missing(_appIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(_nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('platform')) {
      context.handle(_platformMeta, platform.isAcceptableOrUnknown(data['platform']!, _platformMeta));
    } else if (isInserting) {
      context.missing(_platformMeta);
    }
    if (data.containsKey('selected')) {
      context.handle(_selectedMeta, selected.isAcceptableOrUnknown(data['selected']!, _selectedMeta));
    }
    if (data.containsKey('acknowledged')) {
      context.handle(_acknowledgedMeta, acknowledged.isAcceptableOrUnknown(data['acknowledged']!, _acknowledgedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publisher, appId};
  @override
  AdmobApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdmobApp(
      publisher: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}publisher'])!,
      appId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}app_id'])!,
      name: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      platform: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}platform'])!,
      selected: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}selected'])!,
      acknowledged: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}acknowledged'])!,
    );
  }

  @override
  $AdmobAppsTable createAlias(String alias) {
    return $AdmobAppsTable(attachedDatabase, alias);
  }
}

class AdmobApp extends DataClass implements Insertable<AdmobApp> {
  final String publisher;
  final String appId;
  final String name;
  final String platform;
  final bool selected;
  final bool acknowledged;
  const AdmobApp({
    required this.publisher,
    required this.appId,
    required this.name,
    required this.platform,
    required this.selected,
    required this.acknowledged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['publisher'] = Variable<String>(publisher);
    map['app_id'] = Variable<String>(appId);
    map['name'] = Variable<String>(name);
    map['platform'] = Variable<String>(platform);
    map['selected'] = Variable<bool>(selected);
    map['acknowledged'] = Variable<bool>(acknowledged);
    return map;
  }

  AdmobAppsCompanion toCompanion(bool nullToAbsent) {
    return AdmobAppsCompanion(
      publisher: Value(publisher),
      appId: Value(appId),
      name: Value(name),
      platform: Value(platform),
      selected: Value(selected),
      acknowledged: Value(acknowledged),
    );
  }

  factory AdmobApp.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdmobApp(
      publisher: serializer.fromJson<String>(json['publisher']),
      appId: serializer.fromJson<String>(json['appId']),
      name: serializer.fromJson<String>(json['name']),
      platform: serializer.fromJson<String>(json['platform']),
      selected: serializer.fromJson<bool>(json['selected']),
      acknowledged: serializer.fromJson<bool>(json['acknowledged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publisher': serializer.toJson<String>(publisher),
      'appId': serializer.toJson<String>(appId),
      'name': serializer.toJson<String>(name),
      'platform': serializer.toJson<String>(platform),
      'selected': serializer.toJson<bool>(selected),
      'acknowledged': serializer.toJson<bool>(acknowledged),
    };
  }

  AdmobApp copyWith({
    String? publisher,
    String? appId,
    String? name,
    String? platform,
    bool? selected,
    bool? acknowledged,
  }) => AdmobApp(
    publisher: publisher ?? this.publisher,
    appId: appId ?? this.appId,
    name: name ?? this.name,
    platform: platform ?? this.platform,
    selected: selected ?? this.selected,
    acknowledged: acknowledged ?? this.acknowledged,
  );
  AdmobApp copyWithCompanion(AdmobAppsCompanion data) {
    return AdmobApp(
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      appId: data.appId.present ? data.appId.value : this.appId,
      name: data.name.present ? data.name.value : this.name,
      platform: data.platform.present ? data.platform.value : this.platform,
      selected: data.selected.present ? data.selected.value : this.selected,
      acknowledged: data.acknowledged.present ? data.acknowledged.value : this.acknowledged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdmobApp(')
          ..write('publisher: $publisher, ')
          ..write('appId: $appId, ')
          ..write('name: $name, ')
          ..write('platform: $platform, ')
          ..write('selected: $selected, ')
          ..write('acknowledged: $acknowledged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(publisher, appId, name, platform, selected, acknowledged);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdmobApp &&
          other.publisher == this.publisher &&
          other.appId == this.appId &&
          other.name == this.name &&
          other.platform == this.platform &&
          other.selected == this.selected &&
          other.acknowledged == this.acknowledged);
}

class AdmobAppsCompanion extends UpdateCompanion<AdmobApp> {
  final Value<String> publisher;
  final Value<String> appId;
  final Value<String> name;
  final Value<String> platform;
  final Value<bool> selected;
  final Value<bool> acknowledged;
  final Value<int> rowid;
  const AdmobAppsCompanion({
    this.publisher = const Value.absent(),
    this.appId = const Value.absent(),
    this.name = const Value.absent(),
    this.platform = const Value.absent(),
    this.selected = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdmobAppsCompanion.insert({
    required String publisher,
    required String appId,
    required String name,
    required String platform,
    this.selected = const Value.absent(),
    this.acknowledged = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publisher = Value(publisher),
       appId = Value(appId),
       name = Value(name),
       platform = Value(platform);
  static Insertable<AdmobApp> custom({
    Expression<String>? publisher,
    Expression<String>? appId,
    Expression<String>? name,
    Expression<String>? platform,
    Expression<bool>? selected,
    Expression<bool>? acknowledged,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publisher != null) 'publisher': publisher,
      if (appId != null) 'app_id': appId,
      if (name != null) 'name': name,
      if (platform != null) 'platform': platform,
      if (selected != null) 'selected': selected,
      if (acknowledged != null) 'acknowledged': acknowledged,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdmobAppsCompanion copyWith({
    Value<String>? publisher,
    Value<String>? appId,
    Value<String>? name,
    Value<String>? platform,
    Value<bool>? selected,
    Value<bool>? acknowledged,
    Value<int>? rowid,
  }) {
    return AdmobAppsCompanion(
      publisher: publisher ?? this.publisher,
      appId: appId ?? this.appId,
      name: name ?? this.name,
      platform: platform ?? this.platform,
      selected: selected ?? this.selected,
      acknowledged: acknowledged ?? this.acknowledged,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (appId.present) {
      map['app_id'] = Variable<String>(appId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (platform.present) {
      map['platform'] = Variable<String>(platform.value);
    }
    if (selected.present) {
      map['selected'] = Variable<bool>(selected.value);
    }
    if (acknowledged.present) {
      map['acknowledged'] = Variable<bool>(acknowledged.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdmobAppsCompanion(')
          ..write('publisher: $publisher, ')
          ..write('appId: $appId, ')
          ..write('name: $name, ')
          ..write('platform: $platform, ')
          ..write('selected: $selected, ')
          ..write('acknowledged: $acknowledged, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AdmobSyncStateTable extends AdmobSyncState with TableInfo<$AdmobSyncStateTable, AdmobSyncStateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AdmobSyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publisherMeta = const VerificationMeta('publisher');
  @override
  late final GeneratedColumn<String> publisher = GeneratedColumn<String>(
    'publisher',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backfillCursorMeta = const VerificationMeta('backfillCursor');
  @override
  late final GeneratedColumn<String> backfillCursor = GeneratedColumn<String>(
    'backfill_cursor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backfillDoneMeta = const VerificationMeta('backfillDone');
  @override
  late final GeneratedColumn<bool> backfillDone = GeneratedColumn<bool>(
    'backfill_done',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('CHECK ("backfill_done" IN (0, 1))'),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _oldestDataMeta = const VerificationMeta('oldestData');
  @override
  late final GeneratedColumn<String> oldestData = GeneratedColumn<String>(
    'oldest_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastCompleteDayMeta = const VerificationMeta('lastCompleteDay');
  @override
  late final GeneratedColumn<String> lastCompleteDay = GeneratedColumn<String>(
    'last_complete_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta('timezone');
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastOkMeta = const VerificationMeta('lastOk');
  @override
  late final GeneratedColumn<int> lastOk = GeneratedColumn<int>(
    'last_ok',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorAtMeta = const VerificationMeta('lastErrorAt');
  @override
  late final GeneratedColumn<int> lastErrorAt = GeneratedColumn<int>(
    'last_error_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    publisher,
    backfillCursor,
    backfillDone,
    oldestData,
    lastCompleteDay,
    timezone,
    currency,
    lastOk,
    lastError,
    lastErrorAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'admob_sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<AdmobSyncStateData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('publisher')) {
      context.handle(_publisherMeta, publisher.isAcceptableOrUnknown(data['publisher']!, _publisherMeta));
    } else if (isInserting) {
      context.missing(_publisherMeta);
    }
    if (data.containsKey('backfill_cursor')) {
      context.handle(
        _backfillCursorMeta,
        backfillCursor.isAcceptableOrUnknown(data['backfill_cursor']!, _backfillCursorMeta),
      );
    }
    if (data.containsKey('backfill_done')) {
      context.handle(_backfillDoneMeta, backfillDone.isAcceptableOrUnknown(data['backfill_done']!, _backfillDoneMeta));
    }
    if (data.containsKey('oldest_data')) {
      context.handle(_oldestDataMeta, oldestData.isAcceptableOrUnknown(data['oldest_data']!, _oldestDataMeta));
    }
    if (data.containsKey('last_complete_day')) {
      context.handle(
        _lastCompleteDayMeta,
        lastCompleteDay.isAcceptableOrUnknown(data['last_complete_day']!, _lastCompleteDayMeta),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(_timezoneMeta, timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta));
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta, currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    }
    if (data.containsKey('last_ok')) {
      context.handle(_lastOkMeta, lastOk.isAcceptableOrUnknown(data['last_ok']!, _lastOkMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta, lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('last_error_at')) {
      context.handle(_lastErrorAtMeta, lastErrorAt.isAcceptableOrUnknown(data['last_error_at']!, _lastErrorAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publisher};
  @override
  AdmobSyncStateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AdmobSyncStateData(
      publisher: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}publisher'])!,
      backfillCursor: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}backfill_cursor']),
      backfillDone: attachedDatabase.typeMapping.read(DriftSqlType.bool, data['${effectivePrefix}backfill_done'])!,
      oldestData: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}oldest_data']),
      lastCompleteDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_complete_day'],
      ),
      timezone: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}timezone']),
      currency: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}currency']),
      lastOk: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_ok']),
      lastError: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      lastErrorAt: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}last_error_at']),
    );
  }

  @override
  $AdmobSyncStateTable createAlias(String alias) {
    return $AdmobSyncStateTable(attachedDatabase, alias);
  }
}

class AdmobSyncStateData extends DataClass implements Insertable<AdmobSyncStateData> {
  final String publisher;
  final String? backfillCursor;
  final bool backfillDone;
  final String? oldestData;
  final String? lastCompleteDay;
  final String? timezone;
  final String? currency;
  final int? lastOk;
  final String? lastError;
  final int? lastErrorAt;
  const AdmobSyncStateData({
    required this.publisher,
    this.backfillCursor,
    required this.backfillDone,
    this.oldestData,
    this.lastCompleteDay,
    this.timezone,
    this.currency,
    this.lastOk,
    this.lastError,
    this.lastErrorAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['publisher'] = Variable<String>(publisher);
    if (!nullToAbsent || backfillCursor != null) {
      map['backfill_cursor'] = Variable<String>(backfillCursor);
    }
    map['backfill_done'] = Variable<bool>(backfillDone);
    if (!nullToAbsent || oldestData != null) {
      map['oldest_data'] = Variable<String>(oldestData);
    }
    if (!nullToAbsent || lastCompleteDay != null) {
      map['last_complete_day'] = Variable<String>(lastCompleteDay);
    }
    if (!nullToAbsent || timezone != null) {
      map['timezone'] = Variable<String>(timezone);
    }
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    if (!nullToAbsent || lastOk != null) {
      map['last_ok'] = Variable<int>(lastOk);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || lastErrorAt != null) {
      map['last_error_at'] = Variable<int>(lastErrorAt);
    }
    return map;
  }

  AdmobSyncStateCompanion toCompanion(bool nullToAbsent) {
    return AdmobSyncStateCompanion(
      publisher: Value(publisher),
      backfillCursor: backfillCursor == null && nullToAbsent ? const Value.absent() : Value(backfillCursor),
      backfillDone: Value(backfillDone),
      oldestData: oldestData == null && nullToAbsent ? const Value.absent() : Value(oldestData),
      lastCompleteDay: lastCompleteDay == null && nullToAbsent ? const Value.absent() : Value(lastCompleteDay),
      timezone: timezone == null && nullToAbsent ? const Value.absent() : Value(timezone),
      currency: currency == null && nullToAbsent ? const Value.absent() : Value(currency),
      lastOk: lastOk == null && nullToAbsent ? const Value.absent() : Value(lastOk),
      lastError: lastError == null && nullToAbsent ? const Value.absent() : Value(lastError),
      lastErrorAt: lastErrorAt == null && nullToAbsent ? const Value.absent() : Value(lastErrorAt),
    );
  }

  factory AdmobSyncStateData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AdmobSyncStateData(
      publisher: serializer.fromJson<String>(json['publisher']),
      backfillCursor: serializer.fromJson<String?>(json['backfillCursor']),
      backfillDone: serializer.fromJson<bool>(json['backfillDone']),
      oldestData: serializer.fromJson<String?>(json['oldestData']),
      lastCompleteDay: serializer.fromJson<String?>(json['lastCompleteDay']),
      timezone: serializer.fromJson<String?>(json['timezone']),
      currency: serializer.fromJson<String?>(json['currency']),
      lastOk: serializer.fromJson<int?>(json['lastOk']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      lastErrorAt: serializer.fromJson<int?>(json['lastErrorAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publisher': serializer.toJson<String>(publisher),
      'backfillCursor': serializer.toJson<String?>(backfillCursor),
      'backfillDone': serializer.toJson<bool>(backfillDone),
      'oldestData': serializer.toJson<String?>(oldestData),
      'lastCompleteDay': serializer.toJson<String?>(lastCompleteDay),
      'timezone': serializer.toJson<String?>(timezone),
      'currency': serializer.toJson<String?>(currency),
      'lastOk': serializer.toJson<int?>(lastOk),
      'lastError': serializer.toJson<String?>(lastError),
      'lastErrorAt': serializer.toJson<int?>(lastErrorAt),
    };
  }

  AdmobSyncStateData copyWith({
    String? publisher,
    Value<String?> backfillCursor = const Value.absent(),
    bool? backfillDone,
    Value<String?> oldestData = const Value.absent(),
    Value<String?> lastCompleteDay = const Value.absent(),
    Value<String?> timezone = const Value.absent(),
    Value<String?> currency = const Value.absent(),
    Value<int?> lastOk = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    Value<int?> lastErrorAt = const Value.absent(),
  }) => AdmobSyncStateData(
    publisher: publisher ?? this.publisher,
    backfillCursor: backfillCursor.present ? backfillCursor.value : this.backfillCursor,
    backfillDone: backfillDone ?? this.backfillDone,
    oldestData: oldestData.present ? oldestData.value : this.oldestData,
    lastCompleteDay: lastCompleteDay.present ? lastCompleteDay.value : this.lastCompleteDay,
    timezone: timezone.present ? timezone.value : this.timezone,
    currency: currency.present ? currency.value : this.currency,
    lastOk: lastOk.present ? lastOk.value : this.lastOk,
    lastError: lastError.present ? lastError.value : this.lastError,
    lastErrorAt: lastErrorAt.present ? lastErrorAt.value : this.lastErrorAt,
  );
  AdmobSyncStateData copyWithCompanion(AdmobSyncStateCompanion data) {
    return AdmobSyncStateData(
      publisher: data.publisher.present ? data.publisher.value : this.publisher,
      backfillCursor: data.backfillCursor.present ? data.backfillCursor.value : this.backfillCursor,
      backfillDone: data.backfillDone.present ? data.backfillDone.value : this.backfillDone,
      oldestData: data.oldestData.present ? data.oldestData.value : this.oldestData,
      lastCompleteDay: data.lastCompleteDay.present ? data.lastCompleteDay.value : this.lastCompleteDay,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      currency: data.currency.present ? data.currency.value : this.currency,
      lastOk: data.lastOk.present ? data.lastOk.value : this.lastOk,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      lastErrorAt: data.lastErrorAt.present ? data.lastErrorAt.value : this.lastErrorAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AdmobSyncStateData(')
          ..write('publisher: $publisher, ')
          ..write('backfillCursor: $backfillCursor, ')
          ..write('backfillDone: $backfillDone, ')
          ..write('oldestData: $oldestData, ')
          ..write('lastCompleteDay: $lastCompleteDay, ')
          ..write('timezone: $timezone, ')
          ..write('currency: $currency, ')
          ..write('lastOk: $lastOk, ')
          ..write('lastError: $lastError, ')
          ..write('lastErrorAt: $lastErrorAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    publisher,
    backfillCursor,
    backfillDone,
    oldestData,
    lastCompleteDay,
    timezone,
    currency,
    lastOk,
    lastError,
    lastErrorAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AdmobSyncStateData &&
          other.publisher == this.publisher &&
          other.backfillCursor == this.backfillCursor &&
          other.backfillDone == this.backfillDone &&
          other.oldestData == this.oldestData &&
          other.lastCompleteDay == this.lastCompleteDay &&
          other.timezone == this.timezone &&
          other.currency == this.currency &&
          other.lastOk == this.lastOk &&
          other.lastError == this.lastError &&
          other.lastErrorAt == this.lastErrorAt);
}

class AdmobSyncStateCompanion extends UpdateCompanion<AdmobSyncStateData> {
  final Value<String> publisher;
  final Value<String?> backfillCursor;
  final Value<bool> backfillDone;
  final Value<String?> oldestData;
  final Value<String?> lastCompleteDay;
  final Value<String?> timezone;
  final Value<String?> currency;
  final Value<int?> lastOk;
  final Value<String?> lastError;
  final Value<int?> lastErrorAt;
  final Value<int> rowid;
  const AdmobSyncStateCompanion({
    this.publisher = const Value.absent(),
    this.backfillCursor = const Value.absent(),
    this.backfillDone = const Value.absent(),
    this.oldestData = const Value.absent(),
    this.lastCompleteDay = const Value.absent(),
    this.timezone = const Value.absent(),
    this.currency = const Value.absent(),
    this.lastOk = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AdmobSyncStateCompanion.insert({
    required String publisher,
    this.backfillCursor = const Value.absent(),
    this.backfillDone = const Value.absent(),
    this.oldestData = const Value.absent(),
    this.lastCompleteDay = const Value.absent(),
    this.timezone = const Value.absent(),
    this.currency = const Value.absent(),
    this.lastOk = const Value.absent(),
    this.lastError = const Value.absent(),
    this.lastErrorAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : publisher = Value(publisher);
  static Insertable<AdmobSyncStateData> custom({
    Expression<String>? publisher,
    Expression<String>? backfillCursor,
    Expression<bool>? backfillDone,
    Expression<String>? oldestData,
    Expression<String>? lastCompleteDay,
    Expression<String>? timezone,
    Expression<String>? currency,
    Expression<int>? lastOk,
    Expression<String>? lastError,
    Expression<int>? lastErrorAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publisher != null) 'publisher': publisher,
      if (backfillCursor != null) 'backfill_cursor': backfillCursor,
      if (backfillDone != null) 'backfill_done': backfillDone,
      if (oldestData != null) 'oldest_data': oldestData,
      if (lastCompleteDay != null) 'last_complete_day': lastCompleteDay,
      if (timezone != null) 'timezone': timezone,
      if (currency != null) 'currency': currency,
      if (lastOk != null) 'last_ok': lastOk,
      if (lastError != null) 'last_error': lastError,
      if (lastErrorAt != null) 'last_error_at': lastErrorAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AdmobSyncStateCompanion copyWith({
    Value<String>? publisher,
    Value<String?>? backfillCursor,
    Value<bool>? backfillDone,
    Value<String?>? oldestData,
    Value<String?>? lastCompleteDay,
    Value<String?>? timezone,
    Value<String?>? currency,
    Value<int?>? lastOk,
    Value<String?>? lastError,
    Value<int?>? lastErrorAt,
    Value<int>? rowid,
  }) {
    return AdmobSyncStateCompanion(
      publisher: publisher ?? this.publisher,
      backfillCursor: backfillCursor ?? this.backfillCursor,
      backfillDone: backfillDone ?? this.backfillDone,
      oldestData: oldestData ?? this.oldestData,
      lastCompleteDay: lastCompleteDay ?? this.lastCompleteDay,
      timezone: timezone ?? this.timezone,
      currency: currency ?? this.currency,
      lastOk: lastOk ?? this.lastOk,
      lastError: lastError ?? this.lastError,
      lastErrorAt: lastErrorAt ?? this.lastErrorAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publisher.present) {
      map['publisher'] = Variable<String>(publisher.value);
    }
    if (backfillCursor.present) {
      map['backfill_cursor'] = Variable<String>(backfillCursor.value);
    }
    if (backfillDone.present) {
      map['backfill_done'] = Variable<bool>(backfillDone.value);
    }
    if (oldestData.present) {
      map['oldest_data'] = Variable<String>(oldestData.value);
    }
    if (lastCompleteDay.present) {
      map['last_complete_day'] = Variable<String>(lastCompleteDay.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (lastOk.present) {
      map['last_ok'] = Variable<int>(lastOk.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (lastErrorAt.present) {
      map['last_error_at'] = Variable<int>(lastErrorAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AdmobSyncStateCompanion(')
          ..write('publisher: $publisher, ')
          ..write('backfillCursor: $backfillCursor, ')
          ..write('backfillDone: $backfillDone, ')
          ..write('oldestData: $oldestData, ')
          ..write('lastCompleteDay: $lastCompleteDay, ')
          ..write('timezone: $timezone, ')
          ..write('currency: $currency, ')
          ..write('lastOk: $lastOk, ')
          ..write('lastError: $lastError, ')
          ..write('lastErrorAt: $lastErrorAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(Insertable<Setting> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(_valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(key: serializer.fromJson<String>(json['key']), value: serializer.fromJson<String>(json['value']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key), 'value': serializer.toJson<String>(value)};
  }

  Setting copyWith({String? key, String? value}) => Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({required String key, required String value, this.rowid = const Value.absent()})
    : key = Value(key),
      value = Value(value);
  static Insertable<Setting> custom({Expression<String>? key, Expression<String>? value, Expression<int>? rowid}) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SettingsCompanion(key: key ?? this.key, value: value ?? this.value, rowid: rowid ?? this.rowid);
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RcProjectsTable rcProjects = $RcProjectsTable(this);
  late final $RcChartPointsTable rcChartPoints = $RcChartPointsTable(this);
  late final $RcChartFetchesTable rcChartFetches = $RcChartFetchesTable(this);
  late final $RcOverviewTable rcOverview = $RcOverviewTable(this);
  late final $RcTodayTable rcToday = $RcTodayTable(this);
  late final $RcChartOptionsTable rcChartOptions = $RcChartOptionsTable(this);
  late final $RcTransactionsTable rcTransactions = $RcTransactionsTable(this);
  late final $RcTxDetailsTable rcTxDetails = $RcTxDetailsTable(this);
  late final $RcSyncStateTable rcSyncState = $RcSyncStateTable(this);
  late final $RcPayersTable rcPayers = $RcPayersTable(this);
  late final $RcPayerDetailsTable rcPayerDetails = $RcPayerDetailsTable(this);
  late final $RcAudienceStateTable rcAudienceState = $RcAudienceStateTable(this);
  late final $RcCustomersTable rcCustomers = $RcCustomersTable(this);
  late final $RcSubscriptionsTable rcSubscriptions = $RcSubscriptionsTable(this);
  late final $RcLifecycleEventsTable rcLifecycleEvents = $RcLifecycleEventsTable(this);
  late final $RcCustomerUsageTable rcCustomerUsage = $RcCustomerUsageTable(this);
  late final $AdmobDailyTable admobDaily = $AdmobDailyTable(this);
  late final $AdmobCoverageTable admobCoverage = $AdmobCoverageTable(this);
  late final $AdmobAppsTable admobApps = $AdmobAppsTable(this);
  late final $AdmobSyncStateTable admobSyncState = $AdmobSyncStateTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index rcTransactionsCustomer = Index(
    'rc_transactions_customer',
    'CREATE INDEX rc_transactions_customer ON rc_transactions (project, customer_ref)',
  );
  late final Index rcCustomersState = Index(
    'rc_customers_state',
    'CREATE INDEX rc_customers_state ON rc_customers (project, state)',
  );
  late final Index rcCustomersProduct = Index(
    'rc_customers_product',
    'CREATE INDEX rc_customers_product ON rc_customers (project, product)',
  );
  late final Index rcCustomersStore = Index(
    'rc_customers_store',
    'CREATE INDEX rc_customers_store ON rc_customers (project, store)',
  );
  late final Index rcCustomersEnds = Index(
    'rc_customers_ends',
    'CREATE INDEX rc_customers_ends ON rc_customers (project, ends_at)',
  );
  late final Index rcCustomersRef = Index(
    'rc_customers_ref',
    'CREATE INDEX rc_customers_ref ON rc_customers (project, customer_ref)',
  );
  late final Index rcSubscriptionsCustomer = Index(
    'rc_subscriptions_customer',
    'CREATE INDEX rc_subscriptions_customer ON rc_subscriptions (project, app_user_id)',
  );
  late final Index rcSubscriptionsPeriodEnd = Index(
    'rc_subscriptions_period_end',
    'CREATE INDEX rc_subscriptions_period_end ON rc_subscriptions (project, current_period_ends_at)',
  );
  late final Index rcLifecycleEventsCustomer = Index(
    'rc_lifecycle_events_customer',
    'CREATE INDEX rc_lifecycle_events_customer ON rc_lifecycle_events (project, app_user_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    rcProjects,
    rcChartPoints,
    rcChartFetches,
    rcOverview,
    rcToday,
    rcChartOptions,
    rcTransactions,
    rcTxDetails,
    rcSyncState,
    rcPayers,
    rcPayerDetails,
    rcAudienceState,
    rcCustomers,
    rcSubscriptions,
    rcLifecycleEvents,
    rcCustomerUsage,
    admobDaily,
    admobCoverage,
    admobApps,
    admobSyncState,
    settings,
    rcTransactionsCustomer,
    rcCustomersState,
    rcCustomersProduct,
    rcCustomersStore,
    rcCustomersEnds,
    rcCustomersRef,
    rcSubscriptionsCustomer,
    rcSubscriptionsPeriodEnd,
    rcLifecycleEventsCustomer,
  ];
}

typedef $$RcProjectsTableCreateCompanionBuilder = RcProjectsCompanion Function({
  required String id,
  required String name,
  Value<String?> iconUrl,
  Value<String?> iconUrlLarge,
  required String maskedKey,
  required String status,
  Value<int?> lastListedAt,
  Value<int> rowid,
});
typedef $$RcProjectsTableUpdateCompanionBuilder = RcProjectsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> iconUrl,
  Value<String?> iconUrlLarge,
  Value<String> maskedKey,
  Value<String> status,
  Value<int?> lastListedAt,
  Value<int> rowid,
});

class $$RcProjectsTableFilterComposer extends Composer<_$AppDatabase, $RcProjectsTable> {
  $$RcProjectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconUrl =>
      $composableBuilder(column: $table.iconUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconUrlLarge =>
      $composableBuilder(column: $table.iconUrlLarge, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get maskedKey =>
      $composableBuilder(column: $table.maskedKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastListedAt =>
      $composableBuilder(column: $table.lastListedAt, builder: (column) => ColumnFilters(column));
}

class $$RcProjectsTableOrderingComposer extends Composer<_$AppDatabase, $RcProjectsTable> {
  $$RcProjectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconUrl =>
      $composableBuilder(column: $table.iconUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconUrlLarge =>
      $composableBuilder(column: $table.iconUrlLarge, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get maskedKey =>
      $composableBuilder(column: $table.maskedKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastListedAt =>
      $composableBuilder(column: $table.lastListedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcProjectsTableAnnotationComposer extends Composer<_$AppDatabase, $RcProjectsTable> {
  $$RcProjectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconUrl => $composableBuilder(column: $table.iconUrl, builder: (column) => column);

  GeneratedColumn<String> get iconUrlLarge =>
      $composableBuilder(column: $table.iconUrlLarge, builder: (column) => column);

  GeneratedColumn<String> get maskedKey => $composableBuilder(column: $table.maskedKey, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get lastListedAt => $composableBuilder(column: $table.lastListedAt, builder: (column) => column);
}

class $$RcProjectsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcProjectsTable,
          RcProjectRow,
          $$RcProjectsTableFilterComposer,
          $$RcProjectsTableOrderingComposer,
          $$RcProjectsTableAnnotationComposer,
          $$RcProjectsTableCreateCompanionBuilder,
          $$RcProjectsTableUpdateCompanionBuilder,
          (RcProjectRow, BaseReferences<_$AppDatabase, $RcProjectsTable, RcProjectRow>),
          RcProjectRow,
          PrefetchHooks Function()
        > {
  $$RcProjectsTableTableManager(_$AppDatabase db, $RcProjectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcProjectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcProjectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcProjectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> iconUrl = const Value.absent(),
                Value<String?> iconUrlLarge = const Value.absent(),
                Value<String> maskedKey = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int?> lastListedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcProjectsCompanion(
                id: id,
                name: name,
                iconUrl: iconUrl,
                iconUrlLarge: iconUrlLarge,
                maskedKey: maskedKey,
                status: status,
                lastListedAt: lastListedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> iconUrl = const Value.absent(),
                Value<String?> iconUrlLarge = const Value.absent(),
                required String maskedKey,
                required String status,
                Value<int?> lastListedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcProjectsCompanion.insert(
                id: id,
                name: name,
                iconUrl: iconUrl,
                iconUrlLarge: iconUrlLarge,
                maskedKey: maskedKey,
                status: status,
                lastListedAt: lastListedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcProjectsTable, RcProjectRow>(table),
                  BaseReferences<_$AppDatabase, $RcProjectsTable, RcProjectRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcProjectsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcProjectsTable,
      RcProjectRow,
      $$RcProjectsTableFilterComposer,
      $$RcProjectsTableOrderingComposer,
      $$RcProjectsTableAnnotationComposer,
      $$RcProjectsTableCreateCompanionBuilder,
      $$RcProjectsTableUpdateCompanionBuilder,
      (RcProjectRow, BaseReferences<_$AppDatabase, $RcProjectsTable, RcProjectRow>),
      RcProjectRow,
      PrefetchHooks Function()
    >;
typedef $$RcChartPointsTableCreateCompanionBuilder = RcChartPointsCompanion Function({
  required String project,
  required String chart,
  required String resolution,
  required String currency,
  required String date,
  Value<double?> value,
  Value<bool> incomplete,
  required int fetchedAt,
  Value<String> filterKey,
  Value<int> rowid,
});
typedef $$RcChartPointsTableUpdateCompanionBuilder = RcChartPointsCompanion Function({
  Value<String> project,
  Value<String> chart,
  Value<String> resolution,
  Value<String> currency,
  Value<String> date,
  Value<double?> value,
  Value<bool> incomplete,
  Value<int> fetchedAt,
  Value<String> filterKey,
  Value<int> rowid,
});

class $$RcChartPointsTableFilterComposer extends Composer<_$AppDatabase, $RcChartPointsTable> {
  $$RcChartPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chart =>
      $composableBuilder(column: $table.chart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resolution =>
      $composableBuilder(column: $table.resolution, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get incomplete =>
      $composableBuilder(column: $table.incomplete, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filterKey =>
      $composableBuilder(column: $table.filterKey, builder: (column) => ColumnFilters(column));
}

class $$RcChartPointsTableOrderingComposer extends Composer<_$AppDatabase, $RcChartPointsTable> {
  $$RcChartPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chart =>
      $composableBuilder(column: $table.chart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resolution =>
      $composableBuilder(column: $table.resolution, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get incomplete =>
      $composableBuilder(column: $table.incomplete, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filterKey =>
      $composableBuilder(column: $table.filterKey, builder: (column) => ColumnOrderings(column));
}

class $$RcChartPointsTableAnnotationComposer extends Composer<_$AppDatabase, $RcChartPointsTable> {
  $$RcChartPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get chart => $composableBuilder(column: $table.chart, builder: (column) => column);

  GeneratedColumn<String> get resolution => $composableBuilder(column: $table.resolution, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get value => $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<bool> get incomplete => $composableBuilder(column: $table.incomplete, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<String> get filterKey => $composableBuilder(column: $table.filterKey, builder: (column) => column);
}

class $$RcChartPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcChartPointsTable,
          RcChartPoint,
          $$RcChartPointsTableFilterComposer,
          $$RcChartPointsTableOrderingComposer,
          $$RcChartPointsTableAnnotationComposer,
          $$RcChartPointsTableCreateCompanionBuilder,
          $$RcChartPointsTableUpdateCompanionBuilder,
          (RcChartPoint, BaseReferences<_$AppDatabase, $RcChartPointsTable, RcChartPoint>),
          RcChartPoint,
          PrefetchHooks Function()
        > {
  $$RcChartPointsTableTableManager(_$AppDatabase db, $RcChartPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcChartPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcChartPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcChartPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> chart = const Value.absent(),
                Value<String> resolution = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double?> value = const Value.absent(),
                Value<bool> incomplete = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<String> filterKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcChartPointsCompanion(
                project: project,
                chart: chart,
                resolution: resolution,
                currency: currency,
                date: date,
                value: value,
                incomplete: incomplete,
                fetchedAt: fetchedAt,
                filterKey: filterKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String chart,
                required String resolution,
                required String currency,
                required String date,
                Value<double?> value = const Value.absent(),
                Value<bool> incomplete = const Value.absent(),
                required int fetchedAt,
                Value<String> filterKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcChartPointsCompanion.insert(
                project: project,
                chart: chart,
                resolution: resolution,
                currency: currency,
                date: date,
                value: value,
                incomplete: incomplete,
                fetchedAt: fetchedAt,
                filterKey: filterKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcChartPointsTable, RcChartPoint>(table),
                  BaseReferences<_$AppDatabase, $RcChartPointsTable, RcChartPoint>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcChartPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcChartPointsTable,
      RcChartPoint,
      $$RcChartPointsTableFilterComposer,
      $$RcChartPointsTableOrderingComposer,
      $$RcChartPointsTableAnnotationComposer,
      $$RcChartPointsTableCreateCompanionBuilder,
      $$RcChartPointsTableUpdateCompanionBuilder,
      (RcChartPoint, BaseReferences<_$AppDatabase, $RcChartPointsTable, RcChartPoint>),
      RcChartPoint,
      PrefetchHooks Function()
    >;
typedef $$RcChartFetchesTableCreateCompanionBuilder = RcChartFetchesCompanion Function({
  required String project,
  required String chart,
  required String resolution,
  required String currency,
  required String rangeStart,
  required String rangeEnd,
  Value<int> excluded,
  required int fetchedAt,
  Value<String> filterKey,
  Value<int> rowid,
});
typedef $$RcChartFetchesTableUpdateCompanionBuilder = RcChartFetchesCompanion Function({
  Value<String> project,
  Value<String> chart,
  Value<String> resolution,
  Value<String> currency,
  Value<String> rangeStart,
  Value<String> rangeEnd,
  Value<int> excluded,
  Value<int> fetchedAt,
  Value<String> filterKey,
  Value<int> rowid,
});

class $$RcChartFetchesTableFilterComposer extends Composer<_$AppDatabase, $RcChartFetchesTable> {
  $$RcChartFetchesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chart =>
      $composableBuilder(column: $table.chart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resolution =>
      $composableBuilder(column: $table.resolution, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rangeStart =>
      $composableBuilder(column: $table.rangeStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get excluded =>
      $composableBuilder(column: $table.excluded, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get filterKey =>
      $composableBuilder(column: $table.filterKey, builder: (column) => ColumnFilters(column));
}

class $$RcChartFetchesTableOrderingComposer extends Composer<_$AppDatabase, $RcChartFetchesTable> {
  $$RcChartFetchesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chart =>
      $composableBuilder(column: $table.chart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resolution =>
      $composableBuilder(column: $table.resolution, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rangeStart =>
      $composableBuilder(column: $table.rangeStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rangeEnd =>
      $composableBuilder(column: $table.rangeEnd, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get excluded =>
      $composableBuilder(column: $table.excluded, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get filterKey =>
      $composableBuilder(column: $table.filterKey, builder: (column) => ColumnOrderings(column));
}

class $$RcChartFetchesTableAnnotationComposer extends Composer<_$AppDatabase, $RcChartFetchesTable> {
  $$RcChartFetchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get chart => $composableBuilder(column: $table.chart, builder: (column) => column);

  GeneratedColumn<String> get resolution => $composableBuilder(column: $table.resolution, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get rangeStart => $composableBuilder(column: $table.rangeStart, builder: (column) => column);

  GeneratedColumn<String> get rangeEnd => $composableBuilder(column: $table.rangeEnd, builder: (column) => column);

  GeneratedColumn<int> get excluded => $composableBuilder(column: $table.excluded, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);

  GeneratedColumn<String> get filterKey => $composableBuilder(column: $table.filterKey, builder: (column) => column);
}

class $$RcChartFetchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcChartFetchesTable,
          RcChartFetche,
          $$RcChartFetchesTableFilterComposer,
          $$RcChartFetchesTableOrderingComposer,
          $$RcChartFetchesTableAnnotationComposer,
          $$RcChartFetchesTableCreateCompanionBuilder,
          $$RcChartFetchesTableUpdateCompanionBuilder,
          (RcChartFetche, BaseReferences<_$AppDatabase, $RcChartFetchesTable, RcChartFetche>),
          RcChartFetche,
          PrefetchHooks Function()
        > {
  $$RcChartFetchesTableTableManager(_$AppDatabase db, $RcChartFetchesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcChartFetchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcChartFetchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcChartFetchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> chart = const Value.absent(),
                Value<String> resolution = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> rangeStart = const Value.absent(),
                Value<String> rangeEnd = const Value.absent(),
                Value<int> excluded = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<String> filterKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcChartFetchesCompanion(
                project: project,
                chart: chart,
                resolution: resolution,
                currency: currency,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                excluded: excluded,
                fetchedAt: fetchedAt,
                filterKey: filterKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String chart,
                required String resolution,
                required String currency,
                required String rangeStart,
                required String rangeEnd,
                Value<int> excluded = const Value.absent(),
                required int fetchedAt,
                Value<String> filterKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcChartFetchesCompanion.insert(
                project: project,
                chart: chart,
                resolution: resolution,
                currency: currency,
                rangeStart: rangeStart,
                rangeEnd: rangeEnd,
                excluded: excluded,
                fetchedAt: fetchedAt,
                filterKey: filterKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcChartFetchesTable, RcChartFetche>(table),
                  BaseReferences<_$AppDatabase, $RcChartFetchesTable, RcChartFetche>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcChartFetchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcChartFetchesTable,
      RcChartFetche,
      $$RcChartFetchesTableFilterComposer,
      $$RcChartFetchesTableOrderingComposer,
      $$RcChartFetchesTableAnnotationComposer,
      $$RcChartFetchesTableCreateCompanionBuilder,
      $$RcChartFetchesTableUpdateCompanionBuilder,
      (RcChartFetche, BaseReferences<_$AppDatabase, $RcChartFetchesTable, RcChartFetche>),
      RcChartFetche,
      PrefetchHooks Function()
    >;
typedef $$RcOverviewTableCreateCompanionBuilder = RcOverviewCompanion Function({
  required String project,
  required String currency,
  Value<double?> mrr,
  Value<double?> activeSubscriptions,
  Value<double?> activeCustomers28d,
  Value<double?> activeTrials,
  Value<double?> revenue28d,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$RcOverviewTableUpdateCompanionBuilder = RcOverviewCompanion Function({
  Value<String> project,
  Value<String> currency,
  Value<double?> mrr,
  Value<double?> activeSubscriptions,
  Value<double?> activeCustomers28d,
  Value<double?> activeTrials,
  Value<double?> revenue28d,
  Value<int> fetchedAt,
  Value<int> rowid,
});

class $$RcOverviewTableFilterComposer extends Composer<_$AppDatabase, $RcOverviewTable> {
  $$RcOverviewTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get mrr => $composableBuilder(column: $table.mrr, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get activeSubscriptions =>
      $composableBuilder(column: $table.activeSubscriptions, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get activeCustomers28d =>
      $composableBuilder(column: $table.activeCustomers28d, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get activeTrials =>
      $composableBuilder(column: $table.activeTrials, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get revenue28d =>
      $composableBuilder(column: $table.revenue28d, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$RcOverviewTableOrderingComposer extends Composer<_$AppDatabase, $RcOverviewTable> {
  $$RcOverviewTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get mrr =>
      $composableBuilder(column: $table.mrr, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get activeSubscriptions =>
      $composableBuilder(column: $table.activeSubscriptions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get activeCustomers28d =>
      $composableBuilder(column: $table.activeCustomers28d, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get activeTrials =>
      $composableBuilder(column: $table.activeTrials, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get revenue28d =>
      $composableBuilder(column: $table.revenue28d, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcOverviewTableAnnotationComposer extends Composer<_$AppDatabase, $RcOverviewTable> {
  $$RcOverviewTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get mrr => $composableBuilder(column: $table.mrr, builder: (column) => column);

  GeneratedColumn<double> get activeSubscriptions =>
      $composableBuilder(column: $table.activeSubscriptions, builder: (column) => column);

  GeneratedColumn<double> get activeCustomers28d =>
      $composableBuilder(column: $table.activeCustomers28d, builder: (column) => column);

  GeneratedColumn<double> get activeTrials =>
      $composableBuilder(column: $table.activeTrials, builder: (column) => column);

  GeneratedColumn<double> get revenue28d => $composableBuilder(column: $table.revenue28d, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$RcOverviewTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcOverviewTable,
          RcOverviewData,
          $$RcOverviewTableFilterComposer,
          $$RcOverviewTableOrderingComposer,
          $$RcOverviewTableAnnotationComposer,
          $$RcOverviewTableCreateCompanionBuilder,
          $$RcOverviewTableUpdateCompanionBuilder,
          (RcOverviewData, BaseReferences<_$AppDatabase, $RcOverviewTable, RcOverviewData>),
          RcOverviewData,
          PrefetchHooks Function()
        > {
  $$RcOverviewTableTableManager(_$AppDatabase db, $RcOverviewTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcOverviewTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcOverviewTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcOverviewTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<double?> mrr = const Value.absent(),
                Value<double?> activeSubscriptions = const Value.absent(),
                Value<double?> activeCustomers28d = const Value.absent(),
                Value<double?> activeTrials = const Value.absent(),
                Value<double?> revenue28d = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcOverviewCompanion(
                project: project,
                currency: currency,
                mrr: mrr,
                activeSubscriptions: activeSubscriptions,
                activeCustomers28d: activeCustomers28d,
                activeTrials: activeTrials,
                revenue28d: revenue28d,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String currency,
                Value<double?> mrr = const Value.absent(),
                Value<double?> activeSubscriptions = const Value.absent(),
                Value<double?> activeCustomers28d = const Value.absent(),
                Value<double?> activeTrials = const Value.absent(),
                Value<double?> revenue28d = const Value.absent(),
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcOverviewCompanion.insert(
                project: project,
                currency: currency,
                mrr: mrr,
                activeSubscriptions: activeSubscriptions,
                activeCustomers28d: activeCustomers28d,
                activeTrials: activeTrials,
                revenue28d: revenue28d,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcOverviewTable, RcOverviewData>(table),
                  BaseReferences<_$AppDatabase, $RcOverviewTable, RcOverviewData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcOverviewTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcOverviewTable,
      RcOverviewData,
      $$RcOverviewTableFilterComposer,
      $$RcOverviewTableOrderingComposer,
      $$RcOverviewTableAnnotationComposer,
      $$RcOverviewTableCreateCompanionBuilder,
      $$RcOverviewTableUpdateCompanionBuilder,
      (RcOverviewData, BaseReferences<_$AppDatabase, $RcOverviewTable, RcOverviewData>),
      RcOverviewData,
      PrefetchHooks Function()
    >;
typedef $$RcTodayTableCreateCompanionBuilder = RcTodayCompanion Function({
  required String project,
  required String currency,
  required String date,
  Value<double?> value,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$RcTodayTableUpdateCompanionBuilder = RcTodayCompanion Function({
  Value<String> project,
  Value<String> currency,
  Value<String> date,
  Value<double?> value,
  Value<int> fetchedAt,
  Value<int> rowid,
});

class $$RcTodayTableFilterComposer extends Composer<_$AppDatabase, $RcTodayTable> {
  $$RcTodayTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$RcTodayTableOrderingComposer extends Composer<_$AppDatabase, $RcTodayTable> {
  $$RcTodayTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcTodayTableAnnotationComposer extends Composer<_$AppDatabase, $RcTodayTable> {
  $$RcTodayTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get value => $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$RcTodayTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcTodayTable,
          RcTodayRow,
          $$RcTodayTableFilterComposer,
          $$RcTodayTableOrderingComposer,
          $$RcTodayTableAnnotationComposer,
          $$RcTodayTableCreateCompanionBuilder,
          $$RcTodayTableUpdateCompanionBuilder,
          (RcTodayRow, BaseReferences<_$AppDatabase, $RcTodayTable, RcTodayRow>),
          RcTodayRow,
          PrefetchHooks Function()
        > {
  $$RcTodayTableTableManager(_$AppDatabase db, $RcTodayTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcTodayTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcTodayTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcTodayTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<double?> value = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcTodayCompanion(
                project: project,
                currency: currency,
                date: date,
                value: value,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String currency,
                required String date,
                Value<double?> value = const Value.absent(),
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcTodayCompanion.insert(
                project: project,
                currency: currency,
                date: date,
                value: value,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcTodayTable, RcTodayRow>(table),
                  BaseReferences<_$AppDatabase, $RcTodayTable, RcTodayRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcTodayTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcTodayTable,
      RcTodayRow,
      $$RcTodayTableFilterComposer,
      $$RcTodayTableOrderingComposer,
      $$RcTodayTableAnnotationComposer,
      $$RcTodayTableCreateCompanionBuilder,
      $$RcTodayTableUpdateCompanionBuilder,
      (RcTodayRow, BaseReferences<_$AppDatabase, $RcTodayTable, RcTodayRow>),
      RcTodayRow,
      PrefetchHooks Function()
    >;
typedef $$RcChartOptionsTableCreateCompanionBuilder = RcChartOptionsCompanion Function({
  required String project,
  required String chart,
  required String json,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$RcChartOptionsTableUpdateCompanionBuilder = RcChartOptionsCompanion Function({
  Value<String> project,
  Value<String> chart,
  Value<String> json,
  Value<int> fetchedAt,
  Value<int> rowid,
});

class $$RcChartOptionsTableFilterComposer extends Composer<_$AppDatabase, $RcChartOptionsTable> {
  $$RcChartOptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chart =>
      $composableBuilder(column: $table.chart, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get json => $composableBuilder(column: $table.json, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$RcChartOptionsTableOrderingComposer extends Composer<_$AppDatabase, $RcChartOptionsTable> {
  $$RcChartOptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chart =>
      $composableBuilder(column: $table.chart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcChartOptionsTableAnnotationComposer extends Composer<_$AppDatabase, $RcChartOptionsTable> {
  $$RcChartOptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get chart => $composableBuilder(column: $table.chart, builder: (column) => column);

  GeneratedColumn<String> get json => $composableBuilder(column: $table.json, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$RcChartOptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcChartOptionsTable,
          RcChartOption,
          $$RcChartOptionsTableFilterComposer,
          $$RcChartOptionsTableOrderingComposer,
          $$RcChartOptionsTableAnnotationComposer,
          $$RcChartOptionsTableCreateCompanionBuilder,
          $$RcChartOptionsTableUpdateCompanionBuilder,
          (RcChartOption, BaseReferences<_$AppDatabase, $RcChartOptionsTable, RcChartOption>),
          RcChartOption,
          PrefetchHooks Function()
        > {
  $$RcChartOptionsTableTableManager(_$AppDatabase db, $RcChartOptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcChartOptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcChartOptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcChartOptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> project = const Value.absent(),
            Value<String> chart = const Value.absent(),
            Value<String> json = const Value.absent(),
            Value<int> fetchedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => RcChartOptionsCompanion(project: project, chart: chart, json: json, fetchedAt: fetchedAt, rowid: rowid),
          createCompanionCallback:
              ({
                required String project,
                required String chart,
                required String json,
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcChartOptionsCompanion.insert(
                project: project,
                chart: chart,
                json: json,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcChartOptionsTable, RcChartOption>(table),
                  BaseReferences<_$AppDatabase, $RcChartOptionsTable, RcChartOption>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcChartOptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcChartOptionsTable,
      RcChartOption,
      $$RcChartOptionsTableFilterComposer,
      $$RcChartOptionsTableOrderingComposer,
      $$RcChartOptionsTableAnnotationComposer,
      $$RcChartOptionsTableCreateCompanionBuilder,
      $$RcChartOptionsTableUpdateCompanionBuilder,
      (RcChartOption, BaseReferences<_$AppDatabase, $RcChartOptionsTable, RcChartOption>),
      RcChartOption,
      PrefetchHooks Function()
    >;
typedef $$RcTransactionsTableCreateCompanionBuilder = RcTransactionsCompanion Function({
  required String project,
  required String store,
  required String transactionId,
  required String publicId,
  required String customerRef,
  Value<String> product,
  required String purchasedAt,
  required String date,
  required String type,
  Value<String?> country,
  Value<double?> amount,
  Value<String?> currency,
  Value<double?> amountReport,
  Value<String?> reportCurrency,
  required String status,
  Value<String> subscriptionId,
  Value<String?> expirationAt,
  Value<String?> subscriptionJson,
  required String updatedAt,
  Value<int> rowid,
});
typedef $$RcTransactionsTableUpdateCompanionBuilder = RcTransactionsCompanion Function({
  Value<String> project,
  Value<String> store,
  Value<String> transactionId,
  Value<String> publicId,
  Value<String> customerRef,
  Value<String> product,
  Value<String> purchasedAt,
  Value<String> date,
  Value<String> type,
  Value<String?> country,
  Value<double?> amount,
  Value<String?> currency,
  Value<double?> amountReport,
  Value<String?> reportCurrency,
  Value<String> status,
  Value<String> subscriptionId,
  Value<String?> expirationAt,
  Value<String?> subscriptionJson,
  Value<String> updatedAt,
  Value<int> rowid,
});

class $$RcTransactionsTableFilterComposer extends Composer<_$AppDatabase, $RcTransactionsTable> {
  $$RcTransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId =>
      $composableBuilder(column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerRef =>
      $composableBuilder(column: $table.customerRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get purchasedAt =>
      $composableBuilder(column: $table.purchasedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amountReport =>
      $composableBuilder(column: $table.amountReport, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subscriptionId =>
      $composableBuilder(column: $table.subscriptionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expirationAt =>
      $composableBuilder(column: $table.expirationAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subscriptionJson =>
      $composableBuilder(column: $table.subscriptionJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnFilters(column));
}

class $$RcTransactionsTableOrderingComposer extends Composer<_$AppDatabase, $RcTransactionsTable> {
  $$RcTransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId =>
      $composableBuilder(column: $table.transactionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerRef =>
      $composableBuilder(column: $table.customerRef, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get purchasedAt =>
      $composableBuilder(column: $table.purchasedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amountReport =>
      $composableBuilder(column: $table.amountReport, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subscriptionId =>
      $composableBuilder(column: $table.subscriptionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expirationAt =>
      $composableBuilder(column: $table.expirationAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subscriptionJson =>
      $composableBuilder(column: $table.subscriptionJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcTransactionsTableAnnotationComposer extends Composer<_$AppDatabase, $RcTransactionsTable> {
  $$RcTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get store => $composableBuilder(column: $table.store, builder: (column) => column);

  GeneratedColumn<String> get transactionId =>
      $composableBuilder(column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get publicId => $composableBuilder(column: $table.publicId, builder: (column) => column);

  GeneratedColumn<String> get customerRef =>
      $composableBuilder(column: $table.customerRef, builder: (column) => column);

  GeneratedColumn<String> get product => $composableBuilder(column: $table.product, builder: (column) => column);

  GeneratedColumn<String> get purchasedAt =>
      $composableBuilder(column: $table.purchasedAt, builder: (column) => column);

  GeneratedColumn<String> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get type => $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<double> get amount => $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get amountReport =>
      $composableBuilder(column: $table.amountReport, builder: (column) => column);

  GeneratedColumn<String> get reportCurrency =>
      $composableBuilder(column: $table.reportCurrency, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get subscriptionId =>
      $composableBuilder(column: $table.subscriptionId, builder: (column) => column);

  GeneratedColumn<String> get expirationAt =>
      $composableBuilder(column: $table.expirationAt, builder: (column) => column);

  GeneratedColumn<String> get subscriptionJson =>
      $composableBuilder(column: $table.subscriptionJson, builder: (column) => column);

  GeneratedColumn<String> get updatedAt => $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$RcTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcTransactionsTable,
          RcTransaction,
          $$RcTransactionsTableFilterComposer,
          $$RcTransactionsTableOrderingComposer,
          $$RcTransactionsTableAnnotationComposer,
          $$RcTransactionsTableCreateCompanionBuilder,
          $$RcTransactionsTableUpdateCompanionBuilder,
          (RcTransaction, BaseReferences<_$AppDatabase, $RcTransactionsTable, RcTransaction>),
          RcTransaction,
          PrefetchHooks Function()
        > {
  $$RcTransactionsTableTableManager(_$AppDatabase db, $RcTransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcTransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcTransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcTransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> store = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String> publicId = const Value.absent(),
                Value<String> customerRef = const Value.absent(),
                Value<String> product = const Value.absent(),
                Value<String> purchasedAt = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<double?> amount = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<double?> amountReport = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> subscriptionId = const Value.absent(),
                Value<String?> expirationAt = const Value.absent(),
                Value<String?> subscriptionJson = const Value.absent(),
                Value<String> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcTransactionsCompanion(
                project: project,
                store: store,
                transactionId: transactionId,
                publicId: publicId,
                customerRef: customerRef,
                product: product,
                purchasedAt: purchasedAt,
                date: date,
                type: type,
                country: country,
                amount: amount,
                currency: currency,
                amountReport: amountReport,
                reportCurrency: reportCurrency,
                status: status,
                subscriptionId: subscriptionId,
                expirationAt: expirationAt,
                subscriptionJson: subscriptionJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String store,
                required String transactionId,
                required String publicId,
                required String customerRef,
                Value<String> product = const Value.absent(),
                required String purchasedAt,
                required String date,
                required String type,
                Value<String?> country = const Value.absent(),
                Value<double?> amount = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<double?> amountReport = const Value.absent(),
                Value<String?> reportCurrency = const Value.absent(),
                required String status,
                Value<String> subscriptionId = const Value.absent(),
                Value<String?> expirationAt = const Value.absent(),
                Value<String?> subscriptionJson = const Value.absent(),
                required String updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcTransactionsCompanion.insert(
                project: project,
                store: store,
                transactionId: transactionId,
                publicId: publicId,
                customerRef: customerRef,
                product: product,
                purchasedAt: purchasedAt,
                date: date,
                type: type,
                country: country,
                amount: amount,
                currency: currency,
                amountReport: amountReport,
                reportCurrency: reportCurrency,
                status: status,
                subscriptionId: subscriptionId,
                expirationAt: expirationAt,
                subscriptionJson: subscriptionJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcTransactionsTable, RcTransaction>(table),
                  BaseReferences<_$AppDatabase, $RcTransactionsTable, RcTransaction>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcTransactionsTable,
      RcTransaction,
      $$RcTransactionsTableFilterComposer,
      $$RcTransactionsTableOrderingComposer,
      $$RcTransactionsTableAnnotationComposer,
      $$RcTransactionsTableCreateCompanionBuilder,
      $$RcTransactionsTableUpdateCompanionBuilder,
      (RcTransaction, BaseReferences<_$AppDatabase, $RcTransactionsTable, RcTransaction>),
      RcTransaction,
      PrefetchHooks Function()
    >;
typedef $$RcTxDetailsTableCreateCompanionBuilder = RcTxDetailsCompanion Function({
  required String project,
  required String store,
  required String transactionId,
  Value<String?> currency,
  Value<double?> gross,
  Value<double?> tax,
  Value<double?> commission,
  Value<double?> proceeds,
  Value<String?> eventJson,
  Value<String?> effectiveExpirationAt,
  Value<int> rowid,
});
typedef $$RcTxDetailsTableUpdateCompanionBuilder = RcTxDetailsCompanion Function({
  Value<String> project,
  Value<String> store,
  Value<String> transactionId,
  Value<String?> currency,
  Value<double?> gross,
  Value<double?> tax,
  Value<double?> commission,
  Value<double?> proceeds,
  Value<String?> eventJson,
  Value<String?> effectiveExpirationAt,
  Value<int> rowid,
});

class $$RcTxDetailsTableFilterComposer extends Composer<_$AppDatabase, $RcTxDetailsTable> {
  $$RcTxDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get transactionId =>
      $composableBuilder(column: $table.transactionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get gross =>
      $composableBuilder(column: $table.gross, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get tax => $composableBuilder(column: $table.tax, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get commission =>
      $composableBuilder(column: $table.commission, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get proceeds =>
      $composableBuilder(column: $table.proceeds, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get eventJson =>
      $composableBuilder(column: $table.eventJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get effectiveExpirationAt =>
      $composableBuilder(column: $table.effectiveExpirationAt, builder: (column) => ColumnFilters(column));
}

class $$RcTxDetailsTableOrderingComposer extends Composer<_$AppDatabase, $RcTxDetailsTable> {
  $$RcTxDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get transactionId =>
      $composableBuilder(column: $table.transactionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get gross =>
      $composableBuilder(column: $table.gross, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get tax =>
      $composableBuilder(column: $table.tax, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get commission =>
      $composableBuilder(column: $table.commission, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get proceeds =>
      $composableBuilder(column: $table.proceeds, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get eventJson =>
      $composableBuilder(column: $table.eventJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get effectiveExpirationAt =>
      $composableBuilder(column: $table.effectiveExpirationAt, builder: (column) => ColumnOrderings(column));
}

class $$RcTxDetailsTableAnnotationComposer extends Composer<_$AppDatabase, $RcTxDetailsTable> {
  $$RcTxDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get store => $composableBuilder(column: $table.store, builder: (column) => column);

  GeneratedColumn<String> get transactionId =>
      $composableBuilder(column: $table.transactionId, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get gross => $composableBuilder(column: $table.gross, builder: (column) => column);

  GeneratedColumn<double> get tax => $composableBuilder(column: $table.tax, builder: (column) => column);

  GeneratedColumn<double> get commission => $composableBuilder(column: $table.commission, builder: (column) => column);

  GeneratedColumn<double> get proceeds => $composableBuilder(column: $table.proceeds, builder: (column) => column);

  GeneratedColumn<String> get eventJson => $composableBuilder(column: $table.eventJson, builder: (column) => column);

  GeneratedColumn<String> get effectiveExpirationAt =>
      $composableBuilder(column: $table.effectiveExpirationAt, builder: (column) => column);
}

class $$RcTxDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcTxDetailsTable,
          RcTxDetail,
          $$RcTxDetailsTableFilterComposer,
          $$RcTxDetailsTableOrderingComposer,
          $$RcTxDetailsTableAnnotationComposer,
          $$RcTxDetailsTableCreateCompanionBuilder,
          $$RcTxDetailsTableUpdateCompanionBuilder,
          (RcTxDetail, BaseReferences<_$AppDatabase, $RcTxDetailsTable, RcTxDetail>),
          RcTxDetail,
          PrefetchHooks Function()
        > {
  $$RcTxDetailsTableTableManager(_$AppDatabase db, $RcTxDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcTxDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcTxDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcTxDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> store = const Value.absent(),
                Value<String> transactionId = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<double?> gross = const Value.absent(),
                Value<double?> tax = const Value.absent(),
                Value<double?> commission = const Value.absent(),
                Value<double?> proceeds = const Value.absent(),
                Value<String?> eventJson = const Value.absent(),
                Value<String?> effectiveExpirationAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcTxDetailsCompanion(
                project: project,
                store: store,
                transactionId: transactionId,
                currency: currency,
                gross: gross,
                tax: tax,
                commission: commission,
                proceeds: proceeds,
                eventJson: eventJson,
                effectiveExpirationAt: effectiveExpirationAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String store,
                required String transactionId,
                Value<String?> currency = const Value.absent(),
                Value<double?> gross = const Value.absent(),
                Value<double?> tax = const Value.absent(),
                Value<double?> commission = const Value.absent(),
                Value<double?> proceeds = const Value.absent(),
                Value<String?> eventJson = const Value.absent(),
                Value<String?> effectiveExpirationAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcTxDetailsCompanion.insert(
                project: project,
                store: store,
                transactionId: transactionId,
                currency: currency,
                gross: gross,
                tax: tax,
                commission: commission,
                proceeds: proceeds,
                eventJson: eventJson,
                effectiveExpirationAt: effectiveExpirationAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcTxDetailsTable, RcTxDetail>(table),
                  BaseReferences<_$AppDatabase, $RcTxDetailsTable, RcTxDetail>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcTxDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcTxDetailsTable,
      RcTxDetail,
      $$RcTxDetailsTableFilterComposer,
      $$RcTxDetailsTableOrderingComposer,
      $$RcTxDetailsTableAnnotationComposer,
      $$RcTxDetailsTableCreateCompanionBuilder,
      $$RcTxDetailsTableUpdateCompanionBuilder,
      (RcTxDetail, BaseReferences<_$AppDatabase, $RcTxDetailsTable, RcTxDetail>),
      RcTxDetail,
      PrefetchHooks Function()
    >;
typedef $$RcSyncStateTableCreateCompanionBuilder = RcSyncStateCompanion Function({
  required String project,
  required String mode,
  Value<String?> checkpointJson,
  Value<int> progressDone,
  Value<int> progressTotal,
  Value<bool> coverageComplete,
  Value<int?> lastOk,
  Value<String?> lastError,
  Value<int?> lastErrorAt,
  Value<String?> lockOwner,
  Value<int?> lockUntil,
  Value<int> rowid,
});
typedef $$RcSyncStateTableUpdateCompanionBuilder = RcSyncStateCompanion Function({
  Value<String> project,
  Value<String> mode,
  Value<String?> checkpointJson,
  Value<int> progressDone,
  Value<int> progressTotal,
  Value<bool> coverageComplete,
  Value<int?> lastOk,
  Value<String?> lastError,
  Value<int?> lastErrorAt,
  Value<String?> lockOwner,
  Value<int?> lockUntil,
  Value<int> rowid,
});

class $$RcSyncStateTableFilterComposer extends Composer<_$AppDatabase, $RcSyncStateTable> {
  $$RcSyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mode => $composableBuilder(column: $table.mode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get checkpointJson =>
      $composableBuilder(column: $table.checkpointJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get progressDone =>
      $composableBuilder(column: $table.progressDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get progressTotal =>
      $composableBuilder(column: $table.progressTotal, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get coverageComplete =>
      $composableBuilder(column: $table.coverageComplete, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastOk =>
      $composableBuilder(column: $table.lastOk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastErrorAt =>
      $composableBuilder(column: $table.lastErrorAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lockOwner =>
      $composableBuilder(column: $table.lockOwner, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lockUntil =>
      $composableBuilder(column: $table.lockUntil, builder: (column) => ColumnFilters(column));
}

class $$RcSyncStateTableOrderingComposer extends Composer<_$AppDatabase, $RcSyncStateTable> {
  $$RcSyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get checkpointJson =>
      $composableBuilder(column: $table.checkpointJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get progressDone =>
      $composableBuilder(column: $table.progressDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get progressTotal =>
      $composableBuilder(column: $table.progressTotal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get coverageComplete =>
      $composableBuilder(column: $table.coverageComplete, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastOk =>
      $composableBuilder(column: $table.lastOk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastErrorAt =>
      $composableBuilder(column: $table.lastErrorAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lockOwner =>
      $composableBuilder(column: $table.lockOwner, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lockUntil =>
      $composableBuilder(column: $table.lockUntil, builder: (column) => ColumnOrderings(column));
}

class $$RcSyncStateTableAnnotationComposer extends Composer<_$AppDatabase, $RcSyncStateTable> {
  $$RcSyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get mode => $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get checkpointJson =>
      $composableBuilder(column: $table.checkpointJson, builder: (column) => column);

  GeneratedColumn<int> get progressDone => $composableBuilder(column: $table.progressDone, builder: (column) => column);

  GeneratedColumn<int> get progressTotal =>
      $composableBuilder(column: $table.progressTotal, builder: (column) => column);

  GeneratedColumn<bool> get coverageComplete =>
      $composableBuilder(column: $table.coverageComplete, builder: (column) => column);

  GeneratedColumn<int> get lastOk => $composableBuilder(column: $table.lastOk, builder: (column) => column);

  GeneratedColumn<String> get lastError => $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get lastErrorAt => $composableBuilder(column: $table.lastErrorAt, builder: (column) => column);

  GeneratedColumn<String> get lockOwner => $composableBuilder(column: $table.lockOwner, builder: (column) => column);

  GeneratedColumn<int> get lockUntil => $composableBuilder(column: $table.lockUntil, builder: (column) => column);
}

class $$RcSyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcSyncStateTable,
          RcSyncStateData,
          $$RcSyncStateTableFilterComposer,
          $$RcSyncStateTableOrderingComposer,
          $$RcSyncStateTableAnnotationComposer,
          $$RcSyncStateTableCreateCompanionBuilder,
          $$RcSyncStateTableUpdateCompanionBuilder,
          (RcSyncStateData, BaseReferences<_$AppDatabase, $RcSyncStateTable, RcSyncStateData>),
          RcSyncStateData,
          PrefetchHooks Function()
        > {
  $$RcSyncStateTableTableManager(_$AppDatabase db, $RcSyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcSyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcSyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcSyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String?> checkpointJson = const Value.absent(),
                Value<int> progressDone = const Value.absent(),
                Value<int> progressTotal = const Value.absent(),
                Value<bool> coverageComplete = const Value.absent(),
                Value<int?> lastOk = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> lastErrorAt = const Value.absent(),
                Value<String?> lockOwner = const Value.absent(),
                Value<int?> lockUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcSyncStateCompanion(
                project: project,
                mode: mode,
                checkpointJson: checkpointJson,
                progressDone: progressDone,
                progressTotal: progressTotal,
                coverageComplete: coverageComplete,
                lastOk: lastOk,
                lastError: lastError,
                lastErrorAt: lastErrorAt,
                lockOwner: lockOwner,
                lockUntil: lockUntil,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String mode,
                Value<String?> checkpointJson = const Value.absent(),
                Value<int> progressDone = const Value.absent(),
                Value<int> progressTotal = const Value.absent(),
                Value<bool> coverageComplete = const Value.absent(),
                Value<int?> lastOk = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> lastErrorAt = const Value.absent(),
                Value<String?> lockOwner = const Value.absent(),
                Value<int?> lockUntil = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcSyncStateCompanion.insert(
                project: project,
                mode: mode,
                checkpointJson: checkpointJson,
                progressDone: progressDone,
                progressTotal: progressTotal,
                coverageComplete: coverageComplete,
                lastOk: lastOk,
                lastError: lastError,
                lastErrorAt: lastErrorAt,
                lockOwner: lockOwner,
                lockUntil: lockUntil,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcSyncStateTable, RcSyncStateData>(table),
                  BaseReferences<_$AppDatabase, $RcSyncStateTable, RcSyncStateData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcSyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcSyncStateTable,
      RcSyncStateData,
      $$RcSyncStateTableFilterComposer,
      $$RcSyncStateTableOrderingComposer,
      $$RcSyncStateTableAnnotationComposer,
      $$RcSyncStateTableCreateCompanionBuilder,
      $$RcSyncStateTableUpdateCompanionBuilder,
      (RcSyncStateData, BaseReferences<_$AppDatabase, $RcSyncStateTable, RcSyncStateData>),
      RcSyncStateData,
      PrefetchHooks Function()
    >;
typedef $$RcPayersTableCreateCompanionBuilder = RcPayersCompanion Function({
  required String project,
  required String customerId,
  Value<int> lastPurchaseAt,
  Value<String?> status,
  Value<double?> totalSpent,
  Value<String?> currency,
  Value<int?> checkedAt,
  Value<bool> isPayer,
  Value<int> rowid,
});
typedef $$RcPayersTableUpdateCompanionBuilder = RcPayersCompanion Function({
  Value<String> project,
  Value<String> customerId,
  Value<int> lastPurchaseAt,
  Value<String?> status,
  Value<double?> totalSpent,
  Value<String?> currency,
  Value<int?> checkedAt,
  Value<bool> isPayer,
  Value<int> rowid,
});

class $$RcPayersTableFilterComposer extends Composer<_$AppDatabase, $RcPayersTable> {
  $$RcPayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId =>
      $composableBuilder(column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastPurchaseAt =>
      $composableBuilder(column: $table.lastPurchaseAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalSpent =>
      $composableBuilder(column: $table.totalSpent, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPayer =>
      $composableBuilder(column: $table.isPayer, builder: (column) => ColumnFilters(column));
}

class $$RcPayersTableOrderingComposer extends Composer<_$AppDatabase, $RcPayersTable> {
  $$RcPayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId =>
      $composableBuilder(column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastPurchaseAt =>
      $composableBuilder(column: $table.lastPurchaseAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalSpent =>
      $composableBuilder(column: $table.totalSpent, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPayer =>
      $composableBuilder(column: $table.isPayer, builder: (column) => ColumnOrderings(column));
}

class $$RcPayersTableAnnotationComposer extends Composer<_$AppDatabase, $RcPayersTable> {
  $$RcPayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(column: $table.customerId, builder: (column) => column);

  GeneratedColumn<int> get lastPurchaseAt =>
      $composableBuilder(column: $table.lastPurchaseAt, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<double> get totalSpent => $composableBuilder(column: $table.totalSpent, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get checkedAt => $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<bool> get isPayer => $composableBuilder(column: $table.isPayer, builder: (column) => column);
}

class $$RcPayersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcPayersTable,
          RcPayer,
          $$RcPayersTableFilterComposer,
          $$RcPayersTableOrderingComposer,
          $$RcPayersTableAnnotationComposer,
          $$RcPayersTableCreateCompanionBuilder,
          $$RcPayersTableUpdateCompanionBuilder,
          (RcPayer, BaseReferences<_$AppDatabase, $RcPayersTable, RcPayer>),
          RcPayer,
          PrefetchHooks Function()
        > {
  $$RcPayersTableTableManager(_$AppDatabase db, $RcPayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcPayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcPayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcPayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<int> lastPurchaseAt = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<double?> totalSpent = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<int?> checkedAt = const Value.absent(),
                Value<bool> isPayer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcPayersCompanion(
                project: project,
                customerId: customerId,
                lastPurchaseAt: lastPurchaseAt,
                status: status,
                totalSpent: totalSpent,
                currency: currency,
                checkedAt: checkedAt,
                isPayer: isPayer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String customerId,
                Value<int> lastPurchaseAt = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<double?> totalSpent = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<int?> checkedAt = const Value.absent(),
                Value<bool> isPayer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcPayersCompanion.insert(
                project: project,
                customerId: customerId,
                lastPurchaseAt: lastPurchaseAt,
                status: status,
                totalSpent: totalSpent,
                currency: currency,
                checkedAt: checkedAt,
                isPayer: isPayer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcPayersTable, RcPayer>(table),
                  BaseReferences<_$AppDatabase, $RcPayersTable, RcPayer>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcPayersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcPayersTable,
      RcPayer,
      $$RcPayersTableFilterComposer,
      $$RcPayersTableOrderingComposer,
      $$RcPayersTableAnnotationComposer,
      $$RcPayersTableCreateCompanionBuilder,
      $$RcPayersTableUpdateCompanionBuilder,
      (RcPayer, BaseReferences<_$AppDatabase, $RcPayersTable, RcPayer>),
      RcPayer,
      PrefetchHooks Function()
    >;
typedef $$RcPayerDetailsTableCreateCompanionBuilder = RcPayerDetailsCompanion Function({
  required String project,
  required String customerId,
  required String stateKey,
  required int since,
  required int loadedAt,
  Value<int> rowid,
});
typedef $$RcPayerDetailsTableUpdateCompanionBuilder = RcPayerDetailsCompanion Function({
  Value<String> project,
  Value<String> customerId,
  Value<String> stateKey,
  Value<int> since,
  Value<int> loadedAt,
  Value<int> rowid,
});

class $$RcPayerDetailsTableFilterComposer extends Composer<_$AppDatabase, $RcPayerDetailsTable> {
  $$RcPayerDetailsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerId =>
      $composableBuilder(column: $table.customerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stateKey =>
      $composableBuilder(column: $table.stateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get since => $composableBuilder(column: $table.since, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => ColumnFilters(column));
}

class $$RcPayerDetailsTableOrderingComposer extends Composer<_$AppDatabase, $RcPayerDetailsTable> {
  $$RcPayerDetailsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerId =>
      $composableBuilder(column: $table.customerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stateKey =>
      $composableBuilder(column: $table.stateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get since =>
      $composableBuilder(column: $table.since, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get loadedAt =>
      $composableBuilder(column: $table.loadedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcPayerDetailsTableAnnotationComposer extends Composer<_$AppDatabase, $RcPayerDetailsTable> {
  $$RcPayerDetailsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get customerId => $composableBuilder(column: $table.customerId, builder: (column) => column);

  GeneratedColumn<String> get stateKey => $composableBuilder(column: $table.stateKey, builder: (column) => column);

  GeneratedColumn<int> get since => $composableBuilder(column: $table.since, builder: (column) => column);

  GeneratedColumn<int> get loadedAt => $composableBuilder(column: $table.loadedAt, builder: (column) => column);
}

class $$RcPayerDetailsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcPayerDetailsTable,
          RcPayerDetail,
          $$RcPayerDetailsTableFilterComposer,
          $$RcPayerDetailsTableOrderingComposer,
          $$RcPayerDetailsTableAnnotationComposer,
          $$RcPayerDetailsTableCreateCompanionBuilder,
          $$RcPayerDetailsTableUpdateCompanionBuilder,
          (RcPayerDetail, BaseReferences<_$AppDatabase, $RcPayerDetailsTable, RcPayerDetail>),
          RcPayerDetail,
          PrefetchHooks Function()
        > {
  $$RcPayerDetailsTableTableManager(_$AppDatabase db, $RcPayerDetailsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcPayerDetailsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcPayerDetailsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcPayerDetailsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String> stateKey = const Value.absent(),
                Value<int> since = const Value.absent(),
                Value<int> loadedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcPayerDetailsCompanion(
                project: project,
                customerId: customerId,
                stateKey: stateKey,
                since: since,
                loadedAt: loadedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String customerId,
                required String stateKey,
                required int since,
                required int loadedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcPayerDetailsCompanion.insert(
                project: project,
                customerId: customerId,
                stateKey: stateKey,
                since: since,
                loadedAt: loadedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcPayerDetailsTable, RcPayerDetail>(table),
                  BaseReferences<_$AppDatabase, $RcPayerDetailsTable, RcPayerDetail>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcPayerDetailsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcPayerDetailsTable,
      RcPayerDetail,
      $$RcPayerDetailsTableFilterComposer,
      $$RcPayerDetailsTableOrderingComposer,
      $$RcPayerDetailsTableAnnotationComposer,
      $$RcPayerDetailsTableCreateCompanionBuilder,
      $$RcPayerDetailsTableUpdateCompanionBuilder,
      (RcPayerDetail, BaseReferences<_$AppDatabase, $RcPayerDetailsTable, RcPayerDetail>),
      RcPayerDetail,
      PrefetchHooks Function()
    >;
typedef $$RcAudienceStateTableCreateCompanionBuilder = RcAudienceStateCompanion Function({
  required String project,
  required int checkedAt,
  required String result,
  Value<String?> keyFingerprint,
  Value<int?> lastRunAt,
  Value<bool> incomplete,
  Value<int?> lastFallbackScan,
  Value<int> rowid,
});
typedef $$RcAudienceStateTableUpdateCompanionBuilder = RcAudienceStateCompanion Function({
  Value<String> project,
  Value<int> checkedAt,
  Value<String> result,
  Value<String?> keyFingerprint,
  Value<int?> lastRunAt,
  Value<bool> incomplete,
  Value<int?> lastFallbackScan,
  Value<int> rowid,
});

class $$RcAudienceStateTableFilterComposer extends Composer<_$AppDatabase, $RcAudienceStateTable> {
  $$RcAudienceStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get keyFingerprint =>
      $composableBuilder(column: $table.keyFingerprint, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastRunAt =>
      $composableBuilder(column: $table.lastRunAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get incomplete =>
      $composableBuilder(column: $table.incomplete, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastFallbackScan =>
      $composableBuilder(column: $table.lastFallbackScan, builder: (column) => ColumnFilters(column));
}

class $$RcAudienceStateTableOrderingComposer extends Composer<_$AppDatabase, $RcAudienceStateTable> {
  $$RcAudienceStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get result =>
      $composableBuilder(column: $table.result, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get keyFingerprint =>
      $composableBuilder(column: $table.keyFingerprint, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastRunAt =>
      $composableBuilder(column: $table.lastRunAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get incomplete =>
      $composableBuilder(column: $table.incomplete, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastFallbackScan =>
      $composableBuilder(column: $table.lastFallbackScan, builder: (column) => ColumnOrderings(column));
}

class $$RcAudienceStateTableAnnotationComposer extends Composer<_$AppDatabase, $RcAudienceStateTable> {
  $$RcAudienceStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<int> get checkedAt => $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  GeneratedColumn<String> get result => $composableBuilder(column: $table.result, builder: (column) => column);

  GeneratedColumn<String> get keyFingerprint =>
      $composableBuilder(column: $table.keyFingerprint, builder: (column) => column);

  GeneratedColumn<int> get lastRunAt => $composableBuilder(column: $table.lastRunAt, builder: (column) => column);

  GeneratedColumn<bool> get incomplete => $composableBuilder(column: $table.incomplete, builder: (column) => column);

  GeneratedColumn<int> get lastFallbackScan =>
      $composableBuilder(column: $table.lastFallbackScan, builder: (column) => column);
}

class $$RcAudienceStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcAudienceStateTable,
          RcAudienceStateData,
          $$RcAudienceStateTableFilterComposer,
          $$RcAudienceStateTableOrderingComposer,
          $$RcAudienceStateTableAnnotationComposer,
          $$RcAudienceStateTableCreateCompanionBuilder,
          $$RcAudienceStateTableUpdateCompanionBuilder,
          (RcAudienceStateData, BaseReferences<_$AppDatabase, $RcAudienceStateTable, RcAudienceStateData>),
          RcAudienceStateData,
          PrefetchHooks Function()
        > {
  $$RcAudienceStateTableTableManager(_$AppDatabase db, $RcAudienceStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcAudienceStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcAudienceStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcAudienceStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<String> result = const Value.absent(),
                Value<String?> keyFingerprint = const Value.absent(),
                Value<int?> lastRunAt = const Value.absent(),
                Value<bool> incomplete = const Value.absent(),
                Value<int?> lastFallbackScan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcAudienceStateCompanion(
                project: project,
                checkedAt: checkedAt,
                result: result,
                keyFingerprint: keyFingerprint,
                lastRunAt: lastRunAt,
                incomplete: incomplete,
                lastFallbackScan: lastFallbackScan,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required int checkedAt,
                required String result,
                Value<String?> keyFingerprint = const Value.absent(),
                Value<int?> lastRunAt = const Value.absent(),
                Value<bool> incomplete = const Value.absent(),
                Value<int?> lastFallbackScan = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcAudienceStateCompanion.insert(
                project: project,
                checkedAt: checkedAt,
                result: result,
                keyFingerprint: keyFingerprint,
                lastRunAt: lastRunAt,
                incomplete: incomplete,
                lastFallbackScan: lastFallbackScan,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcAudienceStateTable, RcAudienceStateData>(table),
                  BaseReferences<_$AppDatabase, $RcAudienceStateTable, RcAudienceStateData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcAudienceStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcAudienceStateTable,
      RcAudienceStateData,
      $$RcAudienceStateTableFilterComposer,
      $$RcAudienceStateTableOrderingComposer,
      $$RcAudienceStateTableAnnotationComposer,
      $$RcAudienceStateTableCreateCompanionBuilder,
      $$RcAudienceStateTableUpdateCompanionBuilder,
      (RcAudienceStateData, BaseReferences<_$AppDatabase, $RcAudienceStateTable, RcAudienceStateData>),
      RcAudienceStateData,
      PrefetchHooks Function()
    >;
typedef $$RcCustomersTableCreateCompanionBuilder = RcCustomersCompanion Function({
  required String project,
  required String appUserId,
  required String customerRef,
  required String state,
  Value<bool> trial,
  Value<bool> billingWithAccess,
  Value<String?> product,
  Value<String?> store,
  Value<int?> cancelledAt,
  Value<String?> cancelReason,
  Value<String?> expiryReason,
  Value<int?> firstStart,
  Value<int?> endsAt,
  Value<int> activeDays,
  Value<int> subscriptionCount,
  Value<double?> revenueReport,
  Value<int?> lastPurchaseAt,
  required int checkedAt,
  Value<int> rowid,
});
typedef $$RcCustomersTableUpdateCompanionBuilder = RcCustomersCompanion Function({
  Value<String> project,
  Value<String> appUserId,
  Value<String> customerRef,
  Value<String> state,
  Value<bool> trial,
  Value<bool> billingWithAccess,
  Value<String?> product,
  Value<String?> store,
  Value<int?> cancelledAt,
  Value<String?> cancelReason,
  Value<String?> expiryReason,
  Value<int?> firstStart,
  Value<int?> endsAt,
  Value<int> activeDays,
  Value<int> subscriptionCount,
  Value<double?> revenueReport,
  Value<int?> lastPurchaseAt,
  Value<int> checkedAt,
  Value<int> rowid,
});

class $$RcCustomersTableFilterComposer extends Composer<_$AppDatabase, $RcCustomersTable> {
  $$RcCustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get customerRef =>
      $composableBuilder(column: $table.customerRef, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get trial => $composableBuilder(column: $table.trial, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get billingWithAccess =>
      $composableBuilder(column: $table.billingWithAccess, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cancelledAt =>
      $composableBuilder(column: $table.cancelledAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancelReason =>
      $composableBuilder(column: $table.cancelReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expiryReason =>
      $composableBuilder(column: $table.expiryReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get firstStart =>
      $composableBuilder(column: $table.firstStart, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeDays =>
      $composableBuilder(column: $table.activeDays, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get subscriptionCount =>
      $composableBuilder(column: $table.subscriptionCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get revenueReport =>
      $composableBuilder(column: $table.revenueReport, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastPurchaseAt =>
      $composableBuilder(column: $table.lastPurchaseAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnFilters(column));
}

class $$RcCustomersTableOrderingComposer extends Composer<_$AppDatabase, $RcCustomersTable> {
  $$RcCustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get customerRef =>
      $composableBuilder(column: $table.customerRef, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get trial =>
      $composableBuilder(column: $table.trial, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get billingWithAccess =>
      $composableBuilder(column: $table.billingWithAccess, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get product =>
      $composableBuilder(column: $table.product, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cancelledAt =>
      $composableBuilder(column: $table.cancelledAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelReason =>
      $composableBuilder(column: $table.cancelReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expiryReason =>
      $composableBuilder(column: $table.expiryReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get firstStart =>
      $composableBuilder(column: $table.firstStart, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeDays =>
      $composableBuilder(column: $table.activeDays, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get subscriptionCount =>
      $composableBuilder(column: $table.subscriptionCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get revenueReport =>
      $composableBuilder(column: $table.revenueReport, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastPurchaseAt =>
      $composableBuilder(column: $table.lastPurchaseAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcCustomersTableAnnotationComposer extends Composer<_$AppDatabase, $RcCustomersTable> {
  $$RcCustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get appUserId => $composableBuilder(column: $table.appUserId, builder: (column) => column);

  GeneratedColumn<String> get customerRef =>
      $composableBuilder(column: $table.customerRef, builder: (column) => column);

  GeneratedColumn<String> get state => $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<bool> get trial => $composableBuilder(column: $table.trial, builder: (column) => column);

  GeneratedColumn<bool> get billingWithAccess =>
      $composableBuilder(column: $table.billingWithAccess, builder: (column) => column);

  GeneratedColumn<String> get product => $composableBuilder(column: $table.product, builder: (column) => column);

  GeneratedColumn<String> get store => $composableBuilder(column: $table.store, builder: (column) => column);

  GeneratedColumn<int> get cancelledAt => $composableBuilder(column: $table.cancelledAt, builder: (column) => column);

  GeneratedColumn<String> get cancelReason =>
      $composableBuilder(column: $table.cancelReason, builder: (column) => column);

  GeneratedColumn<String> get expiryReason =>
      $composableBuilder(column: $table.expiryReason, builder: (column) => column);

  GeneratedColumn<int> get firstStart => $composableBuilder(column: $table.firstStart, builder: (column) => column);

  GeneratedColumn<int> get endsAt => $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<int> get activeDays => $composableBuilder(column: $table.activeDays, builder: (column) => column);

  GeneratedColumn<int> get subscriptionCount =>
      $composableBuilder(column: $table.subscriptionCount, builder: (column) => column);

  GeneratedColumn<double> get revenueReport =>
      $composableBuilder(column: $table.revenueReport, builder: (column) => column);

  GeneratedColumn<int> get lastPurchaseAt =>
      $composableBuilder(column: $table.lastPurchaseAt, builder: (column) => column);

  GeneratedColumn<int> get checkedAt => $composableBuilder(column: $table.checkedAt, builder: (column) => column);
}

class $$RcCustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcCustomersTable,
          RcCustomer,
          $$RcCustomersTableFilterComposer,
          $$RcCustomersTableOrderingComposer,
          $$RcCustomersTableAnnotationComposer,
          $$RcCustomersTableCreateCompanionBuilder,
          $$RcCustomersTableUpdateCompanionBuilder,
          (RcCustomer, BaseReferences<_$AppDatabase, $RcCustomersTable, RcCustomer>),
          RcCustomer,
          PrefetchHooks Function()
        > {
  $$RcCustomersTableTableManager(_$AppDatabase db, $RcCustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcCustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcCustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcCustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> appUserId = const Value.absent(),
                Value<String> customerRef = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<bool> trial = const Value.absent(),
                Value<bool> billingWithAccess = const Value.absent(),
                Value<String?> product = const Value.absent(),
                Value<String?> store = const Value.absent(),
                Value<int?> cancelledAt = const Value.absent(),
                Value<String?> cancelReason = const Value.absent(),
                Value<String?> expiryReason = const Value.absent(),
                Value<int?> firstStart = const Value.absent(),
                Value<int?> endsAt = const Value.absent(),
                Value<int> activeDays = const Value.absent(),
                Value<int> subscriptionCount = const Value.absent(),
                Value<double?> revenueReport = const Value.absent(),
                Value<int?> lastPurchaseAt = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcCustomersCompanion(
                project: project,
                appUserId: appUserId,
                customerRef: customerRef,
                state: state,
                trial: trial,
                billingWithAccess: billingWithAccess,
                product: product,
                store: store,
                cancelledAt: cancelledAt,
                cancelReason: cancelReason,
                expiryReason: expiryReason,
                firstStart: firstStart,
                endsAt: endsAt,
                activeDays: activeDays,
                subscriptionCount: subscriptionCount,
                revenueReport: revenueReport,
                lastPurchaseAt: lastPurchaseAt,
                checkedAt: checkedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String appUserId,
                required String customerRef,
                required String state,
                Value<bool> trial = const Value.absent(),
                Value<bool> billingWithAccess = const Value.absent(),
                Value<String?> product = const Value.absent(),
                Value<String?> store = const Value.absent(),
                Value<int?> cancelledAt = const Value.absent(),
                Value<String?> cancelReason = const Value.absent(),
                Value<String?> expiryReason = const Value.absent(),
                Value<int?> firstStart = const Value.absent(),
                Value<int?> endsAt = const Value.absent(),
                Value<int> activeDays = const Value.absent(),
                Value<int> subscriptionCount = const Value.absent(),
                Value<double?> revenueReport = const Value.absent(),
                Value<int?> lastPurchaseAt = const Value.absent(),
                required int checkedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcCustomersCompanion.insert(
                project: project,
                appUserId: appUserId,
                customerRef: customerRef,
                state: state,
                trial: trial,
                billingWithAccess: billingWithAccess,
                product: product,
                store: store,
                cancelledAt: cancelledAt,
                cancelReason: cancelReason,
                expiryReason: expiryReason,
                firstStart: firstStart,
                endsAt: endsAt,
                activeDays: activeDays,
                subscriptionCount: subscriptionCount,
                revenueReport: revenueReport,
                lastPurchaseAt: lastPurchaseAt,
                checkedAt: checkedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcCustomersTable, RcCustomer>(table),
                  BaseReferences<_$AppDatabase, $RcCustomersTable, RcCustomer>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcCustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcCustomersTable,
      RcCustomer,
      $$RcCustomersTableFilterComposer,
      $$RcCustomersTableOrderingComposer,
      $$RcCustomersTableAnnotationComposer,
      $$RcCustomersTableCreateCompanionBuilder,
      $$RcCustomersTableUpdateCompanionBuilder,
      (RcCustomer, BaseReferences<_$AppDatabase, $RcCustomersTable, RcCustomer>),
      RcCustomer,
      PrefetchHooks Function()
    >;
typedef $$RcSubscriptionsTableCreateCompanionBuilder = RcSubscriptionsCompanion Function({
  required String project,
  required String id,
  required String appUserId,
  Value<String?> storeSubscriptionId,
  required String productId,
  required String store,
  required String status,
  Value<String?> autoRenewalStatus,
  Value<bool?> givesAccess,
  required int startsAt,
  Value<int?> currentPeriodEndsAt,
  Value<int?> endsAt,
  Value<bool> trialing,
  required int snapshotAt,
  Value<int> rowid,
});
typedef $$RcSubscriptionsTableUpdateCompanionBuilder = RcSubscriptionsCompanion Function({
  Value<String> project,
  Value<String> id,
  Value<String> appUserId,
  Value<String?> storeSubscriptionId,
  Value<String> productId,
  Value<String> store,
  Value<String> status,
  Value<String?> autoRenewalStatus,
  Value<bool?> givesAccess,
  Value<int> startsAt,
  Value<int?> currentPeriodEndsAt,
  Value<int?> endsAt,
  Value<bool> trialing,
  Value<int> snapshotAt,
  Value<int> rowid,
});

class $$RcSubscriptionsTableFilterComposer extends Composer<_$AppDatabase, $RcSubscriptionsTable> {
  $$RcSubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get storeSubscriptionId =>
      $composableBuilder(column: $table.storeSubscriptionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get autoRenewalStatus =>
      $composableBuilder(column: $table.autoRenewalStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get givesAccess =>
      $composableBuilder(column: $table.givesAccess, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get currentPeriodEndsAt =>
      $composableBuilder(column: $table.currentPeriodEndsAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get trialing =>
      $composableBuilder(column: $table.trialing, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get snapshotAt =>
      $composableBuilder(column: $table.snapshotAt, builder: (column) => ColumnFilters(column));
}

class $$RcSubscriptionsTableOrderingComposer extends Composer<_$AppDatabase, $RcSubscriptionsTable> {
  $$RcSubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get storeSubscriptionId =>
      $composableBuilder(column: $table.storeSubscriptionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get store =>
      $composableBuilder(column: $table.store, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get autoRenewalStatus =>
      $composableBuilder(column: $table.autoRenewalStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get givesAccess =>
      $composableBuilder(column: $table.givesAccess, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get startsAt =>
      $composableBuilder(column: $table.startsAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get currentPeriodEndsAt =>
      $composableBuilder(column: $table.currentPeriodEndsAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get endsAt =>
      $composableBuilder(column: $table.endsAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get trialing =>
      $composableBuilder(column: $table.trialing, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get snapshotAt =>
      $composableBuilder(column: $table.snapshotAt, builder: (column) => ColumnOrderings(column));
}

class $$RcSubscriptionsTableAnnotationComposer extends Composer<_$AppDatabase, $RcSubscriptionsTable> {
  $$RcSubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get appUserId => $composableBuilder(column: $table.appUserId, builder: (column) => column);

  GeneratedColumn<String> get storeSubscriptionId =>
      $composableBuilder(column: $table.storeSubscriptionId, builder: (column) => column);

  GeneratedColumn<String> get productId => $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get store => $composableBuilder(column: $table.store, builder: (column) => column);

  GeneratedColumn<String> get status => $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get autoRenewalStatus =>
      $composableBuilder(column: $table.autoRenewalStatus, builder: (column) => column);

  GeneratedColumn<bool> get givesAccess => $composableBuilder(column: $table.givesAccess, builder: (column) => column);

  GeneratedColumn<int> get startsAt => $composableBuilder(column: $table.startsAt, builder: (column) => column);

  GeneratedColumn<int> get currentPeriodEndsAt =>
      $composableBuilder(column: $table.currentPeriodEndsAt, builder: (column) => column);

  GeneratedColumn<int> get endsAt => $composableBuilder(column: $table.endsAt, builder: (column) => column);

  GeneratedColumn<bool> get trialing => $composableBuilder(column: $table.trialing, builder: (column) => column);

  GeneratedColumn<int> get snapshotAt => $composableBuilder(column: $table.snapshotAt, builder: (column) => column);
}

class $$RcSubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcSubscriptionsTable,
          RcSubscription,
          $$RcSubscriptionsTableFilterComposer,
          $$RcSubscriptionsTableOrderingComposer,
          $$RcSubscriptionsTableAnnotationComposer,
          $$RcSubscriptionsTableCreateCompanionBuilder,
          $$RcSubscriptionsTableUpdateCompanionBuilder,
          (RcSubscription, BaseReferences<_$AppDatabase, $RcSubscriptionsTable, RcSubscription>),
          RcSubscription,
          PrefetchHooks Function()
        > {
  $$RcSubscriptionsTableTableManager(_$AppDatabase db, $RcSubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcSubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcSubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcSubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> appUserId = const Value.absent(),
                Value<String?> storeSubscriptionId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> store = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> autoRenewalStatus = const Value.absent(),
                Value<bool?> givesAccess = const Value.absent(),
                Value<int> startsAt = const Value.absent(),
                Value<int?> currentPeriodEndsAt = const Value.absent(),
                Value<int?> endsAt = const Value.absent(),
                Value<bool> trialing = const Value.absent(),
                Value<int> snapshotAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcSubscriptionsCompanion(
                project: project,
                id: id,
                appUserId: appUserId,
                storeSubscriptionId: storeSubscriptionId,
                productId: productId,
                store: store,
                status: status,
                autoRenewalStatus: autoRenewalStatus,
                givesAccess: givesAccess,
                startsAt: startsAt,
                currentPeriodEndsAt: currentPeriodEndsAt,
                endsAt: endsAt,
                trialing: trialing,
                snapshotAt: snapshotAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String id,
                required String appUserId,
                Value<String?> storeSubscriptionId = const Value.absent(),
                required String productId,
                required String store,
                required String status,
                Value<String?> autoRenewalStatus = const Value.absent(),
                Value<bool?> givesAccess = const Value.absent(),
                required int startsAt,
                Value<int?> currentPeriodEndsAt = const Value.absent(),
                Value<int?> endsAt = const Value.absent(),
                Value<bool> trialing = const Value.absent(),
                required int snapshotAt,
                Value<int> rowid = const Value.absent(),
              }) => RcSubscriptionsCompanion.insert(
                project: project,
                id: id,
                appUserId: appUserId,
                storeSubscriptionId: storeSubscriptionId,
                productId: productId,
                store: store,
                status: status,
                autoRenewalStatus: autoRenewalStatus,
                givesAccess: givesAccess,
                startsAt: startsAt,
                currentPeriodEndsAt: currentPeriodEndsAt,
                endsAt: endsAt,
                trialing: trialing,
                snapshotAt: snapshotAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcSubscriptionsTable, RcSubscription>(table),
                  BaseReferences<_$AppDatabase, $RcSubscriptionsTable, RcSubscription>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcSubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcSubscriptionsTable,
      RcSubscription,
      $$RcSubscriptionsTableFilterComposer,
      $$RcSubscriptionsTableOrderingComposer,
      $$RcSubscriptionsTableAnnotationComposer,
      $$RcSubscriptionsTableCreateCompanionBuilder,
      $$RcSubscriptionsTableUpdateCompanionBuilder,
      (RcSubscription, BaseReferences<_$AppDatabase, $RcSubscriptionsTable, RcSubscription>),
      RcSubscription,
      PrefetchHooks Function()
    >;
typedef $$RcLifecycleEventsTableCreateCompanionBuilder = RcLifecycleEventsCompanion Function({
  Value<int> rowId,
  required String project,
  required String appUserId,
  required String type,
  required int at,
  Value<String?> subscriptionId,
  Value<String?> productId,
  Value<String?> newProductId,
  Value<String?> cancelReason,
  Value<String?> expirationReason,
});
typedef $$RcLifecycleEventsTableUpdateCompanionBuilder = RcLifecycleEventsCompanion Function({
  Value<int> rowId,
  Value<String> project,
  Value<String> appUserId,
  Value<String> type,
  Value<int> at,
  Value<String?> subscriptionId,
  Value<String?> productId,
  Value<String?> newProductId,
  Value<String?> cancelReason,
  Value<String?> expirationReason,
});

class $$RcLifecycleEventsTableFilterComposer extends Composer<_$AppDatabase, $RcLifecycleEventsTable> {
  $$RcLifecycleEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get rowId => $composableBuilder(column: $table.rowId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get subscriptionId =>
      $composableBuilder(column: $table.subscriptionId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get newProductId =>
      $composableBuilder(column: $table.newProductId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cancelReason =>
      $composableBuilder(column: $table.cancelReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get expirationReason =>
      $composableBuilder(column: $table.expirationReason, builder: (column) => ColumnFilters(column));
}

class $$RcLifecycleEventsTableOrderingComposer extends Composer<_$AppDatabase, $RcLifecycleEventsTable> {
  $$RcLifecycleEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get rowId =>
      $composableBuilder(column: $table.rowId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get at => $composableBuilder(column: $table.at, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get subscriptionId =>
      $composableBuilder(column: $table.subscriptionId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get productId =>
      $composableBuilder(column: $table.productId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get newProductId =>
      $composableBuilder(column: $table.newProductId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cancelReason =>
      $composableBuilder(column: $table.cancelReason, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get expirationReason =>
      $composableBuilder(column: $table.expirationReason, builder: (column) => ColumnOrderings(column));
}

class $$RcLifecycleEventsTableAnnotationComposer extends Composer<_$AppDatabase, $RcLifecycleEventsTable> {
  $$RcLifecycleEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get rowId => $composableBuilder(column: $table.rowId, builder: (column) => column);

  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get appUserId => $composableBuilder(column: $table.appUserId, builder: (column) => column);

  GeneratedColumn<String> get type => $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get at => $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get subscriptionId =>
      $composableBuilder(column: $table.subscriptionId, builder: (column) => column);

  GeneratedColumn<String> get productId => $composableBuilder(column: $table.productId, builder: (column) => column);

  GeneratedColumn<String> get newProductId =>
      $composableBuilder(column: $table.newProductId, builder: (column) => column);

  GeneratedColumn<String> get cancelReason =>
      $composableBuilder(column: $table.cancelReason, builder: (column) => column);

  GeneratedColumn<String> get expirationReason =>
      $composableBuilder(column: $table.expirationReason, builder: (column) => column);
}

class $$RcLifecycleEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcLifecycleEventsTable,
          RcLifecycleEvent,
          $$RcLifecycleEventsTableFilterComposer,
          $$RcLifecycleEventsTableOrderingComposer,
          $$RcLifecycleEventsTableAnnotationComposer,
          $$RcLifecycleEventsTableCreateCompanionBuilder,
          $$RcLifecycleEventsTableUpdateCompanionBuilder,
          (RcLifecycleEvent, BaseReferences<_$AppDatabase, $RcLifecycleEventsTable, RcLifecycleEvent>),
          RcLifecycleEvent,
          PrefetchHooks Function()
        > {
  $$RcLifecycleEventsTableTableManager(_$AppDatabase db, $RcLifecycleEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcLifecycleEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcLifecycleEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcLifecycleEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                Value<String> project = const Value.absent(),
                Value<String> appUserId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String?> subscriptionId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> newProductId = const Value.absent(),
                Value<String?> cancelReason = const Value.absent(),
                Value<String?> expirationReason = const Value.absent(),
              }) => RcLifecycleEventsCompanion(
                rowId: rowId,
                project: project,
                appUserId: appUserId,
                type: type,
                at: at,
                subscriptionId: subscriptionId,
                productId: productId,
                newProductId: newProductId,
                cancelReason: cancelReason,
                expirationReason: expirationReason,
              ),
          createCompanionCallback:
              ({
                Value<int> rowId = const Value.absent(),
                required String project,
                required String appUserId,
                required String type,
                required int at,
                Value<String?> subscriptionId = const Value.absent(),
                Value<String?> productId = const Value.absent(),
                Value<String?> newProductId = const Value.absent(),
                Value<String?> cancelReason = const Value.absent(),
                Value<String?> expirationReason = const Value.absent(),
              }) => RcLifecycleEventsCompanion.insert(
                rowId: rowId,
                project: project,
                appUserId: appUserId,
                type: type,
                at: at,
                subscriptionId: subscriptionId,
                productId: productId,
                newProductId: newProductId,
                cancelReason: cancelReason,
                expirationReason: expirationReason,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcLifecycleEventsTable, RcLifecycleEvent>(table),
                  BaseReferences<_$AppDatabase, $RcLifecycleEventsTable, RcLifecycleEvent>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcLifecycleEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcLifecycleEventsTable,
      RcLifecycleEvent,
      $$RcLifecycleEventsTableFilterComposer,
      $$RcLifecycleEventsTableOrderingComposer,
      $$RcLifecycleEventsTableAnnotationComposer,
      $$RcLifecycleEventsTableCreateCompanionBuilder,
      $$RcLifecycleEventsTableUpdateCompanionBuilder,
      (RcLifecycleEvent, BaseReferences<_$AppDatabase, $RcLifecycleEventsTable, RcLifecycleEvent>),
      RcLifecycleEvent,
      PrefetchHooks Function()
    >;
typedef $$RcCustomerUsageTableCreateCompanionBuilder = RcCustomerUsageCompanion Function({
  required String project,
  required String appUserId,
  Value<int?> lastSeenAt,
  Value<String?> country,
  Value<String?> appVersion,
  Value<String?> platform,
  Value<String?> platformVersion,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$RcCustomerUsageTableUpdateCompanionBuilder = RcCustomerUsageCompanion Function({
  Value<String> project,
  Value<String> appUserId,
  Value<int?> lastSeenAt,
  Value<String?> country,
  Value<String?> appVersion,
  Value<String?> platform,
  Value<String?> platformVersion,
  Value<int> fetchedAt,
  Value<int> rowid,
});

class $$RcCustomerUsageTableFilterComposer extends Composer<_$AppDatabase, $RcCustomerUsageTable> {
  $$RcCustomerUsageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastSeenAt =>
      $composableBuilder(column: $table.lastSeenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appVersion =>
      $composableBuilder(column: $table.appVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platformVersion =>
      $composableBuilder(column: $table.platformVersion, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$RcCustomerUsageTableOrderingComposer extends Composer<_$AppDatabase, $RcCustomerUsageTable> {
  $$RcCustomerUsageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get project =>
      $composableBuilder(column: $table.project, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appUserId =>
      $composableBuilder(column: $table.appUserId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastSeenAt =>
      $composableBuilder(column: $table.lastSeenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appVersion =>
      $composableBuilder(column: $table.appVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platformVersion =>
      $composableBuilder(column: $table.platformVersion, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$RcCustomerUsageTableAnnotationComposer extends Composer<_$AppDatabase, $RcCustomerUsageTable> {
  $$RcCustomerUsageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get project => $composableBuilder(column: $table.project, builder: (column) => column);

  GeneratedColumn<String> get appUserId => $composableBuilder(column: $table.appUserId, builder: (column) => column);

  GeneratedColumn<int> get lastSeenAt => $composableBuilder(column: $table.lastSeenAt, builder: (column) => column);

  GeneratedColumn<String> get country => $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get appVersion => $composableBuilder(column: $table.appVersion, builder: (column) => column);

  GeneratedColumn<String> get platform => $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get platformVersion =>
      $composableBuilder(column: $table.platformVersion, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$RcCustomerUsageTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RcCustomerUsageTable,
          RcCustomerUsageRow,
          $$RcCustomerUsageTableFilterComposer,
          $$RcCustomerUsageTableOrderingComposer,
          $$RcCustomerUsageTableAnnotationComposer,
          $$RcCustomerUsageTableCreateCompanionBuilder,
          $$RcCustomerUsageTableUpdateCompanionBuilder,
          (RcCustomerUsageRow, BaseReferences<_$AppDatabase, $RcCustomerUsageTable, RcCustomerUsageRow>),
          RcCustomerUsageRow,
          PrefetchHooks Function()
        > {
  $$RcCustomerUsageTableTableManager(_$AppDatabase db, $RcCustomerUsageTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$RcCustomerUsageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$RcCustomerUsageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$RcCustomerUsageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> project = const Value.absent(),
                Value<String> appUserId = const Value.absent(),
                Value<int?> lastSeenAt = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> appVersion = const Value.absent(),
                Value<String?> platform = const Value.absent(),
                Value<String?> platformVersion = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RcCustomerUsageCompanion(
                project: project,
                appUserId: appUserId,
                lastSeenAt: lastSeenAt,
                country: country,
                appVersion: appVersion,
                platform: platform,
                platformVersion: platformVersion,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String project,
                required String appUserId,
                Value<int?> lastSeenAt = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> appVersion = const Value.absent(),
                Value<String?> platform = const Value.absent(),
                Value<String?> platformVersion = const Value.absent(),
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => RcCustomerUsageCompanion.insert(
                project: project,
                appUserId: appUserId,
                lastSeenAt: lastSeenAt,
                country: country,
                appVersion: appVersion,
                platform: platform,
                platformVersion: platformVersion,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RcCustomerUsageTable, RcCustomerUsageRow>(table),
                  BaseReferences<_$AppDatabase, $RcCustomerUsageTable, RcCustomerUsageRow>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RcCustomerUsageTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RcCustomerUsageTable,
      RcCustomerUsageRow,
      $$RcCustomerUsageTableFilterComposer,
      $$RcCustomerUsageTableOrderingComposer,
      $$RcCustomerUsageTableAnnotationComposer,
      $$RcCustomerUsageTableCreateCompanionBuilder,
      $$RcCustomerUsageTableUpdateCompanionBuilder,
      (RcCustomerUsageRow, BaseReferences<_$AppDatabase, $RcCustomerUsageTable, RcCustomerUsageRow>),
      RcCustomerUsageRow,
      PrefetchHooks Function()
    >;
typedef $$AdmobDailyTableCreateCompanionBuilder = AdmobDailyCompanion Function({
  required String publisher,
  required String appId,
  required String platform,
  required String date,
  Value<int?> earningsMicros,
  required String currency,
  Value<int?> impressions,
  Value<int?> requests,
  Value<int?> matched,
  Value<int?> clicks,
  Value<bool> provisional,
  required int fetchedAt,
  Value<int> rowid,
});
typedef $$AdmobDailyTableUpdateCompanionBuilder = AdmobDailyCompanion Function({
  Value<String> publisher,
  Value<String> appId,
  Value<String> platform,
  Value<String> date,
  Value<int?> earningsMicros,
  Value<String> currency,
  Value<int?> impressions,
  Value<int?> requests,
  Value<int?> matched,
  Value<int?> clicks,
  Value<bool> provisional,
  Value<int> fetchedAt,
  Value<int> rowid,
});

class $$AdmobDailyTableFilterComposer extends Composer<_$AppDatabase, $AdmobDailyTable> {
  $$AdmobDailyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appId =>
      $composableBuilder(column: $table.appId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get earningsMicros =>
      $composableBuilder(column: $table.earningsMicros, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get requests =>
      $composableBuilder(column: $table.requests, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get matched =>
      $composableBuilder(column: $table.matched, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get provisional =>
      $composableBuilder(column: $table.provisional, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnFilters(column));
}

class $$AdmobDailyTableOrderingComposer extends Composer<_$AppDatabase, $AdmobDailyTable> {
  $$AdmobDailyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appId =>
      $composableBuilder(column: $table.appId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get earningsMicros =>
      $composableBuilder(column: $table.earningsMicros, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get impressions =>
      $composableBuilder(column: $table.impressions, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get requests =>
      $composableBuilder(column: $table.requests, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get matched =>
      $composableBuilder(column: $table.matched, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get clicks =>
      $composableBuilder(column: $table.clicks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get provisional =>
      $composableBuilder(column: $table.provisional, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => ColumnOrderings(column));
}

class $$AdmobDailyTableAnnotationComposer extends Composer<_$AppDatabase, $AdmobDailyTable> {
  $$AdmobDailyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publisher => $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get appId => $composableBuilder(column: $table.appId, builder: (column) => column);

  GeneratedColumn<String> get platform => $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<String> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get earningsMicros =>
      $composableBuilder(column: $table.earningsMicros, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get impressions => $composableBuilder(column: $table.impressions, builder: (column) => column);

  GeneratedColumn<int> get requests => $composableBuilder(column: $table.requests, builder: (column) => column);

  GeneratedColumn<int> get matched => $composableBuilder(column: $table.matched, builder: (column) => column);

  GeneratedColumn<int> get clicks => $composableBuilder(column: $table.clicks, builder: (column) => column);

  GeneratedColumn<bool> get provisional => $composableBuilder(column: $table.provisional, builder: (column) => column);

  GeneratedColumn<int> get fetchedAt => $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$AdmobDailyTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdmobDailyTable,
          AdmobDailyData,
          $$AdmobDailyTableFilterComposer,
          $$AdmobDailyTableOrderingComposer,
          $$AdmobDailyTableAnnotationComposer,
          $$AdmobDailyTableCreateCompanionBuilder,
          $$AdmobDailyTableUpdateCompanionBuilder,
          (AdmobDailyData, BaseReferences<_$AppDatabase, $AdmobDailyTable, AdmobDailyData>),
          AdmobDailyData,
          PrefetchHooks Function()
        > {
  $$AdmobDailyTableTableManager(_$AppDatabase db, $AdmobDailyTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AdmobDailyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AdmobDailyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AdmobDailyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publisher = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int?> earningsMicros = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int?> impressions = const Value.absent(),
                Value<int?> requests = const Value.absent(),
                Value<int?> matched = const Value.absent(),
                Value<int?> clicks = const Value.absent(),
                Value<bool> provisional = const Value.absent(),
                Value<int> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdmobDailyCompanion(
                publisher: publisher,
                appId: appId,
                platform: platform,
                date: date,
                earningsMicros: earningsMicros,
                currency: currency,
                impressions: impressions,
                requests: requests,
                matched: matched,
                clicks: clicks,
                provisional: provisional,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publisher,
                required String appId,
                required String platform,
                required String date,
                Value<int?> earningsMicros = const Value.absent(),
                required String currency,
                Value<int?> impressions = const Value.absent(),
                Value<int?> requests = const Value.absent(),
                Value<int?> matched = const Value.absent(),
                Value<int?> clicks = const Value.absent(),
                Value<bool> provisional = const Value.absent(),
                required int fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => AdmobDailyCompanion.insert(
                publisher: publisher,
                appId: appId,
                platform: platform,
                date: date,
                earningsMicros: earningsMicros,
                currency: currency,
                impressions: impressions,
                requests: requests,
                matched: matched,
                clicks: clicks,
                provisional: provisional,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdmobDailyTable, AdmobDailyData>(table),
                  BaseReferences<_$AppDatabase, $AdmobDailyTable, AdmobDailyData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdmobDailyTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdmobDailyTable,
      AdmobDailyData,
      $$AdmobDailyTableFilterComposer,
      $$AdmobDailyTableOrderingComposer,
      $$AdmobDailyTableAnnotationComposer,
      $$AdmobDailyTableCreateCompanionBuilder,
      $$AdmobDailyTableUpdateCompanionBuilder,
      (AdmobDailyData, BaseReferences<_$AppDatabase, $AdmobDailyTable, AdmobDailyData>),
      AdmobDailyData,
      PrefetchHooks Function()
    >;
typedef $$AdmobCoverageTableCreateCompanionBuilder = AdmobCoverageCompanion Function({
  required String publisher,
  required String date,
  Value<bool> provisional,
  Value<int> rowid,
});
typedef $$AdmobCoverageTableUpdateCompanionBuilder = AdmobCoverageCompanion Function({
  Value<String> publisher,
  Value<String> date,
  Value<bool> provisional,
  Value<int> rowid,
});

class $$AdmobCoverageTableFilterComposer extends Composer<_$AppDatabase, $AdmobCoverageTable> {
  $$AdmobCoverageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get date => $composableBuilder(column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get provisional =>
      $composableBuilder(column: $table.provisional, builder: (column) => ColumnFilters(column));
}

class $$AdmobCoverageTableOrderingComposer extends Composer<_$AppDatabase, $AdmobCoverageTable> {
  $$AdmobCoverageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get provisional =>
      $composableBuilder(column: $table.provisional, builder: (column) => ColumnOrderings(column));
}

class $$AdmobCoverageTableAnnotationComposer extends Composer<_$AppDatabase, $AdmobCoverageTable> {
  $$AdmobCoverageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publisher => $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get date => $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get provisional => $composableBuilder(column: $table.provisional, builder: (column) => column);
}

class $$AdmobCoverageTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdmobCoverageTable,
          AdmobCoverageData,
          $$AdmobCoverageTableFilterComposer,
          $$AdmobCoverageTableOrderingComposer,
          $$AdmobCoverageTableAnnotationComposer,
          $$AdmobCoverageTableCreateCompanionBuilder,
          $$AdmobCoverageTableUpdateCompanionBuilder,
          (AdmobCoverageData, BaseReferences<_$AppDatabase, $AdmobCoverageTable, AdmobCoverageData>),
          AdmobCoverageData,
          PrefetchHooks Function()
        > {
  $$AdmobCoverageTableTableManager(_$AppDatabase db, $AdmobCoverageTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AdmobCoverageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AdmobCoverageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AdmobCoverageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> publisher = const Value.absent(),
            Value<String> date = const Value.absent(),
            Value<bool> provisional = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AdmobCoverageCompanion(publisher: publisher, date: date, provisional: provisional, rowid: rowid),
          createCompanionCallback: ({
            required String publisher,
            required String date,
            Value<bool> provisional = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AdmobCoverageCompanion.insert(publisher: publisher, date: date, provisional: provisional, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdmobCoverageTable, AdmobCoverageData>(table),
                  BaseReferences<_$AppDatabase, $AdmobCoverageTable, AdmobCoverageData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdmobCoverageTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdmobCoverageTable,
      AdmobCoverageData,
      $$AdmobCoverageTableFilterComposer,
      $$AdmobCoverageTableOrderingComposer,
      $$AdmobCoverageTableAnnotationComposer,
      $$AdmobCoverageTableCreateCompanionBuilder,
      $$AdmobCoverageTableUpdateCompanionBuilder,
      (AdmobCoverageData, BaseReferences<_$AppDatabase, $AdmobCoverageTable, AdmobCoverageData>),
      AdmobCoverageData,
      PrefetchHooks Function()
    >;
typedef $$AdmobAppsTableCreateCompanionBuilder = AdmobAppsCompanion Function({
  required String publisher,
  required String appId,
  required String name,
  required String platform,
  Value<bool> selected,
  Value<bool> acknowledged,
  Value<int> rowid,
});
typedef $$AdmobAppsTableUpdateCompanionBuilder = AdmobAppsCompanion Function({
  Value<String> publisher,
  Value<String> appId,
  Value<String> name,
  Value<String> platform,
  Value<bool> selected,
  Value<bool> acknowledged,
  Value<int> rowid,
});

class $$AdmobAppsTableFilterComposer extends Composer<_$AppDatabase, $AdmobAppsTable> {
  $$AdmobAppsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get appId =>
      $composableBuilder(column: $table.appId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get selected =>
      $composableBuilder(column: $table.selected, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get acknowledged =>
      $composableBuilder(column: $table.acknowledged, builder: (column) => ColumnFilters(column));
}

class $$AdmobAppsTableOrderingComposer extends Composer<_$AppDatabase, $AdmobAppsTable> {
  $$AdmobAppsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get appId =>
      $composableBuilder(column: $table.appId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get platform =>
      $composableBuilder(column: $table.platform, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get selected =>
      $composableBuilder(column: $table.selected, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get acknowledged =>
      $composableBuilder(column: $table.acknowledged, builder: (column) => ColumnOrderings(column));
}

class $$AdmobAppsTableAnnotationComposer extends Composer<_$AppDatabase, $AdmobAppsTable> {
  $$AdmobAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publisher => $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get appId => $composableBuilder(column: $table.appId, builder: (column) => column);

  GeneratedColumn<String> get name => $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get platform => $composableBuilder(column: $table.platform, builder: (column) => column);

  GeneratedColumn<bool> get selected => $composableBuilder(column: $table.selected, builder: (column) => column);

  GeneratedColumn<bool> get acknowledged =>
      $composableBuilder(column: $table.acknowledged, builder: (column) => column);
}

class $$AdmobAppsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdmobAppsTable,
          AdmobApp,
          $$AdmobAppsTableFilterComposer,
          $$AdmobAppsTableOrderingComposer,
          $$AdmobAppsTableAnnotationComposer,
          $$AdmobAppsTableCreateCompanionBuilder,
          $$AdmobAppsTableUpdateCompanionBuilder,
          (AdmobApp, BaseReferences<_$AppDatabase, $AdmobAppsTable, AdmobApp>),
          AdmobApp,
          PrefetchHooks Function()
        > {
  $$AdmobAppsTableTableManager(_$AppDatabase db, $AdmobAppsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AdmobAppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AdmobAppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AdmobAppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publisher = const Value.absent(),
                Value<String> appId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> platform = const Value.absent(),
                Value<bool> selected = const Value.absent(),
                Value<bool> acknowledged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdmobAppsCompanion(
                publisher: publisher,
                appId: appId,
                name: name,
                platform: platform,
                selected: selected,
                acknowledged: acknowledged,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publisher,
                required String appId,
                required String name,
                required String platform,
                Value<bool> selected = const Value.absent(),
                Value<bool> acknowledged = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdmobAppsCompanion.insert(
                publisher: publisher,
                appId: appId,
                name: name,
                platform: platform,
                selected: selected,
                acknowledged: acknowledged,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdmobAppsTable, AdmobApp>(table),
                  BaseReferences<_$AppDatabase, $AdmobAppsTable, AdmobApp>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdmobAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdmobAppsTable,
      AdmobApp,
      $$AdmobAppsTableFilterComposer,
      $$AdmobAppsTableOrderingComposer,
      $$AdmobAppsTableAnnotationComposer,
      $$AdmobAppsTableCreateCompanionBuilder,
      $$AdmobAppsTableUpdateCompanionBuilder,
      (AdmobApp, BaseReferences<_$AppDatabase, $AdmobAppsTable, AdmobApp>),
      AdmobApp,
      PrefetchHooks Function()
    >;
typedef $$AdmobSyncStateTableCreateCompanionBuilder = AdmobSyncStateCompanion Function({
  required String publisher,
  Value<String?> backfillCursor,
  Value<bool> backfillDone,
  Value<String?> oldestData,
  Value<String?> lastCompleteDay,
  Value<String?> timezone,
  Value<String?> currency,
  Value<int?> lastOk,
  Value<String?> lastError,
  Value<int?> lastErrorAt,
  Value<int> rowid,
});
typedef $$AdmobSyncStateTableUpdateCompanionBuilder = AdmobSyncStateCompanion Function({
  Value<String> publisher,
  Value<String?> backfillCursor,
  Value<bool> backfillDone,
  Value<String?> oldestData,
  Value<String?> lastCompleteDay,
  Value<String?> timezone,
  Value<String?> currency,
  Value<int?> lastOk,
  Value<String?> lastError,
  Value<int?> lastErrorAt,
  Value<int> rowid,
});

class $$AdmobSyncStateTableFilterComposer extends Composer<_$AppDatabase, $AdmobSyncStateTable> {
  $$AdmobSyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backfillCursor =>
      $composableBuilder(column: $table.backfillCursor, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get backfillDone =>
      $composableBuilder(column: $table.backfillDone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get oldestData =>
      $composableBuilder(column: $table.oldestData, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastCompleteDay =>
      $composableBuilder(column: $table.lastCompleteDay, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastOk =>
      $composableBuilder(column: $table.lastOk, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastErrorAt =>
      $composableBuilder(column: $table.lastErrorAt, builder: (column) => ColumnFilters(column));
}

class $$AdmobSyncStateTableOrderingComposer extends Composer<_$AppDatabase, $AdmobSyncStateTable> {
  $$AdmobSyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publisher =>
      $composableBuilder(column: $table.publisher, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backfillCursor =>
      $composableBuilder(column: $table.backfillCursor, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get backfillDone =>
      $composableBuilder(column: $table.backfillDone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get oldestData =>
      $composableBuilder(column: $table.oldestData, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastCompleteDay =>
      $composableBuilder(column: $table.lastCompleteDay, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastOk =>
      $composableBuilder(column: $table.lastOk, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastErrorAt =>
      $composableBuilder(column: $table.lastErrorAt, builder: (column) => ColumnOrderings(column));
}

class $$AdmobSyncStateTableAnnotationComposer extends Composer<_$AppDatabase, $AdmobSyncStateTable> {
  $$AdmobSyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publisher => $composableBuilder(column: $table.publisher, builder: (column) => column);

  GeneratedColumn<String> get backfillCursor =>
      $composableBuilder(column: $table.backfillCursor, builder: (column) => column);

  GeneratedColumn<bool> get backfillDone =>
      $composableBuilder(column: $table.backfillDone, builder: (column) => column);

  GeneratedColumn<String> get oldestData => $composableBuilder(column: $table.oldestData, builder: (column) => column);

  GeneratedColumn<String> get lastCompleteDay =>
      $composableBuilder(column: $table.lastCompleteDay, builder: (column) => column);

  GeneratedColumn<String> get timezone => $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get currency => $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get lastOk => $composableBuilder(column: $table.lastOk, builder: (column) => column);

  GeneratedColumn<String> get lastError => $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get lastErrorAt => $composableBuilder(column: $table.lastErrorAt, builder: (column) => column);
}

class $$AdmobSyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AdmobSyncStateTable,
          AdmobSyncStateData,
          $$AdmobSyncStateTableFilterComposer,
          $$AdmobSyncStateTableOrderingComposer,
          $$AdmobSyncStateTableAnnotationComposer,
          $$AdmobSyncStateTableCreateCompanionBuilder,
          $$AdmobSyncStateTableUpdateCompanionBuilder,
          (AdmobSyncStateData, BaseReferences<_$AppDatabase, $AdmobSyncStateTable, AdmobSyncStateData>),
          AdmobSyncStateData,
          PrefetchHooks Function()
        > {
  $$AdmobSyncStateTableTableManager(_$AppDatabase db, $AdmobSyncStateTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$AdmobSyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$AdmobSyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$AdmobSyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> publisher = const Value.absent(),
                Value<String?> backfillCursor = const Value.absent(),
                Value<bool> backfillDone = const Value.absent(),
                Value<String?> oldestData = const Value.absent(),
                Value<String?> lastCompleteDay = const Value.absent(),
                Value<String?> timezone = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<int?> lastOk = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> lastErrorAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdmobSyncStateCompanion(
                publisher: publisher,
                backfillCursor: backfillCursor,
                backfillDone: backfillDone,
                oldestData: oldestData,
                lastCompleteDay: lastCompleteDay,
                timezone: timezone,
                currency: currency,
                lastOk: lastOk,
                lastError: lastError,
                lastErrorAt: lastErrorAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String publisher,
                Value<String?> backfillCursor = const Value.absent(),
                Value<bool> backfillDone = const Value.absent(),
                Value<String?> oldestData = const Value.absent(),
                Value<String?> lastCompleteDay = const Value.absent(),
                Value<String?> timezone = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<int?> lastOk = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int?> lastErrorAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AdmobSyncStateCompanion.insert(
                publisher: publisher,
                backfillCursor: backfillCursor,
                backfillDone: backfillDone,
                oldestData: oldestData,
                lastCompleteDay: lastCompleteDay,
                timezone: timezone,
                currency: currency,
                lastOk: lastOk,
                lastError: lastError,
                lastErrorAt: lastErrorAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AdmobSyncStateTable, AdmobSyncStateData>(table),
                  BaseReferences<_$AppDatabase, $AdmobSyncStateTable, AdmobSyncStateData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AdmobSyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AdmobSyncStateTable,
      AdmobSyncStateData,
      $$AdmobSyncStateTableFilterComposer,
      $$AdmobSyncStateTableOrderingComposer,
      $$AdmobSyncStateTableAnnotationComposer,
      $$AdmobSyncStateTableCreateCompanionBuilder,
      $$AdmobSyncStateTableUpdateCompanionBuilder,
      (AdmobSyncStateData, BaseReferences<_$AppDatabase, $AdmobSyncStateTable, AdmobSyncStateData>),
      AdmobSyncStateData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SettingsTableOrderingComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SettingsTableAnnotationComposer extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value => $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RcProjectsTableTableManager get rcProjects => $$RcProjectsTableTableManager(_db, _db.rcProjects);
  $$RcChartPointsTableTableManager get rcChartPoints => $$RcChartPointsTableTableManager(_db, _db.rcChartPoints);
  $$RcChartFetchesTableTableManager get rcChartFetches => $$RcChartFetchesTableTableManager(_db, _db.rcChartFetches);
  $$RcOverviewTableTableManager get rcOverview => $$RcOverviewTableTableManager(_db, _db.rcOverview);
  $$RcTodayTableTableManager get rcToday => $$RcTodayTableTableManager(_db, _db.rcToday);
  $$RcChartOptionsTableTableManager get rcChartOptions => $$RcChartOptionsTableTableManager(_db, _db.rcChartOptions);
  $$RcTransactionsTableTableManager get rcTransactions => $$RcTransactionsTableTableManager(_db, _db.rcTransactions);
  $$RcTxDetailsTableTableManager get rcTxDetails => $$RcTxDetailsTableTableManager(_db, _db.rcTxDetails);
  $$RcSyncStateTableTableManager get rcSyncState => $$RcSyncStateTableTableManager(_db, _db.rcSyncState);
  $$RcPayersTableTableManager get rcPayers => $$RcPayersTableTableManager(_db, _db.rcPayers);
  $$RcPayerDetailsTableTableManager get rcPayerDetails => $$RcPayerDetailsTableTableManager(_db, _db.rcPayerDetails);
  $$RcAudienceStateTableTableManager get rcAudienceState =>
      $$RcAudienceStateTableTableManager(_db, _db.rcAudienceState);
  $$RcCustomersTableTableManager get rcCustomers => $$RcCustomersTableTableManager(_db, _db.rcCustomers);
  $$RcSubscriptionsTableTableManager get rcSubscriptions =>
      $$RcSubscriptionsTableTableManager(_db, _db.rcSubscriptions);
  $$RcLifecycleEventsTableTableManager get rcLifecycleEvents =>
      $$RcLifecycleEventsTableTableManager(_db, _db.rcLifecycleEvents);
  $$RcCustomerUsageTableTableManager get rcCustomerUsage =>
      $$RcCustomerUsageTableTableManager(_db, _db.rcCustomerUsage);
  $$AdmobDailyTableTableManager get admobDaily => $$AdmobDailyTableTableManager(_db, _db.admobDaily);
  $$AdmobCoverageTableTableManager get admobCoverage => $$AdmobCoverageTableTableManager(_db, _db.admobCoverage);
  $$AdmobAppsTableTableManager get admobApps => $$AdmobAppsTableTableManager(_db, _db.admobApps);
  $$AdmobSyncStateTableTableManager get admobSyncState => $$AdmobSyncStateTableTableManager(_db, _db.admobSyncState);
  $$SettingsTableTableManager get settings => $$SettingsTableTableManager(_db, _db.settings);
}
