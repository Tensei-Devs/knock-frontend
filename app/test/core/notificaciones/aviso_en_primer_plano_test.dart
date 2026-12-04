// Spec 024, R-07: avisos que llegan con la app abierta.
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';
import '../../soporte/montar_avisos.dart';
import '../../soporte/notificaciones_locales_falsas.dart';
import '../../soporte/preparar_maqueta.dart';

final _es = lookupAppLocalizations(const Locale('es'));

/// Globo ya conectado con un mensaje sin leer.
class _Globo extends GloboController {
  @override
  EstadoGlobo build() => const EstadoGlobo(total: 1, conectado: true);
}

class _Resumen implements ResumenTrabajoRepository {
  var consultas = 0;

  @override
  Future<ResumenDeTrabajo> consultar({String? cursor, Future<void>? cancelar}) {
    consultas++;
    return Future.error(Exception('sin datos'));
  }
}

const _otra = 'dddddddddddddddddddddddd';

Map<String, Object?> _mensaje(String aviso, [Map<String, Object?>? cambios]) =>
    cargaValida('mensaje_nuevo', {
      'aviso': '00000000-0000-4000-8000-0000000000$aviso',
      ...?cambios,
    });

void main() {
  prepararPruebasDeMaqueta();

  group('CA_024_12 mensajes con la app abierta', () {
    testWidgets('CA_024_12 de la conversación abierta no se muestra nada', (
      tester,
    ) async {
      final app = await montarConAvisos(tester);
      app.servicio.tocar(cargaValida('mensaje_nuevo'));
      await tester.pumpAndSettle();

      app.servicio.recibir(_mensaje('aa'));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('CA_024_12 de otra conversación se avisa y sube el globo', (
      tester,
    ) async {
      final app = await montarConAvisos(
        tester,
        extra: [globoProvider.overrideWith(_Globo.new)],
      );
      app.servicio.tocar(cargaValida('mensaje_nuevo'));
      await tester.pumpAndSettle();
      expect(app.contenedor.read(globoProvider).total, 1);

      app.servicio.recibir(
        _mensaje('bb', {'recurso': _otra, 'conversacion': _otra}),
      );
      await tester.pumpAndSettle();

      expect(find.text(_es.avisoMensajeNuevoTitulo), findsOneWidget);
      expect(app.contenedor.read(globoProvider).total, 3);
    });

    testWidgets('CA_024_12 al salir de la conversación vuelve a avisar', (
      tester,
    ) async {
      final app = await montarConAvisos(tester);
      app.servicio.tocar(cargaValida('mensaje_nuevo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(_es.conversacionAtras));
      await tester.pumpAndSettle();

      app.servicio.recibir(_mensaje('cc'));
      await tester.pumpAndSettle();

      expect(find.text(_es.avisoMensajeNuevoTitulo), findsOneWidget);
    });
  });

  group('KNOCK-288 con la app abierta también la notificación del sistema', () {
    testWidgets('KNOCK-288 sale con los textos del ARB y el aviso interno', (
      tester,
    ) async {
      final locales = NotificacionesLocalesFalsas();
      final app = await montarConAvisos(
        tester,
        extra: [notificacionesLocalesProvider.overrideWithValue(locales)],
      );

      app.servicio.recibir(cargaValida('cotizacion_nueva'));
      await tester.pumpAndSettle();

      expect(find.text(_es.avisoCotizacionNuevaTitulo), findsOneWidget);
      expect(locales.mostradas, hasLength(1));
      expect(locales.mostradas.single.titulo, _es.avisoCotizacionNuevaTitulo);
    });

    testWidgets('KNOCK-288 no sale de la conversación a la vista ni repetido', (
      tester,
    ) async {
      final locales = NotificacionesLocalesFalsas();
      final app = await montarConAvisos(
        tester,
        extra: [notificacionesLocalesProvider.overrideWithValue(locales)],
      );
      app.servicio.tocar(cargaValida('mensaje_nuevo'));
      await tester.pumpAndSettle();

      app.servicio.recibir(_mensaje('aa'));
      app.servicio.recibir(_mensaje('aa'));
      await tester.pumpAndSettle();

      expect(locales.mostradas, isEmpty);
    });
  });

  testWidgets('R-07 el aviso dura 6 segundos y solo queda el último', (
    tester,
  ) async {
    final app = await montarConAvisos(tester);

    app.servicio.recibir(cargaValida('cotizacion_nueva'));
    await tester.pumpAndSettle();
    app.servicio.recibir(cargaValida('solicitud_sin_tecnicos'));
    await tester.pumpAndSettle();

    expect(find.text(_es.avisoCotizacionNuevaTitulo), findsNothing);
    expect(find.text(_es.avisoSolicitudSinTecnicosTitulo), findsOneWidget);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('R-02 una carga inválida no muestra texto', (tester) async {
    final app = await montarConAvisos(tester);

    app.servicio.recibir(cargaDeEjemplo('invalida_evento_desconocido'));
    app.servicio.recibir({'tipo': 'sistema', 'titulo': 'texto ajeno'});
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('texto ajeno'), findsNothing);
  });

  testWidgets('R-07 un aviso de técnico vuelve a pedir Trabajo', (
    tester,
  ) async {
    final resumen = _Resumen();
    final app = await montarConAvisos(
      tester,
      esTecnico: true,
      maqueta: true,
      extra: [
        solicitudesRealesActivasProvider.overrideWithValue(true),
        resumenTrabajoRepositoryProvider.overrideWithValue(resumen),
      ],
    );
    app.servicio.tocar(cargaValida('solicitud_nueva'));
    await tester.pumpAndSettle();
    final antes = resumen.consultas;
    expect(antes, greaterThan(0));

    app.servicio.recibir(
      cargaValida('cotizacion_vencida', {
        'aviso': '00000000-0000-4000-8000-0000000000dd',
      }),
    );
    await tester.pumpAndSettle();

    expect(resumen.consultas, antes + 1);
  });
}
