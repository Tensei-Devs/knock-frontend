// Los nombres de `--dart-define` que usa la compilación publicada y el
// interruptor que lee cada uno. Corre igual con o sin ellos: un nombre mal
// escrito en el código hace fallar la compilación que sí los define.
import 'package:app/core/config/asistente_ia.dart';
import 'package:app/core/config/bloqueo_en_chat.dart';
import 'package:app/core/config/envio_de_verificacion.dart';
import 'package:app/core/config/exportacion_de_datos.dart';
import 'package:app/core/config/notificaciones_push.dart';
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/config/sugerencia_oficio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter_test/flutter_test.dart';

void main() {
  final interruptores = <String, (bool, ProviderListenable<bool>)>{
    'ASISTENTE_IA': (
      const bool.fromEnvironment('ASISTENTE_IA'),
      asistenteIaActivoProvider,
    ),
    'BLOQUEO_EN_CHAT': (
      const bool.fromEnvironment('BLOQUEO_EN_CHAT'),
      bloqueoEnChatActivoProvider,
    ),
    'ENVIO_DE_VERIFICACION': (
      const bool.fromEnvironment('ENVIO_DE_VERIFICACION'),
      envioDeVerificacionActivoProvider,
    ),
    'EXPORTACION_DE_DATOS': (
      const bool.fromEnvironment('EXPORTACION_DE_DATOS'),
      exportacionDeDatosActivaProvider,
    ),
    'NOTIFICACIONES_PUSH': (
      const bool.fromEnvironment('NOTIFICACIONES_PUSH'),
      notificacionesPushActivasProvider,
    ),
    'SUBIDA_DE_FOTOS': (
      const bool.fromEnvironment('SUBIDA_DE_FOTOS'),
      subidaDeFotosActivaProvider,
    ),
    'SUGERENCIA_OFICIO': (
      const bool.fromEnvironment('SUGERENCIA_OFICIO'),
      sugerenciaOficioActivaProvider,
    ),
  };

  for (final MapEntry(key: nombre, value: (definido, proveedor))
      in interruptores.entries) {
    test('$nombre manda sobre su interruptor', () {
      final contenedor = ProviderContainer();
      addTearDown(contenedor.dispose);
      expect(contenedor.read(proveedor), definido);
    });
  }
}
