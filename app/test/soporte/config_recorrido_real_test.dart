import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/soporte/config_recorrido_real.dart';

/// Candados del recorrido real (KNOCK-100). Los números se arman con valores
/// inventados; no se escriben los de las cuentas de prueba.
const _uno = '${prefijoFicticio}98';
const _otro = '${prefijoFicticio}99';
const _tercero = '${prefijoFicticio}97';

ConfigRecorrido _config({
  String cliente = _uno,
  String tecnico = _otro,
  String codigo = '000000',
  String url = urlDeDesarrollo,
  bool maqueta = true,
  String nuevo = '',
  String codigoNuevo = '',
}) => ConfigRecorrido(
  clienteNumero: cliente,
  clienteCodigo: codigo,
  tecnicoNumero: tecnico,
  tecnicoCodigo: codigo,
  urlApi: url,
  nuevoNumero: nuevo,
  nuevoCodigo: codigoNuevo,
  modoMaqueta: maqueta,
);

void main() {
  test('sin los cuatro datos se omite; con alguno, no', () {
    expect(
      _config(cliente: '', tecnico: '', codigo: '').motivoDeOmision,
      isNotNull,
    );
    expect(_config(codigo: '').motivoDeOmision, isNull);
    expect(_config(codigo: '').motivoDeRechazo, isNotNull);
  });

  test('solo corre con números ficticios distintos y contra desarrollo', () {
    expect(_config().motivoDeRechazo, isNull);
    expect(_config(url: '$urlDeDesarrollo/').motivoDeRechazo, isNull);
    for (final rechazada in [
      _config(cliente: '5512345678'),
      _config(tecnico: '7712345678'),
      _config(cliente: '55555550'),
      _config(tecnico: _uno),
      _config(codigo: '12'),
      _config(url: ''),
      _config(url: 'https://ejemplo.invalid'),
      _config(maqueta: false),
    ]) {
      expect(rechazada.motivoDeRechazo, isNotNull);
    }
  });

  test('la cuenta desechable es opcional y exige un tercer número', () {
    expect(_config().hayNumeroNuevo, isFalse);
    final con = _config(nuevo: _tercero, codigoNuevo: '123456');
    expect(con.hayNumeroNuevo, isTrue);
    expect(con.motivoDeRechazo, isNull);
    for (final rechazada in [
      _config(nuevo: _tercero),
      _config(codigoNuevo: '123456'),
      _config(nuevo: _uno, codigoNuevo: '123456'),
      _config(nuevo: _otro, codigoNuevo: '123456'),
      _config(nuevo: '5512345678', codigoNuevo: '123456'),
      _config(nuevo: _tercero, codigoNuevo: '12'),
    ]) {
      expect(rechazada.motivoDeRechazo, isNotNull);
    }
    expect(
      con.ocultar('entra $_tercero con 123456'),
      isNot(contains('123456')),
    );
  });

  test('los mensajes no llevan números ni códigos', () {
    final limpio = _config(
      codigo: '000000',
    ).ocultar('entra $_uno con 000000, visita 4821, 771 555 0142, error 422');
    expect(limpio, isNot(contains(_uno)));
    expect(limpio, isNot(contains('000000')));
    expect(limpio, isNot(contains('4821')));
    expect(limpio, isNot(contains('0142')));
    expect(limpio, contains('422'));
    expect(
      _config(cliente: '5512345678').motivoDeRechazo,
      isNot(contains('5512345678')),
    );
  });
}
