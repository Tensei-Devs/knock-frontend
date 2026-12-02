//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ReportAppealView {
  /// Returns a new [ReportAppealView] instance.
  ReportAppealView({
    required this.origen,
    required this.estado,
    required this.presentadaEn,
    this.texto,
  });

  String origen;

  String estado;

  DateTime presentadaEn;

  String? texto;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportAppealView &&
    other.origen == origen &&
    other.estado == estado &&
    other.presentadaEn == presentadaEn &&
    other.texto == texto;

  @override
  int get hashCode =>
    (origen.hashCode) +
    (estado.hashCode) +
    (presentadaEn.hashCode) +
    (texto == null ? 0 : texto!.hashCode);

  @override
  String toString() => 'ReportAppealView[origen=$origen, estado=$estado, presentadaEn=$presentadaEn, texto=$texto]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'origen'] = this.origen;
      json[r'estado'] = this.estado;
      json[r'presentadaEn'] = this.presentadaEn.toUtc().toIso8601String();
    if (this.texto != null) {
      json[r'texto'] = this.texto;
    } else {
      json[r'texto'] = null;
    }
    return json;
  }

  /// Returns a new [ReportAppealView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ReportAppealView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'origen'), 'Required key "ReportAppealView[origen]" is missing from JSON.');
        assert(json[r'origen'] != null, 'Required key "ReportAppealView[origen]" has a null value in JSON.');
        assert(json.containsKey(r'estado'), 'Required key "ReportAppealView[estado]" is missing from JSON.');
        assert(json[r'estado'] != null, 'Required key "ReportAppealView[estado]" has a null value in JSON.');
        assert(json.containsKey(r'presentadaEn'), 'Required key "ReportAppealView[presentadaEn]" is missing from JSON.');
        assert(json[r'presentadaEn'] != null, 'Required key "ReportAppealView[presentadaEn]" has a null value in JSON.');
        return true;
      }());

      return ReportAppealView(
        origen: mapValueOfType<String>(json, r'origen')!,
        estado: mapValueOfType<String>(json, r'estado')!,
        presentadaEn: mapDateTime(json, r'presentadaEn', r'')!,
        texto: mapValueOfType<String>(json, r'texto'),
      );
    }
    return null;
  }

  static List<ReportAppealView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportAppealView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportAppealView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportAppealView> mapFromJson(dynamic json) {
    final map = <String, ReportAppealView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ReportAppealView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportAppealView-objects as value to a dart map
  static Map<String, List<ReportAppealView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportAppealView>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportAppealView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'origen',
    'estado',
    'presentadaEn',
  };
}

