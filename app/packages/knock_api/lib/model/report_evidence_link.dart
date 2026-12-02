//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ReportEvidenceLink {
  /// Returns a new [ReportEvidenceLink] instance.
  ReportEvidenceLink({
    required this.url,
    required this.venceEn,
  });

  String url;

  DateTime venceEn;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportEvidenceLink &&
    other.url == url &&
    other.venceEn == venceEn;

  @override
  int get hashCode =>
    (url.hashCode) +
    (venceEn.hashCode);

  @override
  String toString() => 'ReportEvidenceLink[url=$url, venceEn=$venceEn]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'url'] = this.url;
      json[r'venceEn'] = this.venceEn.toUtc().toIso8601String();
    return json;
  }

  /// Returns a new [ReportEvidenceLink] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ReportEvidenceLink? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'url'), 'Required key "ReportEvidenceLink[url]" is missing from JSON.');
        assert(json[r'url'] != null, 'Required key "ReportEvidenceLink[url]" has a null value in JSON.');
        assert(json.containsKey(r'venceEn'), 'Required key "ReportEvidenceLink[venceEn]" is missing from JSON.');
        assert(json[r'venceEn'] != null, 'Required key "ReportEvidenceLink[venceEn]" has a null value in JSON.');
        return true;
      }());

      return ReportEvidenceLink(
        url: mapValueOfType<String>(json, r'url')!,
        venceEn: mapDateTime(json, r'venceEn', r'')!,
      );
    }
    return null;
  }

  static List<ReportEvidenceLink> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportEvidenceLink>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportEvidenceLink.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportEvidenceLink> mapFromJson(dynamic json) {
    final map = <String, ReportEvidenceLink>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ReportEvidenceLink.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportEvidenceLink-objects as value to a dart map
  static Map<String, List<ReportEvidenceLink>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportEvidenceLink>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportEvidenceLink.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'url',
    'venceEn',
  };
}

