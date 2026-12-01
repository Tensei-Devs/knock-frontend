//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class SugerenciaOficioResponse {
  /// Returns a new [SugerenciaOficioResponse] instance.
  SugerenciaOficioResponse({
    required this.estado,
    required this.fuente,
    required this.motivoRespaldo,
    this.sugerencias = const [],
  });

  String estado;

  String fuente;

  String? motivoRespaldo;

  List<OficioSugeridoResponse> sugerencias;

  @override
  bool operator ==(Object other) => identical(this, other) || other is SugerenciaOficioResponse &&
    other.estado == estado &&
    other.fuente == fuente &&
    other.motivoRespaldo == motivoRespaldo &&
    _deepEquality.equals(other.sugerencias, sugerencias);

  @override
  int get hashCode =>
    (estado.hashCode) +
    (fuente.hashCode) +
    (motivoRespaldo == null ? 0 : motivoRespaldo!.hashCode) +
    (sugerencias.hashCode);

  @override
  String toString() => 'SugerenciaOficioResponse[estado=$estado, fuente=$fuente, motivoRespaldo=$motivoRespaldo, sugerencias=$sugerencias]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'estado'] = this.estado;
      json[r'fuente'] = this.fuente;
    if (this.motivoRespaldo != null) {
      json[r'motivoRespaldo'] = this.motivoRespaldo;
    } else {
      json[r'motivoRespaldo'] = null;
    }
      json[r'sugerencias'] = this.sugerencias;
    return json;
  }

  /// Returns a new [SugerenciaOficioResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static SugerenciaOficioResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'estado'), 'Required key "SugerenciaOficioResponse[estado]" is missing from JSON.');
        assert(json[r'estado'] != null, 'Required key "SugerenciaOficioResponse[estado]" has a null value in JSON.');
        assert(json.containsKey(r'fuente'), 'Required key "SugerenciaOficioResponse[fuente]" is missing from JSON.');
        assert(json[r'fuente'] != null, 'Required key "SugerenciaOficioResponse[fuente]" has a null value in JSON.');
        assert(json.containsKey(r'motivoRespaldo'), 'Required key "SugerenciaOficioResponse[motivoRespaldo]" is missing from JSON.');
        assert(json.containsKey(r'sugerencias'), 'Required key "SugerenciaOficioResponse[sugerencias]" is missing from JSON.');
        assert(json[r'sugerencias'] != null, 'Required key "SugerenciaOficioResponse[sugerencias]" has a null value in JSON.');
        return true;
      }());

      return SugerenciaOficioResponse(
        estado: mapValueOfType<String>(json, r'estado')!,
        fuente: mapValueOfType<String>(json, r'fuente')!,
        motivoRespaldo: mapValueOfType<String>(json, r'motivoRespaldo'),
        sugerencias: OficioSugeridoResponse.listFromJson(json[r'sugerencias']),
      );
    }
    return null;
  }

  static List<SugerenciaOficioResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <SugerenciaOficioResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = SugerenciaOficioResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, SugerenciaOficioResponse> mapFromJson(dynamic json) {
    final map = <String, SugerenciaOficioResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = SugerenciaOficioResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of SugerenciaOficioResponse-objects as value to a dart map
  static Map<String, List<SugerenciaOficioResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<SugerenciaOficioResponse>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = SugerenciaOficioResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'estado',
    'fuente',
    'motivoRespaldo',
    'sugerencias',
  };
}

