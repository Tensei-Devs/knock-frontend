// Spec 009 (R-09), spec 042 (D-04) y spec 051 (CA-09): un 429 del asistente
// hace esperar solo a `/asistente/*`; el flujo manual sigue disponible.
import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/espera_por_limite.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _base = 'https://api.ejemplo.test/api/v1';

void main() {
  late DateTime reloj;
  late List<String> enviadas;
  late String limitada;
  late String cuerpo;
  late ClienteConEspera cliente;

  setUp(() {
    reloj = DateTime.utc(2026, 11, 30, 12);
    enviadas = [];
    limitada = '/asistente/conversaciones';
    cuerpo = '{"code":"ai_daily_limit_reached"}';
    cliente = ClienteConEspera(
      MockClient((peticion) async {
        enviadas.add(peticion.url.path);
        return peticion.url.path.endsWith(limitada)
            ? http.Response(cuerpo, 429, headers: {'retry-after': '1800'})
            : http.Response('{}', 200);
      }),
      ahora: () => reloj,
    );
  });

  Future<DemasiadosIntentosFailure?> llamar(String ruta) async {
    try {
      await cliente.post(Uri.parse('$_base$ruta'));
      return null;
    } on DemasiadosIntentosFailure catch (falla) {
      return falla;
    }
  }

  test('CA_042_03 CA_009_06 el límite diario no detiene el resto de la app y '
      'el asistente no vuelve a llamar hasta que pase la espera', () async {
    final primero = await llamar('/asistente/conversaciones');
    expect(primero?.codigo, 'ai_daily_limit_reached');
    expect(primero?.espera, const Duration(minutes: 30));

    expect(await llamar('/solicitudes'), isNull);
    expect(await llamar('/auth/refresh'), isNull);

    reloj = reloj.add(const Duration(minutes: 29));
    final durante = await llamar('/asistente/resumen-chat');
    expect(durante?.codigo, 'ai_daily_limit_reached');
    expect(durante?.espera, const Duration(minutes: 1));
    expect(enviadas, [
      '/api/v1/asistente/conversaciones',
      '/api/v1/solicitudes',
      '/api/v1/auth/refresh',
    ]);

    reloj = reloj.add(const Duration(minutes: 1));
    expect(await llamar('/asistente/resumen-chat'), isNull);
  });

  test(
    'CA_051_09 un 429 de la sugerencia de oficio deja enviar el formulario',
    () async {
      limitada = '/asistente/sugerencia-oficio';
      cuerpo = '';

      final falla = await llamar('/asistente/sugerencia-oficio');
      expect(falla, isNotNull);
      expect(falla?.codigo, isNull);
      expect(await llamar('/solicitudes'), isNull);
    },
  );

  test('CA_009_06 un 429 de otra ruta sigue deteniendo toda la app, también al '
      'asistente', () async {
    limitada = '/solicitudes';

    expect(await llamar('/solicitudes'), isNotNull);
    expect(await llamar('/asistente/conversaciones'), isNotNull);
    expect(await llamar('/tecnicos'), isNotNull);
    expect(enviadas, ['/api/v1/solicitudes']);
  });
}
