//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class AgendaZone {
  /// Returns a new [AgendaZone] instance.
  AgendaZone({
    required this.lat,
    required this.lng,
  });

  double lat;

  double lng;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AgendaZone &&
    other.lat == lat &&
    other.lng == lng;

  @override
  int get hashCode =>
    (lat.hashCode) +
    (lng.hashCode);

  @override
  String toString() => 'AgendaZone[lat=$lat, lng=$lng]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'lat'] = this.lat;
      json[r'lng'] = this.lng;
    return json;
  }

  /// Returns a new [AgendaZone] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static AgendaZone? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'lat'), 'Required key "AgendaZone[lat]" is missing from JSON.');
        assert(json[r'lat'] != null, 'Required key "AgendaZone[lat]" has a null value in JSON.');
        assert(json.containsKey(r'lng'), 'Required key "AgendaZone[lng]" is missing from JSON.');
        assert(json[r'lng'] != null, 'Required key "AgendaZone[lng]" has a null value in JSON.');
        return true;
      }());

      return AgendaZone(
        lat: mapValueOfType<double>(json, r'lat')!,
        lng: mapValueOfType<double>(json, r'lng')!,
      );
    }
    return null;
  }

  static List<AgendaZone> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AgendaZone>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AgendaZone.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AgendaZone> mapFromJson(dynamic json) {
    final map = <String, AgendaZone>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = AgendaZone.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AgendaZone-objects as value to a dart map
  static Map<String, List<AgendaZone>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AgendaZone>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AgendaZone.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'lat',
    'lng',
  };
}

