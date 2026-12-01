import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/core/notificaciones/refresco_por_aviso.dart';
import 'package:app/core/notificaciones/registro_dispositivos.dart';
import 'package:app/core/notificaciones/registro_dispositivos_provider.dart';
import 'package:app/core/notificaciones/servicio_notificaciones.dart';
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/features/notificaciones/data/notificaciones_locales_plugin.dart';
import 'package:app/features/notificaciones/data/registro_dispositivos_api.dart';
import 'package:app/features/notificaciones/data/segundo_plano_fcm.dart';
import 'package:app/features/notificaciones/data/servicio_notificaciones_fcm.dart';
import 'package:app/features/notificaciones/refresco_de_listas.dart';
import 'package:firebase_messaging/firebase_messaging.dart'
    show FirebaseMessaging;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// FCM de esta ejecución. Las pruebas lo sustituyen por una fuente falsa.
final fuenteFcmProvider = Provider<FuenteFcm>((ref) => FuenteFcmFirebase());

/// Registro del dispositivo con el contrato real si hay `KNOCK_API_URL`
/// válida; sin ella, el SIMULADO (solo fuera de `release`: `main.dart` ya
/// rechaza un `release` sin URL, spec 026 R-10).
RegistroDispositivosRepository registroDispositivosReal(Ref ref) {
  if (!usaApiReal(ref)) return RegistroDispositivosSimulado();
  return RegistroDispositivosApi(
    transporte: ref.watch(transporteApiProvider),
    url: ref.watch(urlApiProvider),
    plataforma: defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
  );
}

/// Sustituciones de la raíz de composición para las notificaciones
/// (spec 012, KNOCK-60).
///
/// El registro usa siempre el repositorio real. FCM (identificador, toques y
/// permiso) solo entra con el interruptor [pushActivo] encendido y Firebase
/// iniciado; si no, la app sigue sin notificaciones, como hasta ahora.
/// [locales] son las notificaciones del sistema ya iniciadas por el arranque
/// (spec 024, T-10).
List<Override> overridesDeNotificaciones({
  required bool pushActivo,
  required bool firebaseListo,
  NotificacionesLocales? locales,
}) => [
  registroDispositivosRepositoryProvider.overrideWith(registroDispositivosReal),
  refrescoPorAvisoProvider.overrideWith(
    (ref) =>
        (carga) => refrescarPorAviso(ref, carga),
  ),
  if (pushActivo && firebaseListo) ...[
    notificacionesLocalesProvider.overrideWithValue(
      locales ?? const NotificacionesLocalesNoDisponibles(),
    ),
    servicioNotificacionesProvider.overrideWith(
      (ref) => ServicioNotificacionesFcm(
        ref.watch(fuenteFcmProvider),
        ref.watch(notificacionesLocalesProvider),
      ),
    ),
    gestorPermisosProvider.overrideWith(
      (ref) => GestorPermisosFcm(ref.watch(fuenteFcmProvider)),
    ),
  ],
];

/// Prepara las notificaciones del sistema al arrancar con el interruptor
/// `NOTIFICACIONES_PUSH` encendido y Firebase listo: registra el manejador de
/// segundo plano e inicia el plugin para no perder el toque que abra la app
/// (spec 024, T-10).
Future<NotificacionesLocales> prepararNotificacionesDelSistema() async {
  FirebaseMessaging.onBackgroundMessage(manejarMensajeEnSegundoPlano);
  final locales = NotificacionesLocalesPlugin();
  await locales.iniciar();
  return locales;
}
