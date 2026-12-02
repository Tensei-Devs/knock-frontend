//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class AdminReviewPhoto {
  /// Returns a new [AdminReviewPhoto] instance.
  AdminReviewPhoto({
    required this.url,
  });

  String url;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AdminReviewPhoto &&
    other.url == url;

  @override
  int get hashCode =>
    (url.hashCode);

  @override
  String toString() => 'AdminReviewPhoto[url=$url]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'url'] = this.url;
    return json;
  }

  /// Returns a new [AdminReviewPhoto] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static AdminReviewPhoto? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'url'), 'Required key "AdminReviewPhoto[url]" is missing from JSON.');
        assert(json[r'url'] != null, 'Required key "AdminReviewPhoto[url]" has a null value in JSON.');
        return true;
      }());

      return AdminReviewPhoto(
        url: mapValueOfType<String>(json, r'url')!,
      );
    }
    return null;
  }

  static List<AdminReviewPhoto> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AdminReviewPhoto>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AdminReviewPhoto.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AdminReviewPhoto> mapFromJson(dynamic json) {
    final map = <String, AdminReviewPhoto>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = AdminReviewPhoto.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AdminReviewPhoto-objects as value to a dart map
  static Map<String, List<AdminReviewPhoto>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AdminReviewPhoto>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AdminReviewPhoto.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'url',
  };
}

