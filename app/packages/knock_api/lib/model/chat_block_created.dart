//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ChatBlockCreated {
  /// Returns a new [ChatBlockCreated] instance.
  ChatBlockCreated({
    required this.bloqueoId,
  });

  String bloqueoId;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ChatBlockCreated &&
    other.bloqueoId == bloqueoId;

  @override
  int get hashCode =>
    (bloqueoId.hashCode);

  @override
  String toString() => 'ChatBlockCreated[bloqueoId=$bloqueoId]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'bloqueoId'] = this.bloqueoId;
    return json;
  }

  /// Returns a new [ChatBlockCreated] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ChatBlockCreated? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'bloqueoId'), 'Required key "ChatBlockCreated[bloqueoId]" is missing from JSON.');
        assert(json[r'bloqueoId'] != null, 'Required key "ChatBlockCreated[bloqueoId]" has a null value in JSON.');
        return true;
      }());

      return ChatBlockCreated(
        bloqueoId: mapValueOfType<String>(json, r'bloqueoId')!,
      );
    }
    return null;
  }

  static List<ChatBlockCreated> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ChatBlockCreated>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ChatBlockCreated.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ChatBlockCreated> mapFromJson(dynamic json) {
    final map = <String, ChatBlockCreated>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ChatBlockCreated.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ChatBlockCreated-objects as value to a dart map
  static Map<String, List<ChatBlockCreated>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ChatBlockCreated>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ChatBlockCreated.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'bloqueoId',
  };
}

