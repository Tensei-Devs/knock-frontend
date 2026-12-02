// Interruptores de la seguridad del teléfono (spec 049 y su enmienda de
// fijación y dispositivo). Todos se deciden al compilar y ninguno cambia nada
// si no se define: la compilación publicada de hoy se comporta igual.

/// Spec 049, parte A: una conexión aparte, como máximo cada 24 horas, que mide
/// si la fijación dejaría sin conexión a la app. No cambia ninguna petición.
const bool observarTlsDeCompilacion = bool.fromEnvironment('OBSERVAR_TLS');

/// Enmienda de la spec 049: `exigir` hace que las peticiones a la API solo
/// confíen en el juego de raíces de la app (`core/red/raices_de_confianza.dart`).
/// Cualquier otro valor, o sin definir, deja la validación normal del sistema.
const String fijacionTlsDeCompilacion = String.fromEnvironment('FIJACION_TLS');

/// Enmienda de la spec 049: fecha (`AAAA-MM-DD`, UTC) desde la cual la fijación
/// se apaga sola y vuelve la validación normal del sistema. Cada publicación
/// debe renovarla tras revisar la lista oficial de Azure. Si no es una fecha
/// válida, la fijación queda apagada.
const String fijacionTlsVenceDeCompilacion = String.fromEnvironment(
  'FIJACION_TLS_VENCE',
  defaultValue: '2027-03-31',
);

/// Spec 049, parte B: calcular las cinco señales locales de teléfono o app
/// modificados. Sin definir, no se recoge nada.
const bool observarDispositivoDeCompilacion = bool.fromEnvironment(
  'OBSERVAR_DISPOSITIVO',
);

/// Enmienda de la spec 049: qué se hace con las señales. `observar` (por
/// omisión) no cambia nada; `aviso` muestra un aviso; `limitar` además
/// deshabilita las acciones sensibles con riesgo alto. Nunca bloquea la app.
const String politicaDeDispositivoDeCompilacion = String.fromEnvironment(
  'POLITICA_DISPOSITIVO',
  defaultValue: 'observar',
);

/// Huella SHA-256 pública del certificado de firma esperado (spec 049, §9). Sin
/// valor, `firma_distinta` es `sin_dato`. No se escribe en el repositorio.
const String firmaEsperadaDeCompilacion = String.fromEnvironment(
  'FIRMA_ESPERADA',
);

/// Spec 049, CA-11 y spec 050, §5: solo en compilaciones de prueba del equipo,
/// anota en `knock.observacion` si App Check consiguió un token (nunca el
/// token). Apagado por omisión y nunca en la publicada.
const bool diagnosticoSeguridadDeCompilacion = bool.fromEnvironment(
  'DIAGNOSTICO_SEGURIDAD',
);
