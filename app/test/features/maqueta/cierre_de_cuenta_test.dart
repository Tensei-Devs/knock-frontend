// Specs 002 (R-03) y 026 (CA-26), KNOCK-100: al cerrar la sesión no quedan en
// memoria el nombre, la colonia ni el registro de técnico de esa cuenta. Solo
// datos ficticios.
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../soporte/api_falsa.dart';
import '../../soporte/montar_app.dart';
import '../../soporte/preparar_maqueta.dart';

Future<void> _cerrarConDatos(
  WidgetTester tester, {
  required bool conServidor,
}) async {
  final api = ApiFalsa((_) => http.Response('', 404));
  final container = await montarApp(
    tester,
    esTecnico: false,
    maqueta: true,
    extra: [
      if (conServidor) ...[
        urlApiProvider.overrideWithValue(urlApiPrueba),
        transporteHttpProvider.overrideWithValue(api.transporte),
      ],
    ],
  );
  maq.user
    ..name = 'Ana López'
    ..first = 'Ana'
    ..col = 'Colonia Ficticia'
    ..cp = '99999'
    ..addr = 'Calle Ficticia 1'
    ..photoPath = 'foto-ficticia.jpg';
  maq.pv.me
    ..registered = true
    ..name = 'Ana López';

  container.read(sesionIniciadaProvider.notifier).cerrar();
  await asentarMaqueta(tester);
}

void main() {
  prepararPruebasDeMaqueta();

  tearDown(() {
    final inicial = UserData();
    maq.user
      ..name = inicial.name
      ..first = inicial.first
      ..col = inicial.col
      ..cp = inicial.cp
      ..addr = inicial.addr
      ..photoPath = inicial.photoPath;
    maq.pv.me
      ..registered = false
      ..name = '';
  });

  testWidgets('CA_026_26 al cerrar la sesión no quedan nombre, colonia ni '
      'registro de técnico de la cuenta', (tester) async {
    await _cerrarConDatos(tester, conServidor: true);

    final inicial = UserData();
    expect(maq.user.name, inicial.name);
    expect(maq.user.first, inicial.first);
    expect(maq.user.col, inicial.col);
    expect(maq.user.cp, inicial.cp);
    expect(maq.user.addr, inicial.addr);
    expect(maq.user.photoPath, isNull);
    expect(maq.pv.me.registered, isFalse);
    expect(maq.pv.me.name, isEmpty);
  });

  testWidgets('CA_026_26 sin servidor la maqueta conserva lo escrito, que no '
      'se puede volver a pedir', (tester) async {
    await _cerrarConDatos(tester, conServidor: false);

    expect(maq.user.name, 'Ana López');
    expect(maq.user.col, 'Colonia Ficticia');
  });
}
