import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor de la spec 050: mandar la prueba de App Check para que el
/// servidor la mida. **Apagado por omisión**.
///
/// Se enciende al compilar con `--dart-define=APP_CHECK=true`. Mientras no haya
/// un `ProveedorDeAppCheck` (falta la dependencia `firebase_app_check`, T-01),
/// encendido tampoco manda nada.
const bool appCheckDeCompilacion = bool.fromEnvironment('APP_CHECK');

/// El interruptor de esta ejecución. Las pruebas lo sustituyen.
final appCheckActivoProvider = Provider<bool>((ref) => appCheckDeCompilacion);
