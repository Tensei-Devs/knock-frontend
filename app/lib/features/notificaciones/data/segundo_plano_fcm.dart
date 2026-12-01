import 'dart:ui';

import 'package:app/core/notificaciones/aviso_en_segundo_plano.dart';
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/almacen_sesion.dart';
import 'package:app/core/sesion/arranque_sesion.dart';
import 'package:app/features/notificaciones/data/notificaciones_locales_plugin.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Idioma de los textos: el del teléfono si la app lo traduce, y si no el
/// español (idioma fuente).
AppLocalizations textosDelTelefono(Locale telefono) {
  final admitido = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == telefono.languageCode,
  );
  return lookupAppLocalizations(
    admitido ? Locale(telefono.languageCode) : const Locale('es'),
  );
}

/// Mensaje de datos con la app en segundo plano o cerrada (spec 024, T-10).
///
/// Firebase lo ejecuta en un aislado propio, sin árbol de widgets: aquí se
/// leen la sesión (almacenamiento seguro) y la preferencia de cada tipo
/// (recargada de disco porque el aislado de la app pudo cambiarla) y se muestra la notificación del sistema con los textos de los
/// ARB. Nunca lanza ni registra nada de la carga.
@pragma('vm:entry-point')
Future<void> manejarMensajeEnSegundoPlano(RemoteMessage mensaje) async {
  try {
    DartPluginRegistrant.ensureInitialized();
    final tokens = await leerTokensGuardados(
      AlmacenSesion(AlmacenSeguroFlutterSecureStorage()),
    );
    final recibe = await leerRecepcionDeAvisosActual();
    await mostrarAvisoEnSegundoPlano(
      datos: Map<String, Object?>.of(mensaje.data),
      textos: textosDelTelefono(PlatformDispatcher.instance.locale),
      haySesion: tokens != null,
      recibe: recibe,
      locales: NotificacionesLocalesPlugin(),
    );
    // Sin registro: ni la carga ni el error se escriben (R-12).
  } on Object {
    return;
  }
}
