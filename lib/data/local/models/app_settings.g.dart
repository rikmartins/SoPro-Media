// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types, experimental_member_use

extension GetAppSettingsCollection on Isar {
  IsarCollection<AppSettings> get settings => this.collection();
}

const AppSettingsSchema = CollectionSchema(
  name: r'AppSettings',
  id: -5633561779022347008,
  properties: {
    r'bufferProfile': PropertySchema(
      id: 0,
      name: r'bufferProfile',
      type: IsarType.byte,
      enumMap: _AppSettingsbufferProfileEnumValueMap,
    ),
    r'directDecoding': PropertySchema(
      id: 1,
      name: r'directDecoding',
      type: IsarType.bool,
    ),
    r'keepDisplayRate': PropertySchema(
      id: 2,
      name: r'keepDisplayRate',
      type: IsarType.bool,
    ),
    r'playerEngine': PropertySchema(
      id: 3,
      name: r'playerEngine',
      type: IsarType.byte,
      enumMap: _AppSettingsplayerEngineEnumValueMap,
    ),
    r'theme': PropertySchema(
      id: 4,
      name: r'theme',
      type: IsarType.byte,
      enumMap: _AppSettingsthemeEnumValueMap,
    ),
    r'vpnWholeDevice': PropertySchema(
      id: 5,
      name: r'vpnWholeDevice',
      type: IsarType.bool,
    ),
  },

  estimateSize: _appSettingsEstimateSize,
  serialize: _appSettingsSerialize,
  deserialize: _appSettingsDeserialize,
  deserializeProp: _appSettingsDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},

  getId: _appSettingsGetId,
  getLinks: _appSettingsGetLinks,
  attach: _appSettingsAttach,
  version: '3.4.1',
);

int _appSettingsEstimateSize(
  AppSettings object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  return bytesCount;
}

void _appSettingsSerialize(
  AppSettings object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeByte(offsets[0], object.bufferProfile.index);
  writer.writeBool(offsets[1], object.directDecoding);
  writer.writeBool(offsets[2], object.keepDisplayRate);
  writer.writeByte(offsets[3], object.playerEngine.index);
  writer.writeByte(offsets[4], object.theme.index);
  writer.writeBool(offsets[5], object.vpnWholeDevice);
}

AppSettings _appSettingsDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = AppSettings();
  object.bufferProfile =
      _AppSettingsbufferProfileValueEnumMap[reader.readByteOrNull(
        offsets[0],
      )] ??
      BufferProfile.fast;
  object.directDecoding = reader.readBool(offsets[1]);
  object.id = id;
  object.keepDisplayRate = reader.readBool(offsets[2]);
  object.playerEngine =
      _AppSettingsplayerEngineValueEnumMap[reader.readByteOrNull(offsets[3])] ??
      PlayerEngine.mpv;
  object.theme =
      _AppSettingsthemeValueEnumMap[reader.readByteOrNull(offsets[4])] ??
      ThemePreference.light;
  object.vpnWholeDevice = reader.readBool(offsets[5]);
  return object;
}

