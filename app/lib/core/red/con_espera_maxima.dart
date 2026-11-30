import 'package:app/core/errores/failure.dart';

/// Tiempo máximo de una consulta o un guardado de la zona (spec 017, CA-10).
const esperaMaximaDeZona = Duration(seconds: 15);

/// [llamada] con tope: pasada [espera] falla con
/// [ServicioNoDisponibleFailure], para que la pantalla muestre el error y
/// ofrezca reintentar en vez de quedarse cargando. No reintenta nada.
Future<T> conEsperaMaxima<T>(
  Future<T> llamada, [
  Duration espera = esperaMaximaDeZona,
]) => llamada.timeout(
  espera,
  onTimeout: () => throw const ServicioNoDisponibleFailure(),
);
