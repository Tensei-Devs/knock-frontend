import 'dart:async';
import 'dart:convert';

import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Ícono pequeño monocromo de las notificaciones (`res/drawable`).
const iconoDeNotificacion = 'ic_stat_knock';

/// Detalles de Android de [n]: canal de su tipo, etiqueta `evento:recurso` y
/// visibilidad privada (spec 024, R-08 y §7).
AndroidNotificationDetails detallesAndroidDe(NotificacionLocal n) =>
    AndroidNotificationDetails(
      idDeCanal(n.tipo),
      n.nombreCanal,
      icon: iconoDeNotificacion,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.message,
      visibility: n.privada
          ? NotificationVisibility.private
          : NotificationVisibility.public,
      tag: n.etiqueta,
    );

/// Identificador numérico estable de [etiqueta]; junto con la etiqueta decide
/// qué notificación se reemplaza.
int idDeEtiqueta(String etiqueta) {
  var hash = 0;
  for (final unidad in etiqueta.codeUnits) {
    hash = (hash * 31 + unidad) & 0x7fffffff;
  }
  return hash;
}

/// [NotificacionesLocales] sobre `flutter_local_notifications` (spec 024,
/// D-02). La carga viaja en el `payload` de un `PendingIntent` inmutable que
/// crea el plugin; no se programa nada, así que no se guarda en disco.
class NotificacionesLocalesPlugin implements NotificacionesLocales {
  NotificacionesLocalesPlugin([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _toques = StreamController<Map<String, Object?>>.broadcast();
  Future<void>? _inicio;

  /// Inicia el plugin una sola vez; es seguro llamarlo varias veces. Hay que
  /// hacerlo al arrancar para no perder el toque que abrió la app.
  Future<void> iniciar() => _inicio ??= _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings(iconoDeNotificacion),
    ),
    onDidReceiveNotificationResponse: (respuesta) {
      final datos = leerPayloadDeToque(respuesta.payload);
      if (datos != null) _toques.add(datos);
    },
  );

  @override
  Future<void> mostrar(NotificacionLocal notificacion) async {
    await iniciar();
    // Crear un canal que ya existe no lo cambia: el nombre queda como estaba.
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          AndroidNotificationChannel(
            idDeCanal(notificacion.tipo),
            notificacion.nombreCanal,
            importance: Importance.high,
          ),
        );
    await _plugin.show(
      id: idDeEtiqueta(notificacion.etiqueta),
      title: notificacion.titulo,
      body: notificacion.cuerpo,
      notificationDetails: NotificationDetails(
        android: detallesAndroidDe(notificacion),
      ),
      payload: jsonEncode(notificacion.datos),
    );
  }

  @override
  Future<void> cancelarTodas() async {
    await iniciar();
    await _plugin.cancelAll();
  }

  @override
  Stream<Map<String, Object?>> get toques => _toques.stream;

  @override
  Future<Map<String, Object?>?> toqueInicial() async {
    await iniciar();
    final detalles = await _plugin.getNotificationAppLaunchDetails();
    if (detalles == null || !detalles.didNotificationLaunchApp) return null;
    return leerPayloadDeToque(detalles.notificationResponse?.payload);
  }
}

/// Lee el `payload` de un toque; `null` si no es un objeto JSON. Solo llegan
/// notificaciones que la propia app mostró, y de todos modos la carga se
/// valida de nuevo antes de navegar (R-04).
Map<String, Object?>? leerPayloadDeToque(String? payload) {
  if (payload == null) return null;
  try {
    final datos = jsonDecode(payload);
    return datos is Map ? Map<String, Object?>.from(datos) : null;
  } on FormatException {
    return null;
  }
}