P _appSettingsDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (_AppSettingsbufferProfileValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              BufferProfile.fast)
          as P;
    case 1:
      return (reader.readBool(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (_AppSettingsplayerEngineValueEnumMap[reader.readByteOrNull(
                offset,
              )] ??
              PlayerEngine.mpv)
          as P;
    case 4:
      return (_AppSettingsthemeValueEnumMap[reader.readByteOrNull(offset)] ??
              ThemePreference.light)
          as P;
    case 5:
      return (reader.readBool(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _AppSettingsbufferProfileEnumValueMap = {
  'fast': 0,
  'normal': 1,
  'stable': 2,
};
const _AppSettingsbufferProfileValueEnumMap = {
  0: BufferProfile.fast,
  1: BufferProfile.normal,
  2: BufferProfile.stable,
};
const _AppSettingsplayerEngineEnumValueMap = {
  'mpv': 0,
  'exoplayer': 1,
  'vlc': 2,
};
const _AppSettingsplayerEngineValueEnumMap = {
  0: PlayerEngine.mpv,
  1: PlayerEngine.exoplayer,
  2: PlayerEngine.vlc,
};
const _AppSettingsthemeEnumValueMap = {'light': 0, 'dark': 1, 'system': 2};
const _AppSettingsthemeValueEnumMap = {
  0: ThemePreference.light,
  1: ThemePreference.dark,
  2: ThemePreference.system,
};

Id _appSettingsGetId(AppSettings object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _appSettingsGetLinks(AppSettings object) {
  return [];
}

void _appSettingsAttach(
  IsarCollection<dynamic> col,
  Id id,
  AppSettings object,
) {
  object.id = id;
}

extension AppSettingsQueryWhereSort
    on QueryBuilder<AppSettings, AppSettings, QWhere> {
  QueryBuilder<AppSettings, AppSettings, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension AppSettingsQueryWhere
    on QueryBuilder<AppSettings, AppSettings, QWhereClause> {
  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(lower: id, upper: id));
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idNotEqualTo(
    Id id,
  ) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idGreaterThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idLessThan(
    Id id, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterWhereClause> idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.between(
          lower: lowerId,
          includeLower: includeLower,
          upper: upperId,
          includeUpper: includeUpper,
        ),
      );
    });
  }
}

extension AppSettingsQueryFilter
    on QueryBuilder<AppSettings, AppSettings, QFilterCondition> {
  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bufferProfileEqualTo(BufferProfile value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'bufferProfile', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bufferProfileGreaterThan(BufferProfile value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'bufferProfile',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bufferProfileLessThan(BufferProfile value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'bufferProfile',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  bufferProfileBetween(
    BufferProfile lower,
    BufferProfile upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'bufferProfile',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  directDecodingEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'directDecoding', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idEqualTo(
    Id value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'id', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'id',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'id',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  keepDisplayRateEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'keepDisplayRate', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerEngineEqualTo(PlayerEngine value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'playerEngine', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerEngineGreaterThan(PlayerEngine value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'playerEngine',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerEngineLessThan(PlayerEngine value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'playerEngine',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  playerEngineBetween(
    PlayerEngine lower,
    PlayerEngine upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'playerEngine',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> themeEqualTo(
    ThemePreference value,
  ) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'theme', value: value),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  themeGreaterThan(ThemePreference value, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.greaterThan(
          include: include,
          property: r'theme',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> themeLessThan(
    ThemePreference value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.lessThan(
          include: include,
          property: r'theme',
          value: value,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition> themeBetween(
    ThemePreference lower,
    ThemePreference upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.between(
          property: r'theme',
          lower: lower,
          includeLower: includeLower,
          upper: upper,
          includeUpper: includeUpper,
        ),
      );
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterFilterCondition>
  vpnWholeDeviceEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(
        FilterCondition.equalTo(property: r'vpnWholeDevice', value: value),
      );
    });
  }
}

extension AppSettingsQueryObject
    on QueryBuilder<AppSettings, AppSettings, QFilterCondition> {}

extension AppSettingsQueryLinks
    on QueryBuilder<AppSettings, AppSettings, QFilterCondition> {}

extension AppSettingsQuerySortBy
    on QueryBuilder<AppSettings, AppSettings, QSortBy> {
  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByBufferProfile() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bufferProfile', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByBufferProfileDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bufferProfile', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByDirectDecoding() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directDecoding', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByDirectDecodingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directDecoding', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByKeepDisplayRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepDisplayRate', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByKeepDisplayRateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepDisplayRate', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByPlayerEngine() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerEngine', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByPlayerEngineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerEngine', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByTheme() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theme', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByThemeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theme', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> sortByVpnWholeDevice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vpnWholeDevice', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  sortByVpnWholeDeviceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vpnWholeDevice', Sort.desc);
    });
  }
}

extension AppSettingsQuerySortThenBy
    on QueryBuilder<AppSettings, AppSettings, QSortThenBy> {
  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByBufferProfile() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bufferProfile', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByBufferProfileDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'bufferProfile', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByDirectDecoding() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directDecoding', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByDirectDecodingDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'directDecoding', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByKeepDisplayRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepDisplayRate', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByKeepDisplayRateDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'keepDisplayRate', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByPlayerEngine() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerEngine', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByPlayerEngineDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'playerEngine', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByTheme() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theme', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByThemeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'theme', Sort.desc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy> thenByVpnWholeDevice() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vpnWholeDevice', Sort.asc);
    });
  }

  QueryBuilder<AppSettings, AppSettings, QAfterSortBy>
  thenByVpnWholeDeviceDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'vpnWholeDevice', Sort.desc);
    });
  }
}

extension AppSettingsQueryWhereDistinct
    on QueryBuilder<AppSettings, AppSettings, QDistinct> {
  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByBufferProfile() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'bufferProfile');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByDirectDecoding() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'directDecoding');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct>
  distinctByKeepDisplayRate() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'keepDisplayRate');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByPlayerEngine() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'playerEngine');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByTheme() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'theme');
    });
  }

  QueryBuilder<AppSettings, AppSettings, QDistinct> distinctByVpnWholeDevice() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'vpnWholeDevice');
    });
  }
}

extension AppSettingsQueryProperty
    on QueryBuilder<AppSettings, AppSettings, QQueryProperty> {
  QueryBuilder<AppSettings, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<AppSettings, BufferProfile, QQueryOperations>
  bufferProfileProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'bufferProfile');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> directDecodingProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'directDecoding');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> keepDisplayRateProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'keepDisplayRate');
    });
  }

  QueryBuilder<AppSettings, PlayerEngine, QQueryOperations>
  playerEngineProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'playerEngine');
    });
  }

  QueryBuilder<AppSettings, ThemePreference, QQueryOperations> themeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'theme');
    });
  }

  QueryBuilder<AppSettings, bool, QQueryOperations> vpnWholeDeviceProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'vpnWholeDevice');
    });
  }
}
