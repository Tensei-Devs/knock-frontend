/// Formateadores de teclado reutilizables: bloquean lo que no puede ser
/// válido mientras la persona escribe o pega.
library;

import 'package:app/core/validacion/limites.dart';
import 'package:app/core/validacion/normalizar.dart';
import 'package:flutter/services.dart';

/// Reemplaza un valor editado por [texto] dejando el cursor al final.
TextEditingValue _con(TextEditingValue valor, String texto) {
  if (texto == valor.text) return valor;
  return TextEditingValue(
    text: texto,
    selection: TextSelection.collapsed(offset: texto.length),
  );
}

/// Quita NUL y caracteres de control; normaliza los saltos de línea.
class FormateadorSinControl extends TextInputFormatter {
  const FormateadorSinControl({this.multilinea = false});

  final bool multilinea;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue nuevo,
  ) => _con(nuevo, quitarControl(nuevo.text, multilinea: multilinea));
}

/// Celular de México: solo números y como mucho 10; al pegar con espacios,
/// guiones o `+52` se normaliza a los 10 dígitos.
class FormateadorCelularMx extends TextInputFormatter {
  const FormateadorCelularMx();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue anterior,
    TextEditingValue nuevo,
  ) => _con(nuevo, normalizarCelularMx(nuevo.text));
}

/// Solo los dígitos, hasta [max].
List<TextInputFormatter> formateadoresDeDigitos(int max) => [
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(max),
];

/// Texto libre: sin control y con tope de [max] caracteres.
List<TextInputFormatter> formateadoresDeTexto(
  int max, {
  bool multilinea = false,
}) => [
  FormateadorSinControl(multilinea: multilinea),
  LengthLimitingTextInputFormatter(max),
];

/// Nombres de persona: sin control y con tope; las letras permitidas las
/// valida [TipoCampo.nombre] y la pantalla muestra qué corregir.
List<TextInputFormatter> formateadoresDeNombre([int max = limiteNombre]) => [
  const FormateadorSinControl(),
  LengthLimitingTextInputFormatter(max),
];

/// Hora `HH:MM`: dígitos y dos puntos.
List<TextInputFormatter> formateadoresDeHora() => [
  FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
  LengthLimitingTextInputFormatter(5),
];

/// Correo: sin espacios ni control, hasta [limiteCorreo].
List<TextInputFormatter> formateadoresDeCorreo() => [
  const FormateadorSinControl(),
  FilteringTextInputFormatter.deny(RegExp(r'\s')),
  LengthLimitingTextInputFormatter(limiteCorreo),
];
