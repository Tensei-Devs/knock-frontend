import 'package:app/features/mensajes/domain/conversacion.dart';
import 'package:app/features/mensajes/domain/mensajes_por_solicitud.dart';
import 'package:app/features/mensajes/mensajes_providers.dart';
import 'package:app/features/mensajes/presentation/globo_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Páginas de conversaciones que se leen como máximo (20 por página): de sobra
/// para el piloto y sin pedir sin fin.
const int _maxPaginas = 5;

/// El último mensaje y los no leídos de cada solicitud, para las tarjetas de
/// Actividad (spec 020, CA-04). Se vuelve a pedir cuando cambia el contador
/// del servidor (R-04). Solo en memoria y sin reintento automático.
final mensajesPorSolicitudProvider =
    FutureProvider.autoDispose<Map<String, MensajesDeSolicitud>>((ref) async {
      ref.watch(globoProvider.select((e) => e.total));
      final repositorio = ref.watch(conversacionesRepositoryProvider);
      final todas = <Conversacion>[];
      String? cursor;
      for (var pagina = 0; pagina < _maxPaginas; pagina++) {
        final resumen = await repositorio.consultar(cursor: cursor);
        todas.addAll(resumen.conversaciones);
        cursor = resumen.siguiente;
        if (cursor == null) break;
      }
      return mensajesPorSolicitud(todas);
    }, retry: (_, _) => null);
