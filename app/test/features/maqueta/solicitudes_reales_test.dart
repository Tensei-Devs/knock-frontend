import 'dart:async';

// Spec 045 (enmienda 1, E-06) y spec 015: Actividad de la maqueta muestra las
// solicitudes reales (`GET /solicitudes`) y su detalle al abrirlas; sin sesión
// o sin API no cambia nada; sin datos de ejemplo cuando falla (CA-12).
import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/domain/franja.dart';
import 'package:app/features/actividad/domain/cotizacion.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:app/features/actividad/domain/regla_cancelacion.dart';
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:app/features/maqueta/datos.dart' show cats, iconoDeOficio;
import 'package:app/features/maqueta/estado.dart' show CargaReal, Job, maq;
import 'package:app/features/maqueta/pantallas_actividad.dart'
    show VisitaMaqueta;
import 'package:app/features/maqueta/solicitudes_reales.dart';
import 'package:app/features/oficios/oficios.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';
import '../../soporte/solicitud_falsa.dart';

/// `listar` toma la siguiente respuesta; una [Failure] hace fallar.
class _Solicitudes extends SolicitudesFalsas {
  _Solicitudes(this.respuestas);

  final List<Object> respuestas;
  int listados = 0;
  final detallesPedidos = <String>[];
  Failure? falloAlObtener;
  Completer<void>? esperaDetalle;
  bool cancelada = false;
  final cancelaciones = <String>[];
  MotivoCancelacion? motivoEnviado;
  Completer<ResultadoCancelacion>? respuestaCancelacion;
  EstadoSolicitud estadoDetalle = EstadoSolicitud.enviada;
  bool permiteRepetir = false;
  ResultadoComparacion? comparacionReal;

  @override
  Future<ResultadoComparacion> cotizaciones(
    String id, {
    OrdenCotizaciones orden = OrdenCotizaciones.recomendadas,
  }) async => comparacionReal ?? super.cotizaciones(id, orden: orden);

  @override
  Future<ResultadoCancelacion> cancelar(
    String id, {
    MotivoCancelacion? motivo,
  }) async {
    cancelaciones.add(id);
    motivoEnviado = motivo;
    if (respuestaCancelacion != null) return respuestaCancelacion!.future;
    cancelada = true;
    return Cancelada(DateTime(2026));
  }

  @override
  Future<List<Solicitud>> listar() async {
    final r = respuestas[listados < respuestas.length ? listados : 0];
    listados++;
    if (r is Failure) throw r;
    return r as List<Solicitud>;
  }

  @override
  Future<Solicitud> obtener(String id) async {
    detallesPedidos.add(id);
    await esperaDetalle?.future;
    if (falloAlObtener != null) throw falloAlObtener!;
    return _solicitud(
      id: id,
      estado: cancelada ? EstadoSolicitud.cancelada : estadoDetalle,
      permiteRepetir: permiteRepetir,
      descripcion: 'Gotea la llave del baño desde ayer',
      oficioClave: 'plo',
    );
  }
}

final _idUno = 'a' * 24;
final _idDos = 'b' * 24;

Solicitud _solicitud({
  String? id,
  EstadoSolicitud estado = EstadoSolicitud.enviada,
  String oficio = 'Plomería',
  String? oficioClave,
  String descripcion = '',
  int cotizaciones = 0,
  String? visitaId,
  bool permiteRepetir = false,
}) => Solicitud(
  id: id ?? _idUno,
  estado: estado,
  oficioNombre: oficio,
  oficioClave: oficioClave,
  coloniaNombre: 'Col. Centro',
  descripcion: descripcion,
  totalFotos: 0,
  dia: DateTime(2026, 11, 12),
  franja: Franja.tarde,
  creadoEn: DateTime(2026, 11, 10),
  totalCotizaciones: cotizaciones,
  visitaId: visitaId,
  puedeVolverAPedir: permiteRepetir,
);

