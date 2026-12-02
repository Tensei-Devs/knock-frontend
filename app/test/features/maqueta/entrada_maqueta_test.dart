// Spec 045 (KNOCK-297, plan de cobertura de Sonar): la entrada del cliente de la
// maqueta. El SMS, la sesión, el perfil y la zona usan sus repositorios (CA-05
// y CA-10); cuando fallan se ve el error del servidor sin datos de ejemplo
// (CA-12). Todo corre con repositorios sustituidos, sin red ni Firebase.
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:app/core/preferencias/almacen_preferencias.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/cuenta/domain/perfil.dart';
import 'package:app/features/cuenta/domain/perfil_repository.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/domain/colonias_repository.dart';
import 'package:app/features/inicio/domain/zona.dart';
import 'package:app/features/inicio/domain/zonas_repository.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:app/features/inicio/domain/ubicacion_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../inicio/presentation/mapa/fakes_ubicacion.dart';

import '../../soporte/entrada_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';

const _centro = Colonia(
  id: 'col-1',
  nombre: 'Centro',
  cp: '42800',
  municipio: 'Tula de Allende',
);
const _otra = Colonia(
  id: 'col-2',
  nombre: 'San Marcos',
  cp: '42800',
  municipio: 'Tula de Allende',
);

class _ZonasFalsas implements ZonasRepository {
  ResultadoZona respuesta = const ResultadoZona(
    enCobertura: true,
    ciudadPiloto: 'Tula de Allende',
    colonias: [_centro, _otra],
  );
  Failure? error;
  final codigosPedidos = <String>[];

  @override
  Future<ResultadoZona> porCodigoPostal(String cp) async {
    codigosPedidos.add(cp);
    final e = error;
    if (e != null) throw e;
    return respuesta;
  }
}

class _ListaEsperaFalsa implements ListaEsperaRepository {
  bool yaRegistrado = false;
  final codigos = <String>[];

  @override
  Future<RegistroListaEspera> registrar({
    required String cp,
    String? municipio,
  }) async {
    codigos.add(cp);
    return RegistroListaEspera(cp: cp, yaRegistrado: yaRegistrado);
  }
}

class _ColoniasFalsas implements ColoniasRepository {
  ResultadoColonia respuesta = const ResultadoColonia(
    enCobertura: true,
    colonia: _centro,
  );
  final puntos = <({double latitud, double longitud})>[];

  @override
  Future<ResultadoColonia> enPunto({
    required double latitud,
    required double longitud,
  }) async {
    puntos.add((latitud: latitud, longitud: longitud));
    return respuesta;
  }
}

class _PerfilFalso implements PerfilRepository {
  Object? errorAlGuardar;

  /// Solo falla el guardado que lleva colonia (422 o 503 del servidor).
  Object? errorAlGuardarZona;
  Perfil actual = Perfil.nuevo;
  final nombresGuardados = <String>[];
  final zonasGuardadas = <ZonaDelPerfil?>[];

  @override
  Future<Perfil> obtener() async => actual;

  @override
  Future<Perfil> guardarNombre(
    String nombre, {
    ZonaDelPerfil? zona,
    String? fotoUrl,
    bool quitarFoto = false,
  }) async {
    final e = errorAlGuardar ?? (zona == null ? null : errorAlGuardarZona);
    if (e != null) Error.throwWithStackTrace(e, StackTrace.current);
    nombresGuardados.add(nombre);
    zonasGuardadas.add(zona);
    return actual = Perfil(
      nombre: nombre,
      colonia: zona?.colonia,
      codigoPostal: zona?.codigoPostal,
      perfilCompleto: true,
    );
  }

  @override
  Future<void> cerrarSesion() async {}
}

/// Avisos (toasts) que la maqueta emite durante la prueba.
final _avisos = <String>[];

class _Entorno {
  _Entorno() {
    _avisos.clear();
    final sub = maq.avisos.stream.listen((a) => _avisos.add(a.msg));
    addTearDown(sub.cancel);
  }

  final servicio = ServicioEntradaFalso();
  final zonas = _ZonasFalsas();
  final listaEspera = _ListaEsperaFalsa();
  final colonias = _ColoniasFalsas();
  final perfil = _PerfilFalso();
}

