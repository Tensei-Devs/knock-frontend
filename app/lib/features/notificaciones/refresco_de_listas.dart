import 'dart:async';

import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/features/actividad/actividad.dart'
    show
        cotizacionesRealesProvider,
        solicitudRealDetalleProvider,
        solicitudesRealesControllerProvider,
        visitaRealProvider;
import 'package:app/features/actividad/presentation/cotizaciones_controller.dart'
    show cotizacionesProvider;
import 'package:app/features/actividad/presentation/solicitud_detalle_screen.dart'
    show solicitudDetalleProvider;
import 'package:app/features/bandeja_avisos/bandeja_avisos.dart'
    show bandejaAvisosControllerProvider;
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/tecnico/tecnico.dart'
    show reputacionControllerProvider;
import 'package:app/features/trabajo/trabajo.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Vuelve a pedir las listas y el detalle que [carga] afecta (spec 024, R-07).
/// Lo que nadie está mirando no se pide.
void refrescarPorAviso(Ref ref, CargaAviso carga) {
  final id = carga.recurso.valor;
  switch (carga.evento) {
    case EventoAviso.cotizacionNueva || EventoAviso.solicitudSinTecnicos:
      ref
        ..invalidate(solicitudDetalleProvider(id))
        ..invalidate(cotizacionesProvider(id))
        ..invalidate(solicitudesRealesControllerProvider)
        ..invalidate(solicitudRealDetalleProvider(id))
        ..invalidate(cotizacionesRealesProvider);
    case EventoAviso.solicitudNueva ||
        EventoAviso.cotizacionAceptada ||
        EventoAviso.cotizacionVencida:
      ref
        ..invalidate(resumenTrabajoProvider)
        ..invalidate(solicitudesRecibidasProvider)
        ..invalidate(cotizacionesEnviadasProvider);
    case EventoAviso.opinionNueva:
      ref.invalidate(reputacionControllerProvider);
    case EventoAviso.recuperacionSolicitada:
      ref.invalidate(bandejaAvisosControllerProvider);
    case EventoAviso.visitaBloqueada:
      ref
        ..invalidate(bandejaAvisosControllerProvider)
        ..invalidate(visitaRealProvider(id));
    case EventoAviso.mensajeNuevo:
      ref.invalidate(mensajesPorSolicitudProvider);
      // Crear el globo abriría el canal: solo se actualiza el que ya existe.
      if (ref.exists(globoProvider)) {
        unawaited(ref.read(globoProvider.notifier).actualizar());
      }
  }
}
