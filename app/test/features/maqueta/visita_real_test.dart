// Spec 045 (enmienda 1, E-06), spec 016 y spec 022: la visita, la cita y el aviso
// de confianza de la maqueta usan los endpoints reales. El código solo sale
// cuando el servidor lo manda (nunca un «0000» inventado), el aviso lo escribe
// el servidor sin código ni dirección y los errores salen sin códigos HTTP.
import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/enlaces/enlaces.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/domain/aviso.dart';
import 'package:app/features/actividad/domain/cotizacion.dart';
import 'package:app/features/actividad/domain/franja.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:app/features/actividad/domain/visita.dart';
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/mensajes/mensajes_providers.dart';
import 'package:app/features/oficios/oficios.dart';
import 'package:app/features/visita/visita.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/conversacion_falsa.dart';
import '../../soporte/mensajes_falsos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/pantalla_maqueta.dart';
import '../../soporte/preparar_maqueta.dart';
import '../../soporte/solicitud_falsa.dart';

final _id = 'b' * 24;
const _visitaId = 'c1c1c1c1c1c1c1c1c1c1c1c1';

class _VisitasFalsas implements VisitaRepository, AvisoRepository {
  /// Cada `obtenerVisita` toma la siguiente respuesta; una excepción falla.
  final List<Object> respuestas;
  _VisitasFalsas(this.respuestas);

  int visitasPedidas = 0;
  int avisosPedidos = 0;
  Object aviso = const MensajeAviso(
    texto: 'Hoy me visita Ricardo Mendoza entre 16:00 y 18:00.',
    incluyeCodigo: false,
    incluyeDireccion: false,
  );

  @override
  Future<Visita> obtenerVisita(String id) async {
    final r =
        respuestas[visitasPedidas < respuestas.length
            ? visitasPedidas
            : respuestas.length - 1];
    visitasPedidas++;
    if (r is Failure) throw r;
    return r as Visita;
  }

  @override
  Future<MensajeAviso> pedirAviso(String visitaId) async {
    avisosPedidos++;
    final a = aviso;
    if (a is Failure) throw a;
    return a as MensajeAviso;
  }
}

class _AccionesFalsas implements AccionesVisitaRepository {
  final llamadas = <String>[];
  Failure? falla;
  bool tardia = false;

  void _anotar(String llamada) {
    llamadas.add(llamada);
    if (falla case final f?) throw f;
  }

  @override
  Future<VisitaCancelada> cancelar(String visitaId, String motivo) async {
    _anotar('cancelar $motivo');
    return VisitaCancelada(estado: 'cancelada', tardia: tardia);
  }

  @override
  Future<PropuestaDeFecha> reprogramar(String visitaId, DateTime f) async {
    _anotar('reprogramar ${f.hour}:00');
    return PropuestaDeFecha(fechaHora: f, propuestaPor: 'u-1', venceEn: f);
  }

  @override
  Future<RespuestaDeReprogramacion> responderReprogramacion(
    String visitaId, {
    required bool acepta,
  }) async {
    _anotar('responder $acepta');
    return RespuestaDeReprogramacion(
      aceptada: acepta,
      fechaHora: DateTime.utc(2026, 11, 20, 18),
      reprogramaciones: 1,
    );
  }

  @override
  Future<String> clienteAusente(String visitaId) => throw UnimplementedError();

  @override
  Future<String> tecnicoAusente(String visitaId) async {
    _anotar('tecnico-ausente');
    return 'no_presentado';
  }

  @override
  Future<String> terminar(
    String visitaId, {
    required String descripcion,
    required List<String> fotos,
    String? recomendacion,
  }) => throw UnimplementedError();

  @override
  Future<void> reportarNoTerminado(String visitaId, String texto) async =>
      _anotar('no-terminado $texto');
}

/// Sin cotización final ni ajustes (spec 039).
class _SinPrecio implements PrecioDeVisitaRepository {
  @override
  Future<CotizacionFinal?> cotizacionFinal(String visitaId) async => null;

  @override
  Future<List<AjusteDePrecio>> ajustesPendientes(String visitaId) async => [];

  @override
  Future<void> decidirCotizacionFinal(
    String visitaId, {
    required bool aprueba,
  }) async {}

  @override
  Future<void> decidirAjuste(String ajusteId, {required bool aprueba}) async {}
}

class _EnlacesFalsos implements AbridorDeEnlaces {
  final abiertos = <Uri>[];
  bool abre = true;

