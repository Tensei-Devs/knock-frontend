import 'dart:async';

import 'package:app/core/config/bloqueo_de_capturas.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Marca o desmarca la ventana como segura (`FLAG_SECURE`, spec 048, parte A):
/// marcada, Android no deja tomar capturas ni grabar la pantalla y la vista de
/// apps recientes la muestra en negro. Lo hace `MainActivity` por el canal
/// `knock/pantalla`; en otras plataformas no hace nada.
abstract interface class VentanaSegura {
  Future<void> marcar({required bool segura});
}

class VentanaSeguraAndroid implements VentanaSegura {
  const VentanaSeguraAndroid();

  static const _canal = MethodChannel('knock/pantalla');

  @override
  Future<void> marcar({required bool segura}) async {
    // iOS y web quedan fuera de la spec 048 (§3): no hay ventana que marcar.
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _canal.invokeMethod<void>('ventanaSegura', segura);
    } on MissingPluginException {
      // Sin canal (pruebas): no hay ventana que marcar.
    } on PlatformException {
      // Un fallo del canal no debe romper la pantalla (CA-05).
    }
  }
}

final ventanaSeguraProvider = Provider<VentanaSegura>(
  (ref) => const VentanaSeguraAndroid(),
);

/// Cuenta las pantallas sensibles abiertas (spec 048, §9): la ventana se marca
/// al entrar a la primera y se desmarca solo al salir de la última, así dos
/// pantallas apiladas o un diálogo encima no la desmarcan antes de tiempo.
///
/// Con el interruptor `BLOQUEO_CAPTURAS` apagado no marca nunca.
class ContadorDeVentanaSegura {
  ContadorDeVentanaSegura(this._ventana, {required this.activo});

  final VentanaSegura _ventana;

  /// El interruptor `BLOQUEO_CAPTURAS` de esta ejecución.
  final bool activo;
  int _abiertas = 0;

  /// Pantallas sensibles abiertas en este momento.
  int get abiertas => _abiertas;

  /// Si la ventana está marcada como segura.
  bool get marcada => activo && _abiertas > 0;

  /// Una pantalla sensible se abrió.
  void entrar() {
    _abiertas++;
    if (activo && _abiertas == 1) {
      unawaited(_ventana.marcar(segura: true));
    }
  }

  /// Una pantalla sensible se cerró. Un `salir` de más no deja el contador
  /// en negativo.
  void salir() {
    if (_abiertas == 0) return;
    _abiertas--;
    if (activo && _abiertas == 0) {
      unawaited(_ventana.marcar(segura: false));
    }
  }
}

/// El contador compartido por todas las pantallas sensibles de la app.
final contadorDeVentanaSeguraProvider = Provider<ContadorDeVentanaSegura>(
  (ref) => ContadorDeVentanaSegura(
    ref.watch(ventanaSeguraProvider),
    activo: ref.watch(bloqueoDeCapturasActivoProvider),
  ),
);
