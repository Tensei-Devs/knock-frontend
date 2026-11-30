// Spec 018: reglas puras (CURP, calidad de la foto, estado y vista pública).
// Solo datos sintéticos.
import 'dart:typed_data';

import 'package:app/features/verificacion/data/preparar_foto.dart';
import 'package:app/features/verificacion/data/verificacion_mapper.dart';
import 'package:app/features/verificacion/domain/curp.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/verificacion_falsa.dart';

MedidasDeFoto _medidas({
  int ancho = 640,
  int alto = 480,
  double brillo = 120,
  double saturada = 0,
  double varianza = 100,
}) => MedidasDeFoto(
  ancho: ancho,
  alto: alto,
  brilloMedio: brillo,
  fraccionSaturada: saturada,
  varianzaLaplaciana: varianza,
);

CodigoDeRevision? _revisar(MedidasDeFoto m, {bool esIne = true}) =>
    RevisionFoto.evaluar(m, esIne: esIne).codigo;

CodigoDeRevision? _codigoDe(ResultadoDeCaptura r) =>
    r is FotoNoAceptada ? r.codigo : null;

void main() {
  group('CA_018_03 calidad en el teléfono', () {
    test('CA_018_03 los límites exactos pasan', () {
      expect(_revisar(_medidas()), isNull);
      expect(_revisar(_medidas(brillo: 40)), isNull);
      expect(_revisar(_medidas(brillo: 220, saturada: 0.05)), isNull);
    });

    for (final (nombre, medidas, codigo) in [
      ('muy pequeña a lo ancho', _medidas(ancho: 639), 'muyPequena'),
      ('muy pequeña a lo alto', _medidas(alto: 479), 'muyPequena'),
      ('INE en vertical', _medidas(ancho: 480, alto: 640), 'vertical'),
      ('oscura', _medidas(brillo: 39.9), 'muyOscura'),
      ('demasiada luz', _medidas(brillo: 220.1), 'reflejo'),
      ('reflejo', _medidas(saturada: 0.0501), 'reflejo'),
      ('borrosa', _medidas(varianza: 99.9), 'borrosa'),
    ]) {
      test('CA_018_03 rechaza: $nombre', () {
        expect(_revisar(medidas)?.name, codigo);
      });
    }

    test('CA_018_03 la selfie sí puede ir en vertical', () {
      expect(_revisar(_medidas(ancho: 480, alto: 640), esIne: false), isNull);
    });

    test('CA_018_03 con imágenes sintéticas reales', () {
      ResultadoDeCaptura preparar(Uint8List bytes) =>
          prepararFotoDeVerificacion(bytes, TipoDeFoto.ineFrente);
      expect(preparar(jpegSintetico()), isA<FotoTomada>());
      expect(
        _codigoDe(preparar(jpegSintetico(claro: 128, oscuro: 128))),
        CodigoDeRevision.borrosa,
      );
      expect(
        _codigoDe(preparar(jpegSintetico(claro: 30, oscuro: 5))),
        CodigoDeRevision.muyOscura,
      );
      expect(
        _codigoDe(preparar(jpegSintetico(claro: 255, oscuro: 120))),
        CodigoDeRevision.reflejo,
      );
      expect(
        _codigoDe(preparar(jpegSintetico(ancho: 520, alto: 800))),
        CodigoDeRevision.vertical,
      );
    });
  });

  group('CA_018_22 CURP', () {
    test('CA_018_22 18 caracteres con el patrón; se normaliza', () {
      expect(Curp.leer(curpFicticia)?.valor, curpFicticia);
      expect(
        Curp.leer('  ${curpFicticia.toLowerCase()} ')?.valor,
        curpFicticia,
      );
    });

    for (final (nombre, texto) in [
      ('17 caracteres', curpFicticia.substring(1)),
      ('19 caracteres', '${curpFicticia}1'),
      ('vacía', ''),
      ('sexo inválido', 'XEXX010101ZNEXXXA4'),
      ('vocal donde van consonantes', 'XEXX010101HNEAXXA4'),
      ('último no es dígito', 'XEXX010101HNEXXXAA'),
    ]) {
      test('CA_018_22 rechaza: $nombre', () {
        expect(Curp.leer(texto), isNull);
      });
    }

    test('CA_018_23 su texto no muestra el valor', () {
      expect('${Curp.leer(curpFicticia)}', isNot(contains('XEXX')));
    });
  });

  group('estado de la verificación', () {
    test(
      'CA_018_11 las fotos borradas son Sin verificar y se pueden reenviar',
      () {
        final v = verificacionDelContrato(
          estadoJson(
            'sin_verificar',
            motivo: 'fotos_borradas',
            nivel: 'completa',
            fotos: {'ine_frente': 'borrada'},
          ),
        );
        expect(v.estado, EstadoDeVerificacion.sinVerificar);
        expect(v.fotosBorradas, isTrue);
        expect(v.fotos, {TipoDeFoto.ineFrente: EstadoDeFoto.borrada});
        expect(v.nivelPorEnviar, NivelDeVerificacion.completa);
      },
    );

    test('CA_018_13 la vista pública solo dice verificado o sin verificar', () {
      for (final estado in EstadoDeVerificacion.values) {
        expect(
          Verificacion(
            estado: estado,
            motivo: 'm',
            consejos: ['c'],
          ).vistaPublica,
          estado == EstadoDeVerificacion.verificada
              ? VistaPublicaDeVerificacion.verificado
              : VistaPublicaDeVerificacion.sinVerificar,
        );
      }
    });

    for (final (nombre, cuerpo, esperado) in [
      ('en revisión no envía', estadoJson('en_revision'), null),
      (
        'sin permiso del servidor',
        estadoJson('no_verificada', puedeReintentar: false),
        null,
      ),
      (
        'básica sube a completa',
        estadoJson('verificada', nivelOtorgado: 'basica'),
        NivelDeVerificacion.completa,
      ),
      (
        'completa no envía',
        estadoJson('verificada', nivelOtorgado: 'completa'),
        null,
      ),
      (
        'rechazada repite su nivel',
        estadoJson('no_verificada', nivel: 'basica'),
        NivelDeVerificacion.basica,
      ),
      (
        'nueva empieza en básica',
        estadoJson('sin_verificar'),
        NivelDeVerificacion.basica,
      ),
    ]) {
      test('CA_018_10 nivel por enviar: $nombre', () {
        expect(verificacionDelContrato(cuerpo).nivelPorEnviar, esperado);
      });
    }
  });
}
