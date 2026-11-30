typedef ResumenDeTrabajo = ({
  bool disponibleHoy,
  String verificacion,
  String? nivel,
  List<VisitaProxima> visitas,
  List<CotizacionEnviada> cotizaciones,
  PaginaTerminadas terminadas,
  int trabajosTerminados,
  double? calificacion,
});

typedef VisitaProxima = ({
  String id,
  String solicitudId,
  DateTime dia,
  String hora,
  String modalidad,
  String estado,
  String colonia,
  String? direccion,
  int? precio,
  int tope,
  bool puedeLlegar,
});

typedef CotizacionEnviada = ({
  String oficio,
  String tipoPrecio,
  int? precio,
  int? precioMin,
  int? precioMax,
  int tope,
  String estado,
  String? motivoRechazo,
  DateTime enviadaEn,
});

typedef TrabajoTerminado = ({
  String id,
  String oficio,
  DateTime fecha,
  int? precio,
  double? calificacion,
});

typedef PaginaTerminadas = ({List<TrabajoTerminado> items, String? siguiente});

abstract interface class ResumenTrabajoRepository {
  Future<ResumenDeTrabajo> consultar({String? cursor, Future<void>? cancelar});
}
