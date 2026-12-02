import 'package:app/core/config/aviso_de_privacidad.dart';

/// Dirección de los términos y condiciones (spec 028, TER-A1 y DOM-A1): la
/// página `/terminos/` de la landing en el dominio oficial.
const String terminosPorDefecto = 'https://knock.tdevs.com.mx/terminos/';

/// Dirección elegida al compilar con `--dart-define=KNOCK_TERMS_URL=...`.
/// Vacía si no se definió.
const String _terminosDefinidosAlCompilar = String.fromEnvironment(
  'KNOCK_TERMS_URL',
);

/// Dirección que usa la app para los términos. Las mismas reglas que el aviso
/// de privacidad: solo `https`, con servidor y sin credenciales; si no cumple,
/// se usa [terminosPorDefecto]. [definida] solo cambia en las pruebas.
String direccionDeLosTerminos([
  String definida = _terminosDefinidosAlCompilar,
]) => direccionHttpsOPorDefecto(definida, terminosPorDefecto);

/// Dirección de los términos para esta compilación.
final Uri urlDeLosTerminos = Uri.parse(direccionDeLosTerminos());
