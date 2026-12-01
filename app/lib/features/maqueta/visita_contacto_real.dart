import 'dart:async';

import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/enlaces/enlaces.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/maqueta/boton_conversacion.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Escribirle en la app» de una visita o cita real: la conversación del
/// servidor con el técnico elegido (spec 047, CA-01 y D-04). La vista del
/// cliente de la visita no trae su identificador; sale de la cotización
/// aceptada de la solicitud.
class ChatDeVisitaReal extends ConsumerWidget {
  const ChatDeVisitaReal({super.key, required this.solicitudId});

  final String solicitudId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => BotonConversacion(
    etiqueta: 'Escribirle en la app',
    solicitudId: solicitudId,
    buscarTecnico: () async {
      final comparacion = await ref
          .read(act.solicitudesRealesRepositoryProvider)
          .cotizaciones(solicitudId);
      for (final cotizacion in comparacion.cotizaciones) {
        if (cotizacion.elegida) return cotizacion.tecnico.id;
      }
      throw const NoEncontradoFailure();
    },
    kind: Bk.pri,
  );
}

/// El contacto público del técnico de una visita real: llamar o escribir por
/// WhatsApp y, si no publicó ninguno, decirlo (spec 016, CA-21).
class ContactoDeVisitaReal extends ConsumerWidget {
  const ContactoDeVisitaReal({super.key, required this.visitaId});

  final String visitaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tecnico = ref.watch(act.visitaRealProvider(visitaId)).value?.tecnico;
    if (tecnico == null) return const SizedBox.shrink();
    final textos = AppLocalizations.of(context);
    final telefono = tecnico.telefono;
    final whatsapp = tecnico.whatsapp;
    final llamada = telefono == null ? null : Enlaces.llamada(telefono);
    final chat = whatsapp == null ? null : Enlaces.whatsapp(whatsapp);
    if (llamada == null && chat == null) {
      return sMut(textos.cotizacionSinTelefono);
    }
    return stack([
      if (llamada != null)
        BtnK(
          textos.visitaLlamar,
          () => _abrir(
            context,
            ref,
            llamada,
            textos.visitaNoSePudoAbrir(telefono!),
          ),
          kind: Bk.sec,
          icon: 'phone',
        ),
      if (chat != null)
        BtnK(
          textos.visitaWhatsapp,
          () =>
              _abrir(context, ref, chat, textos.visitaNoSePudoAbrir(whatsapp!)),
          kind: Bk.sec,
          icon: 'chat',
        ),
    ], gap: 8);
  }
}

/// «Cómo llegar» de una cita real en taller: la app de mapas con la dirección
/// que mandó el servidor (spec 016, CA-04 y R-05).
class ComoLlegarReal extends ConsumerWidget {
  const ComoLlegarReal({super.key, required this.visitaId});

  final String visitaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final direccion = ref
        .watch(act.visitaRealProvider(visitaId))
        .value
        ?.direccion;
    if (direccion == null || direccion.isEmpty) return const SizedBox.shrink();
    final textos = AppLocalizations.of(context);
    return BtnK(
      textos.visitaComoLlegar,
      () =>
          _abrir(context, ref, Enlaces.mapa(direccion), textos.visitaSinMapas),
      icon: 'route',
    );
  }
}

/// Abre [enlace] en la app del sistema; si no se puede, avisa sin bloquear.
void _abrir(BuildContext context, WidgetRef ref, Uri enlace, String aviso) {
  final mensajero = ScaffoldMessenger.maybeOf(context);
  final abridor = ref.read(abridorDeEnlacesProvider);
  unawaited(
    abridor.abrir(enlace).then((abierto) {
      if (!abierto) {
        mensajero?.showSnackBar(SnackBar(content: Text(aviso)));
      }
    }),
  );
}
