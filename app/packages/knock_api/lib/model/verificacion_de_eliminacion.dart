//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class VerificacionDeEliminacion {
  /// Returns a new [VerificacionDeEliminacion] instance.
  VerificacionDeEliminacion({
    required this.pendiente,
  });

  bool pendiente;

  @override
  bool operator ==(Object other) => identical(this, other) || other is VerificacionDeEliminacion &&
    other.pendiente == pendiente;

  @override
  int get hashCode =>
    (pendiente.hashCode);

  @override
  String toString() => 'VerificacionDeEliminacion[pendiente=$pendiente]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'pendiente'] = this.pendiente;
    return json;
  }

  /// Returns a new [VerificacionDeEliminacion] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static VerificacionDeEliminacion? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'pendiente'), 'Required key "VerificacionDeEliminacion[pendiente]" is missing from JSON.');
        assert(json[r'pendiente'] != null, 'Required key "VerificacionDeEliminacion[pendiente]" has a null value in JSON.');
        return true;
      }());

      return VerificacionDeEliminacion(
        pendiente: mapValueOfType<bool>(json, r'pendiente')!,
      );
    }
    return null;
  }

  static List<VerificacionDeEliminacion> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <VerificacionDeEliminacion>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = VerificacionDeEliminacion.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, VerificacionDeEliminacion> mapFromJson(dynamic json) {
    final map = <String, VerificacionDeEliminacion>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = VerificacionDeEliminacion.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of VerificacionDeEliminacion-objects as value to a dart map
  static Map<String, List<VerificacionDeEliminacion>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<VerificacionDeEliminacion>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = VerificacionDeEliminacion.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'pendiente',
  };
}

