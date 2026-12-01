/// Validadores puros y tipos de campo. La validación del servidor es la
/// autoridad; esta solo guía a la persona antes de enviar.
library;

import 'package:app/core/validacion/formateadores.dart';
import 'package:app/core/validacion/limites.dart';
import 'package:app/core/validacion/normalizar.dart';
import 'package:flutter/services.dart';

/// Qué está mal en un campo; la pantalla lo convierte en un mensaje.
enum ErrorDeCampo {
  vacio,
  demasiadoLargo,
  noEsNumero,
  celular,
  codigo,
  codigoPostal,
  correo,
  nombre,
  monto,
  hora,
  caracteres,
}

/// Clases de campo con su teclado, formateadores y validación.
enum TipoCampo {
  texto,
  textoLargo,
  nombre,
  celular,
  codigo,
  codigoPostal,
  correo,
  entero,
  monto,
  hora;

  /// Tope de caracteres cuando la pantalla no da uno propio.
  int get limitePorDefecto => switch (this) {
    TipoCampo.texto => limiteTextoCorto,
    TipoCampo.textoLargo => limiteTextoLargo,
    TipoCampo.nombre => limiteNombre,
    TipoCampo.celular => limiteCelular,
    TipoCampo.codigo => limiteCodigoSms,
    TipoCampo.codigoPostal => limiteCodigoPostal,
    TipoCampo.correo => limiteCorreo,
    TipoCampo.entero => 9,
    TipoCampo.monto => limiteDigitosMonto,
    TipoCampo.hora => 5,
  };

  /// Si la persona solo escribe números.
  bool get esNumerico =>
      this == TipoCampo.celular ||
      this == TipoCampo.codigo ||
      this == TipoCampo.codigoPostal ||
      this == TipoCampo.entero ||
      this == TipoCampo.monto;

  /// Teclado que conviene al tipo.
  TextInputType? get teclado => switch (this) {
    TipoCampo.celular => TextInputType.phone,
    TipoCampo.codigo ||
    TipoCampo.codigoPostal ||
    TipoCampo.entero ||
    TipoCampo.monto => TextInputType.number,
    TipoCampo.hora => TextInputType.datetime,
    TipoCampo.correo => TextInputType.emailAddress,
    TipoCampo.textoLargo => TextInputType.multiline,
    _ => null,
  };

  /// Formateadores del campo con tope [max] (el propio si no se da).
  List<TextInputFormatter> formateadores({int? max, bool multilinea = false}) {
    final tope = max ?? limitePorDefecto;
    return switch (this) {
      TipoCampo.celular => const [FormateadorCelularMx()],
      TipoCampo.codigo ||
      TipoCampo.codigoPostal ||
      TipoCampo.entero ||
      TipoCampo.monto => formateadoresDeDigitos(tope),
      TipoCampo.nombre => formateadoresDeNombre(tope),
      TipoCampo.hora => formateadoresDeHora(),
      TipoCampo.correo => formateadoresDeCorreo(),
      TipoCampo.texto || TipoCampo.textoLargo => formateadoresDeTexto(
        tope,
        multilinea: multilinea || this == TipoCampo.textoLargo,
      ),
    };
  }

  /// `null` si [texto] sirve; si no, qué corregir. Un campo opcional vacío
  /// sirve. Los espacios de los extremos no cuentan.
  ErrorDeCampo? validar(String texto, {bool obligatorio = true, int? max}) =>
      validarCampo(this, texto, obligatorio: obligatorio, max: max);
}

final RegExp _nombre = RegExp(
  r"^[\p{L}\p{M}][\p{L}\p{M} '’.\-]*$",
  unicode: true,
);
final RegExp _correo = RegExp(
  r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9]"
  r'(?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?'
  r'(?:\.[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$',
);
final RegExp _hora = RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$');
final RegExp _digitos = RegExp(r'^[0-9]+$');
final RegExp _controlRaro = RegExp(
  r'[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F-\u009F]',
);

/// Ver [TipoCampo.validar].
ErrorDeCampo? validarCampo(
  TipoCampo tipo,
  String texto, {
  bool obligatorio = true,
  int? max,
}) {
  if (_controlRaro.hasMatch(texto)) return ErrorDeCampo.caracteres;
  final limpio = texto.trim();
  if (limpio.isEmpty) return obligatorio ? ErrorDeCampo.vacio : null;
  final tope = max ?? tipo.limitePorDefecto;
  if (largoVisible(limpio) > tope && tipo != TipoCampo.celular) {
    return ErrorDeCampo.demasiadoLargo;
  }
  ErrorDeCampo? exacto(int largo, ErrorDeCampo error) {
    if (!_digitos.hasMatch(limpio)) return ErrorDeCampo.noEsNumero;
    return limpio.length == largo ? null : error;
  }

  switch (tipo) {
    case TipoCampo.texto:
    case TipoCampo.textoLargo:
      return null;
    case TipoCampo.nombre:
      return _nombre.hasMatch(limpio) ? null : ErrorDeCampo.nombre;
    case TipoCampo.celular:
      return exacto(limiteCelular, ErrorDeCampo.celular);
    case TipoCampo.codigo:
      return exacto(limiteCodigoSms, ErrorDeCampo.codigo);
    case TipoCampo.codigoPostal:
      return exacto(limiteCodigoPostal, ErrorDeCampo.codigoPostal);
    case TipoCampo.correo:
      return _correo.hasMatch(limpio) ? null : ErrorDeCampo.correo;
    case TipoCampo.entero:
      return _digitos.hasMatch(limpio) ? null : ErrorDeCampo.noEsNumero;
    case TipoCampo.monto:
      if (!_digitos.hasMatch(limpio)) return ErrorDeCampo.noEsNumero;
      return int.parse(limpio) > 0 ? null : ErrorDeCampo.monto;
    case TipoCampo.hora:
      return _hora.hasMatch(limpio) ? null : ErrorDeCampo.hora;
  }
}
