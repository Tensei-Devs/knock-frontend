//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ReportReferenceView {
  /// Returns a new [ReportReferenceView] instance.
  ReportReferenceView({
    required this.tipo,
    this.id,
    this.texto,
    this.funcion,
  });

  String tipo;

  String? id;

  String? texto;

  String? funcion;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportReferenceView &&
    other.tipo == tipo &&
    other.id == id &&
    other.texto == texto &&
    other.funcion == funcion;

  @override
  int get hashCode =>
    (tipo.hashCode) +
    (id == null ? 0 : id!.hashCode) +
    (texto == null ? 0 : texto!.hashCode) +
    (funcion == null ? 0 : funcion!.hashCode);

  @override
  String toString() => 'ReportReferenceView[tipo=$tipo, id=$id, texto=$texto, funcion=$funcion]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'tipo'] = this.tipo;
    if (this.id != null) {
      json[r'id'] = this.id;
    } else {
      json[r'id'] = null;
    }
    if (this.texto != null) {
      json[r'texto'] = this.texto;
    } else {
      json[r'texto'] = null;
    }
    if (this.funcion != null) {
      json[r'funcion'] = this.funcion;
    } else {
      json[r'funcion'] = null;
    }
    return json;
  }

  /// Returns a new [ReportReferenceView] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ReportReferenceView? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'tipo'), 'Required key "ReportReferenceView[tipo]" is missing from JSON.');
        assert(json[r'tipo'] != null, 'Required key "ReportReferenceView[tipo]" has a null value in JSON.');
        return true;
      }());

      return ReportReferenceView(
        tipo: mapValueOfType<String>(json, r'tipo')!,
        id: mapValueOfType<String>(json, r'id'),
        texto: mapValueOfType<String>(json, r'texto'),
        funcion: mapValueOfType<String>(json, r'funcion'),
      );
    }
    return null;
  }

  static List<ReportReferenceView> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportReferenceView>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportReferenceView.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportReferenceView> mapFromJson(dynamic json) {
    final map = <String, ReportReferenceView>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ReportReferenceView.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportReferenceView-objects as value to a dart map
  static Map<String, List<ReportReferenceView>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportReferenceView>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportReferenceView.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'tipo',
  };
}

