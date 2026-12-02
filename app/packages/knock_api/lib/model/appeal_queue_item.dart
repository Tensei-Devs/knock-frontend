//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class AppealQueueItem {
  /// Returns a new [AppealQueueItem] instance.
  AppealQueueItem({
    required this.id,
    required this.estado,
    required this.presentadaEn,
    required this.resueltaEn,
    required this.gravedad,
    required this.mismaPersona,
  });

  String id;

  String estado;

  DateTime presentadaEn;

  DateTime? resueltaEn;

  String? gravedad;

  bool mismaPersona;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AppealQueueItem &&
    other.id == id &&
    other.estado == estado &&
    other.presentadaEn == presentadaEn &&
    other.resueltaEn == resueltaEn &&
    other.gravedad == gravedad &&
    other.mismaPersona == mismaPersona;

  @override
  int get hashCode =>
    (id.hashCode) +
    (estado.hashCode) +
    (presentadaEn.hashCode) +
    (resueltaEn == null ? 0 : resueltaEn!.hashCode) +
    (gravedad == null ? 0 : gravedad!.hashCode) +
    (mismaPersona.hashCode);

  @override
  String toString() => 'AppealQueueItem[id=$id, estado=$estado, presentadaEn=$presentadaEn, resueltaEn=$resueltaEn, gravedad=$gravedad, mismaPersona=$mismaPersona]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'estado'] = this.estado;
      json[r'presentadaEn'] = this.presentadaEn.toUtc().toIso8601String();
    if (this.resueltaEn != null) {
      json[r'resueltaEn'] = this.resueltaEn!.toUtc().toIso8601String();
    } else {
      json[r'resueltaEn'] = null;
    }
    if (this.gravedad != null) {
      json[r'gravedad'] = this.gravedad;
    } else {
      json[r'gravedad'] = null;
    }
      json[r'mismaPersona'] = this.mismaPersona;
    return json;
  }

  /// Returns a new [AppealQueueItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static AppealQueueItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "AppealQueueItem[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "AppealQueueItem[id]" has a null value in JSON.');
        assert(json.containsKey(r'estado'), 'Required key "AppealQueueItem[estado]" is missing from JSON.');
        assert(json[r'estado'] != null, 'Required key "AppealQueueItem[estado]" has a null value in JSON.');
        assert(json.containsKey(r'presentadaEn'), 'Required key "AppealQueueItem[presentadaEn]" is missing from JSON.');
        assert(json[r'presentadaEn'] != null, 'Required key "AppealQueueItem[presentadaEn]" has a null value in JSON.');
        assert(json.containsKey(r'resueltaEn'), 'Required key "AppealQueueItem[resueltaEn]" is missing from JSON.');
        assert(json.containsKey(r'gravedad'), 'Required key "AppealQueueItem[gravedad]" is missing from JSON.');
        assert(json.containsKey(r'mismaPersona'), 'Required key "AppealQueueItem[mismaPersona]" is missing from JSON.');
        assert(json[r'mismaPersona'] != null, 'Required key "AppealQueueItem[mismaPersona]" has a null value in JSON.');
        return true;
      }());

      return AppealQueueItem(
        id: mapValueOfType<String>(json, r'id')!,
        estado: mapValueOfType<String>(json, r'estado')!,
        presentadaEn: mapDateTime(json, r'presentadaEn', r'')!,
        resueltaEn: mapDateTime(json, r'resueltaEn', r''),
        gravedad: mapValueOfType<String>(json, r'gravedad'),
        mismaPersona: mapValueOfType<bool>(json, r'mismaPersona')!,
      );
    }
    return null;
  }

  static List<AppealQueueItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AppealQueueItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AppealQueueItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AppealQueueItem> mapFromJson(dynamic json) {
    final map = <String, AppealQueueItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = AppealQueueItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AppealQueueItem-objects as value to a dart map
  static Map<String, List<AppealQueueItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AppealQueueItem>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AppealQueueItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'estado',
    'presentadaEn',
    'resueltaEn',
    'gravedad',
    'mismaPersona',
  };
}

