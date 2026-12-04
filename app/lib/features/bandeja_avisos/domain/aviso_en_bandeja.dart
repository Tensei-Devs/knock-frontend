// Avisos dentro de la app (spec 034; backend 044). Solo los campos que usa la
// interfaz. `tipo` es la categoría del aviso; a dónde lleva sale de
// `destino.pantalla` y `destino.id`.

/// Un aviso de la bandeja.
final class AvisoEnBandeja {
  const AvisoEnBandeja({
    required this.id,
    required this.tipo,
    required this.titulo,
    required this.texto,
    required this.leido,
    required this.creadoEn,
    this.pantalla,
    this.recursoId,
    this.visitaId,
    this.comoRol,
  });

  final String id;

  /// La categoría (`visitas`, `seguridad`, `sistema`…). Una que la app no conoce
  /// se muestra igual.
  final String tipo;
  final String titulo;
  final String texto;
  final bool leido;
  final DateTime creadoEn;

  /// `destino.pantalla`; `null` si el aviso no lo trae.
  final String? pantalla;

  /// El caso de recuperación de cuenta (pantalla `recuperacion`); `null` en el
  /// resto.
  final String? recursoId;

  /// La visita de un aviso de la pantalla `visita` (recordatorio, spec 034,
  /// AVI-A3; visita bloqueada, HU-038); `null` en el resto.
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
    pantalla: pantalla,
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

/// Valores de `destino.pantalla` (backend, catálogo de avisos).
const pantallaRecuperacion = 'recuperacion';
const pantallaVisita = 'visita';
const pantallaOpinion = 'opinion';
const pantallaInicio = 'inicio';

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
