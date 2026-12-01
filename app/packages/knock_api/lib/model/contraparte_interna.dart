//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ContraparteInterna {
  /// Returns a new [ContraparteInterna] instance.
  ContraparteInterna({
    required this.contraparteUsuarioId,
    required this.etiqueta,
  });

  String contraparteUsuarioId;

  String etiqueta;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ContraparteInterna &&
    other.contraparteUsuarioId == contraparteUsuarioId &&
    other.etiqueta == etiqueta;

  @override
  int get hashCode =>
    (contraparteUsuarioId.hashCode) +
    (etiqueta.hashCode);

  @override
  String toString() => 'ContraparteInterna[contraparteUsuarioId=$contraparteUsuarioId, etiqueta=$etiqueta]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'contraparteUsuarioId'] = this.contraparteUsuarioId;
      json[r'etiqueta'] = this.etiqueta;
    return json;
  }

  /// Returns a new [ContraparteInterna] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ContraparteInterna? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'contraparteUsuarioId'), 'Required key "ContraparteInterna[contraparteUsuarioId]" is missing from JSON.');
        assert(json[r'contraparteUsuarioId'] != null, 'Required key "ContraparteInterna[contraparteUsuarioId]" has a null value in JSON.');
        assert(json.containsKey(r'etiqueta'), 'Required key "ContraparteInterna[etiqueta]" is missing from JSON.');
        assert(json[r'etiqueta'] != null, 'Required key "ContraparteInterna[etiqueta]" has a null value in JSON.');
        return true;
      }());

      return ContraparteInterna(
        contraparteUsuarioId: mapValueOfType<String>(json, r'contraparteUsuarioId')!,
        etiqueta: mapValueOfType<String>(json, r'etiqueta')!,
      );
    }
    return null;
  }

  static List<ContraparteInterna> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ContraparteInterna>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ContraparteInterna.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ContraparteInterna> mapFromJson(dynamic json) {
    final map = <String, ContraparteInterna>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ContraparteInterna.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ContraparteInterna-objects as value to a dart map
  static Map<String, List<ContraparteInterna>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ContraparteInterna>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ContraparteInterna.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'contraparteUsuarioId',
    'etiqueta',
  };
}

