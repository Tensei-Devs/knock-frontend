//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class DeleteTechnicianBody {
  /// Returns a new [DeleteTechnicianBody] instance.
  DeleteTechnicianBody({
    required this.confirmacion,
  });

  String? confirmacion;

  @override
  bool operator ==(Object other) => identical(this, other) || other is DeleteTechnicianBody &&
    other.confirmacion == confirmacion;

  @override
  int get hashCode =>
    (confirmacion == null ? 0 : confirmacion!.hashCode);

  @override
  String toString() => 'DeleteTechnicianBody[confirmacion=$confirmacion]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.confirmacion != null) {
      json[r'confirmacion'] = this.confirmacion;
    } else {
      json[r'confirmacion'] = null;
    }
    return json;
  }

  /// Returns a new [DeleteTechnicianBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static DeleteTechnicianBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'confirmacion'), 'Required key "DeleteTechnicianBody[confirmacion]" is missing from JSON.');
        return true;
      }());

      return DeleteTechnicianBody(
        confirmacion: mapValueOfType<String>(json, r'confirmacion'),
      );
    }
    return null;
  }

  static List<DeleteTechnicianBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <DeleteTechnicianBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = DeleteTechnicianBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, DeleteTechnicianBody> mapFromJson(dynamic json) {
    final map = <String, DeleteTechnicianBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = DeleteTechnicianBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of DeleteTechnicianBody-objects as value to a dart map
  static Map<String, List<DeleteTechnicianBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<DeleteTechnicianBody>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = DeleteTechnicianBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'confirmacion',
  };
}

