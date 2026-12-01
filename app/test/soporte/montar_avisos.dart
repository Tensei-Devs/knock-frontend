// Montaje de la app con el servicio de notificaciones falso (spec 024).
import 'package:app/core/errores/failure.dart';
import 'package:app/core/notificaciones/servicio_notificaciones.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/domain/cotizacion.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:app/features/mensajes/mensajes_providers.dart';
import 'package:app/features/notificaciones/notificaciones_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'conversacion_falsa.dart';
import 'fakes_notificaciones.dart';
import 'mensajes_falsos.dart';
import 'montar_app.dart';
import 'solicitud_falsa.dart';

/// Solicitudes falsas que cuentan lo que se les pide y pueden fallar.
class SolicitudesContadas extends SolicitudesFalsas {
  Failure? falla;
  final consultadas = <String>[];
  final comparadas = <String>[];

  @override
  Future<Solicitud> obtener(String id) async {
    consultadas.add(id);
    if (falla case final f?) throw f;
    return super.obtener(id);
  }

  @override
  Future<ResultadoComparacion> cotizaciones(
    String solicitudId, {
    OrdenCotizaciones orden = OrdenCotizaciones.recomendadas,
  }) async {
    comparadas.add(solicitudId);
    if (falla case final f?) throw f;
    return super.cotizaciones(solicitudId, orden: orden);
  }
}

class AppConAvisos {
  AppConAvisos(
    this.contenedor,
    this.servicio,
    this.solicitudes,
    this.conversacion,
  );

  final ProviderContainer contenedor;
  final ServicioNotificacionesFalso servicio;
  final SolicitudesContadas solicitudes;
  final ConversacionFalsa conversacion;
}

/// Abre la app con las sustituciones reales de notificaciones (incluido el
/// refresco de listas) y dobles para la red.
Future<AppConAvisos> montarConAvisos(
  WidgetTester tester, {
  bool esTecnico = false,
  bool sesionIniciada = true,
  bool maqueta = false,
  Map<String, Object?>? inicial,
  SolicitudesContadas? solicitudes,
  ConversacionFalsa? conversacion,
  List<Override> extra = const [],
}) async {
  final servicio = ServicioNotificacionesFalso()..inicial = inicial;
  final repo = solicitudes ?? SolicitudesContadas();
  final chat = conversacion ?? ConversacionFalsa();
  final contenedor = await montarApp(
    tester,
    esTecnico: esTecnico,
    sesionIniciada: sesionIniciada,
    abrirEnEntrada: false,
    maqueta: maqueta,
    extra: [
      ...overridesDeNotificaciones(pushActivo: false, firebaseListo: false),
      servicioNotificacionesProvider.overrideWithValue(servicio),
      solicitudRepositoryProvider.overrideWithValue(repo),
      intervaloRefrescoSolicitudProvider.overrideWithValue(null),
      lecturaDeConversacionProvider.overrideWithValue(chat),
      envioDeMensajesProvider.overrideWithValue(chat),
      conversacionesRepositoryProvider.overrideWithValue(
        ConversacionesDePrueba(),
      ),
      canalMensajesProvider.overrideWithValue(CanalDePrueba()),
      ...extra,
    ],
  );
  return AppConAvisos(contenedor, servicio, repo, chat);
}
