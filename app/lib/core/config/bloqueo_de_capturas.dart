import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor de la spec 048, parte A: marcar la ventana como segura
/// (`FLAG_SECURE`) en las pantallas sensibles de su §7. **Encendido por
/// omisión**, para que el valor seguro no dependa de quien compila.
///
/// Solo una compilación de demostración, que nunca se publica ni se sube a una
/// tienda, lo apaga con `--dart-define=BLOQUEO_CAPTURAS=false` (spec 048, §8):
/// así se pueden tomar capturas de datos de prueba o duplicar la pantalla.
const bool bloqueoDeCapturasDeCompilacion = bool.fromEnvironment(
  'BLOQUEO_CAPTURAS',
  defaultValue: true,
);

/// El interruptor de esta ejecución. Las pruebas lo sustituyen para verificar
/// los dos casos.
final bloqueoDeCapturasActivoProvider = Provider<bool>(
  (ref) => bloqueoDeCapturasDeCompilacion,
);
