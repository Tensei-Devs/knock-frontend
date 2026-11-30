// Spec 024, CA-15: permiso de notificaciones negado, con el gestor real de FCM
// sobre una fuente falsa.
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/notificaciones/data/servicio_notificaciones_fcm.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/fuente_fcm_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/montar_avisos.dart';

final _es = lookupAppLocalizations(const Locale('es'));

void main() {
  testWidgets('CA_024_15 con el permiso negado Configuración lo explica, abre '
      'los ajustes y la app sigue funcionando', (tester) async {
    final fcm = FuenteFcmFalsa(
      estadoPermiso: estadoDePermisoFcm(AuthorizationStatus.denied),
    );
    final solicitudes = SolicitudesContadas();
    final container = await montarApp(
      tester,
      esTecnico: false,
      extra: [
        gestorPermisosProvider.overrideWithValue(GestorPermisosFcm(fcm)),
        solicitudRepositoryProvider.overrideWithValue(solicitudes),
        intervaloRefrescoSolicitudProvider.overrideWithValue(null),
      ],
    );

    container.read(appRouterProvider).go(Rutas.configuracion);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Las notificaciones están apagadas en tu teléfono'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text(_es.avisosAbrirAjustes));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_es.avisosAbrirAjustes));
    await tester.pumpAndSettle();
    expect(fcm.ajustesAbiertos, 1);
    expect(fcm.permisosPedidos, 0);

    // El cambio se ve al abrir la pantalla: se pide al servidor.
    container.read(appRouterProvider).go(Rutas.solicitud('b' * 24));
    await tester.pumpAndSettle();
    expect(solicitudes.consultadas, ['b' * 24]);
    expect(find.textContaining('Gotea la llave'), findsOneWidget);
  });
}
