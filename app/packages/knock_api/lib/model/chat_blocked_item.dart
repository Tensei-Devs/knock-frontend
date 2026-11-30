//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ChatBlockedItem {
  /// Returns a new [ChatBlockedItem] instance.
  ChatBlockedItem({
    required this.bloqueoId,
    required this.etiqueta,
    required this.bloqueadoEn,
  });

  String bloqueoId;

  String etiqueta;

  DateTime bloqueadoEn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatBlockedItem &&
    other.bloqueoId == bloqueoId &&
    other.etiqueta == etiqueta &&
    other.bloqueadoEn == bloqueadoEn;

  @override
  int get hashCode =>
    (bloqueoId.hashCode) +
    (etiqueta.hashCode) +
    (bloqueadoEn.hashCode);

  @override
  String toString() => 'ChatBlockedItem[bloqueoId=$bloqueoId, etiqueta=$etiqueta, bloqueadoEn=$bloqueadoEn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bloqueoId'] = this.bloqueoId;
      json[r'etiqueta'] = this.etiqueta;
      json[r'bloqueadoEn'] = this.bloqueadoEn.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ChatBlockedItem] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ChatBlockedItem? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'bloqueoId'), 'Required key "ChatBlockedItem[bloqueoId]" is missing from JSON.');
        assert(json[r'bloqueoId'] != null, 'Required key "ChatBlockedItem[bloqueoId]" has a null value in JSON.');
        assert(json.containsKey(r'etiqueta'), 'Required key "ChatBlockedItem[etiqueta]" is missing from JSON.');
        assert(json[r'etiqueta'] != null, 'Required key "ChatBlockedItem[etiqueta]" has a null value in JSON.');
        assert(json.containsKey(r'bloqueadoEn'), 'Required key "ChatBlockedItem[bloqueadoEn]" is missing from JSON.');
        assert(json[r'bloqueadoEn'] != null, 'Required key "ChatBlockedItem[bloqueadoEn]" has a null value in JSON.');
        return true;
      }());

      return ChatBlockedItem(
        bloqueoId: mapValueOfType<String>(json, r'bloqueoId')!,
        etiqueta: mapValueOfType<String>(json, r'etiqueta')!,
        bloqueadoEn: mapDateTime(json, r'bloqueadoEn', r'')!,
      );
    }
    return null;
  }

  static List<ChatBlockedItem> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatBlockedItem>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatBlockedItem.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatBlockedItem> mapFromJson(dynamic json) {
    final map = <String, ChatBlockedItem>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ChatBlockedItem.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatBlockedItem-objects as value to a dart map
  static Map<String, List<ChatBlockedItem>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatBlockedItem>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatBlockedItem.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bloqueoId',
    'etiqueta',
    'bloqueadoEn',
  };
}

