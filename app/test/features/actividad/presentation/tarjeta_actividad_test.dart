// Spec 020, CA-02 a CA-04: la tarjeta de cada servicio en Actividad (maqueta,
// spec 045 E-01).
import 'package:app/core/errores/failure.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:app/features/maqueta/conversacion_real.dart';
import 'package:app/features/maqueta/pantallas_actividad.dart'
    show VisitaMaqueta;
import 'package:app/features/maqueta/pantallas_solicitud.dart'
    show CompararScreen;
import 'package:app/features/mensajes/mensajes.dart' show conexionEstable;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/actividad_maqueta.dart';
import '../../../soporte/api_falsa.dart';
import '../../../soporte/mensajes_falsos.dart';
import '../../../soporte/preparar_maqueta.dart';

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_020_02 con 3 cotizaciones dice «3 cotizaciones listas» y '
      '«Ver y elegir» abre la comparación', (tester) async {
    await abrirActividad(
      tester,
      ActividadFalsa([
        servicio(1, estado: EstadoSolicitud.cotizando, cotizaciones: 3),
      ]),
    );
    expect(find.text('3 cotizaciones listas'), findsOneWidget);
    await tester.tap(find.text('Ver y elegir'));
    await asentarMaqueta(tester);
    expect(
      tester.widget<CompararScreen>(find.byType(CompararScreen)).id,
      idDeServicio(1),
    );
  });

  for (final (estado, cotizaciones, etiqueta, accion) in [
    (EstadoSolicitud.enviada, 0, 'Esperando cotizaciones', 'Ver detalle'),
    (EstadoSolicitud.cotizando, 1, '1 cotización lista', 'Ver y elegir'),
    (EstadoSolicitud.cotizando, 0, 'Recibiendo cotizaciones', 'Ver detalle'),
    (EstadoSolicitud.citaConfirmada, 1, 'Visita confirmada', 'Ver visita'),
    (EstadoSolicitud.terminada, 1, 'Terminado', 'Ver detalle'),
    (EstadoSolicitud.calificada, 1, 'Calificada', 'Ver detalle'),
    (EstadoSolicitud.cancelada, 0, 'Cancelada', 'Volver a pedir'),
    (EstadoSolicitud.vencida, 0, 'Vencida', 'Volver a pedir'),
    (EstadoSolicitud.desconocido, 2, 'En proceso', 'Ver detalle'),
  ]) {
    testWidgets('CA_020_03 ${estado.name} dice «$etiqueta» y «$accion»', (
      tester,
    ) async {
      await abrirActividad(
        tester,
        ActividadFalsa([
          servicio(
            1,
            estado: estado,
            cotizaciones: cotizaciones,
            visitaId: estado == EstadoSolicitud.citaConfirmada ? 'v1' : null,
          ),
        ]),
      );
      // La etiqueta y la acción son texto: nada depende solo del color.
      expect(find.text(etiqueta), findsOneWidget);
      expect(find.text(accion), findsOneWidget);
    });
  }

  testWidgets('CA_020_03 «Ver visita» abre la visita de la solicitud', (
    tester,
  ) async {
    await abrirActividad(
      tester,
      ActividadFalsa([
        servicio(1, estado: EstadoSolicitud.citaConfirmada, visitaId: 'v1'),
      ]),
    );
    await tester.tap(find.text('Ver visita'));
    await asentarMaqueta(tester);
    expect(
      tester.widget<VisitaMaqueta>(find.byType(VisitaMaqueta)).id,
      idDeServicio(1),
    );
  });

  testWidgets('CA_020_04 muestra el último mensaje más reciente de todas las '
      'conversaciones en una línea y suma los no leídos', (tester) async {
    final semantica = tester.ensureSemantics();
    final largo = 'Llego en la tarde ${'y llevo material ' * 60}';
    final conversaciones = ConversacionesPorPaginas([
      [
        conversacionDe(
          1,
          texto: 'Mensaje viejo',
          enviadoEn: DateTime.utc(2026, 11, 10, 8),
          noLeidos: 2,
        ),
      ],
      [
        conversacionDe(
          1,
          id: 'c2',
          nombre: 'Beto',
          texto: largo,
          enviadoEn: DateTime.utc(2026, 11, 10, 12),
          noLeidos: 1,
        ),
        conversacionDe(2, id: 'c3', texto: 'De otro servicio'),
      ],
    ]);
    await abrirActividad(
      tester,
      ActividadFalsa([
        servicio(1, estado: EstadoSolicitud.cotizando, cotizaciones: 2),
      ]),
      conversaciones: conversaciones,
    );
    expect(conversaciones.cursores, [null, 'p1']);
    final mensaje = find.text('Beto: $largo');
    expect(mensaje, findsOneWidget);
    expect(tester.widget<Text>(mensaje).maxLines, 1);
    expect(tester.widget<Text>(mensaje).overflow, TextOverflow.ellipsis);
    expect(find.textContaining('Mensaje viejo'), findsNothing);
    expect(find.textContaining('De otro servicio'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('3 mensajes sin leer')), findsWidgets);
    expect(tester.takeException(), isNull);

    await tester.tap(mensaje);
    await asentarMaqueta(tester);
    expect(find.byType(ConversacionReal), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('CA_020_04 el contador en vivo actualiza la tarjeta', (
    tester,
  ) async {
    final canal = CanalDePrueba();
    final conversaciones = ConversacionesPorPaginas([
      [conversacionDe(1, texto: 'Hola', noLeidos: 1)],
    ]);
    await abrirActividad(
      tester,
      ActividadFalsa([servicio(1)]),
      conversaciones: conversaciones,
      canal: canal,
      // El canal en vivo solo se abre con sesión.
      extra: [tokensInicialesProvider.overrideWithValue(tokensA)],
    );
    conversaciones.hojas = [
      [conversacionDe(1, texto: 'Ya voy', noLeidos: 2)],
    ];
    canal.emitir(7);
    await asentarMaqueta(tester);
    expect(find.text('Ana: Ya voy'), findsOneWidget);
    // La conexión estable arma su temporizador.
    await tester.pump(conexionEstable);
  });

  testWidgets('CA_020_04 si los mensajes no cargan la lista sigue y se pueden '
      'volver a pedir', (tester) async {
    final conversaciones = ConversacionesPorPaginas([
      [conversacionDe(1, texto: 'Hola')],
    ])..error = const ServicioNoDisponibleFailure();
    await abrirActividad(
      tester,
      ActividadFalsa([servicio(1)]),
      conversaciones: conversaciones,
    );
    expect(find.text('Plomería'), findsOneWidget);
    expect(find.text('No pudimos cargar tus mensajes.'), findsOneWidget);
    conversaciones.error = null;
    await tester.tap(find.text('Reintentar mensajes'));
    await asentarMaqueta(tester);
    expect(find.text('Ana: Hola'), findsOneWidget);
  });
}
