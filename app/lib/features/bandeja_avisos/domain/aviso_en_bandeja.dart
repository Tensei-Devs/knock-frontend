// Avisos dentro de la app (spec 034; backend 044). Solo los campos que usa la
// interfaz. `destino` no se lee: el contrato no publica su forma.

/// Un aviso de la bandeja.
final class AvisoEnBandeja {
  const AvisoEnBandeja({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.texto,
    required this.leido,
    required this.creadoEn,
    this.recursoId,
    this.visitaId,
    this.comoRol,
  });

  final String id;

  /// Un tipo que la app no conoce se muestra igual, con un icono genérico.
  final String tipo;
  final String titulo;
  final String texto;
  final bool leido;
  final DateTime creadoEn;

  /// El caso de `recuperacion_solicitada` (`destino.id`); `null` en el resto.
  final String? recursoId;

  /// La visita de `visita_recordatorio` (spec 034, AVI-A3) o de
  /// `visita_bloqueada` (HU-038) (`destino.id`); `null` en el resto.
  final String? visitaId;

  /// Con qué rol le toca el aviso (`cliente` o `tecnico`), si el servidor lo dice.
  final String? comoRol;

  AvisoEnBandeja comoLeido() => AvisoEnBandeja(
    id: id,
    tipo: tipo,
    titulo: titulo,
    texto: texto,
    leido: true,
    creadoEn: creadoEn,
    recursoId: recursoId,
    visitaId: visitaId,
    comoRol: comoRol,
  );

  @override
  String toString() => 'AvisoEnBandeja(id: $id, tipo: $tipo)';
}

/// Página de avisos; [siguiente] es el cursor opaco o `null`.
final class PaginaAvisos {
  const PaginaAvisos(this.items, this.siguiente);

  final List<AvisoEnBandeja> items;
  final String? siguiente;
}

/// Un interruptor de «Qué avisos recibir».
final class PreferenciaDeAviso {
  const PreferenciaDeAviso({
    required this.tipo,
    required this.activo,
    required this.apagable,
  });

  final String tipo;
  final bool activo;

  /// Lo decide el servidor: los de seguridad no se apagan.
  final bool apagable;
}

/// `GET /avisos/no-leidos/contador`: el servidor cuenta hasta 99 y avisa con
/// [masDe99] si hay más.
final class AvisosSinLeer {
  const AvisosSinLeer(this.cantidad, {this.masDe99 = false});

  final int cantidad;
  final bool masDe99;

  String get texto => masDe99 ? '99+' : '$cantidad';
}

/// Tipo del aviso de seguridad cuando alguien pide recuperar el acceso
/// (spec 029, SEL-A3).
const tipoRecuperacionSolicitada = 'recuperacion_solicitada';

/// Recordatorio de una visita próxima (spec 034, AVI-A3).
const tipoVisitaRecordatorio = 'visita_recordatorio';

/// La visita quedó bloqueada por tres códigos de llegada mal capturados
/// (HU-038, CA3). Categoría `seguridad`; `destino.id` es la visita.
const tipoVisitaBloqueada = 'visita_bloqueada';

/// `POST /me/recuperaciones/{id}/rechazo` (spec 029, SEL-A3).
abstract interface class RecuperacionesRepository {
  /// `NoEncontradoFailure` (404) o `ConflictoFailure` (409
  /// `recovery_not_pending`) si el caso ya no se puede rechazar.
  Future<void> rechazar(String casoId);
}

abstract interface class BandejaAvisosRepository {
  Future<AvisosSinLeer> sinLeer();

  Future<PaginaAvisos> listar({String? cursor});

  /// Falla con `NoEncontradoFailure` si el aviso ya no existe.
  Future<void> marcarLeido(String id);
  Future<void> marcarTodos();
  Future<List<PreferenciaDeAviso>> preferencias();

  /// Cambia un interruptor y devuelve las preferencias vigentes.
  Future<List<PreferenciaDeAviso>> cambiar(String tipo, {required bool activo});
}
