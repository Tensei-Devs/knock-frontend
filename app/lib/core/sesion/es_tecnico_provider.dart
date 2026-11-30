import 'package:app/core/sesion/sesion_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Indica si la cuenta tiene el rol de técnico (gana la pestaña Trabajo).
///
/// Empieza en falso: por defecto la cuenta es de cliente
/// (FUNCIONES_Y_FLUJOS §2). Vive solo en memoria. Es un indicador de
/// interfaz, **no** un control de seguridad: la autorización real la hace la
/// API. Con la API real lo dice el servidor al cargar el perfil (`esTecnico` de
/// `GET /me` y, si viene en falso, `GET /tecnicos/me`) y se olvida al abrir o
/// cerrar sesión; sin ella lo cambia el flujo de ejemplo.
class EsTecnicoNotifier extends Notifier<bool> {
  @override
  bool build() {
    // Al abrir o cerrar una sesión el rol de la cuenta anterior se olvida.
    ref.watch(sesionIniciadaProvider);
    return false;
  }

  /// Cambia el indicador. Solo lo usa el interruptor de prueba de Mi cuenta.
  void cambiar({required bool esTecnico}) => state = esTecnico;
}

final esTecnicoProvider = NotifierProvider<EsTecnicoNotifier, bool>(
  EsTecnicoNotifier.new,
);

/// Si Mi cuenta muestra el interruptor «Modo técnico (prueba)».
///
/// Solo fuera de release: no llega a una compilación de tienda (spec §8
/// decisión 1). Es un provider para que las pruebas cubran el caso release.
final interruptorDePruebaProvider = Provider<bool>((ref) => !kReleaseMode);
