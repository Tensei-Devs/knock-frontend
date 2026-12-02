/// Dirección del aviso de privacidad que abre la pantalla de entrada
/// (spec 028, R-02 y DOM-A1): la página `/privacidad/` de la landing en el
/// dominio oficial. El dominio anterior de Railway sigue sirviéndola (DOM-A2).
const String avisoDePrivacidadPorDefecto =
    'https://knock.tdevs.com.mx/privacidad/';

/// Dirección elegida al compilar con `--dart-define=KNOCK_PRIVACY_URL=...`.
/// Vacía si no se definió.
const String _avisoDefinidoAlCompilar = String.fromEnvironment(
  'KNOCK_PRIVACY_URL',
);

/// [definida] si es una dirección `https` con servidor y sin credenciales
/// incrustadas; si no, [porDefecto]. Lo comparten el aviso de privacidad y los
/// términos (specs 028, R-02 a R-07, y TER-A1).
String direccionHttpsOPorDefecto(String definida, String porDefecto) {
  final candidata = Uri.tryParse(definida.trim());
  final valida =
      candidata != null &&
      candidata.scheme == 'https' &&
      candidata.host.isNotEmpty &&
      candidata.userInfo.isEmpty;
  return valida ? candidata.toString() : porDefecto;
}

/// Dirección que usa la app para el aviso de privacidad (spec 028, R-02).
///
/// Solo se acepta una dirección `https` con servidor y sin credenciales
/// incrustadas; cualquier otra, o ninguna, se ignora y se usa
/// [avisoDePrivacidadPorDefecto]. [definida] solo cambia en las pruebas.
String direccionDelAvisoDePrivacidad([
  String definida = _avisoDefinidoAlCompilar,
]) => direccionHttpsOPorDefecto(definida, avisoDePrivacidadPorDefecto);

/// Dirección del aviso para esta compilación.
final Uri urlDelAvisoDePrivacidad = Uri.parse(direccionDelAvisoDePrivacidad());
