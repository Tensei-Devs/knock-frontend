import 'dart:async';

import 'package:app/core/config/envio_de_verificacion.dart';
import 'package:app/core/plataforma/integridad_dispositivo.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/verificacion/data/foto_local_repository.dart';
import 'package:app/features/verificacion/data/subida_de_verificacion_api.dart';
import 'package:app/features/verificacion/data/verificacion_repository_api.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/verificacion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Verificación de identidad (spec 018). La maqueta lo usa solo con sesión y
/// API.
final verificacionRepositoryProvider = Provider<VerificacionRepository>(
  (ref) => VerificacionRepositoryApi(
    transporte: ref.watch(transporteApiProvider),
    url: ref.watch(urlApiProvider),
  ),
);

/// La cámara y sus copias temporales. Al cambiar la sesión se borran (D-13).
final fotosDeVerificacionProvider = Provider<FotosDeVerificacion>((ref) {
  ref.watch(sesionProvider.select((tokens) => tokens != null));
  final fotos = FotoLocalRepository();
  ref.onDispose(() => unawaited(fotos.borrarTodas()));
  return fotos;
});

/// La subida al enlace firmado, con un transporte aparte que no lleva la sesión.
/// Las pruebas la sustituyen.
final subidaDeVerificacionProvider = Provider<SubidaDeVerificacion?>((ref) {
  final almacenamiento = http.Client();
  ref.onDispose(almacenamiento.close);
  return SubidaDeVerificacionApi(almacenamiento: almacenamiento);
});

/// Solo se ofrece enviar con el interruptor encendido **y** con la subida
/// disponible: sin ella no se pide la CURP ni se abre la cámara. Con la
/// política `limitar` y un teléfono de riesgo alto tampoco (enmienda de la
/// spec 049): la identidad y la CURP no se capturan en un teléfono modificado.
final envioDeVerificacionDisponibleProvider = Provider<bool>(
  (ref) =>
      ref.watch(envioDeVerificacionActivoProvider) &&
      ref.watch(subidaDeVerificacionProvider) != null &&
      !ref.watch(accionesSensiblesLimitadasProvider),
);
