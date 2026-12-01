import 'package:app/core/errores/failure.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:http/http.dart' as http;

/// REAL: el `PUT` de una foto a su enlace firmado, **fuera de la API**: va por
/// [almacenamiento], sin el token de la sesión, con los encabezados que entrega
/// el servidor (backend 025, R-08) y sin seguir redirecciones. El enlace no se
/// registra ni se guarda y ningún error lo lleva. Nada se reintenta aquí.
class SubidaDeVerificacionApi implements SubidaDeVerificacion {
  const SubidaDeVerificacionApi({required this.almacenamiento});

  final http.Client almacenamiento;

  @override
  Future<void> subir(Subida destino, FotoDeVerificacion foto) async {
    final peticion = http.Request('PUT', destino.url)
      ..headers.addAll({...destino.encabezados, 'content-type': 'image/jpeg'})
      ..followRedirects = false
      ..bodyBytes = foto.bytes;
    final int estado;
    try {
      final respuesta = await almacenamiento.send(peticion);
      await respuesta.stream.drain<void>();
      estado = respuesta.statusCode;
    } on Exception {
      throw const ServicioNoDisponibleFailure();
    }
    if (estado >= 500) throw const ServicioNoDisponibleFailure();
    // Enlace vencido o rechazado: la captura ya no sirve (CA-06).
    if (estado < 200 || estado > 299) {
      throw const VerificacionRechazadaFailure(
        MotivoDeVerificacion.capturaVencida,
      );
    }
  }
}
