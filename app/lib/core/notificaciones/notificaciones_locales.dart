import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/texto_aviso.dart';
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notificación del sistema lista para mostrar (spec 024, §7).
///
/// Todo su texto sale de los ARB; nada viene de la carga (R-02). [datos] es la
/// carga ya validada y reducida a los campos de §4.1: es lo que vuelve a la
/// app cuando la persona toca la notificación.
@immutable
class NotificacionLocal {
  const NotificacionLocal({
    required this.tipo,
    required this.etiqueta,
    required this.titulo,
    required this.cuerpo,
    required this.nombreCanal,
    required this.avisoPublico,
    required this.datos,
    this.privada = true,
  });

  /// Canal de Android: uno por tipo de aviso.
  final TipoAviso tipo;

  /// `evento:recurso`: una notificación con la misma etiqueta reemplaza a la
  /// anterior en la bandeja (R-08).
  final String etiqueta;
  final String titulo;
  final String cuerpo;

  /// Nombre visible del canal, en el idioma del teléfono.
  final String nombreCanal;

  /// Texto genérico para la pantalla de bloqueo.
  final String avisoPublico;
  final Map<String, Object?> datos;

  /// Oculta el contenido en la pantalla de bloqueo.
  final bool privada;

  /// Sin identificadores ni texto (R-12): solo el evento.
  @override
  String toString() => 'NotificacionLocal(${datos['evento']})';
}

/// Puerto de las notificaciones del sistema (spec 024, T-10). Lo implementa
/// un adaptador sobre `flutter_local_notifications` (D-02).
abstract interface class NotificacionesLocales {
  /// Muestra [notificacion] en el canal de su tipo; si ya hay una con la misma
  /// etiqueta, la reemplaza.
  Future<void> mostrar(NotificacionLocal notificacion);

  /// Quita de la bandeja todo lo que la app mostró (cierre de sesión, R-10).
  Future<void> cancelarTodas();

  /// Cargas de las notificaciones que la persona toca con la app abierta o en
  /// segundo plano.
  Stream<Map<String, Object?>> get toques;

  /// Carga de la notificación que abrió la app cerrada, si la hubo.
  Future<Map<String, Object?>?> toqueInicial();
}

/// Sin adaptador (interruptor apagado, pruebas o sin Firebase): no muestra
/// nada.
class NotificacionesLocalesNoDisponibles implements NotificacionesLocales {
  const NotificacionesLocalesNoDisponibles();

  @override
  Future<void> mostrar(NotificacionLocal notificacion) async {}

  @override
  Future<void> cancelarTodas() async {}

  @override
  Stream<Map<String, Object?>> get toques => const Stream.empty();

  @override
  Future<Map<String, Object?>?> toqueInicial() async => null;
}

final notificacionesLocalesProvider = Provider<NotificacionesLocales>(
  (ref) => const NotificacionesLocalesNoDisponibles(),
);

/// Identificador del canal de Android de [tipo].
String idDeCanal(TipoAviso tipo) => 'knock_avisos_${tipo.name}';

/// Nombre visible del canal de [tipo], en el idioma del teléfono.
String nombreDeCanal(AppLocalizations t, TipoAviso tipo) => {
  TipoAviso.cotizaciones: t.avisoCanalCotizaciones,
  TipoAviso.mensajes: t.avisoCanalMensajes,
  TipoAviso.visitas: t.avisoCanalVisitas,
  TipoAviso.sistema: t.avisoCanalSistema,
  TipoAviso.seguridad: t.avisoCanalSistema,
}[tipo]!;

/// Arma la notificación de [carga] con los textos de [textos].
///
/// [datos] es la carga recibida: de ella solo se conservan los campos de §4.1
/// que ya validó [CargaAviso], para que lo que viaja en el toque no pueda
/// llevar rutas ni texto ajenos.
NotificacionLocal armarNotificacionLocal(
  AppLocalizations textos,
  CargaAviso carga,
  Map<String, Object?> datos,
) {
  final texto = textoDeAviso(textos, carga.evento);
  return NotificacionLocal(
    tipo: carga.evento.tipo,
    etiqueta: '${carga.evento.contrato}:${carga.recurso.valor}',
    titulo: texto.titulo,
    cuerpo: texto.cuerpo,
    nombreCanal: nombreDeCanal(textos, carga.evento.tipo),
    avisoPublico: textos.avisoPublico,
    datos: {
      'v': '1',
      'evento': carga.evento.contrato,
      'tipo': carga.evento.tipo.name,
      'recurso': carga.recurso.valor,
      'aviso': carga.aviso,
      if (carga.conversacion case final conversacion?)
        'conversacion': conversacion.valor,
    },
  );
}
