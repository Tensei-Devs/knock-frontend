//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class TechnicianRegisteredEventBody {
  /// Returns a new [TechnicianRegisteredEventBody] instance.
  TechnicianRegisteredEventBody({
    required this.eventoId,
    required this.tipo,
    required this.usuarioId,
  });

  String? eventoId;

  String? tipo;

  String? usuarioId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TechnicianRegisteredEventBody &&
    other.eventoId == eventoId &&
    other.tipo == tipo &&
    other.usuarioId == usuarioId;

  @override
  int get hashCode =>
    (eventoId == null ? 0 : eventoId!.hashCode) +
    (tipo == null ? 0 : tipo!.hashCode) +
    (usuarioId == null ? 0 : usuarioId!.hashCode);

  @override
  String toString() => 'TechnicianRegisteredEventBody[eventoId=$eventoId, tipo=$tipo, usuarioId=$usuarioId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.eventoId != null) {
      json[r'eventoId'] = this.eventoId;
    } else {
      json[r'eventoId'] = null;
    }
    if (this.tipo != null) {
      json[r'tipo'] = this.tipo;
    } else {
      json[r'tipo'] = null;
    }
    if (this.usuarioId != null) {
      json[r'usuarioId'] = this.usuarioId;
    } else {
      json[r'usuarioId'] = null;
    }
    return json;
  }

  /// Returns a new [TechnicianRegisteredEventBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static TechnicianRegisteredEventBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'eventoId'), 'Required key "TechnicianRegisteredEventBody[eventoId]" is missing from JSON.');
        assert(json.containsKey(r'tipo'), 'Required key "TechnicianRegisteredEventBody[tipo]" is missing from JSON.');
        assert(json.containsKey(r'usuarioId'), 'Required key "TechnicianRegisteredEventBody[usuarioId]" is missing from JSON.');
        return true;
      }());

      return TechnicianRegisteredEventBody(
        eventoId: mapValueOfType<String>(json, r'eventoId'),
        tipo: mapValueOfType<String>(json, r'tipo'),
        usuarioId: mapValueOfType<String>(json, r'usuarioId'),
      );
    }
    return null;
  }

  static List<TechnicianRegisteredEventBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TechnicianRegisteredEventBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TechnicianRegisteredEventBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TechnicianRegisteredEventBody> mapFromJson(dynamic json) {
    final map = <String, TechnicianRegisteredEventBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = TechnicianRegisteredEventBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TechnicianRegisteredEventBody-objects as value to a dart map
  static Map<String, List<TechnicianRegisteredEventBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TechnicianRegisteredEventBody>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TechnicianRegisteredEventBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'eventoId',
    'tipo',
    'usuarioId',
  };
}

