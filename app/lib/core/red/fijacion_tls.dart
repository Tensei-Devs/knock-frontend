import 'dart:async';
import 'dart:io';

import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/red/raices_de_confianza.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Qué hace la app con las raíces de confianza (enmienda de la spec 049).
enum ModoDeFijacion {
  /// Validación normal del sistema. Es lo que hace la compilación publicada.
  apagado,

  /// Las peticiones a la API confían únicamente en el juego de raíces.
  exigir;

  static ModoDeFijacion desdeTexto(String texto) =>
      texto.trim() == 'exigir' ? exigir : apagado;
}

/// Fecha de vencimiento de la fijación, o `null` si el texto no es una fecha
/// `AAAA-MM-DD` válida (entonces la fijación queda apagada: falla abierta).
DateTime? venceDeFijacion(String texto) {
  final partes = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(texto.trim());
  if (partes == null) return null;
  final anio = int.parse(partes[1]!);
  final mes = int.parse(partes[2]!);
  final dia = int.parse(partes[3]!);
  final fecha = DateTime.utc(anio, mes, dia);
  return fecha.month == mes && fecha.day == dia ? fecha : null;
}

/// Raíces del juego que siguen vigentes en [ahora]. Los certificados vencidos
/// se omiten: no sirven para validar nada y no deben contar como respaldo.
List<RaizDeConfianza> raicesVigentes(
  List<RaizDeConfianza> juego,
  DateTime ahora,
) => [
  for (final raiz in juego)
    if (raiz.venceEl.isAfter(ahora)) raiz,
];

/// Contexto que solo confía en el juego de raíces, o `null` si no se puede
/// armar con seguridad: el juego tiene menos de dos autoridades distintas, o
/// ninguna raíz se pudo cargar. En ambos casos quien llama usa la validación
/// normal del sistema, así una configuración mala nunca deja sin conexión
/// (enmienda de la spec 049: «sin bloquear si falla la configuración»).
SecurityContext? contextoFijado(
  List<RaizDeConfianza> juego,
  DateTime ahora, {
  SecurityContext Function()? crear,
}) {
  final vigentes = raicesVigentes(juego, ahora);
  if (vigentes.map((r) => r.autoridad).toSet().length < 2) return null;
  try {
    final contexto =
        (crear ?? () => SecurityContext(withTrustedRoots: false))();
    var cargadas = 0;
    final autoridades = <String>{};
    for (final raiz in vigentes) {
      try {
        contexto.setTrustedCertificatesBytes(raiz.pem.codeUnits);
        cargadas++;
        autoridades.add(raiz.autoridad);
      } on Object {
        // Una raíz mal armada no tira las demás.
      }
    }
    return cargadas > 0 && autoridades.length >= 2 ? contexto : null;
  } on Object {
    return null;
  }
}

/// [interno] tal cual salvo que el modo sea [ModoDeFijacion.exigir], la URL de
/// la API sea `https` y la fijación no haya vencido ni falle su configuración.
http.Client conFijacion(
  http.Client interno, {
  required ModoDeFijacion modo,
  required String urlBase,
  required DateTime? vence,
  DateTime Function() reloj = DateTime.now,
  List<RaizDeConfianza>? juego,
  http.Client Function(SecurityContext)? crearCliente,
}) {
  final base = Uri.tryParse(normalizarUrlApi(urlBase) ?? '');
  if (modo != ModoDeFijacion.exigir ||
      vence == null ||
      base == null ||
      base.scheme != 'https') {
    return interno;
  }
  return ClienteConFijacion(
    interno,
    base: base,
    vence: vence,
    reloj: reloj,
    juego: juego ?? juegoDeRaices,
    crearCliente: crearCliente ?? (c) => IOClient(HttpClient(context: c)),
  );
}