  @override
  Future<bool> abrir(Uri direccion) async {
    abiertos.add(direccion);
    return abre;
  }
}

Cotizacion _cotizacion(String tecnicoId, {bool elegida = false}) => Cotizacion(
  id: 'cot-$tecnicoId',
  tipoPrecio: TipoPrecio.fijo,
  precio: 450,
  tope: 500,
  requiereAprobacion: false,
  dia: DateTime(2026, 11, 20),
  hora: '16:00',
  cubre: 'Arreglo completo',
  tecnico: TecnicoResumen(id: tecnicoId, nombre: 'T', verificado: true),
  elegida: elegida,
);

ResultadoComparacion _yaElegida(List<Cotizacion> cotizaciones) =>
    ResultadoComparacion(
      cotizaciones: cotizaciones,
      totalCotizaciones: cotizaciones.length,
      tiposMixtos: false,
      puedeElegir: false,
      motivo: MotivoSinEleccion.yaElegida,
      visitaId: _visitaId,
    );

Visita _visita({
  bool taller = false,
  String? codigo = '4821',
  MotivoCodigo? motivo,
  EstadoVisita estado = EstadoVisita.confirmada,
  bool pendiente = false,
  PropuestaDeReprogramacion? propuesta,
  String direccion = 'Calle 5 #10, Col. Centro',
  String? telefono = '+527711234567',
  String? whatsapp,
}) => Visita(
  id: _visitaId,
  estado: estado,
  reprogramacionPendiente: pendiente || propuesta != null,
  propuestaReprogramacion: propuesta,
  esTaller: taller,
  dia: DateTime(2026, 11, 20),
  hora: '16:00 a 18:00',
  tecnico: TecnicoDeVisita(
    nombre: 'Ricardo Mendoza',
    verificado: true,
    telefono: telefono,
    whatsapp: whatsapp,
  ),
  direccion: direccion,
  codigo: codigo,
  motivoCodigo: motivo,
  puedeAvisar: true,
  precio: 450,
  tope: 500,
);

Solicitud _solicitud({
  String clave = 'plo',
  String nombre = 'Plomería',
  EstadoSolicitud estado = EstadoSolicitud.citaConfirmada,
}) => Solicitud(
  id: _id,
  estado: estado,
  oficioNombre: nombre,
  oficioClave: clave,
  coloniaNombre: 'Col. Centro',
  descripcion: '',
  totalFotos: 0,
  dia: DateTime(2026, 11, 12),
  franja: Franja.tarde,
  creadoEn: DateTime(2026, 11, 10),
  totalCotizaciones: 1,
  visitaId: _visitaId,
);

class _ContactosEnMemoria implements ContactosConfianzaRepository {
  _ContactosEnMemoria(this.contactos);

  final List<ContactoConfianza> contactos;

  @override
  Future<List<ContactoConfianza>> listar() async => [...contactos];

  @override
  Future<void> guardar(ContactoConfianza contacto) async =>
      contactos.add(contacto);

  @override
  Future<void> borrar(String id) async =>
      contactos.removeWhere((c) => c.id == id);
}

Future<void> _abrir(
  WidgetTester tester,
  _VisitasFalsas visitas, {
  Solicitud? solicitud,
  String boton = 'Ver visita',
  _EnlacesFalsos? enlaces,
  _AccionesFalsas? acciones,
  Size? tamano,
  double escala = 1,
  ResultadoComparacion? comparacion,
  ConversacionFalsa? chat,
  ContactosConfianzaRepository? contactos,
}) async {
  fijarPantalla(tester, tamano: tamano ?? tamanoMovil, escalaDeTexto: escala);
  maq.resetAll();
  // Los pliegues son estado global de la maqueta: cada prueba parte cerrada.
  maq.fold.clear();
  final repo = SolicitudesFalsas()..listadas.add(solicitud ?? _solicitud());
  if (comparacion != null) repo.comparacion = comparacion;
  final conversacion = chat ?? ConversacionFalsa();
  final container = await montarApp(
    tester,
    esTecnico: false,
    maqueta: true,
    extra: [
      solicitudesRealesRepositoryProvider.overrideWithValue(repo),
      solicitudesRealesActivasProvider.overrideWithValue(true),
      visitasRealesRepositoryProvider.overrideWithValue(visitas),
      avisosRealesRepositoryProvider.overrideWithValue(visitas),
      accionesVisitaRepositoryProvider.overrideWithValue(
        acciones ?? _AccionesFalsas(),
      ),
      precioDeVisitaRepositoryProvider.overrideWithValue(_SinPrecio()),
      abridorDeEnlacesProvider.overrideWithValue(enlaces ?? _EnlacesFalsos()),
      oficiosRepositoryProvider.overrideWithValue(OficiosFalsos()),
      intervaloRefrescoSolicitudProvider.overrideWithValue(null),
      lecturaDeConversacionProvider.overrideWithValue(conversacion),
      envioDeMensajesProvider.overrideWithValue(conversacion),
      conversacionesRepositoryProvider.overrideWithValue(
        ConversacionesDePrueba(),
      ),
      canalMensajesProvider.overrideWithValue(CanalDePrueba()),
      if (contactos != null)
        contactosConfianzaRepositoryProvider.overrideWithValue(contactos),
    ],
  );
  container.read(appRouterProvider).go('/actividad');
  await asentarMaqueta(tester);
  await _tocar(tester, boton);
}

