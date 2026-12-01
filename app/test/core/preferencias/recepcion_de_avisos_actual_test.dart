// Spec 024 (T-10): lectura de las preferencias de avisos desde el aislado de
// segundo plano. `shared_preferences` simulado, sin disco.
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('CA_024_13 sin nada guardado se recibe todo', () async {
    SharedPreferences.setMockInitialValues({});
    final recibe = await leerRecepcionDeAvisosActual();
    for (final tipo in TipoAviso.values) {
      expect(recibe(tipo), isTrue, reason: tipo.name);
    }
  });

  test(
    'CA_024_13 un tipo apagado no se recibe y sistema nunca se apaga',
    () async {
      SharedPreferences.setMockInitialValues({
        claveDeAviso(TipoAviso.mensajes): false,
        claveDeAviso(TipoAviso.visitas): true,
        claveDeAviso(TipoAviso.sistema): false,
      });
      final recibe = await leerRecepcionDeAvisosActual();
      expect(recibe(TipoAviso.mensajes), isFalse);
      expect(recibe(TipoAviso.visitas), isTrue);
      expect(recibe(TipoAviso.cotizaciones), isTrue);
      expect(recibe(TipoAviso.sistema), isTrue);
    },
  );
}