/// Envía las peticiones al origen de la API con un cliente que solo confía en
/// el juego de raíces; el resto (mapas, imágenes, Firebase, otros anfitriones)
/// va por [_interno] con la validación normal. Nunca acepta un certificado
/// inválido ni usa excepciones de certificados (spec 009, R-03).
///
/// Estrategia de rotación segura:
/// - se fijan **raíces**, no la hoja, y el juego trae respaldos (otra
///   autoridad y las raíces que Azure migra), así renovar el certificado o
///   cambiar de intermedia no rompe nada;
/// - pasada [vence] vuelve sola la validación normal del sistema;
/// - sin al menos dos autoridades cargadas, o con una configuración mala,
///   también se usa la validación normal (no se bloquea por la configuración).
class ClienteConFijacion extends http.BaseClient {
  ClienteConFijacion(
    this._interno, {
    required this.base,
    required this.vence,
    required this.reloj,
    required this.juego,
    required this.crearCliente,
  });

  final http.Client _interno;
  final Uri base;
  final DateTime vence;
  final DateTime Function() reloj;
  final List<RaizDeConfianza> juego;
  final http.Client Function(SecurityContext) crearCliente;
  http.Client? _fijado;
  bool _intentado = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    final cliente = _alOrigen(request.url) ? _clienteFijado() : null;
    return (cliente ?? _interno).send(request);
  }

  bool _alOrigen(Uri url) =>
      url.scheme == base.scheme &&
      url.host == base.host &&
      url.port == base.port;

  /// `null` si hay que usar la validación normal.
  http.Client? _clienteFijado() {
    final ahora = reloj();
    if (!ahora.isBefore(vence)) return null;
    if (!_intentado) {
      _intentado = true;
      final contexto = contextoFijado(juego, ahora);
      if (contexto != null) _fijado = crearCliente(contexto);
    }
    return _fijado;
  }

  @override
  void close() {
    _fijado?.close();
    _interno.close();
  }
}

/// Resultado de la comprobación aparte (spec 049, parte A).
enum ResultadoTls {
  coincide,
  noCoincide,
  sinDato;

  String get texto => switch (this) {
    coincide => 'coincide',
    noCoincide => 'no_coincide',
    sinDato => 'sin_dato',
  };
}

/// Abre una conexión TLS al [host]:[puerto] y la cierra sin enviar nada.
/// [contexto] `null` usa la validación normal del sistema.
typedef ConectorTls = Future<void> Function(
  String host,
  int puerto,
  SecurityContext? contexto,
  Duration espera,
);

Future<void> conectorTlsReal(
  String host,
  int puerto,
  SecurityContext? contexto,
  Duration espera,
) async {
  final socket = await SecureSocket.connect(
    host,
    puerto,
    context: contexto,
    timeout: espera,
  );
  socket.destroy();
}

/// Mide, en una conexión aparte, si el servidor presenta una cadena que llega
/// a una raíz del juego (spec 049, CA-02 y CA-03). El resultado no se usa para
/// decidir nada: solo se anota.
Future<ResultadoTls> comprobarTls(
  Uri api, {
  required DateTime ahora,
  List<RaizDeConfianza>? juego,
  ConectorTls conector = conectorTlsReal,
  Duration espera = const Duration(seconds: 5),
  SecurityContext? Function(List<RaizDeConfianza>, DateTime)? armar,
}) async {
  if (api.scheme != 'https' || api.host.isEmpty) return ResultadoTls.sinDato;
  final puerto = api.hasPort ? api.port : 443;
  try {
    final contexto = (armar ?? contextoFijado)(juego ?? juegoDeRaices, ahora);
    if (contexto == null) return ResultadoTls.sinDato;
    try {
      await conector(api.host, puerto, contexto, espera);
      return ResultadoTls.coincide;
    } on TlsException {
      // La cadena no llega al juego. Solo es `no_coincide` si la comprobación
      // normal sí la acepta; si tampoco, no hay dato (CA-03).
      await conector(api.host, puerto, null, espera);
      return ResultadoTls.noCoincide;
    }
  } on Object {
    return ResultadoTls.sinDato;
  }
}
