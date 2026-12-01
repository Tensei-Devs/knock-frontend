/// Limpieza de texto de entrada: Dart puro, sin Flutter.
///
/// Nada de esto interpreta el texto: solo quita lo que nunca es válido
/// (caracteres de control y NUL) y deja el resto tal cual, para que el
/// servidor valide y escape según el destino.
library;

import 'package:app/core/validacion/limites.dart';

final RegExp _control = RegExp(
  r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F-\u009F\u2028\u2029\u200B\u200E\u200F\u202A-\u202E\u2066-\u2069\uFEFF]',
);
final RegExp _noDigito = RegExp(r'[^0-9]');
final RegExp _espacios = RegExp(r'\s+');
final RegExp _saltoOTab = RegExp(r'[\n\t]');

/// Quita NUL y caracteres de control. Los saltos de línea (`\r\n` y `\r`) pasan a `\n`;
/// si no es [multilinea] los saltos y tabuladores pasan a espacio.
String quitarControl(String texto, {bool multilinea = false}) {
  final saltos = texto.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
  if (!multilinea) {
    return saltos.replaceAll(_saltoOTab, ' ').replaceAll(_control, '');
  }
  return saltos.replaceAll('\t', ' ').replaceAll(_control, '');
}

/// Texto listo para enviar: sin control, sin espacios en los extremos y, en
/// una sola línea, con los espacios repetidos reducidos a uno.
String limpiarParaEnviar(String texto, {bool multilinea = false}) {
  final limpio = quitarControl(texto, multilinea: multilinea).trim();
  if (multilinea) {
    return limpio.replaceAll(RegExp(r'\n{3,}'), '\n\n');
  }
  return limpio.replaceAll(_espacios, ' ');
}

/// Solo los dígitos de [texto].
String soloDigitos(String texto) => texto.replaceAll(_noDigito, '');

/// Celular de México a 10 dígitos: acepta espacios, guiones, paréntesis y
/// el prefijo `+52`, `52` o `052`; descarta lo que no sea número.
String normalizarCelularMx(String texto) {
  var digitos = soloDigitos(texto);
  if (digitos.length > limiteCelular) {
    if (digitos.startsWith('052') && digitos.length == 13) {
      digitos = digitos.substring(3);
    } else if (digitos.startsWith('52') && digitos.length == 12) {
      digitos = digitos.substring(2);
    }
  }
  return digitos.length > limiteCelular
      ? digitos.substring(0, limiteCelular)
      : digitos;
}

/// Cuántos caracteres (no unidades UTF-16) tiene [texto]; un emoji cuenta uno.
int largoVisible(String texto) => texto.runes.length;
