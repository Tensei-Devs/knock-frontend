import 'package:app/core/config/app_check.dart';
import 'package:app/core/config/seguridad_movil.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/app_check.dart';
import 'package:app/core/red/cache_respuestas.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/red/espera_por_limite.dart';
import 'package:app/core/red/fijacion_tls.dart';
import 'package:app/core/sesion/cliente_autenticado.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:knock_api/api.dart';

/// URL base cruda de la API. Las pruebas la reemplazan con `overrideWithValue`.
final urlApiProvider = Provider<String>((ref) => urlApiDefinida);

/// Si hay una `KNOCK_API_URL` válida (con o sin sesión). La maqueta la usa
/// para no aceptar datos de demostración cuando hay servidor (KNOCK-288).
final apiConfiguradaProvider = Provider<bool>(
  (ref) => normalizarUrlApi(ref.watch(urlApiProvider)) != null,
);

/// La salida a la red, con App Check si está encendido (spec 050). Lo cierra
/// [transporteHttpProvider].
final clienteDeRedProvider = Provider<http.Client>(
  (ref) => conAppCheck(
    // Con  (enmienda de la spec 049) la salida a la API
    // solo confía en el juego de raíces, con vencimiento y respaldo; sin
    // definir, es la validación normal de siempre.
    conFijacion(
      http.Client(),
      modo: ref.watch(modoDeFijacionProvider),
      urlBase: ref.watch(urlApiProvider),
      vence: venceDeFijacion(fijacionTlsVenceDeCompilacion),
    ),
    activo: ref.watch(appCheckActivoProvider),
    proveedor: ref.watch(proveedorDeAppCheckProvider),
    urlBase: ref.watch(urlApiProvider),
  ),
);

/// El modo de fijación de esta ejecución. Las pruebas lo sustituyen.
final modoDeFijacionProvider = Provider<ModoDeFijacion>(
  (ref) => ModoDeFijacion.desdeTexto(fijacionTlsDeCompilacion),
);

/// Cliente HTTP de red con espera por 429 (`Retry-After`, spec 009). Las pruebas
/// lo reemplazan por un cliente que apunta a un servidor simulado.
final transporteHttpProvider = Provider<http.Client>((ref) {
  final cliente = ClienteConEspera(ref.watch(clienteDeRedProvider));
  ref.onDispose(cliente.close);
  return cliente;
});

/// Si la compilación es de tienda (`release`). Las pruebas lo reemplazan.
final modoReleaseProvider = Provider<bool>((ref) => kReleaseMode);

/// Si se usa la API real: hay `KNOCK_API_URL` válida. Sin ella solo se admite
/// el repositorio simulado fuera de `release`; en `release` falla con
/// [ApiNoConfiguradaFailure] (spec 026, R-10).
bool usaApiReal(Ref ref) {
  if (normalizarUrlApi(ref.watch(urlApiProvider)) != null) return true;
  if (ref.watch(modoReleaseProvider)) throw const ApiNoConfiguradaFailure();
  return false;
}

/// Transporte del cliente generado (spec 002): caché con ETag (R-06) sobre
/// sesión con token y renovación (R-02), sobre [transporteHttpProvider].
/// `colonias/en-punto` (coordenadas exactas), `busqueda` (texto escrito,
/// spec 021 R-05; también en `tecnicos/autocompletar`), `me/direcciones`
/// (dirección exacta, spec 030 §5), la bandeja y el resumen de Trabajo (spec
/// 019 R-07), el detalle de las solicitudes (spec 025 R-10) y las
/// conversaciones con sus mensajes (spec 047, CA-16), los bloqueos (spec 052,
/// CA-10) y la verificación de identidad (spec 018, §4) no se guardan en la
/// caché.
final transporteApiProvider = Provider<http.Client>((ref) {
  final sesion = ref.read(sesionProvider.notifier);
  return ClienteConCache(
    ClienteAutenticado(
      ref.watch(transporteHttpProvider),
      urlBase: ref.watch(urlApiProvider),
      leer: () => ref.read(sesionProvider),
      renovar: sesion.renovar,
      cerrar: sesion.cerrar,
    ),
    ref.watch(cacheRespuestasProvider),
    sinCache: (url) =>
        url.path.endsWith('/colonias/en-punto') ||
        url.path.endsWith('/busqueda') ||
        url.path.endsWith('/tecnicos/autocompletar') ||
        url.path.endsWith('/me/direcciones') ||
        url.path.contains('/me/verificacion') ||
        url.path.contains('/tecnicos/me/solicitudes') ||
        url.path.contains('/tecnicos/me/trabajo') ||
        url.path.contains('/solicitudes/') ||
        url.path.contains('/conversaciones') ||
        url.path.contains('/me/bloqueos'),
  );
});

/// Cliente generado de la API (spec 006). Es la única puerta de la app hacia
/// HTTP: nadie arma peticiones a mano. Lanza [ApiNoConfiguradaFailure] al
/// leerse si la URL base falta o no es válida.
final clienteApiProvider = Provider<ApiClient>((ref) {
  final url = normalizarUrlApi(ref.watch(urlApiProvider));
  if (url == null) throw const ApiNoConfiguradaFailure();
  return ApiClient(basePath: url)..client = ref.watch(transporteApiProvider);
});

/// Operaciones de autenticación del contrato (`/api/v{version}/auth/...`).
final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(clienteApiProvider)),
);
