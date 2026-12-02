/// La zona aproximada de una visita: el centro de la colonia, nunca la
/// dirección (spec 040, AGE-A2; backend 050, AGE-01).
final class ZonaDeAgenda {
  const ZonaDeAgenda({required this.lat, required this.lng});

  final double lat;
  final double lng;
}

final class VisitaAgenda {
  const VisitaAgenda({
    required this.id,
    required this.estado,
    required this.modalidad,
    required this.fechaHora,
    required this.dia,
    required this.hora,
    required this.precio,
    this.zona,
  });

  final String id;
  final String estado;
  final String modalidad;
  final DateTime fechaHora;
  final String dia;
  final String hora;
  final int? precio;

  /// `null` en taller o sin centro registrado: solo va en la lista, no en el
  /// mapa (spec 040, AGE-A1).
  final ZonaDeAgenda? zona;

  /// Una solicitud nueva (y no una visita agendada) se dibuja como «Nueva».
  bool get esSolicitudNueva => estado == 'nueva';
}

final class PaginaAgenda {
  PaginaAgenda(List<VisitaAgenda> items, this.siguiente)
    : items = List.unmodifiable(items);
  final List<VisitaAgenda> items;
  final String? siguiente;
}

abstract interface class AgendaRepository {
  Future<PaginaAgenda> listar({String? cursor});
}
