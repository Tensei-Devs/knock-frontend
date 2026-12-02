//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class DeletionStartedResponse {
  /// Returns a new [DeletionStartedResponse] instance.
  DeletionStartedResponse({
    required this.estado,
  });

  String estado;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeletionStartedResponse &&
    other.estado == estado;

  @override
  int get hashCode =>
    (estado.hashCode);

  @override
  String toString() => 'DeletionStartedResponse[estado=$estado]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'estado'] = this.estado;
    return json;
  }

  /// Returns a new [DeletionStartedResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static DeletionStartedResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'estado'), 'Required key "DeletionStartedResponse[estado]" is missing from JSON.');
        assert(json[r'estado'] != null, 'Required key "DeletionStartedResponse[estado]" has a null value in JSON.');
        return true;
      }());

      return DeletionStartedResponse(
        estado: mapValueOfType<String>(json, r'estado')!,
      );
    }
    return null;
  }

  static List<DeletionStartedResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeletionStartedResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeletionStartedResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeletionStartedResponse> mapFromJson(dynamic json) {
    final map = <String, DeletionStartedResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = DeletionStartedResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeletionStartedResponse-objects as value to a dart map
  static Map<String, List<DeletionStartedResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeletionStartedResponse>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeletionStartedResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'estado',
  };
}

