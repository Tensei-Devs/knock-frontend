/// Los temas de FCM a los que un servicio o fuente de prueba dice estar
/// suscrito (spec 012, TEM-01 a TEM-03).
mixin TemasSuscritosFalsos {
  /// Temas a los que el teléfono quedó suscrito.
  final temas = <String>{};

  /// Si es verdadero, suscribir y desuscribir fallan (sin red).
  bool temasFallan = false;

  Future<void> suscribirTema(String tema) async {
    if (temasFallan) throw Exception('sin red');
    temas.add(tema);
  }

  Future<void> desuscribirTema(String tema) async {
    if (temasFallan) throw Exception('sin red');
    temas.remove(tema);
  }
}