/// Abre la entrada de la maqueta sin sesión, como la ve quien no ha entrado.
Future<void> _abrirEntrada(WidgetTester tester, _Entorno e) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  await montarApp(
    tester,
    esTecnico: false,
    sesionIniciada: false,
    maqueta: true,
    servicioEntrada: e.servicio,
    extra: [
      zonasRepositoryProvider.overrideWithValue(e.zonas),
      listaEsperaRepositoryProvider.overrideWithValue(e.listaEspera),
      coloniasRepositoryProvider.overrideWithValue(e.colonias),
      perfilRepositoryProvider.overrideWithValue(e.perfil),
    ],
  );
}

/// Abre la entrada en el paso del nombre (la ruta de revisión de la maqueta).
Future<void> _abrirEnElNombre(
  WidgetTester tester,
  _Entorno e, {
  List<Override> extra = const [],
}) async {
  fijarPantalla(tester, tamano: tamanoMovil);
  final c = await montarApp(
    tester,
    esTecnico: false,
    maqueta: true,
    servicioEntrada: e.servicio,
    extra: [
      zonasRepositoryProvider.overrideWithValue(e.zonas),
      listaEsperaRepositoryProvider.overrideWithValue(e.listaEspera),
      coloniasRepositoryProvider.overrideWithValue(e.colonias),
      perfilRepositoryProvider.overrideWithValue(e.perfil),
      ...extra,
    ],
  );
  c.read(appRouterProvider).go('/m/entrada-prueba');
  await asentarMaqueta(tester);
}

/// Ubicación sin permiso hasta que [_conceder] la entrega: así Inicio no la
/// consulta antes de que la prueba la pida.
UbicacionFalsa _sinPermiso() =>
    UbicacionFalsa(const Denegada(), permiso: false);

void _conceder(UbicacionFalsa ubicacion) => ubicacion
  ..resultado = const Concedida(latitud: 20.05, longitud: -99.34)
  ..permiso = true;

/// Ni las preferencias ni el almacén seguro del teléfono contienen [datos].
Future<void> _sinGuardar(
  AlmacenSeguroEnMemoria almacen,
  List<String> datos,
) async {
  final preferencias = await SharedPreferences.getInstance();
  final guardado = [
    for (final clave in preferencias.getKeys())
      '$clave=${preferencias.get(clave)}',
    for (final MapEntry(:key, :value) in almacen.contenido.entries)
      '$key=$value',
  ].join(' ');
  for (final dato in datos) {
    expect(guardado, isNot(contains(dato)));
  }
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  // La hoja de la entrada se pinta encima del inicio: su botón es el último.
  await tester.ensureVisible(find.text(texto).last);
  await tester.pump();
  await tester.tap(find.text(texto).last);
  await asentarMaqueta(tester);
}

Future<void> _escribir(WidgetTester tester, String valor) async {
  await tester.enterText(find.byType(TextField).first, valor);
  await tester.pump();
}

/// Nombre «Ana» y un código postal que el servidor deja fuera de cobertura.
Future<void> _hastaFueraDeCobertura(WidgetTester tester, _Entorno e) async {
  e.zonas.respuesta = const ResultadoZona(
    enCobertura: false,
    ciudadPiloto: 'Tula de Allende',
  );
  await _abrirEnElNombre(tester, e);
  await _escribir(tester, 'Ana');
  await _tocar(tester, 'Continuar');
  await _tocar(tester, 'O escribir mi código postal');
  await _escribir(tester, '99999');
  await _tocar(tester, 'Continuar con mi código postal');
}