Future<ProviderContainer> _abrir(
  WidgetTester tester,
  _Solicitudes repo, {
  String ruta = '/actividad',
  bool activas = true,
  Size? tamano,
  double escala = 1,
  List<Override> extra = const [],
}) async {
  fijarPantalla(tester, tamano: tamano ?? tamanoMovil, escalaDeTexto: escala);
  // Sin el set de ejemplo, que no existe en una sesión real.
  if (activas) maq.resetAll();
  final container = await montarApp(
    tester,
    esTecnico: false,
    maqueta: true,
    extra: [
      solicitudesRealesRepositoryProvider.overrideWithValue(repo),
      solicitudesRealesActivasProvider.overrideWithValue(activas),
      oficiosRepositoryProvider.overrideWithValue(OficiosFalsos()),
      ...extra,
    ],
  );
  container.read(appRouterProvider).go(ruta);
  await asentarMaqueta(tester);
  return container;
}

void main() {
  prepararPruebasDeMaqueta();

  group('mapeo del contrato a la maqueta', () {
    test(
      'CA_045_10 cada estado del servidor tiene su estado en la maqueta',
      () {
        const catalogo = {'plomería': 'plo', 'mecánica': 'mec'};
        String estado(EstadoSolicitud e, {String oficio = 'Plomería'}) =>
            jobDeSolicitud(
              _solicitud(estado: e, oficio: oficio),
              catalogo: catalogo,
            ).status;
        expect(estado(EstadoSolicitud.enviada), 'enviada');
        expect(estado(EstadoSolicitud.cotizando), 'cotizando');
        expect(estado(EstadoSolicitud.citaConfirmada), 'visita');
        expect(
          estado(EstadoSolicitud.citaConfirmada, oficio: 'Mecánica'),
          'cita',
        );
        expect(estado(EstadoSolicitud.terminada), 'terminado');
        expect(estado(EstadoSolicitud.calificada), 'terminado');
        expect(estado(EstadoSolicitud.cancelada), 'cancelado');
        expect(estado(EstadoSolicitud.vencida), 'cancelado');
        expect(estado(EstadoSolicitud.desconocido), 'enviada');
      },
    );

    test('CA_045_10 la solicitud real lleva su id, colonia y preferencia', () {
      final job = jobDeSolicitud(
        _solicitud(estado: EstadoSolicitud.cotizando, cotizaciones: 3),
        catalogo: const {},
      )!;
      expect(job.real, isTrue);
      expect(job.id, _idUno);
      expect(job.cat, 'plo');
      expect(job.colonia, 'Col. Centro');
      expect(job.nQuotes, 3);
      expect(job.pref, contains('jueves 12 de noviembre'));
      expect(job.pref, contains('en la tarde'));
    });

    test('CA_045_E04 un oficio que la maqueta no dibuja se muestra con el '
        'nombre del servidor y el icono por defecto', () {
      addTearDown(cats.limpiarDinamicos);
      final job = jobDeSolicitud(
        _solicitud(oficio: 'Jardinería'),
        catalogo: const {},
      );
      expect(job.title, 'Jardinería');
      expect(cats[job.cat]!.short, 'Jardinería');
      expect(iconoDeOficio(job.cat), 'wrench');
    });

    test('CA_045_10 la clave del detalle manda sobre el nombre', () {
      expect(
        jobDeSolicitud(
          _solicitud(oficio: 'Fontanería', oficioClave: 'plo'),
          catalogo: const {},
        ).cat,
        'plo',
      );
    });
  });

  group('Actividad con solicitudes reales', () {
    testWidgets('CA_045_10 muestra las solicitudes del servidor', (
      tester,
    ) async {
      await _abrir(
        tester,
        _Solicitudes([
          [
            _solicitud(estado: EstadoSolicitud.cotizando, cotizaciones: 2),
            _solicitud(id: _idDos, oficio: 'Mecánica'),
          ],
        ]),
      );
      expect(find.text('Plomería'), findsWidgets);
      expect(find.text('Mecánica'), findsWidgets);
      expect(find.text('2 cotizaciones listas'), findsOneWidget);
      expect(find.text('Esperando cotizaciones'), findsOneWidget);
      expect(find.text('Col. Centro · A domicilio'), findsOneWidget);
      expect(find.text('Ver y elegir'), findsOneWidget);
    });

    testWidgets('CA_045_10 se conservan las simuladas creadas en la sesión', (
      tester,
    ) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ]);
      await _abrir(tester, repo);
      maq.jobs.insert(
        0,
        Job(
          id: 'j99',
          title: 'Foco que parpadea',
          cat: 'ele',
          status: 'enviada',
        ),
      );
      maq.refresh();
      await asentarMaqueta(tester);
      expect(find.text('Foco que parpadea'), findsOneWidget);
      expect(find.text('Plomería'), findsWidgets);
      // Al refrescar las reales no se pierden las simuladas.
      maq.fijarSolicitudesReales(const [], estado: CargaReal.lista);
      expect(maq.job('j99'), isNotNull);
      expect(maq.jobs.where((j) => j.real), isEmpty);
    });

    testWidgets(
      'CA_045_12 sin solicitudes sale el vacío, no datos de ejemplo',
      (tester) async {
        await _abrir(tester, _Solicitudes([<Solicitud>[]]));
        expect(find.text('Aún no tienes servicios'), findsOneWidget);
        expect(find.text('El boiler no enciende'), findsNothing);
      },
    );

    testWidgets('CA_045_12 si falla no se inventan solicitudes y Reintentar '
        'las pide de nuevo', (tester) async {
      final repo = _Solicitudes([
        const ServicioNoDisponibleFailure(),
        [_solicitud()],
      ]);
      await _abrir(tester, repo);
      expect(find.text('No pudimos cargar tus solicitudes.'), findsOneWidget);
      expect(find.text('Aún no tienes servicios'), findsNothing);
      expect(find.text('Plomería'), findsNothing);
      await tester.tap(find.text('Reintentar'));
      await asentarMaqueta(tester);
      expect(find.text('No pudimos cargar tus solicitudes.'), findsNothing);
      expect(find.text('Plomería'), findsWidgets);
      expect(repo.listados, 2);
    });

    testWidgets('CA_045_12 un error no muestra códigos HTTP ni la URL', (
      tester,
    ) async {
      await _abrir(tester, _Solicitudes([const NoAutorizadoFailure()]));
      expect(find.textContaining('401'), findsNothing);
      expect(find.textContaining('http'), findsNothing);
    });

    testWidgets('CA_045_10 sin KNOCK_API_URL no se pide nada y queda la '
        'maqueta de ejemplo', (tester) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ]);
      await _abrir(tester, repo, activas: false);
      expect(repo.listados, 0);
      expect(find.text('El boiler no enciende'), findsOneWidget);
    });

    testWidgets('CA_045_10 una solicitud con cita, terminada o cancelada se '
        'dibuja sin inventar al técnico', (tester) async {
      await _abrir(
        tester,
        _Solicitudes([
          [
            _solicitud(estado: EstadoSolicitud.citaConfirmada),
            _solicitud(id: _idDos, estado: EstadoSolicitud.terminada),
            _solicitud(id: 'c' * 24, estado: EstadoSolicitud.vencida),
            _solicitud(id: 'd' * 24, estado: EstadoSolicitud.cancelada),
          ],
        ]),
      );
      expect(find.text('Visita confirmada'), findsOneWidget);
      expect(find.text('Terminado'), findsOneWidget);
      expect(find.text('Cancelada'), findsOneWidget);
      expect(find.text('Vencida'), findsOneWidget);
      expect(
        find.text('Esta solicitud venció sin que eligieras una cotización.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('CA_025_12 Volver a pedir desde Actividad espera el detalle', (
      tester,
    ) async {
      final respuesta = Completer<void>();
      final repo =
          _Solicitudes([
              [_solicitud(estado: EstadoSolicitud.vencida)],
            ])
            ..estadoDetalle = EstadoSolicitud.vencida
            ..permiteRepetir = true
            ..esperaDetalle = respuesta;
      await _abrir(tester, repo);
      await tester.tap(find.text('Volver a pedir'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Volver a pedir'), findsOneWidget);
      respuesta.complete();
      await asentarMaqueta(tester);
      expect(
        find.widgetWithText(TextField, 'Gotea la llave del baño desde ayer'),
        findsOneWidget,
      );
      expect(repo.detallesPedidos, [_idUno]);
      expect(maq.req?.day, -1);
      expect(maq.req?.slot, 1);
    });

    testWidgets('CA_045_13 la lista no desborda a 364 dp con letra 1.3', (
      tester,
    ) async {
      await _abrir(
        tester,
        _Solicitudes([
          [
            _solicitud(estado: EstadoSolicitud.cotizando, cotizaciones: 5),
            _solicitud(id: _idDos, oficio: 'Mecánica'),
            _solicitud(
              id: 'c' * 24,
              estado: EstadoSolicitud.cancelada,
              oficio: 'Electricidad',
            ),
          ],
        ]),
        tamano: const Size(364, 810),
        escala: 1.3,
      );
      expect(find.text('Plomería'), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  });

  group('regla de activación', () {
    test('CA_045_10 solo hay solicitudes reales con sesión y API válida', () {
      ProviderContainer crear({required bool sesion, required String url}) {
        final c = ProviderContainer(
          overrides: [
            conSesion(iniciada: sesion),
            urlApiProvider.overrideWithValue(url),
          ],
        );
        addTearDown(c.dispose);
        return c;
      }

      expect(
        crear(
          sesion: true,
          url: 'https://api.ejemplo.test',
        ).read(solicitudesRealesActivasProvider),
        isTrue,
      );
      expect(
        crear(
          sesion: false,
          url: 'https://api.ejemplo.test',
        ).read(solicitudesRealesActivasProvider),
        isFalse,
      );
      expect(
        crear(sesion: true, url: '').read(solicitudesRealesActivasProvider),
        isFalse,
      );
    });
  });

  group('detalle al abrir', () {
    for (final (estado, motivo, etiqueta, descripcion) in [
      (
        EstadoSolicitud.cancelada,
        MotivoSinEleccion.cancelada,
        'Cancelada',
        'Cancelaste esta solicitud.',
      ),
      (
        EstadoSolicitud.vencida,
        MotivoSinEleccion.vencida,
        'Vencida',
        'Pasaron 48 horas sin que eligieras una cotización.',
      ),
    ]) {
      testWidgets(
        'CA_025_11 CA_025_12 CA_025_14 $etiqueta permite volver a pedir',
        (tester) async {
          final repo =
              _Solicitudes([
                  [_solicitud(estado: estado)],
                ])
                ..estadoDetalle = estado
                ..permiteRepetir = true
                ..comparacionReal = ResultadoComparacion(
                  cotizaciones: const [],
                  totalCotizaciones: 0,
                  tiposMixtos: false,
                  puedeElegir: false,
                  motivo: motivo,
                );
          await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
          expect(find.text(etiqueta), findsOneWidget);
          expect(find.text(descripcion), findsOneWidget);
          expect(find.text('Cancelar solicitud'), findsNothing);
          expect(find.text('Esperando cotizaciones'), findsNothing);
          await tester.ensureVisible(find.text('Volver a pedir'));
          await tester.tap(find.text('Volver a pedir'));
          await tester.pumpAndSettle();
          expect(
            find.widgetWithText(
              TextField,
              'Gotea la llave del baño desde ayer',
            ),
            findsOneWidget,
          );
          expect(maq.req?.cat, 'plo');
          expect(maq.req?.slot, 1);
          expect(maq.req?.day, -1);
          expect(maq.req?.addr, '');
          expect(repo.cancelaciones, isEmpty);
        },
      );
    }
    testWidgets('CA_025_03 cancela desde el detalle real', (tester) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ]);
      await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
      await tester.tap(find.text('Cancelar solicitud'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sí, cancelar'));
      await tester.pumpAndSettle();
      expect(repo.cancelaciones, [_idUno]);
      expect(repo.detallesPedidos.length, greaterThan(1));
    });

    testWidgets('CA_025_05 abre la visita confirmada tras el conflicto', (
      tester,
    ) async {
      final visitaId = 'c' * 24;
      final repo = _Solicitudes([
        [_solicitud()],
      ])..respuestaCancelacion = Completer<ResultadoCancelacion>();
      await _abrir(
        tester,
        repo,
        ruta: '/m/comparar/$_idUno',
        extra: [
          visitasRealesRepositoryProvider.overrideWith(
            (ref) => ref.watch(visitaRepositoryProvider),
          ),
        ],
      );
      await tester.tap(find.text('Cancelar solicitud'));
      await tester.pumpAndSettle();
      expect(find.text('Ver mi visita'), findsNothing);
      final lecturasPrevias = repo.detallesPedidos.length;
      final listadosPrevios = repo.listados;
      await tester.tap(find.text('Sí, cancelar'));
      repo
        ..estadoDetalle = EstadoSolicitud.citaConfirmada
        ..comparacionReal = ResultadoComparacion(
          cotizaciones: const [],
          totalCotizaciones: 0,
          tiposMixtos: false,
          puedeElegir: false,
          motivo: MotivoSinEleccion.yaElegida,
          visitaId: visitaId,
        );
      repo.respuestaCancelacion!.complete(const CancelacionConCita());
      await tester.pumpAndSettle();
      expect(repo.detallesPedidos.length, greaterThan(lecturasPrevias));
      expect(repo.listados, greaterThan(listadosPrevios));
      expect(
        find.textContaining('Ya elegiste una cotización:'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Sí, cancelar'),
            )
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Ver mi visita'));
      await asentarMaqueta(tester);
      expect(maq.job(_idUno)?.visitaId, visitaId);
      expect(
        tester.widget<VisitaMaqueta>(find.byType(VisitaMaqueta)).id,
        _idUno,
      );
      expect(repo.cancelaciones, [_idUno]);
    });

    testWidgets('CA_025_08 espera y muestra error sin cambiar la solicitud', (
      tester,
    ) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ])..respuestaCancelacion = Completer<ResultadoCancelacion>();
      await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
      await tester.tap(find.text('Cancelar solicitud'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tarda mucho'));
      await tester.tap(find.text('Sí, cancelar'));
      await tester.pump();
      expect(repo.motivoEnviado, MotivoCancelacion.tardaMucho);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      repo.respuestaCancelacion!.complete(const CancelacionSinConexion());
      await tester.pumpAndSettle();
      expect(find.textContaining('No pudimos conectar'), findsOneWidget);
      final retry = find.widgetWithText(FilledButton, 'Reintentar');
      expect(tester.widget<FilledButton>(retry).onPressed, isNotNull);
      expect(repo.cancelada, isFalse);
      expect(repo.cancelaciones, hasLength(1));
    });
    testWidgets('CA_025_08 respeta Retry-After y espera un toque', (
      tester,
    ) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ])..respuestaCancelacion = Completer<ResultadoCancelacion>();
      await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
      await tester.tap(find.text('Cancelar solicitud'));
      await tester.pumpAndSettle();
      final confirmar = find.widgetWithText(FilledButton, 'Sí, cancelar');
      await tester.tap(confirmar);
      repo.respuestaCancelacion!.complete(
        const CancelacionLimite(Duration(seconds: 30)),
      );
      await tester.pump();
      expect(tester.widget<FilledButton>(confirmar).onPressed, isNull);
      expect(find.textContaining('Espera 30 segundos'), findsOneWidget);
      expect(repo.cancelaciones, hasLength(1));
      expect(repo.cancelada, isFalse);

      await tester.pump(const Duration(seconds: 30));
      expect(tester.widget<FilledButton>(confirmar).onPressed, isNotNull);
      expect(find.textContaining('Espera 30 segundos'), findsNothing);
      expect(repo.cancelaciones, hasLength(1));
      repo.respuestaCancelacion = null;
      await tester.tap(confirmar);
      await tester.pumpAndSettle();
      expect(repo.cancelaciones, hasLength(2));
      expect(repo.cancelada, isTrue);
    });
    testWidgets('CA_045_10 abrir una solicitud real pide su detalle', (
      tester,
    ) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ]);
      await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
      expect(repo.detallesPedidos, [_idUno]);
      expect(find.text('Gotea la llave del baño desde ayer'), findsOneWidget);
    });

    testWidgets('CA_045_12 si el detalle ya no existe, lo dice sin código', (
      tester,
    ) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ])..falloAlObtener = const NoEncontradoFailure();
      await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
      expect(
        find.text('Esta solicitud ya no está disponible.'),
        findsOneWidget,
      );
      expect(find.textContaining('404'), findsNothing);
      expect(find.text('Reintentar'), findsNothing);
    });

    testWidgets('CA_045_12 si el detalle falla por red hay Reintentar', (
      tester,
    ) async {
      final repo = _Solicitudes([
        [_solicitud()],
      ])..falloAlObtener = const ServicioNoDisponibleFailure();
      await _abrir(tester, repo, ruta: '/m/comparar/$_idUno');
      expect(find.text('Reintentar'), findsOneWidget);
      repo.falloAlObtener = null;
      await tester.tap(find.text('Reintentar'));
      await asentarMaqueta(tester);
      expect(find.text('Gotea la llave del baño desde ayer'), findsOneWidget);
    });
  });
}
