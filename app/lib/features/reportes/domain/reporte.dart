/// Reportes y bloqueos (spec 033, backend 043): solo lo que declara el
/// contrato.
library;

/// Los motivos de la lista cerrada del servidor (backend 043, R-20). Solo
/// [peligro] trae el aviso de llamar al 911.
enum MotivoDeReporte {
  acoso('acoso'),
  fraude('fraude'),
  malServicio('mal_servicio'),
  comportamientoInapropiado('comportamiento_inapropiado'),
  peligro('peligro'),
  otro('otro');

  const MotivoDeReporte(this.valor);

  final String valor;

  /// `null` si la app no conoce el motivo.
  static MotivoDeReporte? desdeTexto(String texto) {
    for (final motivo in values) {
      if (motivo.valor == texto) return motivo;
    }
    return null;
  }
}

/// Los motivos para reportar una respuesta del asistente (backend 043,
/// REP-IA-01; spec 042, IA-R1).
enum MotivoDeRespuesta {
  ofensiva('ofensiva'),
  peligrosa('peligrosa'),
  incorrecta('incorrecta'),
  otro('otro');

  const MotivoDeRespuesta(this.valor);

  final String valor;
}

/// La función del asistente que generó la respuesta reportada.
enum FuncionDelAsistente {
  asistente('asistente'),
  resumen('resumen'),
  borrador('borrador'),
  rango('rango'),
  bitacora('bitacora'),
  sugerenciaDeOficio('sugerencia_oficio');

  const FuncionDelAsistente(this.valor);

  final String valor;
}

/// Un reporte sobre una respuesta del asistente (`referencia.tipo =
/// respuesta_asistente`). No lleva a una persona reportada ni evidencia.
final class NuevoReporteDeRespuesta {
  const NuevoReporteDeRespuesta({
    required this.texto,
    required this.funcion,
    required this.motivo,
    this.comentario = '',
  });

  /// La respuesta mostrada lleva de 1 a 4000 caracteres.
  static const largoMaximoTexto = 4000;

  /// El comentario es opcional: de 0 a 500 caracteres.
  static const largoMaximoComentario = 500;

  final String texto;
  final FuncionDelAsistente funcion;
  final MotivoDeRespuesta motivo;
  final String comentario;
}

/// A quién se reporta desde una visita: la cuenta del técnico y su nombre.
final class DestinoDeReporte {
  const DestinoDeReporte({required this.usuarioId, required this.nombre});

  final String usuarioId;
  final String nombre;
}

/// Un reporte sobre la otra persona de una visita (`CreateReportBody`).
final class NuevoReporte {
  const NuevoReporte({
    required this.reportadoId,
    required this.visitaId,
    required this.motivo,
    required this.descripcion,
  });

  /// La descripción lleva de 8 a 500 caracteres.
  static const largoMinimo = 8;
  static const largoMaximo = 500;

  final String reportadoId;
  final String visitaId;
  final MotivoDeReporte motivo;
  final String descripcion;
}

/// El reporte recién creado (o el abierto igual que ya existía).
final class ReporteCreado {
  const ReporteCreado({
    required this.reporteId,
    required this.estado,
    required this.creadoEn,
    this.avisoEmergencia,
  });

  final String reporteId;
  final String estado;
  final DateTime creadoEn;

  /// El texto del servidor para llamar al 911, si el motivo implica peligro.
  final String? avisoEmergencia;
}

/// Un reporte propio en la lista. Nunca trae datos de la otra parte.
final class ResumenDeReporte {
  const ResumenDeReporte({
    required this.reporteId,
    required this.motivo,
    required this.estado,
    required this.creadoEn,
    required this.puedeApelar,
  });

  final String reporteId;
  final String motivo;

  /// `abierto`, `decidido` o `en_apelacion`.
  final String estado;
  final DateTime creadoEn;
  final bool puedeApelar;
}

final class PaginaReportes {
  const PaginaReportes(this.items, this.siguiente);

  final List<ResumenDeReporte> items;

  /// Cursor opaco de la página siguiente, o `null` si no hay más.
  final String? siguiente;
}

/// Una persona bloqueada: solo identificador, nombre público y fecha.
final class PersonaBloqueada {
  const PersonaBloqueada({
    required this.usuarioId,
    required this.nombre,
    required this.bloqueadoEn,
  });

  final String usuarioId;
  final String nombre;
  final DateTime bloqueadoEn;
}

final class PaginaBloqueados {
  const PaginaBloqueados(this.items, this.siguiente);

  final List<PersonaBloqueada> items;
  final String? siguiente;
}

/// Las rutas REP-01 a REP-03. Falla con un `Failure`.
abstract interface class ReportesRepository {
  /// `null` si la visita no dice a quién reportar.
  Future<DestinoDeReporte?> destinoDeVisita(String visitaId);

  Future<ReporteCreado> crear(NuevoReporte reporte);

  /// Reporta una respuesta del asistente (spec 042, IA-R1). Mismos errores
  /// que [crear].
  Future<ReporteCreado> crearDeRespuesta(NuevoReporteDeRespuesta reporte);

  Future<PaginaReportes> listar({String? cursor});

  /// `ApelacionNoPermitidaFailure` sin decisión o con una apelación previa.
  Future<void> apelar(String reporteId, String texto);
}

/// Las rutas BLO-01 a BLO-03. Falla con un `Failure`.
abstract interface class BloqueosRepository {
  /// `YaBloqueadoFailure` si ya estaba bloqueada.
  Future<void> bloquear(String usuarioId);

  /// `NoEncontradoFailure` si no había bloqueo.
  Future<void> desbloquear(String usuarioId);

  Future<PaginaBloqueados> bloqueados({String? cursor});
}

/// Un bloqueo hecho desde un chat (spec 052, backend 066): un identificador
/// opaco, la etiqueta que el chat ya mostraba y la fecha. La app nunca conoce
/// a la otra persona y no completa la etiqueta.
final class BloqueoDeChat {
  const BloqueoDeChat({
    required this.bloqueoId,
    required this.etiqueta,
    required this.bloqueadoEn,
  });

  final String bloqueoId;
  final String etiqueta;
  final DateTime bloqueadoEn;
}

final class PaginaBloqueosDeChat {
  const PaginaBloqueosDeChat(this.items, this.siguiente);

  final List<BloqueoDeChat> items;
  final String? siguiente;
}

/// Las rutas por conversación de la spec 052. Falla con un `Failure`.
abstract interface class BloqueosDeChatRepository {
  /// Devuelve el `bloqueoId`. `NoEncontradoFailure` si la conversación ya no
  /// está disponible (404 o 422, sin distinguirlos) y `YaBloqueadoFailure` si
  /// ya estaba bloqueada.
  Future<String> bloquearConversacion(String conversacionId);

  /// `NoEncontradoFailure` si ya no había bloqueo.
  Future<void> desbloquearPorId(String bloqueoId);

  Future<PaginaBloqueosDeChat> bloqueadosDesdeChat({String? cursor});
}
