// Spec 024 (KNOCK-60, T-10): la notificación del sistema que se arma con una
// carga válida. Cargas ficticias; sin plugin ni teléfono.
import 'dart:ui';

import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/core/notificaciones/texto_aviso.dart';
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';

CargaAviso _carga(EventoAviso evento, [Map<String, Object?>? datos]) =>
    CargaAviso.desde(datos ?? cargaValida(evento.contrato))!;

void main() {
  for (final idioma in ['es', 'en']) {
    final textos = lookupAppLocalizations(Locale(idioma));
    group('CA_024_01 la notificación del sistema en $idioma', () {
      for (final evento in EventoAviso.values) {
        test('CA_024_01 ${evento.contrato}: texto de los ARB, canal de su '
            'tipo y privada', () {
          final datos = cargaValida(evento.contrato);
          final n = armarNotificacionLocal(textos, _carga(evento), datos);
          final esperado = textoDeAviso(textos, evento);
          expect(n.titulo, esperado.titulo);
          expect(n.cuerpo, esperado.cuerpo);
          expect(n.tipo, evento.tipo);
          expect(n.nombreCanal, nombreDeCanal(textos, evento.tipo));
          expect(n.privada, isTrue);
          expect(n.avisoPublico, textos.avisoPublico);
          expect(
            n.etiqueta,
            '${evento.contrato}:${datos['recurso']}',
            reason: 'reemplaza a la anterior del mismo evento y recurso',
          );
        });
      }

      test('CA_024_01 el texto público no trae datos de la cuenta', () {
        expect(textos.avisoPublico.contains(RegExp(r'\d')), isFalse);
      });
    });
  }

  test('CA_024_01 los textos de los canales salen de los ARB', () {
    final es = lookupAppLocalizations(const Locale('es'));
    expect(
      nombreDeCanal(es, TipoAviso.cotizaciones),
      'Cotizaciones y solicitudes',
    );
    expect(nombreDeCanal(es, TipoAviso.mensajes), 'Mensajes');
    expect(nombreDeCanal(es, TipoAviso.visitas), 'Visitas y citas');
    expect(nombreDeCanal(es, TipoAviso.sistema), 'Cuenta y seguridad');
  });

  test('CA_024_01 cada tipo tiene su propio canal', () {
    final ids = {for (final t in TipoAviso.values) idDeCanal(t)};
    expect(ids, hasLength(TipoAviso.values.length));
  });

  test('R-02 nada que venga en la carga se muestra ni se conserva', () {
    final es = lookupAppLocalizations(const Locale('es'));
    final datos = cargaValida('cotizacion_nueva', {
      'titulo': 'Pague 5000 pesos',
      'body': 'Calle Falsa 123',
      'ruta': '/cuenta',
    });
    final n = armarNotificacionLocal(
      es,
      _carga(EventoAviso.cotizacionNueva, datos),
      datos,
    );
    expect(n.titulo, 'Recibiste una cotización');
    expect(n.datos.keys, isNot(contains('titulo')));
    expect(n.datos.keys, isNot(contains('body')));
    expect(n.datos.keys, isNot(contains('ruta')));
    // Lo que guarda es una carga que se vuelve a leer igual al tocarla.
    expect(
      CargaAviso.desde(n.datos)!.recurso,
      _carga(EventoAviso.cotizacionNueva).recurso,
    );
  });

  test('un mensaje conserva su conversación para el toque', () {
    final es = lookupAppLocalizations(const Locale('es'));
    final datos = cargaValida('mensaje_nuevo');
    final n = armarNotificacionLocal(
      es,
      _carga(EventoAviso.mensajeNuevo),
      datos,
    );
    expect(n.datos['conversacion'], datos['conversacion']);
  });

  test('CA_024_16 la representación en texto no revela nada', () {
    final es = lookupAppLocalizations(const Locale('es'));
    final datos = cargaValida('mensaje_nuevo');
    final n = armarNotificacionLocal(
      es,
      _carga(EventoAviso.mensajeNuevo),
      datos,
    );
    final texto = n.toString();
    expect(texto, contains('mensaje_nuevo'));
    expect(texto, isNot(contains(datos['recurso']! as String)));
    expect(texto, isNot(contains(datos['aviso']! as String)));
    expect(texto, isNot(contains(datos['conversacion']! as String)));
    expect(texto, isNot(contains(n.titulo)));
  });
}
