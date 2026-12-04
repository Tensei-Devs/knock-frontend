// Spec 024, §7: textos de los avisos. Cubre los seis eventos cuyo nombre
// coincide con el backend; los de solicitud cancelada y vencida esperan la
// enmienda de nombres (backend 037, nota del 2026-11-27), por eso estas
// pruebas todavía no llevan el identificador de CA-01 ni de CA-02.
import 'dart:ui';

import 'package:app/core/notificaciones/contenido_notificacion.dart';
import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/core/notificaciones/texto_aviso.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

const _esperados = {
  'es': {
    EventoAviso.solicitudNueva: (
      'Tienes una solicitud nueva',
      'Revísala y cotiza antes de que venza.',
    ),
    EventoAviso.cotizacionNueva: (
      'Recibiste una cotización',
      'Ábrela para compararla.',
    ),
    EventoAviso.cotizacionAceptada: (
      'Te eligieron para un trabajo',
      'Revisa el día y la hora de la visita.',
    ),
    EventoAviso.solicitudSinTecnicos: (
      'Todavía no hay técnicos disponibles',
      'Tu solicitud sigue abierta. Revisa el detalle.',
    ),
    EventoAviso.cotizacionVencida: (
      'Una solicitud que cotizaste venció',
      'El cliente no eligió a tiempo.',
    ),
    EventoAviso.mensajeNuevo: ('Tienes un mensaje nuevo', 'Ábrelo en Knock.'),
    EventoAviso.opinionNueva: (
      'Tienes una opinión nueva',
      'Léela en tu reputación.',
    ),
    EventoAviso.recuperacionSolicitada: (
      'Piden recuperar tu cuenta',
      'Si no fuiste tú, recházalo desde tus avisos.',
    ),
    EventoAviso.visitaBloqueada: (
      'Visita bloqueada',
      'Hubo tres intentos fallidos al confirmar la llegada y la visita quedó '
          'bloqueada. Revísala en la app.',
    ),
  },
  'en': {
    EventoAviso.solicitudNueva: (
      'You have a new request',
      'Check it and send a quote before it expires.',
    ),
    EventoAviso.cotizacionNueva: ('You got a quote', 'Open it to compare.'),
    EventoAviso.cotizacionAceptada: (
      'You were chosen for a job',
      'Check the visit day and time.',
    ),
    EventoAviso.solicitudSinTecnicos: (
      'No pros available yet',
      'Your request is still open. Check the details.',
    ),
    EventoAviso.cotizacionVencida: (
      'A request you quoted expired',
      'The client did not choose in time.',
    ),
    EventoAviso.mensajeNuevo: ('You have a new message', 'Open it in Knock.'),
    EventoAviso.opinionNueva: (
      'You have a new review',
      'Read it in your reputation.',
    ),
    EventoAviso.recuperacionSolicitada: (
      'Someone asked to recover your account',
      "If it wasn't you, reject it from your notices.",
    ),
    EventoAviso.visitaBloqueada: (
      'Visit locked',
      'There were three failed attempts to confirm the arrival and the visit '
          'is now locked. Check it in the app.',
    ),
  },
};

final _prohibidas = RegExp(
  r'c[oó]digo|direcci[oó]n|calle|colonia|\$|pesos|tel[eé]fono|whatsapp|\d{4}',
  caseSensitive: false,
);

void main() {
  for (final MapEntry(key: idioma, value: textos) in _esperados.entries) {
    test('R-03 textos genéricos y seguros en $idioma', () {
      final l10n = lookupAppLocalizations(Locale(idioma));
      expect(textos.keys.toSet(), EventoAviso.values.toSet());
      for (final evento in EventoAviso.values) {
        final texto = textoDeAviso(l10n, evento);
        expect((texto.titulo, texto.cuerpo), textos[evento]);
        for (final parte in [texto.titulo, texto.cuerpo]) {
          expect(esTextoSeguro(parte), isTrue, reason: parte);
          expect(_prohibidas.hasMatch(parte), isFalse, reason: parte);
        }
      }
    });
  }
}
