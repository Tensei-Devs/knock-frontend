import 'dart:async';

import 'package:app/core/config/modo_maqueta.dart';
import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/destino_aviso.dart';
import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/core/notificaciones/presentador_avisos.dart';
import 'package:app/core/notificaciones/refresco_por_aviso.dart';
import 'package:app/core/notificaciones/servicio_notificaciones.dart';
import 'package:app/core/notificaciones/texto_aviso.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/core/widgets/aviso_en_app.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Atiende las notificaciones del teléfono (specs 012 y 024).
///
/// Al tocar una abre su pantalla; sin sesión abre la entrada y descarta el
/// destino. Una carga que no se reconoce se ignora. `go` respeta el
/// `redirect` del router: un técnico sin el rol sigue sin entrar a Trabajo.
/// Con la app abierta muestra un aviso dentro de la app y la notificación
/// del sistema, y refresca lo afectado. Al cerrar la sesión quita también las notificaciones del sistema.
void abrirPantallaDesdeNotificaciones(Ref ref, GoRouter router) {
  BuildContext? contexto() => router.routerDelegate.navigatorKey.currentContext;

  void abrir(Map<String, Object?>? datos) {
    final destino = datos == null
        ? null
        : destinoDeAviso(datos, maqueta: ref.read(modoMaquetaProvider));
    if (destino == null || !ref.mounted) return;
    if (!ref.read(sesionIniciadaProvider)) {
      router.go(Rutas.entrar);
      return;
    }
    final carga = destino.carga;
    if (carga != null) ref.read(refrescoPorAvisoProvider)(carga);
    // La conversación va encima de lo que se ve, para poder volver.
    if (carga?.evento == EventoAviso.mensajeNuevo) {
      unawaited(router.push<void>(destino.ruta));
    } else {
      router.go(destino.ruta);
    }
  }

  void mostrar(Map<String, Object?> datos) {
    final carga = CargaAviso.desde(datos);
    if (carga == null || !ref.mounted) return;
    final decision = ref
        .read(presentadorAvisosProvider.notifier)
        .recibir(carga);
    if (decision == DecisionAviso.descartar) return;
    ref.read(refrescoPorAvisoProvider)(carga);
    final donde = contexto();
    if (decision != DecisionAviso.mostrar || donde == null) return;
    final textos = AppLocalizations.of(donde);
    final texto = textoDeAviso(textos, carga.evento);
    // KNOCK-288, a pedido del equipo (se aparta de la spec 024, R-07, que con
    // la app abierta solo pedía el aviso interno): también la notificación
    // del sistema, con los mismos textos y la misma carga que en segundo
    // plano. No sale si se descartó ni si la conversación está a la vista.
    unawaited(
      ref
          .read(notificacionesLocalesProvider)
          .mostrar(armarNotificacionLocal(textos, carga, datos))
          .catchError((_) {}),
    );
    // Con varios seguidos se ve solo el último.
    ScaffoldMessenger.of(donde)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        avisoEnApp(
          titulo: texto.titulo,
          cuerpo: texto.cuerpo,
          accion: textos.avisoVer,
          alVer: () => abrir(datos),
        ),
      );
  }

  final servicio = ref.read(servicioNotificacionesProvider);
  final toques = servicio.toques.listen(abrir);
  final recibidas = servicio.enPrimerPlano.listen(mostrar);
  ref.onDispose(toques.cancel);
  ref.onDispose(recibidas.cancel);
  // El aviso de una cuenta no queda a la vista al cerrar la sesión (R-10).
  ref.listen(sesionIniciadaProvider, (_, conSesion) {
    if (conSesion) return;
    final donde = contexto();
    if (donde != null) ScaffoldMessenger.of(donde).removeCurrentSnackBar();
    // Y las del sistema: otra persona no debe ver lo de esta cuenta.
    unawaited(
      ref
          .read(notificacionesLocalesProvider)
          .cancelarTodas()
          .catchError((_) {}),
    );
  });
  unawaited(servicio.toqueInicial().then(abrir, onError: (_) {}));
}
