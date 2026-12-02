import 'package:app/core/config/modo_maqueta.dart';
import 'package:app/core/plataforma/integridad_dispositivo.dart';
import 'package:app/core/plataforma/modo_noche_de_la_app.dart';
import 'package:app/core/preferencias/preferencias_provider.dart';
import 'package:app/core/red/diagnostico_app_check.dart';
import 'package:app/core/red/observacion_tls.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/tema/tema.dart';
import 'package:app/features/cuenta/presentation/bloqueo/guardia_de_bloqueo.dart';
import 'package:app/features/cuenta/presentation/temas_por_consentimiento.dart';
import 'package:app/features/maqueta/fachada_maqueta.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Raíz de la app: tema claro y oscuro de la maqueta e idiomas es/en.
///
/// Tema e idioma salen de [preferenciasProvider]; al cambiar se reconstruye
/// el `MaterialApp` sin volver a crear el router (TT-MOB-02).
class KnockApp extends ConsumerWidget {
  const KnockApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferencias = ref.watch(preferenciasProvider);
    // El mapa nativo sigue el modo de noche de Android: se iguala al ajuste.
    ref.watch(modoNocheSincronizadoProvider);
    // Los temas de campañas siguen a los consentimientos (spec 012, TEM-02).
    ref.watch(temasSincronizadosProvider);
    // Spec 049, parte B: con el interruptor encendido calcula las señales al
    // arrancar; sin él no lee nada.
    ref.watch(senalesDeDispositivoProvider);
    // Spec 049, parte A: sin el interruptor no hace nada.
    ref.watch(observacionTlsProvider);
    // Spec 050, §5: solo con DIAGNOSTICO_SEGURIDAD anota si hubo token.
    ref.watch(diagnosticoAppCheckProvider);
    final maqueta = ref.watch(modoMaquetaProvider);
    final router = ref.watch(appRouterProvider);
    if (maqueta) {
      RaizMaqueta.preparar(
        router,
        ingles: preferencias.idioma.languageCode == 'en',
      );
    }
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      scaffoldMessengerKey: maqueta ? RaizMaqueta.mensajero : null,
      theme: maqueta ? RaizMaqueta.conTransiciones(temaClaro) : temaClaro,
      darkTheme: maqueta ? RaizMaqueta.conTransiciones(temaOscuro) : temaOscuro,
      themeMode: preferencias.modoTema,
      locale: preferencias.idioma,
      supportedLocales: idiomasSoportados,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      // El bloqueo local (spec 048, parte B) va por encima de todo el contenido.
      builder: (context, child) => GuardiaDeBloqueo(
        child: maqueta ? RaizMaqueta.envolver(context, child) : child!,
      ),
    );
  }
}
