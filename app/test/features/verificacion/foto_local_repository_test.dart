// Spec 018: la copia temporal de la cámara, la re-codificación y los topes.
// Solo imágenes sintéticas.
import 'dart:convert';
import 'dart:io';

import 'package:app/features/verificacion/data/foto_local_repository.dart';
import 'package:app/features/verificacion/data/preparar_foto.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../soporte/verificacion_falsa.dart';

late Directory _carpeta;

String _temporal(List<int> bytes) {
  final archivo = File('${_carpeta.path}/captura.jpg')..writeAsBytesSync(bytes);
  return archivo.path;
}

/// Un JPEG válido rellenado hasta [bytes].
Uint8List _jpegDe(int bytes) {
  final jpeg = jpegSintetico();
  return Uint8List(bytes)..setAll(0, jpeg);
}

void main() {
  setUp(() => _carpeta = carpetaDeCamara());
  tearDown(() => _carpeta.deleteSync(recursive: true));

  test(
    'CA_018_16 la copia temporal se borra tanto si la foto sirve como si no',
    () async {
      for (final bytes in [
        jpegSintetico(),
        jpegSintetico(claro: 128, oscuro: 128),
        utf8.encode('no es una imagen'),
      ]) {
        final repositorio = FotoLocalRepository(
          camara: (_) async => _temporal(bytes),
        );
        await repositorio.tomar(TipoDeFoto.ineFrente);
        expect(_carpeta.listSync(), isEmpty);
      }
    },
  );

  test('CA_018_16 la copia ya no existe mientras se procesa la foto', () async {
    var quedaban = -1;
    final repositorio = FotoLocalRepository(
      camara: (_) async => _temporal(jpegSintetico()),
      preparar: (bytes, tipo) async {
        quedaban = _carpeta.listSync().length;
        return const CapturaCancelada();
      },
    );
    await repositorio.tomar(TipoDeFoto.selfie);
    expect(quedaban, 0);
  });

  test('CA_018_16 un error al procesar también borra la copia', () async {
    final repositorio = FotoLocalRepository(
      camara: (_) async => _temporal(jpegSintetico()),
      preparar: (bytes, tipo) async => throw StateError('falla'),
    );
    await expectLater(repositorio.tomar(TipoDeFoto.selfie), throwsStateError);
    expect(_carpeta.listSync(), isEmpty);
  });

  test('CA_018_19 borrarTodas no deja nada', () async {
    final repositorio = FotoLocalRepository(
      camara: (_) async => _temporal(jpegSintetico()),
    );
    await repositorio.tomar(TipoDeFoto.selfie);
    await repositorio.borrarTodas();
    expect(_carpeta.listSync(), isEmpty);
  });

  test('CA_018_03 cancelar la cámara y no tener cámara', () async {
    expect(
      await FotoLocalRepository(camara: (_) async => null)
          .tomar(TipoDeFoto.selfie),
      isA<CapturaCancelada>(),
    );
    expect(
      await FotoLocalRepository(
        camara: (_) async =>
            throw PlatformException(code: 'no_available_camera'),
      ).tomar(TipoDeFoto.selfie),
      isA<SinCamara>(),
    );
  });

  test('CA_018_18 la foto que se sube no conserva EXIF', () {
    final original = imagenSintetica();
    original.exif.imageIfd.make = 'Telefono Ficticio';
    original.exif.imageIfd.model = 'Modelo Ficticio';
    original.exif.exifIfd['DateTimeOriginal'] = img.IfdValueAscii(
      '2026:11:28 10:00:00',
    );
    original.exif.gpsIfd[2] = img.IfdValueRational(20, 1);
    final entrada = img.encodeJpg(original);
    expect(img.decodeJpg(entrada)!.exif.isEmpty, isFalse);

    final salida = prepararFotoDeVerificacion(entrada, TipoDeFoto.ineFrente);

    final bytes = (salida as FotoTomada).foto.bytes;
    final leida = img.decodeJpg(bytes)!;
    expect(leida.exif.isEmpty, isTrue);
    expect(leida.exif.gpsIfd.isEmpty, isTrue);
    expect(latin1.decode(bytes), isNot(contains('Ficticio')));
    expect(latin1.decode(bytes), isNot(contains('Exif')));
  });

  test('CA_018_18 un PNG sale como JPEG y reducido', () {
    final png = img.encodePng(imagenSintetica(ancho: 3000, alto: 2000));
    final salida = prepararFotoDeVerificacion(png, TipoDeFoto.selfie);
    final leida = img.decodeJpg((salida as FotoTomada).foto.bytes)!;
    expect((leida.width, leida.height), (maximoLadoDeSubida, 1365));
  });

  test(
    'CA_018_21 8 MB exactos pasan y un byte más se rechaza sin decodificar',
    () async {
      expect(
        prepararFotoDeVerificacion(
          _jpegDe(maximoBytesDeFoto),
          TipoDeFoto.selfie,
        ),
        isA<FotoTomada>(),
      );
      var procesadas = 0;
      final repositorio = FotoLocalRepository(
        camara: (_) async => _temporal(_jpegDe(maximoBytesDeFoto + 1)),
        preparar: (bytes, tipo) async {
          procesadas++;
          return const CapturaCancelada();
        },
      );
      final resultado = await repositorio.tomar(TipoDeFoto.selfie);
      expect((resultado as FotoNoAceptada).codigo, CodigoDeRevision.ilegible);
      expect(procesadas, 0);
      expect(_carpeta.listSync(), isEmpty);
    },
  );

  test('CA_018_21 solo JPEG o PNG, por el contenido', () {
    for (final bytes in [
      img.encodeGif(imagenSintetica()),
      img.encodeBmp(imagenSintetica()),
      Uint8List.fromList(utf8.encode('%PDF-1.7')),
      Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00]),
      Uint8List(0),
    ]) {
      final r = prepararFotoDeVerificacion(bytes, TipoDeFoto.selfie);
      expect((r as FotoNoAceptada).codigo, CodigoDeRevision.ilegible);
    }
  });
}
