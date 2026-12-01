import 'package:app/core/red/configuracion_api.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

/// Encabezado que verifica el servidor (backend 065).
const String encabezadoDeAppCheck = 'X-Firebase-AppCheck';

/// Lo más que una petición espera el token (spec 050, CA-05).
const Duration esperaMaximaDeAppCheck = Duration(seconds: 2);

/// Tras un fallo no se vuelve a pedir el token durante este tiempo (CA-05).
const Duration pausaTrasFalloDeAppCheck = Duration(minutes: 5);

/// Entrega el token de App Check. La biblioteca de Firebase lo guarda y lo
/// renueva; la app no lo conserva ni lo registra (spec 050, §5).
abstract interface class ProveedorDeAppCheck {
  Future<String?> token();
}

/// El proveedor de esta ejecución. `null` mientras no exista la implementación
/// con `firebase_app_check` (spec 050, T-01).
final proveedorDeAppCheckProvider = Provider<ProveedorDeAppCheck?>(
  (ref) => null,
);

/// [interno] tal cual si está apagado o no hay proveedor (CA-01); si no,
/// envuelto en [ClienteConAppCheck].
http.Client conAppCheck(
  http.Client interno, {
  required bool activo,
  required ProveedorDeAppCheck? proveedor,
  required String urlBase,
  DateTime Function() reloj = DateTime.now,
}) => activo && proveedor != null
    ? ClienteConAppCheck(interno, proveedor, urlBase: urlBase, reloj: reloj)
    : interno;

/// Agrega [encabezadoDeAppCheck] a las peticiones hacia `/api/` de la URL base
/// de la API, y a ninguna otra (CA-02, CA-03 y CA-08). Falla abierta: sin
/// token, la petición sale igual (CA-04).
class ClienteConAppCheck extends http.BaseClient {
  ClienteConAppCheck(
    this._interno,
    this._proveedor, {
    required String urlBase,
    this.reloj = DateTime.now,
  }) : _base = Uri.tryParse(normalizarUrlApi(urlBase) ?? '');

  final http.Client _interno;
  final ProveedorDeAppCheck _proveedor;
  final Uri? _base;
  final DateTime Function() reloj;
  DateTime? _pausaHasta;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (_seEvalua(request)) {
      final token = await _token();
      if (token != null) request.headers[encabezadoDeAppCheck] = token;
    }
    return _interno.send(request);
  }

  /// El canal en vivo, salud y `OPTIONS` quedan fuera: la puerta de entrada no
  /// los evalúa.
  bool _seEvalua(http.BaseRequest request) {
    final base = _base;
    final url = request.url;
    return base != null &&
        base.host.isNotEmpty &&
        request.method != 'OPTIONS' &&
        url.scheme == base.scheme &&
        url.host == base.host &&
        url.port == base.port &&
        url.path.startsWith('${base.path}/api/');
  }

  Future<String?> _token() async {
    final pausa = _pausaHasta;
    if (pausa != null && reloj().isBefore(pausa)) return null;
    try {
      final token = await _proveedor.token().timeout(esperaMaximaDeAppCheck);
      if (token != null && token.isNotEmpty) return token;
    } on Object {
      // Falla abierta (CA-04). Nada se registra: el error podría traer datos.
    }
    _pausaHasta = reloj().add(pausaTrasFalloDeAppCheck);
    return null;
  }

  @override
  void close() => _interno.close();
}
