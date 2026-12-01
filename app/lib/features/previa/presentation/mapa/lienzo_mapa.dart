import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:app/core/tema/colores_mapa.dart';
import 'package:app/features/previa/domain/vista_mapa.dart';
import 'package:flutter/material.dart';

/// Pinta el mundo de la maqueta (dibujo ilustrativo con dos barrios, parques,
/// río y avenidas, sin nombres de lugares) aplicando la [vista] actual. Se vuelve a pintar solo
/// cuando cambia la vista.
///
/// El mundo se dibuja una sola vez en una imagen vectorial (`Picture`) por
/// paleta; cada cuadro solo la traslada y la escala.
class LienzoMapa extends CustomPainter {
  LienzoMapa({required this.vista, required this.paleta})
    : super(repaint: vista);

  final ValueNotifier<VistaMapa?> vista;
  final PaletaMapa paleta;

  static final _cache = <PaletaMapa, ui.Picture>{};

  @override
  void paint(Canvas canvas, Size size) {
    final v = vista.value;
    if (v == null) return;
    canvas
      ..clipRect(Offset.zero & size)
      ..save()
      ..translate(v.x, v.y)
      ..scale(v.k)
      ..drawPicture(_cache.putIfAbsent(paleta, () => _dibujarMundo(paleta)))
      ..restore();
  }

  @override
  bool shouldRepaint(LienzoMapa anterior) => anterior.paleta != paleta;
}

/// Número pseudoaleatorio estable (`mrnd` de la maqueta): el mapa se ve igual
/// en cada arranque.
double _mrnd(num i) {
  final x = math.sin(i * 127.1 + 311.7) * 43758.5453;
  return x - x.floorToDouble();
}

ui.Picture _dibujarMundo(PaletaMapa p) {
  final grabador = ui.PictureRecorder();
  final c =
      Canvas(
        grabador,
        const Rect.fromLTWH(0, 0, VistaMapa.ancho, VistaMapa.alto),
      )..drawRect(
        const Rect.fromLTWH(0, 0, VistaMapa.ancho, VistaMapa.alto),
        Paint()..color = p.fondo,
      );

  // Dos barrios con cuadrícula distinta: bloques y calles.
  _barrio(
    c,
    p,
    poligono: const [
      Offset(-10, -10),
      Offset(780, -10),
      Offset(520, 1610),
      Offset(-10, 1610),
    ],
    centro: const Offset(380, 800),
    grados: -11,
    cw: 76,
    ch: 84,
    semilla: 1,
  );
  _barrio(
    c,
    p,
    poligono: const [
      Offset(780, -10),
      Offset(1210, -10),
      Offset(1210, 1610),
      Offset(520, 1610),
    ],
    centro: const Offset(900, 800),
    grados: 16,
    cw: 88,
    ch: 72,
    semilla: 2,
  );

  // Parques.
  final relleno = Paint()..color = p.parque;
  final borde = Paint()
    ..color = p.parqueBorde
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3;
  for (final r in [
    RRect.fromLTRBR(150, 260, 340, 400, const Radius.circular(26)),
    RRect.fromLTRBR(760, 880, 930, 1010, const Radius.circular(24)),
    RRect.fromLTRBR(428, 880, 622, 1014, const Radius.circular(22)),
  ]) {
    c
      ..drawRRect(r, relleno)
      ..drawRRect(r, borde);
  }
  final sendero = Paint()
    ..color = p.parqueSendero
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4;
  c
    ..drawLine(const Offset(165, 330), const Offset(325, 330), sendero)
    ..drawLine(const Offset(245, 275), const Offset(245, 385), sendero)
    ..drawLine(const Offset(780, 945), const Offset(910, 945), sendero)
    ..drawLine(const Offset(845, 895), const Offset(845, 995), sendero)
    ..drawLine(const Offset(445, 940), const Offset(605, 940), sendero);

  // Río con orillas.
  final rio = Path()
    ..moveTo(-60, 1230)
    ..cubicTo(240, 1140, 420, 1310, 650, 1220)
    ..cubicTo(880, 1130, 1010, 1090, 1270, 1170);
  c
    ..drawPath(rio, _trazo(p.rio, 44))
    ..drawPath(rio, _trazo(p.rioBorde, 28));

  // Avenidas (pasan por encima del río: son puentes).
  final avenidas = <_Avenida>[
    _Avenida(
      Path()
        ..moveTo(-60, 430)
        ..cubicTo(300, 360, 700, 560, 1260, 470),
      22,
    ),
    _Avenida(
      Path()
        ..moveTo(300, -60)
        ..cubicTo(350, 400, 250, 900, 370, 1660),
      19,
    ),
    _Avenida(
      Path()
        ..moveTo(900, -60)
        ..cubicTo(830, 500, 960, 1000, 880, 1660),
      19,
    ),
    _Avenida(
      Path()
        ..moveTo(-60, 930)
        ..cubicTo(400, 850, 800, 990, 1260, 890),
      17,
    ),
    _Avenida(
      Path()
        ..moveTo(1260, 130)
        ..cubicTo(1010, 410, 700, 560, 520, 770),
      17,
    ),
  ];
  for (final a in avenidas) {
    c.drawPath(a.trazo, _trazo(p.avenidaBorde, a.ancho + 5));
  }
  for (final a in avenidas) {
    c.drawPath(a.trazo, _trazo(p.avenida, a.ancho));
  }

  return grabador.endRecording();
}

Paint _trazo(Color color, double ancho) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = ancho
  ..strokeCap = StrokeCap.round;

void _barrio(
  Canvas c,
  PaletaMapa p, {
  required List<Offset> poligono,
  required Offset centro,
  required double grados,
  required double cw,
  required double ch,
  required int semilla,
}) {
  c
    ..save()
    ..clipPath(Path()..addPolygon(poligono, true))
    ..translate(centro.dx, centro.dy)
    ..rotate(grados * math.pi / 180)
    ..translate(-centro.dx, -centro.dy);
  final calles = Path();
  for (var gx = -300.0; gx < 1500; gx += cw) {
    for (var gy = -300.0; gy < 1900; gy += ch) {
      final r = _mrnd(gx * 7 + gy * 13 + semilla * 101);
      final color = r < .06
          ? p.bloques[0]
          : r < .45
          ? p.bloques[1]
          : r < .8
          ? p.bloques[2]
          : p.bloques[3];
      c.drawRRect(
        RRect.fromLTRBR(
          gx + 6,
          gy + 6,
          gx + cw - 6,
          gy + ch - 6,
          const Radius.circular(3),
        ),
        Paint()..color = color,
      );
    }
    calles
      ..moveTo(gx, -300)
      ..lineTo(gx, 1900);
  }
  for (var gy = -300.0; gy < 1900; gy += ch) {
    calles
      ..moveTo(-300, gy)
      ..lineTo(1500, gy);
  }
  c
    ..drawPath(
      calles,
      Paint()
        ..color = p.calleBorde
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12,
    )
    ..drawPath(
      calles,
      Paint()
        ..color = p.calle
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8,
    )
    ..restore();
}

class _Avenida {
  const _Avenida(this.trazo, this.ancho);

  final Path trazo;
  final double ancho;
}
