//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18


part of openapi.api;

class AdminReviewDetail {
  /// Returns a new [AdminReviewDetail] instance.
  AdminReviewDetail({
    required this.id,
    required this.tecnicoId,
    required this.calificacion,
    required this.texto,
    this.fotos = const [],
    required this.creadaEn,
    required this.oculta,
    required this.ocultaEn,
    required this.ocultaMotivo,
    required this.respuesta,
  });

  String id;

  String tecnicoId;

  int calificacion;

  String? texto;

  List<AdminReviewPhoto> fotos;

  DateTime creadaEn;

  bool oculta;

  DateTime? ocultaEn;

  String? ocultaMotivo;

  ReviewAnswer? respuesta;

  @override
  bool operator ==(Object other) => identical(this, other) || other is AdminReviewDetail &&
    other.id == id &&
    other.tecnicoId == tecnicoId &&
    other.calificacion == calificacion &&
    other.texto == texto &&
    _deepEquality.equals(other.fotos, fotos) &&
    other.creadaEn == creadaEn &&
    other.oculta == oculta &&
    other.ocultaEn == ocultaEn &&
    other.ocultaMotivo == ocultaMotivo &&
    other.respuesta == respuesta;

  @override
  int get hashCode =>
    (id.hashCode) +
    (tecnicoId.hashCode) +
    (calificacion.hashCode) +
    (texto == null ? 0 : texto!.hashCode) +
    (fotos.hashCode) +
    (creadaEn.hashCode) +
    (oculta.hashCode) +
    (ocultaEn == null ? 0 : ocultaEn!.hashCode) +
    (ocultaMotivo == null ? 0 : ocultaMotivo!.hashCode) +
    (respuesta == null ? 0 : respuesta!.hashCode);

  @override
  String toString() => 'AdminReviewDetail[id=$id, tecnicoId=$tecnicoId, calificacion=$calificacion, texto=$texto, fotos=$fotos, creadaEn=$creadaEn, oculta=$oculta, ocultaEn=$ocultaEn, ocultaMotivo=$ocultaMotivo, respuesta=$respuesta]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'id'] = this.id;
      json[r'tecnicoId'] = this.tecnicoId;
      json[r'calificacion'] = this.calificacion;
    if (this.texto != null) {
      json[r'texto'] = this.texto;
    } else {
      json[r'texto'] = null;
    }
      json[r'fotos'] = this.fotos;
      json[r'creadaEn'] = this.creadaEn.toUtc().toIso8601String();
      json[r'oculta'] = this.oculta;
    if (this.ocultaEn != null) {
      json[r'ocultaEn'] = this.ocultaEn!.toUtc().toIso8601String();
    } else {
      json[r'ocultaEn'] = null;
    }
    if (this.ocultaMotivo != null) {
      json[r'ocultaMotivo'] = this.ocultaMotivo;
    } else {
      json[r'ocultaMotivo'] = null;
    }
    if (this.respuesta != null) {
      json[r'respuesta'] = this.respuesta;
    } else {
      json[r'respuesta'] = null;
    }
    return json;
  }

  /// Returns a new [AdminReviewDetail] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  static AdminReviewDetail? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        assert(json.containsKey(r'id'), 'Required key "AdminReviewDetail[id]" is missing from JSON.');
        assert(json[r'id'] != null, 'Required key "AdminReviewDetail[id]" has a null value in JSON.');
        assert(json.containsKey(r'tecnicoId'), 'Required key "AdminReviewDetail[tecnicoId]" is missing from JSON.');
        assert(json[r'tecnicoId'] != null, 'Required key "AdminReviewDetail[tecnicoId]" has a null value in JSON.');
        assert(json.containsKey(r'calificacion'), 'Required key "AdminReviewDetail[calificacion]" is missing from JSON.');
        assert(json[r'calificacion'] != null, 'Required key "AdminReviewDetail[calificacion]" has a null value in JSON.');
        assert(json.containsKey(r'texto'), 'Required key "AdminReviewDetail[texto]" is missing from JSON.');
        assert(json.containsKey(r'fotos'), 'Required key "AdminReviewDetail[fotos]" is missing from JSON.');
        assert(json[r'fotos'] != null, 'Required key "AdminReviewDetail[fotos]" has a null value in JSON.');
        assert(json.containsKey(r'creadaEn'), 'Required key "AdminReviewDetail[creadaEn]" is missing from JSON.');
        assert(json[r'creadaEn'] != null, 'Required key "AdminReviewDetail[creadaEn]" has a null value in JSON.');
        assert(json.containsKey(r'oculta'), 'Required key "AdminReviewDetail[oculta]" is missing from JSON.');
        assert(json[r'oculta'] != null, 'Required key "AdminReviewDetail[oculta]" has a null value in JSON.');
        assert(json.containsKey(r'ocultaEn'), 'Required key "AdminReviewDetail[ocultaEn]" is missing from JSON.');
        assert(json.containsKey(r'ocultaMotivo'), 'Required key "AdminReviewDetail[ocultaMotivo]" is missing from JSON.');
        assert(json.containsKey(r'respuesta'), 'Required key "AdminReviewDetail[respuesta]" is missing from JSON.');
        return true;
      }());

      return AdminReviewDetail(
        id: mapValueOfType<String>(json, r'id')!,
        tecnicoId: mapValueOfType<String>(json, r'tecnicoId')!,
        calificacion: mapValueOfType<int>(json, r'calificacion')!,
        texto: mapValueOfType<String>(json, r'texto'),
        fotos: AdminReviewPhoto.listFromJson(json[r'fotos']),
        creadaEn: mapDateTime(json, r'creadaEn', r'')!,
        oculta: mapValueOfType<bool>(json, r'oculta')!,
        ocultaEn: mapDateTime(json, r'ocultaEn', r''),
        ocultaMotivo: mapValueOfType<String>(json, r'ocultaMotivo'),
        respuesta: ReviewAnswer.fromJson(json[r'respuesta']),
      );
    }
    return null;
  }

  static List<AdminReviewDetail> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <AdminReviewDetail>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = AdminReviewDetail.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, AdminReviewDetail> mapFromJson(dynamic json) {
    final map = <String, AdminReviewDetail>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        final value = AdminReviewDetail.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of AdminReviewDetail-objects as value to a dart map
  static Map<String, List<AdminReviewDetail>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<AdminReviewDetail>>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = AdminReviewDetail.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
    'id',
    'tecnicoId',
    'calificacion',
    'texto',
    'fotos',
    'creadaEn',
    'oculta',
    'ocultaEn',
    'ocultaMotivo',
    'respuesta',
  };
}

