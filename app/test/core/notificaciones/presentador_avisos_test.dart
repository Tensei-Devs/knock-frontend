// Spec 024: qué se hace con cada aviso que llega (preferencias, sesión y
// repetidos).
import 'package:app/core/notificaciones/avisos_provider.dart';
import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/core/notificaciones/presentador_avisos.dart';
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/actividad/presentation/solicitud_detalle_screen.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/montar_avisos.dart';
import '../../soporte/notificaciones_locales_falsas.dart';

final _es = lookupAppLocalizations(const Locale('es'));
final _solicitud = 'b' * 24;

CargaAviso _carga(String evento, [int n = 1]) => CargaAviso.desde(
  cargaValida(evento, {
    'aviso': '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}',
  }),
)!;

ProviderContainer _contenedor({bool sesion = true}) {
  final c = ProviderContainer(overrides: [conSesion(iniciada: sesion)]);
  addTearDown(c.dispose);
  return c;
}

DecisionAviso _recibir(ProviderContainer c, CargaAviso carga) =>
    c.read(presentadorAvisosProvider.notifier).recibir(carga);

void main() {
  group('CA_024_13 un tipo apagado no se muestra', () {
    test('CA_024_13 Mensajes apagado solo refresca; los demás se muestran', () {
      final c = _contenedor();
      c
          .read(avisosProvider.notifier)
          .elegir(TipoAviso.mensajes, recibir: false);

      expect(
        _recibir(c, _carga('mensaje_nuevo', 1)),
        DecisionAviso.soloRefrescar,
      );
      expect(_recibir(c, _carga('cotizacion_nueva', 2)), DecisionAviso.mostrar);
    });

    test('CA_024_13 los avisos de sistema no se pueden apagar', () {
      final c = _contenedor();
      c.read(avisosProvider.notifier).elegir(TipoAviso.sistema, recibir: false);

      expect(c.read(avisosProvider).recibe(TipoAviso.sistema), isTrue);
    });

    testWidgets('CA_024_13 sin aviso en la app, pero la pantalla abierta se '
        'refresca', (tester) async {
      final app = await montarConAvisos(tester);
      app.contenedor
          .read(avisosProvider.notifier)
          .elegir(TipoAviso.cotizaciones, recibir: false);
      app.servicio.tocar(
        cargaValida('solicitud_sin_tecnicos', {'recurso': _solicitud}),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SolicitudDetalleScreen), findsOneWidget);
      final antes = app.solicitudes.consultadas.length;

      app.servicio.recibir(
        cargaValida('cotizacion_nueva', {'recurso': _solicitud}),
      );
      await tester.pumpAndSettle();

      expect(find.text(_es.avisoCotizacionNuevaTitulo), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
      expect(app.solicitudes.consultadas.length, antes + 1);
    });
  });

  group('CA_024_14 sin sesión no hay avisos', () {
    test('CA_024_14 un aviso recibido se descarta', () {
      final c = _contenedor(sesion: false);

      expect(_recibir(c, _carga('cotizacion_nueva')), DecisionAviso.descartar);
    });

    testWidgets('CA_024_14 no se muestra nada en la app', (tester) async {
      final app = await montarConAvisos(tester, sesionIniciada: false);

      app.servicio.recibir(cargaValida('cotizacion_nueva'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
      expect(app.solicitudes.comparadas, isEmpty);
    });

    for (final cerrada in [false, true]) {
      testWidgets('CA_024_14 tocar un aviso abre Entrada y después de entrar '
          'va a Inicio (app cerrada: $cerrada)', (tester) async {
        final carga = cargaValida('cotizacion_nueva', {'recurso': _solicitud});
        final app = await montarConAvisos(
          tester,
          sesionIniciada: false,
          inicial: cerrada ? carga : null,
        );
        if (!cerrada) {
          app.servicio.tocar(carga);
          await tester.pumpAndSettle();
        }
        expect(ubicacion(app.contenedor), Rutas.entrar);

        app.contenedor.read(sesionIniciadaProvider.notifier).iniciar();
        await tester.pumpAndSettle();

        expect(ubicacion(app.contenedor), Rutas.inicio);
        expect(app.solicitudes.comparadas, isEmpty);
      });
    }
  });

  testWidgets('CA_024_E03 al cerrar la sesión se quitan las notificaciones '
      'del sistema', (tester) async {
    final locales = NotificacionesLocalesFalsas();
    final app = await montarConAvisos(
      tester,
      extra: [notificacionesLocalesProvider.overrideWithValue(locales)],
    );
    expect(locales.canceladas, 0);

    app.contenedor.read(sesionIniciadaProvider.notifier).cerrar();
    await tester.pumpAndSettle();

    expect(locales.canceladas, 1);
  });

  group('R-08 un aviso repetido se muestra una vez', () {
    test('R-08 el mismo `aviso` se descarta la segunda vez', () {
      final c = _contenedor();

      expect(_recibir(c, _carga('cotizacion_nueva')), DecisionAviso.mostrar);
      expect(_recibir(c, _carga('cotizacion_nueva')), DecisionAviso.descartar);
    });

    test('R-08 solo se recuerdan los últimos 100', () {
      final c = _contenedor();
      for (var i = 0; i <= 100; i++) {
        _recibir(c, _carga('cotizacion_nueva', i));
      }

      expect(
        _recibir(c, _carga('cotizacion_nueva', 100)),
        DecisionAviso.descartar,
      );
      expect(_recibir(c, _carga('cotizacion_nueva', 0)), DecisionAviso.mostrar);
    });

    test('R-10 al cerrar la sesión se olvidan', () {
      final c = _contenedor();
      _recibir(c, _carga('cotizacion_nueva'));

      c.read(sesionIniciadaProvider.notifier).cerrar();
      c.read(sesionIniciadaProvider.notifier).iniciar();

      expect(_recibir(c, _carga('cotizacion_nueva')), DecisionAviso.mostrar);
    });
  });
}