Future<void> _tocar(WidgetTester tester, String texto) async {
  await tester.ensureVisible(find.text(texto));
  await tester.tap(find.text(texto));
  await asentarMaqueta(tester);
}

/// Abre un pliegue de la pantalla (vienen cerrados y pueden quedar fuera de
/// la vista).
Future<void> _abrirPliegue(WidgetTester tester, String titulo) async {
  await tester.ensureVisible(find.text(titulo));
  await tester.tap(find.text(titulo));
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta(
    alTerminar: () => provs.removeWhere((k, _) => k.startsWith('api:')),
  );

  testWidgets('CA_040_E01 el cliente registra que el técnico no llegó', (
    tester,
  ) async {
    final acciones = _AccionesFalsas();
    await _abrir(tester, _VisitasFalsas([_visita()]), acciones: acciones);
    await _tocar(tester, 'El técnico no se presentó');
    await _tocar(tester, 'Registrar que no llegó');
    await tester.pump(const Duration(seconds: 4));
    expect(acciones.llamadas, ['tecnico-ausente']);
    expect(
      find.text('Registraste que el técnico no se presentó.'),
      findsWidgets,
    );
    expect(find.text('Registrar que no llegó'), findsNothing);
  });

  testWidgets('CA_040_T01 pide confirmar y solo al confirmar envía; en curso '
      'y cancelada no lo ofrecen', (tester) async {
    final acciones = _AccionesFalsas();
    await _abrir(tester, _VisitasFalsas([_visita()]), acciones: acciones);
    await _tocar(tester, 'El técnico no se presentó');
    expect(find.text('Registrar que no llegó'), findsOneWidget);
    expect(acciones.llamadas, isEmpty, reason: 'falta confirmar');
    await _tocar(tester, 'Registrar que no llegó');
    expect(acciones.llamadas, ['tecnico-ausente']);
  });

  for (final estado in [EstadoVisita.enCurso, EstadoVisita.cancelada]) {
    testWidgets('CA_040_T01 con la visita ${estado.name} no se ofrece', (
      tester,
    ) async {
      await _abrir(tester, _VisitasFalsas([_visita(estado: estado)]));
      expect(find.text('El técnico no se presentó'), findsNothing);
    });
  }

  for (final (falla, texto) in <(Failure, String)>[
    (
      const ConflictoFailure(),
      'Ahora no se puede registrar: solo dentro de la ventana de la cita.',
    ),
    (const NoEncontradoFailure(), 'Esta visita ya no está disponible.'),
  ]) {
    testWidgets('CA_040_E02 $falla lo explica y vuelve a leer la visita', (
      tester,
    ) async {
      final visitas = _VisitasFalsas([_visita()]);
      final acciones = _AccionesFalsas()..falla = falla;
      await _abrir(tester, visitas, acciones: acciones);
      await _tocar(tester, 'El técnico no se presentó');
      final antes = visitas.visitasPedidas;
      await _tocar(tester, 'Registrar que no llegó');
      expect(find.text(texto), findsOneWidget);
      expect(visitas.visitasPedidas, greaterThan(antes));
    });
  }

  group('visita a domicilio', () {
    testWidgets(
      'CA_045_10 muestra el código y los datos que manda el servidor',
      (tester) async {
        final visitas = _VisitasFalsas([_visita()]);
        await _abrir(tester, visitas);
        expect(visitas.visitasPedidas, 1);
        expect(find.text('Tu código para cuando llegue'), findsOneWidget);
        for (final d in ['4', '8', '2', '1']) {
          expect(find.text(d), findsWidgets);
        }
        expect(find.text('Ricardo Mendoza'), findsOneWidget);
        await _abrirPliegue(tester, 'Detalles de la visita');
        expect(find.text('Cotización: \$450'), findsOneWidget);
        expect(
          find.text('Calle 5 #10, Col. Centro'),
          findsOneWidget,
          reason: 'la dirección es la del servidor, no la simulada',
        );
      },
    );

    testWidgets('CA_045_10 sin código no se inventa un «0000»', (tester) async {
      final visitas = _VisitasFalsas([
        _visita(codigo: null, motivo: MotivoCodigo.vencido),
      ]);
      await _abrir(tester, visitas);
      expect(find.text('Tu código venció.'), findsOneWidget);
      expect(find.text('Tu código para cuando llegue'), findsNothing);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('CA_045_12 si falla no hay datos inventados y Reintentar '
        'la pide de nuevo', (tester) async {
      final visitas = _VisitasFalsas([
        const ServicioNoDisponibleFailure(),
        _visita(),
      ]);
      await _abrir(tester, visitas);
      expect(
        find.text(
          'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
        ),
        findsOneWidget,
      );
      expect(find.text('Tu código para cuando llegue'), findsNothing);
      await tester.tap(find.text('Reintentar'));
      await asentarMaqueta(tester);
      expect(find.text('Tu código para cuando llegue'), findsOneWidget);
      expect(visitas.visitasPedidas, 2);
    });

    testWidgets('CA_045_12 una visita que ya no existe lo dice sin código', (
      tester,
    ) async {
      await _abrir(tester, _VisitasFalsas([const NoEncontradoFailure()]));
      expect(
        find.text('Esta solicitud ya no está disponible.'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsNothing);
    });

    for (final (nombre, tamano, escala) in [
      ('320×640', const Size(320, 640), 1.0),
      ('364×810', const Size(364, 810), 1.0),
      ('360×740 con letra grande', const Size(360, 740), 1.3),
    ]) {
      testWidgets('CA_045_13 $nombre: la visita real no desborda', (
        tester,
      ) async {
        await _abrir(
          tester,
          _VisitasFalsas([_visita()]),
          tamano: tamano,
          escala: escala,
        );
        expect(find.text('Tu código para cuando llegue'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('cita en taller', () {
    testWidgets('CA_045_10 muestra el día, la hora y la dirección del taller', (
      tester,
    ) async {
      final visitas = _VisitasFalsas([
        _visita(taller: true, codigo: null, direccion: 'Av. Hidalgo 12'),
      ]);
      await _abrir(
        tester,
        visitas,
        solicitud: _solicitud(clave: 'mec', nombre: 'Mecánica'),
        boton: 'Ver visita',
      );
      expect(find.text('Cita confirmada'), findsOneWidget);
      expect(find.text('Ricardo Mendoza'), findsOneWidget);
      expect(find.text('Av. Hidalgo 12'), findsOneWidget);
      expect(find.textContaining('16:00 a 18:00'), findsWidgets);
      expect(
        find.textContaining(' km'),
        findsNothing,
        reason: 'no se inventa la distancia',
      );
      expect(find.text('Cancelar el servicio'), findsOneWidget);
    });
  });

  testWidgets('CA_040_29 la cita en taller: falla sin conexión, no inventa '
      'datos y Reintentar la pide de nuevo', (tester) async {
    final visitas = _VisitasFalsas([
      const ServicioNoDisponibleFailure(),
      _visita(taller: true, codigo: null, direccion: 'Av. Hidalgo 12'),
    ]);
    await _abrir(
      tester,
      visitas,
      solicitud: _solicitud(clave: 'mec', nombre: 'Mecánica'),
    );
    expect(
      find.text(
        'No pudimos conectar. Revisa tu conexión e inténtalo de nuevo.',
      ),
      findsOneWidget,
    );
    expect(find.text('Av. Hidalgo 12'), findsNothing);
    await tester.tap(find.text('Reintentar'));
    await asentarMaqueta(tester);
    expect(find.text('Av. Hidalgo 12'), findsOneWidget);
    expect(visitas.visitasPedidas, 2);
  });

  testWidgets('CA_040_30 cancelar sin conexión conserva el motivo y se puede '
      'reintentar', (tester) async {
    final acciones = _AccionesFalsas()
      ..falla = const ServicioNoDisponibleFailure();
    await _abrir(tester, _VisitasFalsas([_visita()]), acciones: acciones);
    await _tocar(tester, 'Cancelar el servicio');
    await _tocar(tester, 'Otro motivo');
    await _tocar(tester, 'Sí, cancelar');
    expect(
      find.textContaining('No pudimos conectar con Knock'),
      findsOneWidget,
    );
    acciones.falla = null;
    await _tocar(tester, 'Sí, cancelar');
    expect(acciones.llamadas, ['cancelar Otro motivo', 'cancelar Otro motivo']);
  });

  testWidgets('CA_040_33 el reporte sin conexión conserva el texto y se puede '
      'reintentar', (tester) async {
    final acciones = _AccionesFalsas()
      ..falla = const ServicioNoDisponibleFailure();
    await _abrir(
      tester,
      _VisitasFalsas([_visita()]),
      solicitud: _solicitud(estado: EstadoSolicitud.terminada),
      boton: 'No se terminó el trabajo',
      acciones: acciones,
    );
    await tester.enterText(find.byType(TextField), 'La llave sigue goteando');
    await asentarMaqueta(tester);
    await _tocar(tester, 'Enviar reporte');
    expect(
      find.textContaining('No pudimos conectar con Knock'),
      findsOneWidget,
    );
    expect(find.text('La llave sigue goteando'), findsOneWidget);
    acciones.falla = null;
    await _tocar(tester, 'Enviar reporte');
    expect(acciones.llamadas, hasLength(2));
    expect(find.textContaining('Pasa a revisión'), findsOneWidget);
  });

  testWidgets('CA_040_36 la visita y su hoja caben al 200 % y miden 48 dp', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await _abrir(
      tester,
      _VisitasFalsas([_visita()]),
      tamano: const Size(320, 640),
      escala: 2,
    );
    await tester.ensureVisible(find.text('Cancelar el servicio'));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await _tocar(tester, 'Cancelar el servicio');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(tester.takeException(), isNull);
    semantica.dispose();
  });

  group('acciones del cliente (spec 040)', () {
    testWidgets('CA_040_11 cancela con el motivo elegido y vuelve a '
        'Actividad', (tester) async {
      final acciones = _AccionesFalsas()..tardia = true;
      await _abrir(tester, _VisitasFalsas([_visita()]), acciones: acciones);
      await _tocar(tester, 'Cancelar el servicio');
      await _tocar(tester, 'Sí, cancelar');
      expect(acciones.llamadas, isEmpty, reason: 'el motivo es obligatorio');
      await _tocar(tester, 'Cambié de planes');
      await _tocar(tester, 'Sí, cancelar');
      expect(acciones.llamadas, ['cancelar Cambié de planes']);
      expect(find.textContaining('cancelación tardía'), findsOneWidget);
      expect(find.text('Tu código para cuando llegue'), findsNothing);
    });

    for (final (falla, texto) in <(Failure, String)>[
      (const ConflictoFailure(), 'ya terminó o ya estaba cancelada'),
      (const NoEncontradoFailure(), 'Esta visita ya no está disponible.'),
    ]) {
      testWidgets('CA_040_13 $falla al cancelar: mensaje y se conserva lo '
          'elegido', (tester) async {
        final acciones = _AccionesFalsas()..falla = falla;
        await _abrir(tester, _VisitasFalsas([_visita()]), acciones: acciones);
        await _tocar(tester, 'Cancelar el servicio');
        await _tocar(tester, 'Otro motivo');
        await _tocar(tester, 'Sí, cancelar');
        expect(find.textContaining(texto), findsOneWidget);
        await _tocar(tester, 'Sí, cancelar');
        expect(acciones.llamadas, hasLength(2));
        expect(acciones.llamadas.last, 'cancelar Otro motivo');
      });
    }

    testWidgets('CA_040_05 propone otra fecha y la visita se pide de nuevo', (
      tester,
    ) async {
      final visitas = _VisitasFalsas([_visita(), _visita(pendiente: true)]);
      final acciones = _AccionesFalsas();
      await _abrir(tester, visitas, acciones: acciones);
      await _tocar(tester, 'Reprogramar la cita');
      await _tocar(tester, '12:00');
      await _tocar(tester, 'Enviar cambio');
      expect(acciones.llamadas, ['reprogramar 12:00']);
      expect(visitas.visitasPedidas, 2);
      expect(find.textContaining('esperando respuesta'), findsOneWidget);
      expect(find.text('Reprogramar la cita'), findsNothing);
    });

    testWidgets('CA_040_R01 con un cambio pendiente y sin propuesta visible '
        'se ve el aviso y nadie responde a ciegas', (tester) async {
      final acciones = _AccionesFalsas();
      await _abrir(
        tester,
        _VisitasFalsas([_visita(pendiente: true)]),
        acciones: acciones,
      );
      expect(find.textContaining('esperando respuesta'), findsOneWidget);
      expect(find.text('Aceptar'), findsNothing);
      expect(find.text('Rechazar'), findsNothing);
      expect(find.text('Reprogramar la cita'), findsNothing);
      expect(acciones.llamadas, isEmpty);
    });

    // 22:30 UTC es 16:30 en Ciudad de México (spec 040: zona de la ciudad).
    PropuestaDeReprogramacion propuestaDe(ParteDeVisita parte) =>
        PropuestaDeReprogramacion(
          fechaHora: DateTime.utc(2026, 11, 21, 22, 30),
          propuestaPor: parte,
          venceEn: DateTime.utc(2026, 11, 20, 22),
        );

    testWidgets('CA_040_R02 la propuesta del cliente solo espera respuesta', (
      tester,
    ) async {
      final acciones = _AccionesFalsas();
      await _abrir(
        tester,
        _VisitasFalsas([
          _visita(propuesta: propuestaDe(ParteDeVisita.cliente)),
        ]),
        acciones: acciones,
      );
      expect(find.textContaining('Propusiste mover la cita'), findsOneWidget);
      expect(find.textContaining('a las 16:30'), findsOneWidget);
      expect(find.text('Aceptar'), findsNothing);
      expect(find.text('Rechazar'), findsNothing);
      expect(find.text('Reprogramar la cita'), findsNothing);
      expect(acciones.llamadas, isEmpty);
    });

    for (final (boton, acepta) in [('Aceptar', true), ('Rechazar', false)]) {
      testWidgets('CA_040_R02 con la propuesta del técnico, «$boton» envía una '
          'sola respuesta y vuelve a leer la visita', (tester) async {
        final acciones = _AccionesFalsas();
        final visitas = _VisitasFalsas([
          _visita(propuesta: propuestaDe(ParteDeVisita.tecnico)),
          _visita(),
        ]);
        await _abrir(tester, visitas, acciones: acciones);
        expect(find.textContaining('Proponen mover la cita'), findsOneWidget);
        expect(find.textContaining('a las 16:30'), findsOneWidget);
        final pedidasAntes = visitas.visitasPedidas;

        await tester.ensureVisible(find.text(boton));
        await tester.tap(find.text(boton));
        await tester.tap(find.text(boton), warnIfMissed: false);
        await asentarMaqueta(tester);

        expect(acciones.llamadas, ['responder $acepta']);
        expect(visitas.visitasPedidas, greaterThan(pedidasAntes));
        expect(find.textContaining('Proponen mover la cita'), findsNothing);
      });
    }

    testWidgets('CA_040_R02 un 409 no_pending_proposal avisa que la propuesta '
        'cerró y vuelve a leer la visita', (tester) async {
      final acciones = _AccionesFalsas()..falla = const ConflictoFailure();
      final visitas = _VisitasFalsas([
        _visita(propuesta: propuestaDe(ParteDeVisita.tecnico)),
        _visita(),
      ]);
      await _abrir(tester, visitas, acciones: acciones);
      final pedidasAntes = visitas.visitasPedidas;

      await _tocar(tester, 'Aceptar');

      expect(acciones.llamadas, ['responder true']);
      expect(find.text('Esa propuesta ya no está vigente.'), findsOneWidget);
      expect(visitas.visitasPedidas, greaterThan(pedidasAntes));
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('CA_040_R02 otro error deja la propuesta y lo explica sin '
        'reintentar', (tester) async {
      final acciones = _AccionesFalsas()
        ..falla = const ServicioNoDisponibleFailure();
      await _abrir(
        tester,
        _VisitasFalsas([
          _visita(propuesta: propuestaDe(ParteDeVisita.tecnico)),
        ]),
        acciones: acciones,
      );

      await _tocar(tester, 'Rechazar');

      expect(acciones.llamadas, ['responder false']);
      expect(find.textContaining('Proponen mover la cita'), findsOneWidget);
      expect(find.text('Aceptar'), findsOneWidget);
    });

    testWidgets('CA_040_07 un 409 al reprogramar lo explica', (tester) async {
      final acciones = _AccionesFalsas()..falla = const ConflictoFailure();
      await _abrir(tester, _VisitasFalsas([_visita()]), acciones: acciones);
      await _tocar(tester, 'Reprogramar la cita');
      await _tocar(tester, 'Enviar cambio');
      expect(find.textContaining('ya no se puede reprogramar'), findsOneWidget);
    });

    for (final (estado, cancelar) in [
      (EstadoVisita.enCurso, findsOneWidget),
      (EstadoVisita.cancelada, findsNothing),
    ]) {
      testWidgets('CA_040_28 con la visita ${estado.name} solo ofrece lo que '
          'el servidor acepta', (tester) async {
        await _abrir(tester, _VisitasFalsas([_visita(estado: estado)]));
        expect(find.text('Cancelar el servicio'), cancelar);
        expect(find.text('Reprogramar la cita'), findsNothing);
      });
    }

    Future<void> abrirReporte(
      WidgetTester tester,
      _AccionesFalsas acciones,
    ) async {
      await _abrir(
        tester,
        _VisitasFalsas([_visita()]),
        solicitud: _solicitud(estado: EstadoSolicitud.terminada),
        boton: 'No se terminó el trabajo',
        acciones: acciones,
      );
      await _tocar(tester, 'Enviar reporte');
      expect(acciones.llamadas, isEmpty, reason: 'faltan 8 caracteres');
      await tester.enterText(find.byType(TextField), 'La llave sigue goteando');
      await asentarMaqueta(tester);
      await _tocar(tester, 'Enviar reporte');
    }

    testWidgets('CA_040_20 reporta que no se terminó', (tester) async {
      final acciones = _AccionesFalsas();
      await abrirReporte(tester, acciones);
      expect(acciones.llamadas, ['no-terminado La llave sigue goteando']);
      expect(find.textContaining('Pasa a revisión'), findsOneWidget);
    });

    testWidgets('CA_040_22 fuera de plazo lo dice y conserva el texto', (
      tester,
    ) async {
      await abrirReporte(
        tester,
        _AccionesFalsas()..falla = const ConflictoFailure(),
      );
      expect(find.textContaining('Ya no se puede reportar'), findsOneWidget);
      expect(find.text('La llave sigue goteando'), findsOneWidget);
    });
  });

  group('aviso de confianza', () {
    Future<void> abrirAviso(
      WidgetTester tester,
      _VisitasFalsas visitas, {
      _EnlacesFalsos? enlaces,
    }) async {
      // Con API los contactos salen del almacén seguro (spec 045, REAL-05).
      await _abrir(
        tester,
        visitas,
        enlaces: enlaces,
        contactos: _ContactosEnMemoria([
          const ContactoConfianza(
            id: 'c1',
            nombre: 'Mamá',
            celular: '7712345678',
          ),
        ]),
      );
      await _abrirPliegue(tester, 'Más opciones');
      await tester.ensureVisible(find.text('Avisar a alguien de confianza'));
      await tester.tap(find.text('Avisar a alguien de confianza'));
      await asentarMaqueta(tester);
    }

    testWidgets('CA_045_10 el texto lo escribe el servidor y no lleva el '
        'código ni la dirección', (tester) async {
      final visitas = _VisitasFalsas([_visita()]);
      await abrirAviso(tester, visitas);
      expect(visitas.avisosPedidos, 1);
      expect(
        find.text('Hoy me visita Ricardo Mendoza entre 16:00 y 18:00.'),
        findsOneWidget,
      );
      expect(find.textContaining('4821'), findsNothing);
      expect(find.textContaining('Calle 5'), findsNothing);
    });

    testWidgets('CA_045_10 enviar abre WhatsApp con el texto del servidor', (
      tester,
    ) async {
      final enlaces = _EnlacesFalsos();
      await abrirAviso(tester, _VisitasFalsas([_visita()]), enlaces: enlaces);
      await tester.tap(find.text('Enviar por WhatsApp'));
      await asentarMaqueta(tester);
      expect(enlaces.abiertos, hasLength(1));
      final uri = enlaces.abiertos.single;
      expect(uri.host, 'wa.me');
      expect(uri.path, '/527712345678');
      expect(uri.queryParameters['text'], contains('Ricardo Mendoza'));
      expect(uri.toString(), isNot(contains('4821')));
    });

    testWidgets('CA_045_12 si la visita ya no permite avisar, lo dice', (
      tester,
    ) async {
      final visitas = _VisitasFalsas([_visita()])
        ..aviso = const AvisoNoPermitidoFailure();
      await abrirAviso(tester, visitas);
      expect(
        find.text('Ya no se puede avisar de esta visita.'),
        findsOneWidget,
      );
      expect(find.text('Reintentar'), findsNothing);
    });
  });

  group('contacto y chat de la visita real (KNOCK-288)', () {
    for (final taller in [false, true]) {
      final lugar = taller ? 'la cita en taller' : 'la visita a domicilio';
      final solicitud = taller
          ? _solicitud(clave: 'mec', nombre: 'Mecánica')
          : _solicitud();

      testWidgets('CA_047_01 en $lugar «Escribirle en la app» abre la '
          'conversación real con el técnico elegido', (tester) async {
        final chat = ConversacionFalsa();
        await _abrir(
          tester,
          _VisitasFalsas([_visita(taller: taller)]),
          solicitud: solicitud,
          chat: chat,
          comparacion: _yaElegida([
            _cotizacion('tec-otro'),
            _cotizacion('tec-elegido', elegida: true),
          ]),
        );

        await _tocar(tester, 'Escribirle en la app');

        expect(chat.aperturas, [(solicitudId: _id, tecnicoId: 'tec-elegido')]);
        expect(find.text('No pagues por adelantado.'), findsOneWidget);
        expect(maq.threads.keys.where((k) => k.startsWith('api:')), isEmpty);
      });

      testWidgets('CA_016_21 en $lugar llama al teléfono publicado y no finge '
          'abrir WhatsApp', (tester) async {
        final enlaces = _EnlacesFalsos();
        await _abrir(
          tester,
          _VisitasFalsas([_visita(taller: taller)]),
          solicitud: solicitud,
          enlaces: enlaces,
        );

        expect(find.textContaining('WhatsApp'), findsNothing);
        await _tocar(tester, 'Llamar');

        expect(enlaces.abiertos, [Uri.parse('tel:527711234567')]);
      });
    }

    testWidgets('CA_047_01 sin una cotización elegida lo explica y no abre '
        'ninguna conversación', (tester) async {
      final chat = ConversacionFalsa();
      await _abrir(
        tester,
        _VisitasFalsas([_visita()]),
        chat: chat,
        comparacion: _yaElegida([_cotizacion('tec-otro')]),
      );

      await _tocar(tester, 'Escribirle en la app');

      expect(chat.aperturas, isEmpty);
      expect(
        find.text('Esta conversación ya no está disponible.'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('CA_016_21 con WhatsApp publicado lo abre en wa.me', (
      tester,
    ) async {
      final enlaces = _EnlacesFalsos();
      await _abrir(
        tester,
        _VisitasFalsas([_visita(telefono: null, whatsapp: '7711234567')]),
        enlaces: enlaces,
      );

      expect(find.text('Llamar'), findsNothing);
      await _tocar(tester, 'WhatsApp');

      expect(enlaces.abiertos, [Uri.parse('https://wa.me/527711234567')]);
    });

    testWidgets('CA_016_21 sin teléfono ni WhatsApp lo dice', (tester) async {
      await _abrir(tester, _VisitasFalsas([_visita(telefono: null)]));

      expect(
        find.textContaining('Este técnico no publicó un teléfono'),
        findsOneWidget,
      );
      expect(find.text('Llamar'), findsNothing);
    });

    testWidgets('CA_016_04 «Cómo llegar» abre el mapa con la dirección del '
        'taller', (tester) async {
      final enlaces = _EnlacesFalsos();
      await _abrir(
        tester,
        _VisitasFalsas([
          _visita(taller: true, codigo: null, direccion: 'Av. Hidalgo #12'),
        ]),
        solicitud: _solicitud(clave: 'mec', nombre: 'Mecánica'),
        enlaces: enlaces,
      );

      await _tocar(tester, 'Cómo llegar');

      expect(enlaces.abiertos, [Enlaces.mapa('Av. Hidalgo #12')]);
    });

    testWidgets('CA_016_04 sin app de mapas avisa sin bloquear', (
      tester,
    ) async {
      final enlaces = _EnlacesFalsos()..abre = false;
      await _abrir(
        tester,
        _VisitasFalsas([_visita(taller: true, codigo: null)]),
        solicitud: _solicitud(clave: 'mec', nombre: 'Mecánica'),
        enlaces: enlaces,
      );

      await _tocar(tester, 'Cómo llegar');

      expect(
        find.textContaining('No encontramos una app de mapas'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
