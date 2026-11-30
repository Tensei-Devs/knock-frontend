import 'package:app/features/mensajes/domain/conversacion.dart';

/// Lo que la tarjeta de un servicio dice de sus conversaciones (spec 020,
/// CA-04). Solo en memoria (R-06).
final class MensajesDeSolicitud {
  const MensajesDeSolicitud({
    required this.conversacionId,
    required this.nombre,
    required this.ultimo,
    required this.noLeidos,
  });

  /// La conversación del último mensaje y la persona con quien es.
  final String conversacionId;
  final String nombre;
  final UltimoMensaje ultimo;

  /// Suma de los no leídos de todas las conversaciones del servicio.
  final int noLeidos;
}

/// Junta las conversaciones de cada solicitud (una por técnico): el mensaje
/// más reciente de todas y la suma de sus no leídos. Una solicitud sin
/// mensajes no aparece.
Map<String, MensajesDeSolicitud> mensajesPorSolicitud(
  Iterable<Conversacion> conversaciones,
) {
  final noLeidos = <String, int>{};
  final recientes = <String, (Conversacion, UltimoMensaje)>{};
  for (final c in conversaciones) {
    noLeidos[c.solicitudId] = (noLeidos[c.solicitudId] ?? 0) + c.noLeidos;
    final ultimo = c.ultimoMensaje;
    if (ultimo == null) continue;
    final anterior = recientes[c.solicitudId]?.$2.enviadoEn;
    if (anterior == null || ultimo.enviadoEn.isAfter(anterior)) {
      recientes[c.solicitudId] = (c, ultimo);
    }
  }
  return {
    for (final MapEntry(key: id, value: (c, ultimo)) in recientes.entries)
      id: MensajesDeSolicitud(
        conversacionId: c.id,
        nombre: c.contraparte.nombre,
        ultimo: ultimo,
        noLeidos: noLeidos[id]!,
      ),
  };
}
