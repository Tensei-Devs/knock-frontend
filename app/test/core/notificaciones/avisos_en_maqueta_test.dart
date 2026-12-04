// KNOCK-288 (spec 045, REAL-06 / CA-E06; spec 034, AVI-A1): con la maqueta
// encendida los avisos abren pantallas de la maqueta, y la opinión nueva lleva
// a la reputación del técnico. Solo datos ficticios.
import 'package:app/core/notificaciones/destino_aviso.dart';
import 'package:app/core/router/rutas.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/montar_avisos.dart';
import '../../soporte/preparar_maqueta.dart';

final _id = 'b' * 24;

void main() {
  prepararPruebasDeMaqueta();

  test('CA_045_E06 con maqueta cada aviso abre su pantalla de la maqueta', () {
    String? ruta(String evento, {required bool maqueta}) => destinoDeAviso(
      cargaValida(evento, {'recurso': _id}),
      maqueta: maqueta,
    )?.ruta;

    expect(ruta('cotizacion_nueva', maqueta: true), Rutas.maquetaComparar(_id));
    expect(
      ruta('solicitud_sin_tecnicos', maqueta: true),
      Rutas.maquetaEnviada(_id),
    );
    expect(ruta('opinion_nueva', maqueta: true), Rutas.maquetaReputacion);
    // Sin la maqueta siguen las pantallas de siempre.
    expect(ruta('cotizacion_nueva', maqueta: false), Rutas.cotizaciones(_id));
    expect(ruta('opinion_nueva', maqueta: false), Rutas.trabajo);
    // HU-038 CA3: la visita bloqueada abre la visita del cliente.
    expect(ruta('visita_bloqueada', maqueta: true), Rutas.visita(_id));
    expect(ruta('visita_bloqueada', maqueta: false), Rutas.visita(_id));
  });

  testWidgets('KNOCK-288 HU-038 tocar la notificación de visita bloqueada '
      'abre esa visita', (tester) async {
    final app = await montarConAvisos(tester, esTecnico: false, maqueta: true);

    app.servicio.tocar(cargaValida('visita_bloqueada', {'recurso': _id}));
    await tester.pumpAndSettle();

    expect(ubicacion(app.contenedor), Rutas.visita(_id));
  });

  testWidgets('CA_045_E06 tocar la notificación de opinión nueva abre la '
      'reputación del técnico', (tester) async {
    final app = await montarConAvisos(tester, esTecnico: true, maqueta: true);

    app.servicio.tocar(cargaValida('opinion_nueva'));
    await tester.pumpAndSettle();

    expect(ubicacion(app.contenedor), Rutas.maquetaReputacion);
  });
}
