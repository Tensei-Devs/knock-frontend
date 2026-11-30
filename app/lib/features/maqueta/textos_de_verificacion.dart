import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:app/l10n/generado/app_localizations.dart';

/// Textos del envío de la verificación (spec 018, §7).
String nombreDeFoto(AppLocalizations t, TipoDeFoto tipo) => switch (tipo) {
  TipoDeFoto.ineFrente => t.fotoIneFrente,
  TipoDeFoto.ineReverso => t.fotoIneReverso,
  TipoDeFoto.selfie => t.fotoSelfie,
};

String textoDeRevision(AppLocalizations t, CodigoDeRevision codigo) =>
    switch (codigo) {
      CodigoDeRevision.vertical => t.fotoVertical,
      CodigoDeRevision.muyPequena => t.fotoMuyPequena,
      CodigoDeRevision.muyOscura => t.fotoMuyOscura,
      CodigoDeRevision.reflejo => t.fotoReflejo,
      CodigoDeRevision.borrosa => t.fotoBorrosa,
      CodigoDeRevision.ilegible => t.fotoIlegible,
    };

/// Nunca muestra el código HTTP, la dirección ni el cuerpo (R-12).
String textoDeErrorDeEnvio(AppLocalizations t, Failure error) =>
    switch (error) {
      AvisoNoAceptadoFailure() => t.verificacionErrorAviso,
      ServicioNoDisponibleFailure() => t.verificacionErrorSinConexion,
      NoEncontradoFailure() => t.verificacionErrorNoEncontrada,
      DemasiadosIntentosFailure(:final espera?) => t.verificacionEspera(
        (espera.inMilliseconds / 1000).ceil(),
      ),
      _ => mensajeDeError(t, error),
    };
