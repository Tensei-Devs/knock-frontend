//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class SugerenciaOficioBody {
  /// Returns a new [SugerenciaOficioBody] instance.
  SugerenciaOficioBody({
    required this.archivoId,
    required this.texto,
    required this.consentimientoAnalisisFoto,
  });

  String? archivoId;

  String? texto;

  bool? consentimientoAnalisisFoto;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SugerenciaOficioBody &&
    other.archivoId == archivoId &&
    other.texto == texto &&
    other.consentimientoAnalisisFoto == consentimientoAnalisisFoto;

  @override
  int get hashCode =>
    (archivoId == null ? 0 : archivoId!.hashCode) +
    (texto == null ? 0 : texto!.hashCode) +
    (consentimientoAnalisisFoto == null ? 0 : consentimientoAnalisisFoto!.hashCode);

  @override
  String toString() => 'SugerenciaOficioBody[archivoId=$archivoId, texto=$texto, consentimientoAnalisisFoto=$consentimientoAnalisisFoto]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.archivoId != null) {
      json[r'archivoId'] = this.archivoId;
    } else {
      json[r'archivoId'] = null;
    }
    if (this.texto != null) {
      json[r'texto'] = this.texto;
    } else {
      json[r'texto'] = null;
    }
    if (this.consentimientoAnalisisFoto != null) {
      json[r'consentimientoAnalisisFoto'] = this.consentimientoAnalisisFoto;
    } else {
      json[r'consentimientoAnalisisFoto'] = null;
    }
    return json;
  }

  /// Returns a new [SugerenciaOficioBody] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static SugerenciaOficioBody? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'archivoId'), 'Required key "SugerenciaOficioBody[archivoId]" is missing from JSON.');
        assert(json.containsKey(r'texto'), 'Required key "SugerenciaOficioBody[texto]" is missing from JSON.');
        assert(json.containsKey(r'consentimientoAnalisisFoto'), 'Required key "SugerenciaOficioBody[consentimientoAnalisisFoto]" is missing from JSON.');
        return true;
      }());

      return SugerenciaOficioBody(
        archivoId: mapValueOfType<String>(json, r'archivoId'),
        texto: mapValueOfType<String>(json, r'texto'),
        consentimientoAnalisisFoto: mapValueOfType<bool>(json, r'consentimientoAnalisisFoto'),
      );
    }
    return null;
  }

  static List<SugerenciaOficioBody> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SugerenciaOficioBody>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SugerenciaOficioBody.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SugerenciaOficioBody> mapFromJson(dynamic json) {
    final map = <String, SugerenciaOficioBody>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = SugerenciaOficioBody.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SugerenciaOficioBody-objects as value to a dart map
  static Map<String, List<SugerenciaOficioBody>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SugerenciaOficioBody>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SugerenciaOficioBody.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'archivoId',
    'texto',
    'consentimientoAnalisisFoto',
  };
}

