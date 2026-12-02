// Spec 012 (KNOCK-60): adaptador de Firebase Cloud Messaging con una fuente
// falsa. Sin Firebase ni red; identificadores ficticios.
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/features/notificaciones/data/servicio_notificaciones_fcm.dart';
import 'package:firebase_messaging/firebase_messaging.dart'
    show AuthorizationStatus;
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/fakes_notificaciones.dart';
import '../../../soporte/fuente_fcm_falsa.dart';
import '../../../soporte/notificaciones_locales_falsas.dart';

void main() {
  group('estadoDePermisoFcm', () {
    test('CA_012_01 autorizado o provisional cuenta como concedido', () {
      expect(
        estadoDePermisoFcm(AuthorizationStatus.authorized),
        EstadoPermiso.concedido,
      );
      expect(
        estadoDePermisoFcm(AuthorizationStatus.provisional),
        EstadoPermiso.concedido,
      );
    });

    test('R-07 negado solo se cambia en Ajustes; sin decidir no se pidió', () {
      expect(
        estadoDePermisoFcm(AuthorizationStatus.denied),
        EstadoPermiso.denegadoParaSiempre,
      );
      expect(
        estadoDePermisoFcm(AuthorizationStatus.deniedPermanently),
        EstadoPermiso.denegadoParaSiempre,
      );
      expect(
        estadoDePermisoFcm(AuthorizationStatus.notDetermined),
        EstadoPermiso.sinPedir,
      );
    });
  });

  group('ServicioNotificacionesFcm', () {
    test('CA_012_01 entrega el identificador de FCM', () async {
      final fuente = FuenteFcmFalsa();
      expect(
        await ServicioNotificacionesFcm(fuente).obtenerIdentificador(),
        'fcm-prueba-1',
      );
    });

    test('sin identificador o vacío devuelve null', () async {
      final fuente = FuenteFcmFalsa(identificador: '');
      final servicio = ServicioNotificacionesFcm(fuente);
      expect(await servicio.obtenerIdentificador(), isNull);
      fuente.identificador = null;
      expect(await servicio.obtenerIdentificador(), isNull);
    });

    test('un fallo de FCM no rompe el inicio de sesión: null', () async {
      final fuente = FuenteFcmFalsa()..falloAlPedirToken = Exception('fcm');
      expect(
        await ServicioNotificacionesFcm(fuente).obtenerIdentificador(),
        isNull,
      );
    });

    test('R-07 pasa los mensajes recibidos en primer plano', () async {
      final fuente = FuenteFcmFalsa();
      final servicio = ServicioNotificacionesFcm(fuente);
      final recibida = servicio.enPrimerPlano.first;

      fuente.recibir({'tipo': 'mensajes'});

      expect(await recibida, {'tipo': 'mensajes'});
    });

    test('CA_012_02 borrar invalida el identificador en FCM', () async {
      final fuente = FuenteFcmFalsa();
      await ServicioNotificacionesFcm(fuente).borrarIdentificador();
      expect(fuente.borrados, 1);
      expect(fuente.identificador, isNull);
    });

    test('CA_012_03 pasa los toques y la carga inicial tal cual', () async {
      final fuente = FuenteFcmFalsa()
        ..cargaInicial = {'tipo': 'visitas', 'destino': 'actividad'};
      final servicio = ServicioNotificacionesFcm(fuente);
      expect(await servicio.toqueInicial(), {
        'tipo': 'visitas',
        'destino': 'actividad',
      });
      final primero = servicio.toques.first;
      fuente.tocar({'tipo': 'mensajes'});
      expect(await primero, {'tipo': 'mensajes'});
    });
  });

  group('ServicioNotificacionesFcm con notificaciones del sistema', () {
    test(
      'CA_024_E02 el toque de una notificación local llega como toque',
      () async {
        final locales = NotificacionesLocalesFalsas();
        final servicio = ServicioNotificacionesFcm(FuenteFcmFalsa(), locales);
        final toque = servicio.toques.first;

        locales.tocar({'evento': 'cotizacion_nueva'});

        expect(await toque, {'evento': 'cotizacion_nueva'});
      },
    );

    test('los toques de FCM y los locales llegan por el mismo flujo', () async {
      final fuente = FuenteFcmFalsa();
      final locales = NotificacionesLocalesFalsas();
      final servicio = ServicioNotificacionesFcm(fuente, locales);
      final recibidos = <Map<String, Object?>>[];
      final suscripcion = servicio.toques.listen(recibidos.add);

      fuente.tocar({'tipo': 'mensajes'});
      locales.tocar({'tipo': 'visitas'});
      await Future<void>.delayed(Duration.zero);
      await suscripcion.cancel();
      locales.tocar({'tipo': 'sistema'});
      await Future<void>.delayed(Duration.zero);

      expect(recibidos, [
        {'tipo': 'mensajes'},
        {'tipo': 'visitas'},
      ]);
    });

    test('la app abierta por una notificación local trae su carga', () async {
      final locales = NotificacionesLocalesFalsas()
        ..inicial = {'evento': 'mensaje_nuevo'};
      final servicio = ServicioNotificacionesFcm(FuenteFcmFalsa(), locales);
      expect(await servicio.toqueInicial(), {'evento': 'mensaje_nuevo'});
    });

    test('la carga inicial de FCM va primero', () async {
      final fuente = FuenteFcmFalsa()..cargaInicial = {'tipo': 'visitas'};
      final locales = NotificacionesLocalesFalsas()
        ..inicial = {'evento': 'mensaje_nuevo'};
      final servicio = ServicioNotificacionesFcm(fuente, locales);
      expect(await servicio.toqueInicial(), {'tipo': 'visitas'});
    });
  });

  group('GestorPermisosFcm', () {
    test('R-06 el permiso de notificaciones lo lee y lo pide FCM', () async {
      final fuente = FuenteFcmFalsa();
      final gestor = GestorPermisosFcm(fuente);
      expect(
        await gestor.estado(PermisoApp.notificaciones),
        EstadoPermiso.sinPedir,
      );
      expect(
        await gestor.pedir(PermisoApp.notificaciones),
        EstadoPermiso.concedido,
      );
      expect(fuente.permisosPedidos, 1);
      expect(
        await gestor.estado(PermisoApp.notificaciones),
        EstadoPermiso.concedido,
      );
    });

    test('la ubicación sigue con el otro gestor', () async {
      final fuente = FuenteFcmFalsa();
      final gestor = GestorPermisosFcm(
        fuente,
        otros: GestorPermisosFalso(estadoInicial: EstadoPermiso.concedido),
      );
      expect(
        await gestor.estado(PermisoApp.ubicacion),
        EstadoPermiso.concedido,
      );
      expect(fuente.permisosPedidos, 0);
    });

    test('R-07 abre los ajustes de la app', () async {
      final fuente = FuenteFcmFalsa();
      await GestorPermisosFcm(fuente).abrirAjustes();
      expect(fuente.ajustesAbiertos, 1);
    });
  });

  group('temas', () {
    test(
      'CA_012_E05 el servicio suscribe y desuscribe por la fuente',
      () async {
        final fuente = FuenteFcmFalsa();
        final servicio = ServicioNotificacionesFcm(fuente);
        await servicio.suscribirTema('promociones');
        expect(fuente.temas, {'promociones'});
        await servicio.desuscribirTema('promociones');
        expect(fuente.temas, isEmpty);
      },
    );
  });
}
