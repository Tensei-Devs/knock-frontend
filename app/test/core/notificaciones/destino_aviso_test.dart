// Spec 024, §4.2: a dónde lleva tocar un aviso.
import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/actividad/presentation/cotizaciones_screen.dart';
import 'package:app/features/actividad/presentation/solicitud_detalle_screen.dart';
import 'package:app/features/maqueta/conversacion_real.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';
import '../../soporte/conversacion_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/montar_avisos.dart';
import '../../soporte/preparar_maqueta.dart';

final _es = lookupAppLocalizations(const Locale('es'));

/// El identificador que los dobles de solicitudes reconocen.
final _solicitud = 'b' * 24;

Map<String, Object?> _cotizacion() =>
    cargaValida('cotizacion_nueva', {'recurso': _solicitud});

class _Enlaces implements AbridorDeEnlaces {
  final abiertos = <Uri>[];

  @override
  Future<bool> abrir(Uri uri) async {
    abiertos.add(uri);
    return true;
  }
}

class _SinRed implements ResumenTrabajoRepository {
  @override
  Future<ResumenDeTrabajo> consultar({
    String? cursor,
    Future<void>? cancelar,
  }) => Future.error(const ServicioNoDisponibleFailure());
}

void main() {
  prepararPruebasDeMaqueta();

  group('CA_024_03 una cotización nueva abre la comparación', () {
    void comprobar(AppConAvisos app) {
      expect(ubicacion(app.contenedor), Rutas.cotizaciones(_solicitud));
      expect(find.byType(CotizacionesScreen), findsOneWidget);
      expect(app.solicitudes.comparadas, contains(_solicitud));
    }

    testWidgets('CA_024_03 con la app en segundo plano', (tester) async {
      final app = await montarConAvisos(tester);

      app.servicio.tocar(_cotizacion());
      await tester.pumpAndSettle();

      comprobar(app);
    });

    testWidgets('CA_024_03 con la app cerrada', (tester) async {
      final app = await montarConAvisos(tester, inicial: _cotizacion());

      comprobar(app);
    });

    testWidgets('CA_024_03 en primer plano con «Ver»', (tester) async {
      final app = await montarConAvisos(tester);

      app.servicio.recibir(_cotizacion());
      await tester.pumpAndSettle();
      expect(app.solicitudes.comparadas, isEmpty);
      await tester.tap(find.text(_es.avisoVer));
      await tester.pumpAndSettle();

      comprobar(app);
    });
  });

  testWidgets('CA_024_06 un mensaje nuevo abre su conversación y ninguna otra '
      'app', (tester) async {
    final enlaces = _Enlaces();
    final app = await montarConAvisos(
      tester,
      extra: [abridorDeEnlacesProvider.overrideWithValue(enlaces)],
    );

    app.servicio.tocar(cargaValida('mensaje_nuevo'));
    await tester.pumpAndSettle();

    final pantalla = tester.widget<ConversacionReal>(
      find.byType(ConversacionReal),
    );
    expect(pantalla.conversacionId, cargaValida('mensaje_nuevo')['recurso']);
    expect(app.conversacion.lecturasDeDetalle, 1);
    expect(enlaces.abiertos, isEmpty);
  });

  group('R-06 los avisos de técnico solo abren Trabajo', () {
    for (final evento in [
      'solicitud_nueva',
      'cotizacion_vencida',
      'cotizacion_aceptada',
    ]) {
      testWidgets('R-06 $evento abre Trabajo con el rol', (tester) async {
        final app = await montarConAvisos(tester, esTecnico: true);

        app.servicio.tocar(cargaValida(evento));
        await tester.pumpAndSettle();

        expect(ubicacion(app.contenedor), Rutas.trabajo);
      });

      testWidgets('R-06 $evento sin el rol lleva a Inicio', (tester) async {
        final app = await montarConAvisos(tester);

        app.servicio.tocar(cargaValida(evento));
        await tester.pumpAndSettle();

        expect(ubicacion(app.contenedor), Rutas.inicio);
      });
    }
  });

  group('CA_024_19 sin conexión la pantalla destino ofrece reintentar', () {
    for (final (evento, pantalla) in [
      ('cotizacion_nueva', CotizacionesScreen),
      ('solicitud_sin_tecnicos', SolicitudDetalleScreen),
    ]) {
      testWidgets('CA_024_19 $evento', (tester) async {
        final solicitudes = SolicitudesContadas()
          ..falla = const ServicioNoDisponibleFailure();
        final app = await montarConAvisos(tester, solicitudes: solicitudes);

        app.servicio.tocar(cargaValida(evento, {'recurso': _solicitud}));
        await tester.pumpAndSettle();

        expect(find.byType(pantalla), findsOneWidget);
        expect(find.text(_es.errorSinConexion), findsOneWidget);
        // La carga no se usa para inventar datos de la solicitud.
        expect(find.textContaining('Plomería'), findsNothing);

        solicitudes.falla = null;
        await tester.tap(find.text(_es.inicioReintentar));
        await tester.pumpAndSettle();
        expect(find.text(_es.errorSinConexion), findsNothing);
      });
    }

    testWidgets('CA_024_19 mensaje_nuevo', (tester) async {
      final chat = ConversacionFalsa()
        ..errorDeLectura = const ServicioNoDisponibleFailure();
      final app = await montarConAvisos(tester, conversacion: chat);

      app.servicio.tocar(cargaValida('mensaje_nuevo'));
      await tester.pumpAndSettle();

      expect(find.text(_es.errorSinConexion), findsOneWidget);
      chat.errorDeLectura = null;
      await tester.tap(find.text(_es.bloqueosReintentar));
      await tester.pumpAndSettle();
      expect(find.text(_es.errorSinConexion), findsNothing);
    });

    testWidgets('CA_024_19 solicitud_nueva en Trabajo', (tester) async {
      final app = await montarConAvisos(
        tester,
        esTecnico: true,
        maqueta: true,
        extra: [
          solicitudesRealesActivasProvider.overrideWithValue(true),
          resumenTrabajoRepositoryProvider.overrideWithValue(_SinRed()),
        ],
      );

      app.servicio.tocar(cargaValida('solicitud_nueva'));
      await tester.pumpAndSettle();

      expect(ubicacion(app.contenedor), Rutas.trabajo);
      expect(find.text(_es.opinionesReintentar), findsWidgets);
    });
  });
}
