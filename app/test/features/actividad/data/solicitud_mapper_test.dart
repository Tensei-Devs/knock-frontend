// Spec 015 (CA-23): el cuerpo de `POST /solicitudes` lleva los campos del
// contrato, la dirección solo a domicilio y nunca `modalidad`.
import 'package:app/features/actividad/data/solicitud_mapper.dart';
import 'package:app/features/actividad/domain/franja.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:flutter_test/flutter_test.dart';

NuevaSolicitud _solicitud({String? direccion}) => NuevaSolicitud(
  oficioClave: 'plo',
  descripcion: ' Fuga en la cocina ',
  archivoIds: const ['f1', 'f2'],
  dia: DateTime(2026, 11, 20),
  franja: Franja.tarde,
  coloniaId: '1',
  direccion: direccion,
);

void main() {
  test(
    'CA_015_23 el cuerpo lleva los campos del contrato y no la modalidad',
    () {
      final cuerpo = cuerpoDeSolicitud(_solicitud());

      expect(
        cuerpo.keys,
        unorderedEquals([
          'oficioClave',
          'descripcion',
          'fotos',
          'dia',
          'franja',
          'coloniaId',
        ]),
      );
      expect(cuerpo['descripcion'], 'Fuga en la cocina');
      expect(cuerpo['fotos'], ['f1', 'f2']);
      expect(cuerpo['dia'], '2026-11-20');
      expect(cuerpo.containsKey('modalidad'), isFalse);
    },
  );

  test('CA_015_23 la dirección va solo cuando hay una', () {
    expect(
      cuerpoDeSolicitud(_solicitud(direccion: ' Calle Falsa 1 ')),
      containsPair('direccion', 'Calle Falsa 1'),
    );
    expect(
      cuerpoDeSolicitud(_solicitud(direccion: '  ')).keys,
      isNot(contains('direccion')),
    );
    expect(
      cuerpoDeSolicitud(_solicitud(direccion: '  ')).containsKey('modalidad'),
      isFalse,
    );
  });
}
