import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor del envío de la verificación de identidad (spec 018).
/// **Apagado por omisión**: el almacenamiento privado de Azure para la
/// verificación no está desplegado.
///
/// Apagado, la app no llama a `POST /me/verificacion` ni abre la cámara y lo
/// dice en pantalla. Se enciende al compilar con
/// `--dart-define=ENVIO_DE_VERIFICACION=true`. Encenderlo no basta mientras no
/// exista la subida de las fotos (spec 018, §13).
const bool envioDeVerificacionDeCompilacion = bool.fromEnvironment(
  'ENVIO_DE_VERIFICACION',
);

/// El interruptor de esta ejecución. Las pruebas lo sustituyen.
final envioDeVerificacionActivoProvider = Provider<bool>(
  (ref) => envioDeVerificacionDeCompilacion,
);
