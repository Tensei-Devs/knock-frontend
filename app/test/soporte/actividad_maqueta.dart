// Spec 020: Actividad de la maqueta con solicitudes y conversaciones falsas.
// Solo datos ficticios.
import 'package:app/core/errores/failure.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/domain/actividad_repository.dart';
import 'package:app/features/actividad/domain/franja.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:app/features/actividad/presentation/solicitudes_reales_controller.dart';
import 'package:app/features/maqueta/conversaciones_reales.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/mensajes/domain/conversacion.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/oficios/oficios.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'mensajes_falsos.dart';
import 'montar_app.dart';
import 'pantalla_maqueta.dart';
import 'preparar_maqueta.dart';
import 'solicitud_falsa.dart';

/// Un id de solicitud de 24 hexadecimales a partir de [n].
String idDeServicio(int n) => n.toRadixString(16).padLeft(24, '0');

Solicitud servicio(
  int n, {
  EstadoSolicitud estado = EstadoSolicitud.enviada,
  String oficio = 'Plomería',
  int cotizaciones = 0,
  String? visitaId,
}) => Solicitud(
  id: idDeServicio(n),
  estado: estado,
  oficioNombre: oficio,
  coloniaNombre: 'Col. Centro',
  descripcion: '',
  totalFotos: 0,
  dia: DateTime(2026, 11, 12),
  franja: Franja.tarde,
  creadoEn: DateTime(2026, 11, 10),
  totalCotizaciones: cotizaciones,
  visitaId: visitaId,
);

/// Actividad paginada: cada cursor tiene su página o su falla.
class ActividadFalsa extends SolicitudesFalsas implements ActividadRepository {
  ActividadFalsa(List<Solicitud> primera, {String? siguiente}) {
    paginas[null] = PaginaDeActividad(items: primera, siguiente: siguiente);
  }

  final paginas = <String?, Object>{};
  final cursores = <String?>[];
  Failure? falla;

  @override
  Future<PaginaDeActividad> pagina({String? cursor}) async {
    cursores.add(cursor);
    if (falla != null) throw falla!;
    final respuesta = paginas[cursor]!;
    if (respuesta is Failure) throw respuesta;
    return respuesta as PaginaDeActividad;
  }

  @override
  Future<List<Solicitud>> listar() async => (await pagina()).items;

  @override
  Future<Solicitud> obtener(String id) async =>
      servicio(int.parse(id, radix: 16));
}

Conversacion conversacionDe(
  int solicitud, {
  String id = 'c1',
  String nombre = 'Ana',
  String? texto,
  DateTime? enviadoEn,
  int noLeidos = 0,
}) => Conversacion(
  id: id,
  solicitudId: idDeServicio(solicitud),
  rol: 'cliente',
  estado: 'abierta',
  contraparte: ContraparteConversacion(nombre: nombre),
  servicio: 'Plomería',
  noLeidos: noLeidos,
  ultimoMensaje: texto == null
      ? null
      : UltimoMensaje(
          texto: texto,
          enviadoEn: enviadoEn ?? DateTime.utc(2026, 11, 10, 9),
          autorRol: 'tecnico',
        ),
);

/// Conversaciones por páginas (cursor `p1`, `p2`…).
class ConversacionesPorPaginas extends ConversacionesDePrueba {
  ConversacionesPorPaginas([this.hojas = const [<Conversacion>[]]]);

  List<List<Conversacion>> hojas;
  final cursores = <String?>[];

  @override
  Future<ResumenConversaciones> consultar({String? cursor}) async {
    cursores.add(cursor);
    final fallo = error;
    if (fallo != null) throw fallo;
    final indice = cursor == null ? 0 : int.parse(cursor.substring(1));
    return ResumenConversaciones(
      conversaciones: hojas[indice],
      totalNoLeidos: total,
      siguiente: indice + 1 < hojas.length ? 'p${indice + 1}' : null,
    );
  }
}

/// Monta solo la lista de conversaciones, sin router ni sesión.
Future<void> montarConversaciones(
  WidgetTester tester,
  ConversacionesDePrueba repo,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        conversacionesRepositoryProvider.overrideWithValue(repo),
        canalMensajesProvider.overrideWithValue(CanalDePrueba()),
      ],
      child: const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: ConversacionesReales()),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Monta la maqueta en Actividad con sesión y API simuladas.
Future<ProviderContainer> abrirActividad(
  WidgetTester tester,
  ActividadFalsa solicitudes, {
  ConversacionesPorPaginas? conversaciones,
  CanalDePrueba? canal,
  Size? tamano,
  double escala = 1,
  List<Override> extra = const [],
}) async {
  fijarPantalla(tester, tamano: tamano ?? tamanoMovil, escalaDeTexto: escala);
  maq.resetAll();
  final container = await montarApp(
    tester,
    esTecnico: false,
    maqueta: true,
    extra: [
      solicitudesRealesRepositoryProvider.overrideWithValue(solicitudes),
      actividadRepositoryProvider.overrideWithValue(solicitudes),
      solicitudesRealesActivasProvider.overrideWithValue(true),
      oficiosRepositoryProvider.overrideWithValue(OficiosFalsos()),
      conversacionesRepositoryProvider.overrideWithValue(
        conversaciones ?? ConversacionesPorPaginas(),
      ),
      canalMensajesProvider.overrideWithValue(canal ?? CanalDePrueba()),
      ...extra,
    ],
  );
  container.read(appRouterProvider).go('/actividad');
  await asentarMaqueta(tester);
  return container;
}
