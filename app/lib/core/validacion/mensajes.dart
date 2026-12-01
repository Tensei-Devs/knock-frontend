/// Mensajes en la lengua de la persona para cada [ErrorDeCampo].
library;

import 'package:app/core/validacion/validadores.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// Texto que dice qué corregir. [max] es el tope de caracteres del campo.
String mensajeDeCampo(
  AppLocalizations textos,
  ErrorDeCampo error, {
  required int max,
}) => switch (error) {
  ErrorDeCampo.vacio => textos.validacionObligatorio,
  ErrorDeCampo.demasiadoLargo => textos.validacionLimite(max),
  ErrorDeCampo.noEsNumero => textos.validacionSoloNumeros,
  ErrorDeCampo.celular => textos.validacionCelular,
  ErrorDeCampo.codigo => textos.validacionCodigo,
  ErrorDeCampo.codigoPostal => textos.validacionCodigoPostal,
  ErrorDeCampo.correo => textos.validacionCorreo,
  ErrorDeCampo.nombre => textos.validacionNombre,
  ErrorDeCampo.monto => textos.validacionMonto,
  ErrorDeCampo.hora => textos.validacionHora,
  ErrorDeCampo.caracteres => textos.validacionCaracteres,
};

/// Las localizaciones del contexto, o `null` si no hay (pruebas sin ellas).
AppLocalizations? localizacionesOpcionales(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations);
