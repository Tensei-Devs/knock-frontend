// KNOCK-267: «Revisar y editar mi solicitud» del asistente abría una pantalla
// en blanco (el paso 2 de la solicitud exigía un oficio que nadie había
// elegido). Solo datos ficticios.
import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/config/asistente_ia.dart';
import 'package:app/features/actividad/actividad.dart'
    show solicitudesRealesActivasProvider;
import 'package:app/features/asistente/asistente.dart';
import 'package:app/features/asistente/data/asistente_repository_api.dart';
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/pantallas_solicitud.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/preparar_maqueta.dart';

Future<void> _armar(WidgetTester tester, String categoria) async {
  final api = ApiFalsa(
    (_) => jsonOk({
      'categoria': categoria,
      'mensaje': 'Respuesta ficticia',
      'pideFoto': false,
      'seguridad': null,
      'origen': 'proveedor',
      'generadoPorIa': true,
    }),
  );
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const AsistenteChatReal(texto: 'Fuga de agua'),
      ),
      GoRoute(path: '/m/solicitar', builder: (_, _) => const SolicitarScreen()),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        conSesion(),
        asistenteIaActivoProvider.overrideWithValue(true),
        solicitudesRealesActivasProvider.overrideWithValue(true),
        asistenteRepositoryProvider.overrideWithValue(
          AsistenteRepositoryApi(
            transporte: api.transporte,
            url: urlApiPrueba,
            cache: AlmacenCacheEnMemoria(),
          ),
        ),
      ],
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('es'),
        routerConfig: router,
      ),
    ),
  );
  await asentarMaqueta(tester);
  final es = leerArb('es');
  for (final clave in ['asistenteEnviar', 'asistenteArmarSolicitud']) {
    await tester.ensureVisible(find.text(es[clave]!));
    await tester.tap(find.text(es[clave]!));
    await asentarMaqueta(tester);
  }
}

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('con un oficio que la app no conoce pide elegirlo, sin pantalla '
      'en blanco', (tester) async {
    await _armar(tester, 'oficio-inexistente');
    expect(tester.takeException(), isNull);
    expect(find.text('¿Qué necesitas arreglar?'), findsOneWidget);
    expect(maq.req!.desc, 'Fuga de agua');
  });

  testWidgets('con el oficio clasificado sigue a «Qué pasa» con lo escrito', (
    tester,
  ) async {
    await _armar(tester, 'plo');
    expect(tester.takeException(), isNull);
    expect(find.text('Cuéntanos qué pasa'), findsOneWidget);
    expect(find.text('Fuga de agua'), findsWidgets);
  });

  testWidgets('un paso 2 sin oficio vuelve al paso 1 en vez de fallar', (
    tester,
  ) async {
    maq.startReq(step: 2);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [conSesion()],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SolicitarScreen(),
        ),
      ),
    );
    await asentarMaqueta(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('¿Qué necesitas arreglar?'), findsOneWidget);
  });
}
