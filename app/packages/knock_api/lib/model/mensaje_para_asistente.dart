//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class MensajeParaAsistente {
  /// Returns a new [MensajeParaAsistente] instance.
  MensajeParaAsistente({
    required this.autor,
    required this.texto,
  });

  String autor;

  String texto;

  @override
  bool operator ==(Object other) => identical(this, other) || other is MensajeParaAsistente &&
    other.autor == autor &&
    other.texto == texto;

  @override
  int get hashCode =>
    (autor.hashCode) +
    (texto.hashCode);

  @override
  String toString() => 'MensajeParaAsistente[autor=$autor, texto=$texto]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'autor'] = this.autor;
      json[r'texto'] = this.texto;
    return json;
  }

  /// Returns a new [MensajeParaAsistente] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static MensajeParaAsistente? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'autor'), 'Required key "MensajeParaAsistente[autor]" is missing from JSON.');
        assert(json[r'autor'] != null, 'Required key "MensajeParaAsistente[autor]" has a null value in JSON.');
        assert(json.containsKey(r'texto'), 'Required key "MensajeParaAsistente[texto]" is missing from JSON.');
        assert(json[r'texto'] != null, 'Required key "MensajeParaAsistente[texto]" has a null value in JSON.');
        return true;
      }());

      return MensajeParaAsistente(
        autor: mapValueOfType<String>(json, r'autor')!,
        texto: mapValueOfType<String>(json, r'texto')!,
      );
    }
    return null;
  }

  static List<MensajeParaAsistente> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <MensajeParaAsistente>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = MensajeParaAsistente.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, MensajeParaAsistente> mapFromJson(dynamic json) {
    final map = <String, MensajeParaAsistente>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = MensajeParaAsistente.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of MensajeParaAsistente-objects as value to a dart map
  static Map<String, List<MensajeParaAsistente>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<MensajeParaAsistente>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = MensajeParaAsistente.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'autor',
    'texto',
  };
}

