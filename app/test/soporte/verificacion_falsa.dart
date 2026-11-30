// Spec 018: dobles y datos **sintéticos** (nunca un documento ni una CURP de
// una persona real).
import 'dart:async';
import 'dart:io';

import 'package:app/core/config/envio_de_verificacion.dart';
import 'package:app/features/verificacion/verificacion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image/image.dart' as img;

import 'api_falsa.dart';

/// CURP genérica y ficticia, con el formato válido.
const curpFicticia = 'XEXX010101HNEXXXA4';

/// Parte del enlace falso que no debe aparecer en ningún registro ni pantalla.
const firmaFicticia = 'firma-ficticia';

/// Un patrón de cuadros: nítido y con brillo medio.
img.Image imagenSintetica({
  int ancho = 800,
  int alto = 520,
  int claro = 180,
  int oscuro = 70,
}) {
  final imagen = img.Image(width: ancho, height: alto);
  for (final p in imagen) {
    final v = ((p.x ~/ 8) + (p.y ~/ 8)).isEven ? claro : oscuro;
    p.setRgb(v, v, v);
  }
  return imagen;
}

Uint8List jpegSintetico({
  int ancho = 800,
  int alto = 520,
  int claro = 180,
  int oscuro = 70,
}) => img.encodeJpg(
  imagenSintetica(ancho: ancho, alto: alto, claro: claro, oscuro: oscuro),
);

FotoDeVerificacion fotoSintetica(TipoDeFoto tipo) =>
    FotoDeVerificacion(tipo: tipo, bytes: jpegSintetico(ancho: 64, alto: 48));

Map<String, Object?> estadoJson(
  String estado, {
  String? motivo,
  List<String> consejos = const [],
  String? nivel,
  String? nivelOtorgado,
  Map<String, String> fotos = const {},
  bool puedeReintentar = true,
}) => {
  'estado': estado,
  'nivel': nivel,
  'motivo': motivo,
  'consejos': consejos,
  'nivelOtorgado': nivelOtorgado,
  'fotos': [
    for (final f in fotos.entries) {'tipo': f.key, 'estado': f.value},
  ],
  'enviadoEn': estado == 'en_revision' ? '2026-11-20T18:00:00Z' : null,
  'puedeReintentar': puedeReintentar,
};

Map<String, Object?> creadaJson({
  String id = 'v-1',
  List<String> tipos = const ['ine_frente', 'selfie'],
  String esquema = 'https',
}) => {
  'id': id,
  'estado': 'en_captura',
  'nivel': 'basica',
  'fotos': [
    for (final tipo in tipos)
      {
        'tipo': tipo,
        'estado': 'pendiente',
        'urlSubida': '$esquema://almacen.knock.test/$tipo?sig=$firmaFicticia',
        'venceEn': '2026-11-28T10:05:00Z',
        'encabezados': {'x-ms-blob-type': 'BlockBlob'},
      },
  ],
  'capturaVenceEn': '2026-11-29T10:00:00Z',
};

http.Response conflicto(String codigo, {int estado = 409}) =>
    jsonOk({'code': codigo}, estado: estado);

/// API falsa del camino feliz; [antes] puede responder otra cosa.
ApiFalsa apiDeEnvio([http.Response? Function(PeticionApi p)? antes]) {
  var creadas = 0;
  return ApiFalsa((p) {
    final propia = antes?.call(p);
    if (propia != null) return propia;
    if (p.metodo == 'GET') return jsonOk(estadoJson('sin_verificar'));
    if (p.ruta == 'me/verificacion') {
      creadas++;
      final cuerpo = p.json;
      return jsonOk(
        creadaJson(
          id: 'v-$creadas',
          tipos: [
            'ine_frente',
            if (cuerpo['nivel'] == 'completa') 'ine_reverso',
            'selfie',
          ],
        ),
        estado: 201,
      );
    }
    if (p.ruta.endsWith('/enviar')) {
      return jsonOk({
        'id': 'v-1',
        'estado': 'en_revision',
        'enviadoEn': '2026-11-28T10:00:00Z',
        'expiraEn': '2026-12-05T10:00:00Z',
      });
    }
    final partes = p.ruta.split('/');
    return jsonOk({'tipo': partes[partes.length - 2], 'estado': 'cifrada'});
  });
}

/// Doble de la subida.
class SubidaFalsa implements SubidaDeVerificacion {
  final subidas = <TipoDeFoto>[];

  /// Fallos que se lanzan, en orden, antes de aceptar una subida.
  final fallos = <Exception>[];

  @override
  Future<void> subir(Subida destino, FotoDeVerificacion foto) async {
    if (fallos.isNotEmpty) throw fallos.removeAt(0);
    subidas.add(destino.tipo);
  }
}

/// Doble de la cámara.
class FotosFalsas implements FotosDeVerificacion {
  final pedidas = <TipoDeFoto>[];
  final resultados = <ResultadoDeCaptura>[];
  Completer<void>? espera;
  int borrados = 0;

  @override
  Future<ResultadoDeCaptura> tomar(TipoDeFoto tipo) async {
    pedidas.add(tipo);
    await espera?.future;
    return resultados.isEmpty
        ? FotoTomada(fotoSintetica(tipo))
        : resultados.removeAt(0);
  }

  @override
  Future<void> borrarTodas() async => borrados++;
}

/// Contenedor con el envío encendido y sus dobles. Mantiene vivo el
/// controlador del envío, como lo hace la pantalla.
({ProviderContainer c, SubidaFalsa subida, FotosFalsas fotos}) montarEnvio(
  ApiFalsa api,
) {
  final subida = SubidaFalsa();
  final fotos = FotosFalsas();
  final c = contenedorConApi(
    api,
    extra: [
      envioDeVerificacionActivoProvider.overrideWithValue(true),
      subidaDeVerificacionProvider.overrideWithValue(subida),
      fotosDeVerificacionProvider.overrideWithValue(fotos),
    ],
  );
  c.listen(envioDeVerificacionControllerProvider, (_, _) {});
  return (c: c, subida: subida, fotos: fotos);
}

/// Marca la casilla, valida la CURP ficticia y continúa.
void consentir(
  ProviderContainer c, [
  NivelDeVerificacion nivel = NivelDeVerificacion.basica,
]) {
  final escucha = c.listen(consentimientoControllerProvider, (_, _) {});
  final consentimiento = c.read(consentimientoControllerProvider.notifier)
    ..marcar(aceptado: true);
  final datos = consentimiento.validar(curpFicticia)!;
  c
      .read(envioDeVerificacionControllerProvider.notifier)
      .continuar(nivel, datos.consentimiento, datos.curp);
  escucha.close();
}

/// Toma todas las fotos que falten.
Future<void> tomarTodas(ProviderContainer c) async {
  while (c.read(envioDeVerificacionControllerProvider).paso ==
      PasoDeEnvio.captura) {
    await c.read(envioDeVerificacionControllerProvider.notifier).tomarFoto();
  }
}

/// Una carpeta temporal que hace de caché de la cámara.
Directory carpetaDeCamara() =>
    Directory.systemTemp.createTempSync('knock_verificacion_');
