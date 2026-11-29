import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Interruptor de la spec 051: sugerir el oficio con la foto de la solicitud.
/// **Apagado por omisión** hasta que el servidor desplegado tenga encendida la
/// función de backend 067 y el aviso de privacidad esté actualizado (D-02).
///
/// Apagado, el formulario de la solicitud es el de siempre y la app no llama
/// a `/api/v1/asistente/sugerencia-oficio` ni sube fotos antes de enviar la
/// solicitud. Se enciende al compilar con
/// `--dart-define=SUGERENCIA_OFICIO=true`.
const bool sugerenciaOficioDeCompilacion = bool.fromEnvironment(
  'SUGERENCIA_OFICIO',
);

/// El interruptor de esta ejecución. Las pruebas lo sustituyen.
final sugerenciaOficioActivaProvider = Provider<bool>(
  (ref) => sugerenciaOficioDeCompilacion,
);
