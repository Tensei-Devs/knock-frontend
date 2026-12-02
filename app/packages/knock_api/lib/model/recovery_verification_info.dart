//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class RecoveryVerificationInfo {
  /// Returns a new [RecoveryVerificationInfo] instance.
  RecoveryVerificationInfo({
    required this.estado,
    required this.verificadaEn,
  });

  String estado;

  DateTime? verificadaEn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is RecoveryVerificationInfo &&
    other.estado == estado &&
    other.verificadaEn == verificadaEn;

  @override
  int get hashCode =>
    (estado.hashCode) +
    (verificadaEn == null ? 0 : verificadaEn!.hashCode);

  @override
  String toString() => 'RecoveryVerificationInfo[estado=$estado, verificadaEn=$verificadaEn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'estado'] = this.estado;
    if (this.verificadaEn != null) {
      json[r'verificadaEn'] = this.verificadaEn!.toUtc().toIso8601String();
    } else {
      json[r'verificadaEn'] = null;
    }
    return json;
  }

  /// Returns a new [RecoveryVerificationInfo] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static RecoveryVerificationInfo? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'estado'), 'Required key "RecoveryVerificationInfo[estado]" is missing from JSON.');
        assert(json[r'estado'] != null, 'Required key "RecoveryVerificationInfo[estado]" has a null value in JSON.');
        assert(json.containsKey(r'verificadaEn'), 'Required key "RecoveryVerificationInfo[verificadaEn]" is missing from JSON.');
        return true;
      }());

      return RecoveryVerificationInfo(
        estado: mapValueOfType<String>(json, r'estado')!,
        verificadaEn: mapDateTime(json, r'verificadaEn', r''),
      );
    }
    return null;
  }

  static List<RecoveryVerificationInfo> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <RecoveryVerificationInfo>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = RecoveryVerificationInfo.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, RecoveryVerificationInfo> mapFromJson(dynamic json) {
    final map = <String, RecoveryVerificationInfo>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = RecoveryVerificationInfo.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of RecoveryVerificationInfo-objects as value to a dart map
  static Map<String, List<RecoveryVerificationInfo>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<RecoveryVerificationInfo>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = RecoveryVerificationInfo.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'estado',
    'verificadaEn',
  };
}

