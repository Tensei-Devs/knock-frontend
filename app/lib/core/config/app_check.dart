import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor de la spec 050: mandar la prueba de App Check para que el
/// servidor la mida. **Apagado por omisión**.
///
/// Se enciende al compilar con `--dart-define=APP_CHECK=true`. Encendido, la app
/// activa `firebase_app_check` al arrancar en un teléfono con Firebase listo;
/// si no se consigue el token, las peticiones salen igual sin el encabezado.
const bool appCheckDeCompilacion = bool.fromEnvironment('APP_CHECK');

/// El interruptor de esta ejecución. Las pruebas lo sustituyen.
final appCheckActivoProvider = Provider<bool>((ref) => appCheckDeCompilacion);