void main() {
  prepararPruebasDeMaqueta();

  group('CA_045_05 celular y código con el servicio de entrada', () {
    testWidgets(
      'CA_045_05 el SMS solo se pide con los 10 números del celular',
      (tester) async {
        final e = _Entorno();
        await _abrirEntrada(tester, e);
        expect(find.text('Entra con tu celular'), findsOneWidget);

        await _escribir(tester, '77123');
        await tester.tap(find.text('Enviarme el código'), warnIfMissed: false);
        await tester.pump();
        expect(e.servicio.celularesEnviados, isEmpty);

        await _escribir(tester, '7712345678');
        await _tocar(tester, 'Enviarme el código');
        expect(e.servicio.celularesEnviados, ['7712345678']);
        expect(find.text('Escribe el código'), findsOneWidget);
        expect(find.textContaining('771 234 5678'), findsOneWidget);
      },
    );

    testWidgets('CA_045_05 un código de menos de 6 números no se manda', (
      tester,
    ) async {
      final e = _Entorno();
      await _abrirEntrada(tester, e);
      await _escribir(tester, '7712345678');
      await _tocar(tester, 'Enviarme el código');

      await _escribir(tester, '123');
      await tester.tap(find.text('Entrar').last, warnIfMissed: false);
      await tester.pump();
      expect(e.servicio.codigosVerificados, isEmpty);

      await _escribir(tester, '123456');
      await _tocar(tester, 'Entrar');
      expect(e.servicio.codigosVerificados, ['123456']);
    });

    testWidgets('CA_045_05 «Cambiar número» vuelve al paso del celular', (
      tester,
    ) async {
      final e = _Entorno();
      await _abrirEntrada(tester, e);
      await _escribir(tester, '7712345678');
      await _tocar(tester, 'Enviarme el código');
      await _tocar(tester, 'Cambiar número');
      expect(find.text('Entra con tu celular'), findsOneWidget);
      expect(find.text('Escribe el código'), findsNothing);
    });

    testWidgets('CA_045_05 pasados los 42 s se puede reenviar el código', (
      tester,
    ) async {
      final e = _Entorno();
      await _abrirEntrada(tester, e);
      await _escribir(tester, '7712345678');
      await _tocar(tester, 'Enviarme el código');
      expect(find.textContaining('Reenviar en 0:'), findsOneWidget);
      expect(find.text('Reenviar código'), findsNothing);

      await tester.pump(const Duration(seconds: 43));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Reenviar código'), findsOneWidget);

      await _tocar(tester, 'Reenviar código');
      expect(e.servicio.reenvios, 1);
      expect(find.textContaining('Reenviar en 0:'), findsOneWidget);
      expect(_avisos.last, 'Te mandamos un código nuevo');
    });

    testWidgets('CA_045_12 si no hay conexión al pedir el SMS se ve el error', (
      tester,
    ) async {
      final e = _Entorno();
      e.servicio.errorAlEnviar = const ServicioNoDisponibleFailure();
      await _abrirEntrada(tester, e);
      await _escribir(tester, '7712345678');
      await _tocar(tester, 'Enviarme el código');
      expect(
        find.text(
          'No pudimos conectarnos. Revisa tu internet e inténtalo otra vez.',
        ),
        findsOneWidget,
      );
      expect(find.text('Escribe el código'), findsNothing);
    });
  });

  group('CA_045_10 nombre y zona con sus repositorios', () {
    testWidgets('CA_045_10 un nombre con números no deja continuar', (
      tester,
    ) async {
      final e = _Entorno();
      await _abrirEnElNombre(tester, e);
      expect(find.text('¿Cómo te llamas?'), findsOneWidget);
      await _escribir(tester, 'Ana 3');
      await _tocar(tester, 'Continuar');
      expect(find.text('Escribe tu nombre (solo letras)'), findsOneWidget);
      expect(find.text('¿Dónde buscas expertos?'), findsNothing);
    });

    testWidgets(
      'CA_045_10 CA_017_03 el código postal consulta la zona, se elige la '
      'colonia y guarda el nombre',
      (tester) async {
        final e = _Entorno();
        await _abrirEnElNombre(tester, e);
        await _escribir(tester, 'Mariana  López');
        await _tocar(tester, 'Continuar');
        expect(find.text('¿Dónde buscas expertos?'), findsOneWidget);

        await _tocar(tester, 'O escribir mi código postal');
        await _escribir(tester, '42800');
        await _tocar(tester, 'Continuar con mi código postal');
        expect(e.zonas.codigosPedidos, ['42800']);
        expect(find.text('Te ubicamos en'), findsOneWidget);
        expect(find.textContaining('Centro, Tula de Allende'), findsOneWidget);

        // Cambia a la otra colonia del mismo código postal.
        await _tocar(tester, 'San Marcos');
        expect(
          find.textContaining('San Marcos, Tula de Allende'),
          findsOneWidget,
        );
        await _tocar(tester, 'Continuar');
        expect(maq.user.col, 'San Marcos');
        expect(maq.user.cp, '42800');
        expect(find.textContaining('Tu foto'), findsOneWidget);

        await _tocar(tester, 'Usar mis iniciales');
        expect(e.perfil.nombresGuardados, ['Mariana López']);
        expect(maq.user.name, 'Mariana López');
        expect(maq.user.first, 'Mariana');
        expect(find.text('¡Listo, ya entraste!'), findsOneWidget);
        expect(find.textContaining('Hola, Mariana'), findsOneWidget);
      },
    );

    testWidgets('CA_045_10 «Usar otra opción» deja escoger la zona de nuevo', (
      tester,
    ) async {
      final e = _Entorno();
      await _abrirEnElNombre(tester, e);
      await _escribir(tester, 'Ana');
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'O escribir mi código postal');
      await _escribir(tester, '42800');
      await _tocar(tester, 'Continuar con mi código postal');
      await _tocar(tester, 'Usar otra opción');
      expect(find.text('Te ubicamos en'), findsNothing);
      expect(find.text('Usar mi ubicación'), findsOneWidget);
    });

    testWidgets(
      'CA_045_10 por ubicación solo se usa la colonia que dice el servidor',
      (tester) async {
        final e = _Entorno();
        final ubicacion = _sinPermiso();
        await _abrirEnElNombre(
          tester,
          e,
          extra: [ubicacionRepositoryProvider.overrideWithValue(ubicacion)],
        );
        _conceder(ubicacion);
        await _escribir(tester, 'Ana');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'Usar mi ubicación');
        expect(e.colonias.puntos, [(latitud: 20.05, longitud: -99.34)]);
        expect(find.textContaining('Centro, Tula de Allende'), findsOneWidget);
        expect(find.textContaining('20.05'), findsNothing);
      },
    );

    testWidgets(
      'CA_045_10 fuera de cobertura la lista de espera lleva el código postal',
      (tester) async {
        final e = _Entorno();
        await _hastaFueraDeCobertura(tester, e);
        expect(find.text('Avisarme cuando lleguen'), findsOneWidget);

        await _tocar(tester, 'Avisarme cuando lleguen');
        expect(e.listaEspera.codigos, ['99999']);
        expect(
          _avisos.last,
          '¡Listo! Te avisaremos cuando lleguemos a tu zona.',
        );
        expect(find.text('Ya estás en la lista de espera'), findsOneWidget);
      },
    );

    testWidgets('CA_045_10 si ya estaba en la lista de espera lo dice', (
      tester,
    ) async {
      final e = _Entorno();
      e.listaEspera.yaRegistrado = true;
      await _hastaFueraDeCobertura(tester, e);
      await _tocar(tester, 'Avisarme cuando lleguen');
      expect(_avisos.last, 'Ya estabas en la lista. Te avisaremos.');
    });
  });

  group('spec 017: ubicación y privacidad de la zona', () {
    testWidgets(
      'CA_017_01 la colonia del punto se propone, se puede cambiar o confirmar '
      'y las coordenadas no se guardan',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final almacen = AlmacenSeguroEnMemoria();
        final e = _Entorno();
        final ubicacion = _sinPermiso();
        await _abrirEnElNombre(
          tester,
          e,
          extra: [
            almacenSeguroProvider.overrideWithValue(almacen),
            ubicacionRepositoryProvider.overrideWithValue(ubicacion),
          ],
        );
        _conceder(ubicacion);
        await _escribir(tester, 'Ana');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'Usar mi ubicación');
        expect(find.textContaining('Centro, Tula de Allende'), findsOneWidget);

        // Puede cambiarla…
        await _tocar(tester, 'Usar otra opción');
        expect(find.text('Te ubicamos en'), findsNothing);

        // …o confirmarla.
        await _tocar(tester, 'Usar mi ubicación');
        await _tocar(tester, 'Continuar');
        expect(maq.user.col, 'Centro');
        await _sinGuardar(almacen, ['20.05', '-99.34']);
      },
    );

    testWidgets(
      'CA_017_02 con el permiso negado ve antes la explicación, se le pide el '
      'código postal y puede seguir',
      (tester) async {
        final e = _Entorno();
        final ubicacion = UbicacionFalsa(const Denegada(), permiso: false);
        await _abrirEnElNombre(
          tester,
          e,
          extra: [ubicacionRepositoryProvider.overrideWithValue(ubicacion)],
        );
        await _escribir(tester, 'Ana');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'Usar mi ubicación');
        expect(find.text('¿Usar tu ubicación?'), findsOneWidget);
        expect(ubicacion.llamadas, 0);

        await _tocar(tester, 'Continuar');
        expect(ubicacion.llamadas, 1);
        expect(
          find.text(
            'No pudimos obtener tu ubicación. Escribe tu código postal.',
          ),
          findsWidgets,
        );
        expect(e.colonias.puntos, isEmpty);

        expect(find.text('Tu código postal'), findsOneWidget);
        await _escribir(tester, '42800');
        await _tocar(tester, 'Continuar con mi código postal');
        expect(find.textContaining('Centro, Tula de Allende'), findsOneWidget);
      },
    );

    testWidgets(
      'CA_017_15 el código postal confirmado no queda en preferencias ni en el '
      'almacén seguro',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final almacen = AlmacenSeguroEnMemoria();
        final e = _Entorno();
        await _abrirEnElNombre(
          tester,
          e,
          extra: [almacenSeguroProvider.overrideWithValue(almacen)],
        );
        await _escribir(tester, 'Ana');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'O escribir mi código postal');
        await _escribir(tester, '42800');
        await _tocar(tester, 'Continuar con mi código postal');
        await _tocar(tester, 'Continuar');
        expect(maq.user.cp, '42800');
        await _sinGuardar(almacen, ['42800']);
      },
    );
  });

  group('CA_045_12 errores del servidor en nombre y zona', () {
    testWidgets('CA_045_12 sin conexión la zona se queda y dice qué pasó', (
      tester,
    ) async {
      final e = _Entorno();
      e.zonas.error = const ServicioNoDisponibleFailure();
      await _abrirEnElNombre(tester, e);
      await _escribir(tester, 'Ana');
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'O escribir mi código postal');
      await _escribir(tester, '42800');
      await _tocar(tester, 'Continuar con mi código postal');
      expect(
        find.text(
          'No pudimos consultar tu zona. Revisa tu conexión e inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Te ubicamos en'), findsNothing);
    });

    testWidgets(
      'CA_045_12 con la sesión vencida la zona pide entrar de nuevo',
      (tester) async {
        final e = _Entorno();
        e.zonas.error = const NoAutorizadoFailure();
        await _abrirEnElNombre(tester, e);
        await _escribir(tester, 'Ana');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'O escribir mi código postal');
        await _escribir(tester, '42800');
        await _tocar(tester, 'Continuar con mi código postal');
        expect(find.text('Tu sesión venció. Entra de nuevo.'), findsOneWidget);
      },
    );

    testWidgets(
      'CA_045_12 si no se puede guardar el nombre se ve el error y no avanza',
      (tester) async {
        final e = _Entorno();
        e.perfil.errorAlGuardar = StateError('falló');
        await _abrirEnElNombre(tester, e);
        await _escribir(tester, 'Ana');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'Ahora no');
        expect(find.textContaining('Tu foto'), findsOneWidget);
        await _tocar(tester, 'Usar mis iniciales');
        expect(
          find.text('No pudimos guardar tu nombre. Inténtalo de nuevo.'),
          findsOneWidget,
        );
        expect(find.text('¡Listo, ya entraste!'), findsNothing);
        expect(e.perfil.nombresGuardados, isEmpty);
      },
    );
  });
  group('spec 017: la colonia confirmada se guarda en el perfil', () {
    /// Nombre «Ana» y zona por el código postal 42800, sin confirmar todavía.
    Future<void> hastaLaZona(WidgetTester tester, _Entorno e) async {
      await _abrirEnElNombre(tester, e);
      await _escribir(tester, 'Ana');
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'O escribir mi código postal');
      await _escribir(tester, '42800');
      await _tocar(tester, 'Continuar con mi código postal');
    }

    testWidgets(
      'CA_017_07 la colonia y el código postal confirmados van en el PUT',
      (tester) async {
        final e = _Entorno();
        await hastaLaZona(tester, e);
        await _tocar(tester, 'San Marcos');
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'Usar mis iniciales');
        expect(e.perfil.zonasGuardadas, [
          (colonia: 'San Marcos', codigoPostal: '42800'),
        ]);
        expect(find.text('¡Listo, ya entraste!'), findsOneWidget);
      },
    );

    testWidgets('CA_017_07 la colonia confirmada por ubicación también va', (
      tester,
    ) async {
      final e = _Entorno();
      final ubicacion = _sinPermiso();
      await _abrirEnElNombre(
        tester,
        e,
        extra: [ubicacionRepositoryProvider.overrideWithValue(ubicacion)],
      );
      _conceder(ubicacion);
      await _escribir(tester, 'Ana');
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'Usar mi ubicación');
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'Usar mis iniciales');
      expect(e.perfil.zonasGuardadas, [
        (colonia: 'Centro', codigoPostal: '42800'),
      ]);
    });

    testWidgets('CA_017_06 con «Ahora no» no se guarda ninguna colonia', (
      tester,
    ) async {
      final e = _Entorno();
      await hastaLaZona(tester, e);
      await _tocar(tester, 'Usar otra opción');
      await _tocar(tester, 'Ahora no');
      await _tocar(tester, 'Usar mis iniciales');
      expect(e.perfil.zonasGuardadas, [null]);
    });

    testWidgets(
      'CA_017_E02 sin colonias para el código se puede escribir otro',
      (tester) async {
        final e = _Entorno();
        await _hastaFueraDeCobertura(tester, e);
        await _tocar(tester, 'Escribir otro código postal');
        expect(find.text('¿Dónde buscas expertos?'), findsOneWidget);
        expect(find.text('Tu código postal'), findsOneWidget);
        expect(e.perfil.zonasGuardadas, isEmpty);
      },
    );

    testWidgets(
      'CA_017_E01 si el servidor rechaza la colonia (422) se vuelve a la zona',
      (tester) async {
        final e = _Entorno();
        e.perfil.errorAlGuardarZona = const DatosRechazadosFailure();
        await hastaLaZona(tester, e);
        await _tocar(tester, 'Continuar');
        await _tocar(tester, 'Usar mis iniciales');
        expect(find.text('¿Dónde buscas expertos?'), findsOneWidget);
        expect(
          find.text(
            'No pudimos guardar esa colonia. Elígela otra vez o toca «Ahora no».',
          ),
          findsWidgets,
        );
        expect(e.perfil.nombresGuardados, isEmpty);

        await _tocar(tester, 'Ahora no');
        await _tocar(tester, 'Usar mis iniciales');
        expect(e.perfil.zonasGuardadas, [null]);
        expect(find.text('¡Listo, ya entraste!'), findsOneWidget);
      },
    );

    testWidgets('CA_017_10 sin servicio al guardar, reintentar manda la '
        'colonia otra vez', (tester) async {
      final e = _Entorno();
      e.perfil.errorAlGuardarZona = const ServicioNoDisponibleFailure();
      await hastaLaZona(tester, e);
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'Usar mis iniciales');
      expect(find.text('¡Listo, ya entraste!'), findsNothing);
      expect(e.perfil.nombresGuardados, isEmpty);

      e.perfil.errorAlGuardarZona = null;
      await _tocar(tester, 'Usar mis iniciales');
      expect(e.perfil.zonasGuardadas, [
        (colonia: 'Centro', codigoPostal: '42800'),
      ]);
    });

    testWidgets('CA_017_10 con el guardado de la colonia caído se puede entrar '
        'sin ella', (tester) async {
      final e = _Entorno();
      e.perfil.errorAlGuardarZona = const ServicioNoDisponibleFailure();
      await hastaLaZona(tester, e);
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'Usar mis iniciales');
      await _tocar(tester, 'Seguir sin guardar mi colonia');
      expect(e.perfil.zonasGuardadas, [null]);
      expect(find.text('¡Listo, ya entraste!'), findsOneWidget);
    });

    testWidgets('CA_017_10 tras un 429 la zona dice cuánto esperar', (
      tester,
    ) async {
      final e = _Entorno();
      e.zonas.error = const DemasiadosIntentosFailure(
        espera: Duration(seconds: 42),
      );
      await hastaLaZona(tester, e);
      expect(
        find.text('Hiciste muchos intentos. Espera 42 segundos.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'CA_017_07 la tarjeta de la zona muestra la colonia y el código postal '
      'del perfil',
      (tester) async {
        final e = _Entorno();
        e.perfil.actual = const Perfil(
          nombre: 'Ana',
          colonia: 'San Marcos',
          codigoPostal: '42800',
          perfilCompleto: true,
        );
        fijarPantalla(tester, tamano: tamanoMovil);
        await montarApp(
          tester,
          esTecnico: false,
          maqueta: true,
          servicioEntrada: e.servicio,
          extra: [
            zonasRepositoryProvider.overrideWithValue(e.zonas),
            coloniasRepositoryProvider.overrideWithValue(e.colonias),
            perfilRepositoryProvider.overrideWithValue(e.perfil),
          ],
        );
        await asentarMaqueta(tester);
        expect(find.textContaining('San Marcos · 42800'), findsOneWidget);
      },
    );

    testWidgets('CA_017_07 al confirmar en la entrada la zona queda también en '
        'el teléfono', (tester) async {
      final e = _Entorno();
      final preferencias = AlmacenPreferenciasEnMemoria();
      await _abrirEnElNombre(
        tester,
        e,
        extra: [almacenPreferenciasProvider.overrideWithValue(preferencias)],
      );
      await _escribir(tester, 'Ana');
      await _tocar(tester, 'Continuar');
      await _tocar(tester, 'O escribir mi código postal');
      await _escribir(tester, '42800');
      await _tocar(tester, 'Continuar con mi código postal');
      await _tocar(tester, 'San Marcos');
      await _tocar(tester, 'Continuar');
      expect(preferencias.leerZona(), isNull);
      await _tocar(tester, 'Usar mis iniciales');

      expect(preferencias.leerZona()!.coloniaId, 'col-2');
    });

    testWidgets('CA_017_07 sin zona en el perfil la tarjeta usa la guardada en '
        'el teléfono', (tester) async {
      final e = _Entorno();
      e.perfil.actual = const Perfil(nombre: 'Ana', perfilCompleto: true);
      final preferencias = AlmacenPreferenciasEnMemoria();
      await preferencias.guardarZona((
        coloniaId: 'col-2',
        nombre: 'San Marcos',
        cp: '42800',
        municipio: 'Tula de Allende',
      ));
      fijarPantalla(tester, tamano: tamanoMovil);
      await montarApp(
        tester,
        esTecnico: false,
        maqueta: true,
        servicioEntrada: e.servicio,
        extra: [
          almacenPreferenciasProvider.overrideWithValue(preferencias),
          zonasRepositoryProvider.overrideWithValue(e.zonas),
          coloniasRepositoryProvider.overrideWithValue(e.colonias),
          perfilRepositoryProvider.overrideWithValue(e.perfil),
        ],
      );
      await asentarMaqueta(tester);

      expect(find.textContaining('San Marcos · 42800'), findsOneWidget);
    });

    testWidgets('CA_017_07 con datos reales, cambiar la zona desde Inicio la '
        'guarda en el perfil y en el teléfono', (tester) async {
      final e = _Entorno();
      e.perfil.actual = const Perfil(
        nombre: 'Ana',
        colonia: 'Centro',
        codigoPostal: '42800',
        perfilCompleto: true,
      );
      final preferencias = AlmacenPreferenciasEnMemoria();
      fijarPantalla(tester, tamano: tamanoMovil);
      await montarApp(
        tester,
        esTecnico: false,
        maqueta: true,
        servicioEntrada: e.servicio,
        extra: [
          solicitudesRealesActivasProvider.overrideWithValue(true),
          almacenPreferenciasProvider.overrideWithValue(preferencias),
          zonasRepositoryProvider.overrideWithValue(e.zonas),
          coloniasRepositoryProvider.overrideWithValue(e.colonias),
          perfilRepositoryProvider.overrideWithValue(e.perfil),
        ],
      );
      await asentarMaqueta(tester);

      await _tocar(tester, 'Centro · 42800 ▾');
      await tester.enterText(
        find.widgetWithText(TextField, 'Código postal'),
        '42800',
      );
      await _tocar(tester, 'Buscar');
      await _tocar(tester, 'San Marcos');
      await _tocar(tester, 'Confirmar');

      expect(e.perfil.zonasGuardadas, [
        (colonia: 'San Marcos', codigoPostal: '42800'),
      ]);
      expect(preferencias.leerZona()!.coloniaId, 'col-2');
      expect(find.textContaining('San Marcos · 42800'), findsOneWidget);
    });
  });
}
