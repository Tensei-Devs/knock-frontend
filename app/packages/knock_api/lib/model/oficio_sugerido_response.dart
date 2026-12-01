//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class OficioSugeridoResponse {
  /// Returns a new [OficioSugeridoResponse] instance.
  OficioSugeridoResponse({
    required this.oficioClave,
    required this.nombre,
    required this.puntaje,
  });

  String oficioClave;

  String nombre;

  double? puntaje;

  @override
  bool operator ==(Object other) => identical(this, other) || other is OficioSugeridoResponse &&
    other.oficioClave == oficioClave &&
    other.nombre == nombre &&
    other.puntaje == puntaje;

  @override
  int get hashCode =>
    (oficioClave.hashCode) +
    (nombre.hashCode) +
    (puntaje == null ? 0 : puntaje!.hashCode);

  @override
  String toString() => 'OficioSugeridoResponse[oficioClave=$oficioClave, nombre=$nombre, puntaje=$puntaje]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'oficioClave'] = this.oficioClave;
      json[r'nombre'] = this.nombre;
    if (this.puntaje != null) {
      json[r'puntaje'] = this.puntaje;
    } else {
      json[r'puntaje'] = null;
    }
    return json;
  }

  /// Returns a new [OficioSugeridoResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static OficioSugeridoResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'oficioClave'), 'Required key "OficioSugeridoResponse[oficioClave]" is missing from JSON.');
        assert(json[r'oficioClave'] != null, 'Required key "OficioSugeridoResponse[oficioClave]" has a null value in JSON.');
        assert(json.containsKey(r'nombre'), 'Required key "OficioSugeridoResponse[nombre]" is missing from JSON.');
        assert(json[r'nombre'] != null, 'Required key "OficioSugeridoResponse[nombre]" has a null value in JSON.');
        assert(json.containsKey(r'puntaje'), 'Required key "OficioSugeridoResponse[puntaje]" is missing from JSON.');
        return true;
      }());

      return OficioSugeridoResponse(
        oficioClave: mapValueOfType<String>(json, r'oficioClave')!,
        nombre: mapValueOfType<String>(json, r'nombre')!,
        puntaje: mapValueOfType<double>(json, r'puntaje'),
      );
    }
    return null;
  }

  static List<OficioSugeridoResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <OficioSugeridoResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = OficioSugeridoResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, OficioSugeridoResponse> mapFromJson(dynamic json) {
    final map = <String, OficioSugeridoResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = OficioSugeridoResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of OficioSugeridoResponse-objects as value to a dart map
  static Map<String, List<OficioSugeridoResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<OficioSugeridoResponse>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = OficioSugeridoResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'oficioClave',
    'nombre',
    'puntaje',
  };
}

