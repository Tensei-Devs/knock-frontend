import 'package:app/features/actividad/domain/solicitud.dart';

/// Una página de la lista de Actividad y el cursor de la siguiente.
final class PaginaDeActividad {
  const PaginaDeActividad({required this.items, this.siguiente});

  final List<Solicitud> items;

  /// `null` cuando no hay más.
  final String? siguiente;
}

/// Los servicios de la persona, por páginas y en el orden del servidor (spec
/// 020, R-01). Falla con un `Failure` de `core/errores`.
abstract interface class ActividadRepository {
  Future<PaginaDeActividad> pagina({String? cursor});
}
