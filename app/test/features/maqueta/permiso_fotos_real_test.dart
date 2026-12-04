// Spec 040 (CA-23, CA-25, CA-P01 y CA-P02): el permiso de fotos del cliente
// contra la API falsa.
import 'dart:async';

import 'package:app/features/maqueta/permiso_fotos_real.dart';
import 'package:app/features/visita/data/permiso_fotos_repository_api.dart';
import 'package:app/features/visita/visita_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/montar_app.dart' show leerArb;
import '../../soporte/api_falsa.dart';
import '../../soporte/montar_cuerpo_real.dart';

const _visita = 'v1';

http.Response _vista({
  String estado = 'terminada',
  String rol = 'cliente',
  bool? permiso,
  bool conFotos = true,
}) => jsonOk({
  'id': _visita,
  'rol': rol,
  'estado': estado,
  'permisoFotos': permiso,
  if (conFotos)
    'trabajoRealizado': {
      'descripcion': 'Se cambió la llave',
      'fotos': [
        {'url': 'https://fotos.test/a.jpg', 'venceEn': '2026-12-03T00:00:00Z'},
      ],
    },
});

Future<void> _tocar(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Switch));
  await tester.tap(find.byType(Switch));
}

Future<void> _montar(WidgetTester tester, ApiFalsa api) => montarCuerpoReal(
  tester,
  permisoFotosRepositoryProvider.overrideWithValue(
    PermisoFotosRepositoryApi(transporte: api.transporte, url: urlApiPrueba),
  ),
  const PermisoFotosReal(visitaId: _visita),
);

SwitchListTile _interruptor(WidgetTester tester) =>
    tester.widget<SwitchListTile>(find.byType(SwitchListTile));

Iterable<PeticionApi> _escrituras(ApiFalsa api) =>
    api.peticiones.where((p) => p.metodo == 'PUT');

void main() {
  testWidgets('CA_040_23 CA_040_P02 guarda y muestra el valor del servidor', (
    tester,
  ) async {
    final respuesta = Completer<http.Response>();
    final api = ApiFalsa((p) {
      if (p.metodo == 'PUT') return respuesta.future;
      return _vista();
    });
    await _montar(tester, api);
    expect(_interruptor(tester).value, isFalse);
    await _tocar(tester);
    await tester.pump();
    expect(_interruptor(tester).onChanged, isNull);
    await _tocar(tester);
    respuesta.complete(jsonOk({'visitaId': _visita, 'permiso': true}));
    await tester.pumpAndSettle();
    expect(_interruptor(tester).value, isTrue);
    expect(find.text('Guardamos tu respuesta.'), findsOneWidget);
    final p = _escrituras(api).single;
    expect(p.ruta, 'visitas/$_visita/permiso-fotos');
    expect(p.json, {'permiso': true});
  });

  testWidgets('CA_040_P01 el cliente lo ve apagado, con sus textos', (
    tester,
  ) async {
    await _montar(tester, ApiFalsa((_) => _vista()));
    expect(_interruptor(tester).value, isFalse);
    final textos = leerArb('es');
    expect(find.text(textos['visitaPermisoFotosCasilla']!), findsOneWidget);
    expect(find.text(textos['visitaPermisoFotosDetalle']!), findsOneWidget);
  });

  for (final (estado, texto) in [
    (400, 'Revisa los datos'),
    (403, 'No tienes permiso'),
    (404, 'ya no está disponible'),
    (409, 'choca'),
    (422, 'Revisa los datos'),
    (429, 'demasiados intentos'),
    (500, 'No pudimos conectar'),
  ]) {
    testWidgets('CA_040_25 CA_040_P02 un $estado regresa al valor anterior', (
      tester,
    ) async {
      final api = ApiFalsa(
        (p) => p.metodo == 'PUT' ? http.Response('', estado) : _vista(),
      );
      await _montar(tester, api);
      await _tocar(tester);
      await tester.pumpAndSettle();
      expect(_interruptor(tester).value, isFalse);
      expect(find.textContaining(texto, findRichText: true), findsOneWidget);
      expect(_escrituras(api), hasLength(1));
    });
  }

  testWidgets('CA_040_25 CA_040_P02 sin red conserva el valor', (tester) async {
    final api = ApiFalsa((p) {
      if (p.metodo == 'PUT') throw http.ClientException('sin red');
      return _vista(permiso: true);
    });
    await _montar(tester, api);
    await _tocar(tester);
    await tester.pumpAndSettle();
    expect(_interruptor(tester).value, isTrue);
    expect(_escrituras(api), hasLength(1));
  });

  for (final (estado, rol) in [
    ('en_curso', 'cliente'),
    ('terminada', 'tecnico'),
  ]) {
    testWidgets('CA_040_23 CA_040_P01 no aparece en $estado como $rol', (
      tester,
    ) async {
      final api = ApiFalsa((_) => _vista(estado: estado, rol: rol));
      await _montar(tester, api);
      expect(find.byType(SwitchListTile), findsNothing);
    });
  }

  testWidgets('CA_050_F01 antes de autorizar se ven las fotos y su texto', (
    tester,
  ) async {
    await _montar(tester, ApiFalsa((_) => _vista()));
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Se cambió la llave'), findsOneWidget);
    expect(_interruptor(tester).onChanged, isNotNull);
  });

  for (final permiso in [false, true]) {
    testWidgets('CA_050_F01 sin fotos a la vista y permiso $permiso', (
      tester,
    ) async {
      await _montar(
        tester,
        ApiFalsa((_) => _vista(permiso: permiso, conFotos: false)),
      );
      expect(
        find.text(leerArb('es')['visitaPermisoFotosSinVista']!),
        findsOneWidget,
      );
      // Autorizar a ciegas no se puede; retirar sí.
      expect(_interruptor(tester).onChanged, permiso ? isNotNull : isNull);
    });
  }
}
