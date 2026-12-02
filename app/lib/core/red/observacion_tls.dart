import 'package:app/core/config/seguridad_movil.dart';
import 'package:app/core/preferencias/almacen_observacion.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/red/fijacion_tls.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cada cuánto como máximo se repite la comprobación (spec 049, CA-02).
const Duration cadaCuantoObservarTls = Duration(hours: 24);

final observarTlsActivoProvider = Provider<bool>(
  (ref) => observarTlsDeCompilacion,
);

/// La comprobación de esta ejecución. Las pruebas la sustituyen.
final comprobacionTlsProvider =
    Provider<Future<ResultadoTls> Function(Uri, DateTime)>(
      (ref) =>
          (api, ahora) => comprobarTls(api, ahora: ahora),
    );

/// Mide en segundo plano, sin esperarla ni cambiar ninguna petición, si la
/// fijación dejaría sin conexión (spec 049, parte A). Sin el interruptor no hay
/// comprobación, conexiones ni datos guardados (CA-01). Nunca lanza.
Future<void> observarTls(
  Ref ref, {
  DateTime Function() reloj = DateTime.now,
}) async {
  if (!ref.read(observarTlsActivoProvider)) return;
  try {
    final base = Uri.tryParse(normalizarUrlApi(ref.read(urlApiProvider)) ?? '');
    if (base == null || base.scheme != 'https') return;
    final almacen = ref.read(almacenObservacionProvider);
    final ahora = reloj();
    final ultima = DateTime.tryParse((await almacen.leer())['tls_fecha'] ?? '');
    if (ultima != null && ahora.difference(ultima) < cadaCuantoObservarTls) {
      return;
    }
    final resultado = await ref.read(comprobacionTlsProvider)(base, ahora);
    await almacen.anotar({
      'tls': resultado.texto,
      'tls_fecha': ahora.toUtc().toIso8601String(),
    }, ahora);
  } on Object {
    // Observar nunca afecta a la app.
  }
}

/// Se lee desde la raíz de la app: el arranque no la espera (CA-04).
final observacionTlsProvider = FutureProvider<void>((ref) async {
  // Apagado no programa nada (CA-01).
  if (!ref.read(observarTlsActivoProvider)) return;
  // Fuera del primer cuadro: deja que la app pinte antes de abrir la conexión.
  await Future<void>.delayed(const Duration(seconds: 3));
  await observarTls(ref);
});
