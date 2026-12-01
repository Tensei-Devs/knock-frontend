import 'package:app/core/errores/failure.dart';
import 'package:app/l10n/generado/app_localizations.dart';

/// Texto de una lista que no llegó, en Actividad y en Conversaciones (spec
/// 020, CA-15): sin códigos, URL ni cuerpos (R-09).
String textoDeFallaDeLista(AppLocalizations textos, Object? falla) =>
    switch (falla) {
      DemasiadosIntentosFailure(:final espera?) => textos.actividadErrorLimite(
        espera.inSeconds,
      ),
      DemasiadosIntentosFailure() => textos.errorDemasiadosIntentos,
      NoAutorizadoFailure() => textos.actividadSesionVencida,
      DatosInvalidosFailure() => textos.actividadDatosInvalidos,
      _ => textos.actividadErrorServidor,
    };
