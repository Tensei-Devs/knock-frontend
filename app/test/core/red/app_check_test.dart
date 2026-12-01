// Spec 050: App Check en observación. Interruptor, encabezado, falla abierta,
// tiempos y privacidad. Solo datos ficticios; no se pide ningún token real.
import 'dart:async';

import 'package:app/core/config/app_check.dart';
import 'package:app/core/red/app_check.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _base = 'https://api.knock.test';
const _token = 'token-ficticio-de-app-check';

class _Proveedor implements ProveedorDeAppCheck {
  _Proveedor(this.responder);

  factory _Proveedor.con(String? token) => _Proveedor(() async => token);

  Future<String?> Function() responder;
  var pedidos = 0;

  @override
  Future<String?> token() {
    pedidos++;
    return responder();
  }
}

class _Red {
  final peticiones = <http.Request>[];
  late final cliente = MockClient((r) async {
    peticiones.add(r);
    return http.Response('{}', 200);
  });

  String? get encabezado => peticiones.last.headers[encabezadoDeAppCheck];
}

http.Client _conApp(
  _Red red,
  ProveedorDeAppCheck proveedor, {
  bool activo = true,
  DateTime Function()? reloj,
  String urlBase = _base,
}) => conAppCheck(
  red.cliente,
  activo: activo,
  proveedor: proveedor,
  urlBase: urlBase,
  reloj: reloj ?? DateTime.now,
);

final _ruta = Uri.parse('$_base/api/v1/me');

void main() {
  late _Red red;

  setUp(() => red = _Red());

  test(
    'CA_050_01 apagado no se activa, no pide token ni agrega nada',
    () async {
      final proveedor = _Proveedor.con(_token);
      final cliente = _conApp(red, proveedor, activo: false);
      expect(cliente, same(red.cliente));
      await cliente.get(_ruta);
      expect(proveedor.pedidos, 0);
      expect(red.encabezado, isNull);
    },
  );

  test('CA_050_01 el interruptor sigue a --dart-define=APP_CHECK', () {
    final contenedor = ProviderContainer();
    addTearDown(contenedor.dispose);
    expect(
      contenedor.read(appCheckActivoProvider),
      const bool.fromEnvironment('APP_CHECK'),
    );
    // Todavía no hay implementación con firebase_app_check.
    expect(contenedor.read(proveedorDeAppCheckProvider), isNull);
  });

  test('CA_050_01 sin proveedor el transporte queda igual', () {
    expect(
      conAppCheck(red.cliente, activo: true, proveedor: null, urlBase: _base),
      same(red.cliente),
    );
  });

  test('CA_050_02 hacia la API lleva el encabezado', () async {
    await _conApp(red, _Proveedor.con(_token)).get(_ruta);
    expect(red.encabezado, _token);
  });

  test('CA_050_02 el transporte común lo usa', () {
    final contenedor = ProviderContainer(
      overrides: [
        appCheckActivoProvider.overrideWithValue(true),
        proveedorDeAppCheckProvider.overrideWithValue(_Proveedor.con(_token)),
        urlApiProvider.overrideWithValue(_base),
      ],
    );
    addTearDown(contenedor.dispose);
    expect(contenedor.read(transporteHttpProvider), isA<http.Client>());
    expect(contenedor.read(clienteDeRedProvider), isA<ClienteConAppCheck>());
  });

  test('CA_050_03 a otro anfitrión, esquema o puerto no lo lleva', () async {
    final proveedor = _Proveedor.con(_token);
    final cliente = _conApp(red, proveedor);
    for (final destino in [
      'https://otro.knock.test/api/v1/me',
      'http://api.knock.test/api/v1/me',
      'https://api.knock.test:8443/api/v1/me',
      'https://api.knock.test.malo.example/api/v1/me',
    ]) {
      await cliente.get(Uri.parse(destino));
      expect(red.encabezado, isNull, reason: destino);
    }
    expect(proveedor.pedidos, 0);
  });

  test('CA_050_03 sin URL de la API válida no lo lleva', () async {
    final proveedor = _Proveedor.con(_token);
    await _conApp(red, proveedor, urlBase: '').get(_ruta);
    expect(red.encabezado, isNull);
    expect(proveedor.pedidos, 0);
  });

  for (final (nombre, responder) in <(String, Future<String?> Function())>[
    ('no hay token', () async => null),
    ('el token viene vacío', () async => ''),
    ('el proveedor falla', () async => throw Exception('sin Play')),
    ('el proveedor lanza un error', () => throw StateError('sin Firebase')),
  ]) {
    test('CA_050_04 si $nombre, la petición sale igual sin él', () async {
      final respuesta = await _conApp(red, _Proveedor(responder)).get(_ruta);
      expect(respuesta.statusCode, 200);
      expect(red.peticiones, hasLength(1));
      expect(red.encabezado, isNull);
    });
  }

  testWidgets('CA_050_05 un proveedor lento retrasa como máximo 2 segundos', (
    tester,
  ) async {
    final proveedor = _Proveedor(() => Completer<String?>().future);
    unawaited(_conApp(red, proveedor).get(_ruta));
    await tester.pump(const Duration(milliseconds: 1999));
    expect(red.peticiones, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    expect(red.peticiones, hasLength(1));
    expect(red.encabezado, isNull);
  });

  test('CA_050_05 tras un fallo no se vuelve a pedir en 5 minutos', () async {
    var ahora = DateTime.utc(2026, 11, 30, 12);
    final proveedor = _Proveedor.con(null);
    final cliente = _conApp(red, proveedor, reloj: () => ahora);
    await cliente.get(_ruta);
    ahora = ahora.add(const Duration(minutes: 4, seconds: 59));
    proveedor.responder = () async => _token;
    await cliente.get(_ruta);
    expect(proveedor.pedidos, 1);
    expect(red.encabezado, isNull);
    ahora = ahora.add(const Duration(seconds: 1));
    await cliente.get(_ruta);
    expect(proveedor.pedidos, 2);
    expect(red.encabezado, _token);
  });

  test('CA_050_07 no se escribe en registros, ni al fallar', () async {
    final escrito = <String>[];
    final anterior = debugPrint;
    debugPrint = (mensaje, {wrapWidth}) => escrito.add('$mensaje');
    addTearDown(() => debugPrint = anterior);
    await runZoned(
      () async {
        await _conApp(red, _Proveedor.con(_token)).get(_ruta);
        await _conApp(
          red,
          _Proveedor(() async => throw Exception(_token)),
        ).get(_ruta);
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, linea) => escrito.add(linea),
      ),
    );
    expect(escrito.join('\n'), isNot(contains(_token)));
  });

  test('CA_050_08 el canal en vivo, salud y OPTIONS no lo llevan', () async {
    final proveedor = _Proveedor.con(_token);
    final cliente = _conApp(red, proveedor);
    await cliente.get(Uri.parse('$_base/hubs/chat/negotiate'));
    expect(red.encabezado, isNull);
    await cliente.get(Uri.parse('$_base/health'));
    expect(red.encabezado, isNull);
    await cliente.send(http.Request('OPTIONS', _ruta));
    expect(red.encabezado, isNull);
    expect(proveedor.pedidos, 0);
  });

  test('CA_050_08 Authorization no depende de App Check', () async {
    for (final token in [_token, null]) {
      await _conApp(
        red,
        _Proveedor.con(token),
      ).get(_ruta, headers: {'Authorization': 'Bearer ficticio'});
      expect(red.peticiones.last.headers['Authorization'], 'Bearer ficticio');
      expect(red.encabezado, token);
    }
    expect(red.peticiones, hasLength(2));
  });
}
