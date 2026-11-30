import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/l10n/generado/app_localizations.dart';

/// Los textos de error de la zona (spec 017, §7): sin código HTTP, URL ni
/// cuerpo de la respuesta (R-11).
String textoDeErrorDeZona(AppLocalizations textos, Object error) =>
    switch (error) {
      ServicioNoDisponibleFailure(sinConexion: true) => textos.zonaSinConexion,
      ServicioNoDisponibleFailure() => textos.zonaError,
      DemasiadosIntentosFailure(:final espera?) =>
        textos.zonaDemasiadosIntentos(espera.inSeconds),
      DatosRechazadosFailure() => textos.zonaCodigoPostalInvalido,
      _ => mensajeDeError(textos, error),
    };
