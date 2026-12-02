import 'package:app/core/config/seguridad_movil.dart';
import 'package:app/core/preferencias/almacen_observacion.dart';
import 'package:app/core/red/app_check.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final diagnosticoDeSeguridadActivoProvider = Provider<bool>(
  (ref) => diagnosticoSeguridadDeCompilacion,
);

/// Anota si App Check consiguió un token: `token_obtenido`, `sin_token` o
/// `error` (spec 050, §5). Nunca guarda ni registra el token, y nunca lanza ni
/// cambia ninguna petición. Sin `DIAGNOSTICO_SEGURIDAD` o sin proveedor no hace
/// nada (CA-01).
Future<void> anotarResultadoDeAppCheck(
  Ref ref, {
  DateTime Function() reloj = DateTime.now,
}) async {
  if (!ref.read(diagnosticoDeSeguridadActivoProvider)) return;
  final proveedor = ref.read(proveedorDeAppCheckProvider);
  if (proveedor == null) return;
  String resultado;
  try {
    final token = await proveedor.token().timeout(esperaMaximaDeAppCheck);
    resultado = token != null && token.isNotEmpty
        ? 'token_obtenido'
        : 'sin_token';
  } on Object {
    resultado = 'error';
  }
  try {
    await ref.read(almacenObservacionProvider).anotar({
      'app_check': resultado,
    }, reloj());
  } on Object {
    // Anotar es opcional.
  }
}

/// Se lee desde la raíz de la app y no retrasa el arranque.
final diagnosticoAppCheckProvider = FutureProvider<void>((ref) async {
  if (!ref.read(diagnosticoDeSeguridadActivoProvider)) return;
  await Future<void>.delayed(const Duration(seconds: 5));
  await anotarResultadoDeAppCheck(ref);
});
