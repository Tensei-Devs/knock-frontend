// Spec 024 (KNOCK-60, T-10): lo que el adaptador pide al plugin de
// notificaciones locales. Sin teléfono: se prueban las piezas puras.
import 'dart:ui';

import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/features/notificaciones/data/notificaciones_locales_plugin.dart';
import 'package:app/features/notificaciones/data/segundo_plano_fcm.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/avisos.dart';

NotificacionLocal _notificacion(EventoAviso evento) {
  final datos = cargaValida(evento.contrato);
  return armarNotificacionLocal(
    lookupAppLocalizations(const Locale('es')),
    CargaAviso.desde(datos)!,
    datos,
  );
}

void main() {
  test('CA_024_01 el canal es el de su tipo, la etiqueta es evento:recurso y '
      'la visibilidad es privada', () {
    for (final evento in EventoAviso.values) {
      final n = _notificacion(evento);
      final d = detallesAndroidDe(n);
      expect(d.channelId, idDeCanal(evento.tipo));
      expect(d.channelName, n.nombreCanal);
      expect(d.tag, n.etiqueta);
      expect(d.visibility, NotificationVisibility.private);
      expect(d.icon, iconoDeNotificacion);
    }
  });

  test('CA_024_10 la misma etiqueta da siempre el mismo identificador', () {
    final a = idDeEtiqueta('cotizacion_nueva:${'a' * 24}');
    expect(idDeEtiqueta('cotizacion_nueva:${'a' * 24}'), a);
    expect(idDeEtiqueta('cotizacion_nueva:${'b' * 24}'), isNot(a));
    expect(a, isNonNegative);
  });

  test('el payload de un toque es la carga reducida y se lee de vuelta', () {
    final n = _notificacion(EventoAviso.mensajeNuevo);
    final texto = (n.datos.entries.map((e) => '"${e.key}":"${e.value}"'))
        .join(',');
    final leido = leerPayloadDeToque('{$texto}');
    expect(leido, n.datos);
    expect(CargaAviso.desde(leido!), isNotNull);
  });

  test('un payload ausente, roto o que no es un objeto se ignora', () {
    expect(leerPayloadDeToque(null), isNull);
    expect(leerPayloadDeToque('no es json'), isNull);
    expect(leerPayloadDeToque('[1,2]'), isNull);
    expect(leerPayloadDeToque('"texto"'), isNull);
  });

  test('R-14 los textos siguen el idioma del teléfono y, sin traducción, el '
      'español', () {
    expect(
      textosDelTelefono(const Locale('en', 'US')).avisoPublico,
      'You have a new notice',
    );
    expect(
      textosDelTelefono(const Locale('es', 'MX')).avisoPublico,
      'Tienes un aviso nuevo',
    );
    expect(
      textosDelTelefono(const Locale('fr')).avisoPublico,
      'Tienes un aviso nuevo',
    );
  });
}
