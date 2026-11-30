import 'dart:isolate';
import 'dart:typed_data';

import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/revision_foto.dart';
import 'package:image/image.dart' as img;

/// Tope del archivo antes de decodificarlo y de lo que se sube (R-17).
const int maximoBytesDeFoto = 8 * 1024 * 1024;

/// Tope de píxeles para no decodificar una imagen enorme.
const int maximoPixelesDeFoto = 50 * 1000 * 1000;

/// Parámetros de la copia que se sube; pueden afectar el OCR del servidor y
/// están sin calibrar (spec 018, §13).
const int maximoLadoDeSubida = 2048;
const int calidadDeSubida = 90;

/// Lado mayor de la copia en la que se miden brillo y nitidez, para que los
/// umbrales no dependan de la resolución de la cámara.
const int ladoDeMedicion = 1000;

/// Brillo desde el que un píxel cuenta como quemado por un reflejo.
const int _brilloSaturado = 250;

bool _empiezaCon(Uint8List bytes, List<int> firma) =>
    bytes.length >= firma.length &&
    Iterable<int>.generate(firma.length).every((i) => bytes[i] == firma[i]);

img.Decoder? _decodificador(Uint8List bytes) {
  if (_empiezaCon(bytes, const [0xFF, 0xD8, 0xFF])) return img.JpegDecoder();
  const png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
  return _empiezaCon(bytes, png) ? img.PngDecoder() : null;
}

/// Solo JPEG o PNG de 8 MB o menos, comprobado **antes** de decodificar.
img.Image? _decodificar(Uint8List bytes) {
  if (bytes.length > maximoBytesDeFoto) return null;
  final decodificador = _decodificador(bytes);
  if (decodificador == null) return null;
  try {
    final info = decodificador.startDecode(bytes);
    if (info == null || info.width * info.height > maximoPixelesDeFoto) {
      return null;
    }
    final imagen = decodificador.decode(bytes);
    return imagen == null ? null : img.bakeOrientation(imagen);
  } on Object {
    return null;
  }
}

img.Image _reducir(img.Image imagen, int lado) {
  if (imagen.width <= lado && imagen.height <= lado) return imagen;
  final horizontal = imagen.width >= imagen.height;
  return img.copyResize(
    imagen,
    width: horizontal ? lado : null,
    height: horizontal ? null : lado,
    interpolation: img.Interpolation.average,
  );
}

Uint8List _grises(img.Image imagen) {
  final grises = Uint8List(imagen.width * imagen.height);
  var i = 0;
  for (final p in imagen) {
    grises[i++] = img
        .getLuminanceRgb(
          p.rNormalized * 255,
          p.gNormalized * 255,
          p.bNormalized * 255,
        )
        .round();
  }
  return grises;
}

/// Varianza del laplaciano: baja cuando la foto está borrosa.
double _varianzaLaplaciana(Uint8List g, int ancho, int alto) {
  var suma = 0.0;
  var cuadrados = 0.0;
  var n = 0;
  for (var y = 1; y < alto - 1; y++) {
    for (var i = y * ancho + 1; i < (y + 1) * ancho - 1; i++) {
      final v = g[i - 1] + g[i + 1] + g[i - ancho] + g[i + ancho] - 4 * g[i];
      suma += v;
      cuadrados += v * v;
      n++;
    }
  }
  if (n == 0) return 0;
  final media = suma / n;
  return cuadrados / n - media * media;
}

/// Mide la foto ya orientada.
MedidasDeFoto medirFoto(img.Image imagen) {
  final copia = _reducir(imagen, ladoDeMedicion);
  final grises = _grises(copia);
  var suma = 0;
  var saturados = 0;
  for (final v in grises) {
    suma += v;
    if (v >= _brilloSaturado) saturados++;
  }
  return MedidasDeFoto(
    ancho: imagen.width,
    alto: imagen.height,
    brilloMedio: suma / grises.length,
    fraccionSaturada: saturados / grises.length,
    varianzaLaplaciana: _varianzaLaplaciana(grises, copia.width, copia.height),
  );
}

/// Valida, revisa la calidad y vuelve a codificar **sin metadatos** (CA-03,
/// CA-18 y CA-21).
ResultadoDeCaptura prepararFotoDeVerificacion(
  Uint8List bytes,
  TipoDeFoto tipo,
) {
  final imagen = _decodificar(bytes);
  if (imagen == null) return const FotoNoAceptada(CodigoDeRevision.ilegible);
  final codigo = RevisionFoto.evaluar(
    medirFoto(imagen),
    esIne: tipo.esIne,
  ).codigo;
  if (codigo != null) return FotoNoAceptada(codigo);
  final copia = _reducir(imagen, maximoLadoDeSubida)
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  final salida = img.encodeJpg(copia, quality: calidadDeSubida);
  return salida.length > maximoBytesDeFoto
      ? const FotoNoAceptada(CodigoDeRevision.ilegible)
      : FotoTomada(FotoDeVerificacion(tipo: tipo, bytes: salida));
}

/// [prepararFotoDeVerificacion] en otro isolate, para no congelar la pantalla.
Future<ResultadoDeCaptura> prepararFotoDeVerificacionAparte(
  Uint8List bytes,
  TipoDeFoto tipo,
) => Isolate.run(() => prepararFotoDeVerificacion(bytes, tipo));
