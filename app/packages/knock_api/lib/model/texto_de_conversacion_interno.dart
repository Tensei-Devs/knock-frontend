//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class TextoDeConversacionInterno {
  /// Returns a new [TextoDeConversacionInterno] instance.
  TextoDeConversacionInterno({
    this.mensajes = const [],
  });

  List<MensajeParaAsistente> mensajes;

  @override
  bool operator ==(Object other) => identical(this, other) || other is TextoDeConversacionInterno &&
    _deepEquality.equals(other.mensajes, mensajes);

  @override
  int get hashCode =>
    (mensajes.hashCode);

  @override
  String toString() => 'TextoDeConversacionInterno[mensajes=$mensajes]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'mensajes'] = this.mensajes;
    return json;
  }

  /// Returns a new [TextoDeConversacionInterno] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static TextoDeConversacionInterno? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'mensajes'), 'Required key "TextoDeConversacionInterno[mensajes]" is missing from JSON.');
        assert(json[r'mensajes'] != null, 'Required key "TextoDeConversacionInterno[mensajes]" has a null value in JSON.');
        return true;
      }());

      return TextoDeConversacionInterno(
        mensajes: MensajeParaAsistente.listFromJson(json[r'mensajes']),
      );
    }
    return null;
  }

  static List<TextoDeConversacionInterno> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <TextoDeConversacionInterno>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = TextoDeConversacionInterno.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, TextoDeConversacionInterno> mapFromJson(dynamic json) {
    final map = <String, TextoDeConversacionInterno>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = TextoDeConversacionInterno.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of TextoDeConversacionInterno-objects as value to a dart map
  static Map<String, List<TextoDeConversacionInterno>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<TextoDeConversacionInterno>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = TextoDeConversacionInterno.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'mensajes',
  };
}

