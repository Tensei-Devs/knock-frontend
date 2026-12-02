//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class ReportDetail {
  /// Returns a new [ReportDetail] instance.
  ReportDetail({
    required this.id,
    required this.motivo,
    required this.descripcion,
    required this.gravedad,
    required this.estado,
    required this.creadoEn,
    required this.prioridad,
    required this.referencia,
    required this.apelacion,
    this.evidencia = const [],
  });

  String id;

  String motivo;

  String descripcion;

  String? gravedad;

  String estado;

  DateTime creadoEn;

  String? prioridad;

  ReportReferenceView? referencia;

  ReportAppealView? apelacion;

  List<ReportEvidenceLink> evidencia;

  @override
  bool operator ==(Object other) => identical(this, other) || other is ReportDetail &&
    other.id == id &&
    other.motivo == motivo &&
    other.descripcion == descripcion &&
    other.gravedad == gravedad &&
    other.estado == estado &&
    other.creadoEn == creadoEn &&
    other.prioridad == prioridad &&
    other.referencia == referencia &&
    other.apelacion == apelacion &&
    _deepEquality.equals(other.evidencia, evidencia);

  @override
  int get hashCode =>
    (id.hashCode) +
    (motivo.hashCode) +
    (descripcion.hashCode) +
    (gravedad == null ? 0 : gravedad!.hashCode) +
    (estado.hashCode) +
    (creadoEn.hashCode) +
    (prioridad == null ? 0 : prioridad!.hashCode) +
    (referencia == null ? 0 : referencia!.hashCode) +
    (apelacion == null ? 0 : apelacion!.hashCode) +
    (evidencia.hashCode);

  @override
  String toString() => 'ReportDetail[id=$id, motivo=$motivo, descripcion=$descripcion, gravedad=$gravedad, estado=$estado, creadoEn=$creadoEn, prioridad=$prioridad, referencia=$referencia, apelacion=$apelacion, evidencia=$evidencia]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'motivo'] = this.motivo;
      json[r'descripcion'] = this.descripcion;
    if (this.gravedad != null) {
      json[r'gravedad'] = this.gravedad;
    } else {
      json[r'gravedad'] = null;
    }
      json[r'estado'] = this.estado;
      json[r'creadoEn'] = this.creadoEn.toUtc().toIso8601String();
    if (this.prioridad != null) {
      json[r'prioridad'] = this.prioridad;
    } else {
      json[r'prioridad'] = null;
    }
    if (this.referencia != null) {
      json[r'referencia'] = this.referencia;
    } else {
      json[r'referencia'] = null;
    }
    if (this.apelacion != null) {
      json[r'apelacion'] = this.apelacion;
    } else {
      json[r'apelacion'] = null;
    }
      json[r'evidencia'] = this.evidencia;
    return json;
  }

  /// Returns a new [ReportDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static ReportDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "ReportDetail[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "ReportDetail[id]" has a null value in JSON.');
        assert(json.containsKey(r'motivo'), 'Required key "ReportDetail[motivo]" is missing from JSON.');
        assert(json[r'motivo'] != null, 'Required key "ReportDetail[motivo]" has a null value in JSON.');
        assert(json.containsKey(r'descripcion'), 'Required key "ReportDetail[descripcion]" is missing from JSON.');
        assert(json[r'descripcion'] != null, 'Required key "ReportDetail[descripcion]" has a null value in JSON.');
        assert(json.containsKey(r'gravedad'), 'Required key "ReportDetail[gravedad]" is missing from JSON.');
        assert(json.containsKey(r'estado'), 'Required key "ReportDetail[estado]" is missing from JSON.');
        assert(json[r'estado'] != null, 'Required key "ReportDetail[estado]" has a null value in JSON.');
        assert(json.containsKey(r'creadoEn'), 'Required key "ReportDetail[creadoEn]" is missing from JSON.');
        assert(json[r'creadoEn'] != null, 'Required key "ReportDetail[creadoEn]" has a null value in JSON.');
        assert(json.containsKey(r'prioridad'), 'Required key "ReportDetail[prioridad]" is missing from JSON.');
        assert(json.containsKey(r'referencia'), 'Required key "ReportDetail[referencia]" is missing from JSON.');
        assert(json.containsKey(r'apelacion'), 'Required key "ReportDetail[apelacion]" is missing from JSON.');
        assert(json.containsKey(r'evidencia'), 'Required key "ReportDetail[evidencia]" is missing from JSON.');
        assert(json[r'evidencia'] != null, 'Required key "ReportDetail[evidencia]" has a null value in JSON.');
        return true;
      }());

      return ReportDetail(
        id: mapValueOfType<String>(json, r'id')!,
        motivo: mapValueOfType<String>(json, r'motivo')!,
        descripcion: mapValueOfType<String>(json, r'descripcion')!,
        gravedad: mapValueOfType<String>(json, r'gravedad'),
        estado: mapValueOfType<String>(json, r'estado')!,
        creadoEn: mapDateTime(json, r'creadoEn', r'')!,
        prioridad: mapValueOfType<String>(json, r'prioridad'),
        referencia: ReportReferenceView.fromJson(json[r'referencia']),
        apelacion: ReportAppealView.fromJson(json[r'apelacion']),
        evidencia: ReportEvidenceLink.listFromJson(json[r'evidencia']),
      );
    }
    return null;
  }

  static List<ReportDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <ReportDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = ReportDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, ReportDetail> mapFromJson(dynamic json) {
    final map = <String, ReportDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = ReportDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of ReportDetail-objects as value to a dart map
  static Map<String, List<ReportDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<ReportDetail>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = ReportDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'motivo',
    'descripcion',
    'gravedad',
    'estado',
    'creadoEn',
    'prioridad',
    'referencia',
    'apelacion',
    'evidencia',
  };
}

