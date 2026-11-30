// Spec 024, §4.1: lectura estricta de la carga v1.
import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/destino_aviso.dart';
import 'package:app/core/notificaciones/evento_aviso.dart';
import 'package:app/core/router/rutas.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/avisos.dart';

void main() {
  test('CA_024_08 cada carga válida de ejemplo se lee con su evento', () {
    final nombres = ejemplosDeCarga('valida_');
    expect(nombres, hasLength(EventoAviso.values.length));
    for (final nombre in nombres) {
      final carga = CargaAviso.desde(cargaDeEjemplo(nombre));
      expect(carga, isNotNull, reason: nombre);
      expect('valida_${carga!.evento.contrato}', nombre);
    }
  });

  test('CA_024_08 una carga manipulada no se lee ni abre su ruta: cae en la '
      'pestaña del tipo', () {
    final nombres = ejemplosDeCarga('invalida_');
    expect(nombres.length, greaterThanOrEqualTo(14));
    for (final nombre in nombres) {
      final datos = cargaDeEjemplo(nombre);
      expect(CargaAviso.desde(datos), isNull, reason: nombre);
      // `destino` pide Configuración: con una carga inválida se ignora.
      expect(destinoDeAviso(datos)?.ruta, Rutas.actividad, reason: nombre);
    }
  });

  test('CA_024_08 sin un tipo válido el aviso se ignora', () {
    for (final datos in <Map<String, Object?>>[
      {},
      cargaValida('cotizacion_nueva', {'v': '2', 'tipo': 'otro'}),
      {'evento': 'abrir_cuenta', 'tipo': '/cuenta'},
    ]) {
      expect(destinoDeAviso(datos), isNull, reason: '$datos');
    }
  });

  test('CA_024_08 un campo de 64 caracteres vale y uno de 65 no', () {
    expect(
      CargaAviso.desde(cargaValida('cotizacion_nueva', {'x': 'a' * 64})),
      isNotNull,
    );
    expect(
      CargaAviso.desde(cargaValida('cotizacion_nueva', {'x': 'a' * 65})),
      isNull,
    );
  });

  test('CA_024_08 más de 1 KB o un valor que no es texto invalida sin '
      'lanzar', () {
    expect(
      CargaAviso.desde(
        cargaValida('cotizacion_nueva', {
          for (var i = 0; i < 20; i++) 'x$i': 'a' * 60,
        }),
      ),
      isNull,
    );
    for (final raro in <Object?>[
      1,
      null,
      ['a'],
      {'a': 1},
    ]) {
      expect(
        CargaAviso.desde(cargaValida('cotizacion_nueva', {'recurso': raro})),
        isNull,
        reason: '$raro',
      );
    }
  });

  test('CA_024_08 un mensaje sin su conversación no se acepta', () {
    final datos = cargaValida('mensaje_nuevo')..remove('conversacion');
    expect(CargaAviso.desde(datos), isNull);
    expect(
      CargaAviso.desde(cargaValida('mensaje_nuevo', {'conversacion': '..'})),
      isNull,
    );
  });

  test('R-12 la carga y el identificador no se imprimen', () {
    final datos = cargaValida('mensaje_nuevo');
    final carga = CargaAviso.desde(datos)!;
    final texto = '$carga ${carga.recurso}';
    expect(texto, isNot(contains(datos['recurso']! as String)));
    expect(texto, isNot(contains(datos['aviso']! as String)));
  });
}
