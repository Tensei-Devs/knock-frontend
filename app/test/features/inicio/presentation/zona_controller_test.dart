// Spec 017 (CA-06, CA-10, R-10, R-11, D-09): la tarjeta «Tu zona» de Inicio
// invita a elegir la zona, muestra la guardada sin conexión y distingue la
// falta de señal de un fallo del servidor.
import 'package:app/core/errores/failure.dart';
import 'package:app/core/preferencias/almacen_preferencias.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/enviar_json.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/presentation/colonia_controller.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../../soporte/api_falsa.dart';
import '../../../soporte/montar_app.dart';

class _Fijo extends ColoniaController {
  _Fijo(this._estado);

  final EstadoColonia _estado;

  @override
  EstadoColonia build() => _estado;
}

/// Sesión iniciada y API falsa: lo mínimo para dibujar Inicio.
List<Override> conApiParaInicio(ApiFalsa api) => [
  urlApiProvider.overrideWithValue(urlApiPrueba),
  transporteHttpProvider.overrideWithValue(api.transporte),
  almacenSeguroProvider.overrideWithValue(AlmacenSeguroEnMemoria()),
  tokensInicialesProvider.overrideWithValue(tokensA),
  sesionInicialProvider.overrideWithValue(true),
];

const _centro = Colonia(
  id: '1',
  nombre: 'Centro',
  cp: '42800',
  municipio: 'Tula',
);

void main() {
  testWidgets(
    'CA_017_06 sin zona elegida la tarjeta invita a elegirla y no inventa colonia',
    (tester) async {
      final api = ApiFalsa((_) => jsonOk(perfilJson()));
      await montarApp(
        tester,
        esTecnico: false,
        extra: [
          ...conApiParaInicio(api),
          coloniaControllerProvider.overrideWith(
            () => _Fijo(const ColoniaSinPedir()),
          ),
        ],
      );

      expect(find.text('Tu zona'), findsOneWidget);
      expect(
        find.text('Elige tu zona para ver expertos cerca'),
        findsOneWidget,
      );
      expect(find.textContaining('Centro'), findsNothing);
    },
  );

  testWidgets(
    'CA_017_06 con la zona guardada la tarjeta la muestra sin consultar la red',
    (tester) async {
      final api = ApiFalsa((_) => jsonOk(perfilJson()));
      final almacen = AlmacenPreferenciasEnMemoria();
      await almacen.guardarZona((
        coloniaId: _centro.id,
        nombre: _centro.nombre,
        cp: _centro.cp,
        municipio: _centro.municipio,
      ));
      await montarApp(
        tester,
        esTecnico: false,
        extra: [
          ...conApiParaInicio(api),
          almacenPreferenciasProvider.overrideWithValue(almacen),
          coloniaControllerProvider.overrideWith(
            () => _Fijo(const ColoniaSinPedir()),
          ),
        ],
      );

      expect(find.text('Centro, Tula (C.P. 42800)'), findsOneWidget);
      expect(find.text('Elige tu zona para ver expertos cerca'), findsNothing);
      expect(
        api.peticiones.where((p) => p.ruta.startsWith('colonias')),
        isEmpty,
      );
    },
  );

  testWidgets(
    'CA_017_10 sin señal y fallo del servidor dicen cosas distintas',
    (tester) async {
      final api = ApiFalsa((_) => jsonOk(perfilJson()));
      await montarApp(
        tester,
        esTecnico: false,
        extra: [
          ...conApiParaInicio(api),
          coloniaControllerProvider.overrideWith(
            () => _Fijo(
              const ColoniaConError(
                ServicioNoDisponibleFailure(sinConexion: true),
              ),
            ),
          ),
        ],
      );
      expect(
        find.text('Sin conexión. Intenta de nuevo cuando tengas señal.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('CA_017_10 un 5xx no se presenta como falta de conexión', (
    tester,
  ) async {
    final api = ApiFalsa((_) => jsonOk(perfilJson()));
    await montarApp(
      tester,
      esTecnico: false,
      extra: [
        ...conApiParaInicio(api),
        coloniaControllerProvider.overrideWith(
          () => _Fijo(const ColoniaConError(ServicioNoDisponibleFailure())),
        ),
      ],
    );
    expect(
      find.text('Algo salió mal de nuestro lado. Intenta de nuevo.'),
      findsOneWidget,
    );
    expect(find.textContaining('Sin conexión'), findsNothing);
  });

  test(
    'CA_017_10 la red caída es sin conexión y un 503 es del servidor',
    () async {
      final caida = MockClient((_) async => throw http.ClientException('x'));
      final servidor = MockClient((_) async => http.Response('', 503));

      final sinRed = await _falla(caida);
      final del503 = await _falla(servidor);

      expect(sinRed.sinConexion, isTrue);
      expect(del503.sinConexion, isFalse);
    },
  );
}

Future<ServicioNoDisponibleFailure> _falla(http.Client cliente) async {
  try {
    await enviarJson(cliente, urlApiPrueba, 'GET', 'zonas/cp/42800');
  } on ServicioNoDisponibleFailure catch (falla) {
    return falla;
  }
  throw StateError('debía fallar');
}
