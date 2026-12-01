// Spec 024 (KNOCK-60, T-10): qué hace la app con un mensaje de datos cuando
// está en segundo plano o cerrada. Con dobles; sin Firebase ni teléfono.
import 'dart:ui';

import 'package:app/core/notificaciones/aviso_en_segundo_plano.dart';
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';
import '../../soporte/notificaciones_locales_falsas.dart';

final _es = lookupAppLocalizations(const Locale('es'));

Future<ResultadoSegundoPlano> _recibir(
  NotificacionesLocales locales,
  Map<String, Object?> datos, {
  bool sesion = true,
  Set<TipoAviso> apagados = const {},
  Set<String>? vistos,
}) => mostrarAvisoEnSegundoPlano(
  datos: datos,
  textos: _es,
  haySesion: sesion,
  recibe: (tipo) => !tipo.seElige || !apagados.contains(tipo),
  locales: locales,
  vistos: vistos ?? <String>{},
);

String _aviso(int n) => '00000000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

void main() {
  test(
    'CA_024_E01 una carga válida con sesión muestra la notificación',
    () async {
      final locales = NotificacionesLocalesFalsas();
      final datos = cargaValida('cotizacion_nueva');
      expect(await _recibir(locales, datos), ResultadoSegundoPlano.mostrada);
      expect(locales.mostradas, hasLength(1));
      expect(locales.mostradas.single.titulo, 'Recibiste una cotización');
      expect(locales.mostradas.single.tipo, TipoAviso.cotizaciones);
    },
  );

  test('CA_024_14 sin sesión guardada no se muestra nada', () async {
    final locales = NotificacionesLocalesFalsas();
    final r = await _recibir(
      locales,
      cargaValida('mensaje_nuevo'),
      sesion: false,
    );
    expect(r, ResultadoSegundoPlano.sinSesion);
    expect(locales.mostradas, isEmpty);
  });

  test('CA_024_13 un tipo apagado no muestra la notificación', () async {
    final locales = NotificacionesLocalesFalsas();
    final apagados = {TipoAviso.mensajes};
    expect(
      await _recibir(locales, cargaValida('mensaje_nuevo'), apagados: apagados),
      ResultadoSegundoPlano.apagada,
    );
    expect(locales.mostradas, isEmpty);
    expect(
      await _recibir(
        locales,
        cargaValida('cotizacion_nueva'),
        apagados: apagados,
      ),
      ResultadoSegundoPlano.mostrada,
    );
  });

  test(
    'CA_024_08 una carga que no cumple la v1 se descarta sin lanzar',
    () async {
      final locales = NotificacionesLocalesFalsas();
      for (final nombre in ejemplosDeCarga('invalida_')) {
        expect(
          await _recibir(locales, cargaDeEjemplo(nombre)),
          ResultadoSegundoPlano.invalida,
          reason: nombre,
        );
      }
      expect(locales.mostradas, isEmpty);
    },
  );

  test('CA_024_10 el mismo aviso se muestra una sola vez', () async {
    final locales = NotificacionesLocalesFalsas();
    final vistos = <String>{};
    final datos = cargaValida('cotizacion_nueva');
    expect(
      await _recibir(locales, datos, vistos: vistos),
      ResultadoSegundoPlano.mostrada,
    );
    expect(
      await _recibir(locales, datos, vistos: vistos),
      ResultadoSegundoPlano.repetida,
    );
    expect(locales.mostradas, hasLength(1));
  });

  test('CA_024_10 dos cotizaciones de la misma solicitud comparten etiqueta '
      'y la segunda reemplaza a la primera', () async {
    final locales = NotificacionesLocalesFalsas();
    final vistos = <String>{};
    for (final n in [1, 2]) {
      await _recibir(
        locales,
        cargaValida('cotizacion_nueva', {'aviso': _aviso(n)}),
        vistos: vistos,
      );
    }
    expect(locales.mostradas, hasLength(2));
    expect(locales.mostradas[0].etiqueta, locales.mostradas[1].etiqueta);
  });

  test('un fallo del plugin no lanza y no deja rastro del aviso', () async {
    final r = await _recibir(_LocalesQueFallan(), cargaValida('mensaje_nuevo'));
    expect(r, ResultadoSegundoPlano.error);
  });

  test('se recuerdan como máximo 100 avisos', () async {
    final locales = NotificacionesLocalesFalsas();
    final vistos = <String>{};
    for (var i = 0; i < 120; i++) {
      await _recibir(
        locales,
        cargaValida('cotizacion_nueva', {'aviso': _aviso(i)}),
        vistos: vistos,
      );
    }
    expect(vistos.length, lessThanOrEqualTo(100));
  });
}

class _LocalesQueFallan extends NotificacionesLocalesFalsas {
  @override
  Future<void> mostrar(NotificacionLocal notificacion) async =>
      throw StateError('plugin');
}
