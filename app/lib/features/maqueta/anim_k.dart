import 'dart:async';
import 'dart:io' show Platform;

import 'package:app/features/maqueta/ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Capa de animaciones y microinteracciones de la maqueta. Todo es aditivo y
/// respeta «reducir movimiento» del sistema (`MediaQuery.disableAnimations`).

/// Bajo `flutter test` no hay animaciones infinitas (rompen `pumpAndSettle`).
final bool _enPruebas = Platform.environment['FLUTTER_TEST'] == 'true';

/// Solo para pruebas (spec 045, CA-07): deja de dar por «sin movimiento» todo
/// lo que corre bajo `flutter test`, para comprobar que se respeta el ajuste
/// del sistema.
@visibleForTesting
bool ignorarEntornoDePruebas = false;

bool sinMovimiento(BuildContext c) =>
    (_enPruebas && !ignorarEntornoDePruebas) ||
    (MediaQuery.maybeOf(c)?.disableAnimations ?? false);

// ---------------------------------------------------------------- háptica
void hapticoLigero() =>
    unawaited(HapticFeedback.lightImpact().catchError((Object _) {}));
void hapticoExito() =>
    unawaited(HapticFeedback.mediumImpact().catchError((Object _) {}));
void hapticoSeleccion() =>
    unawaited(HapticFeedback.selectionClick().catchError((Object _) {}));

// ---------------------------------------------------------------- pulsación
/// Escala suave al tocar. No intercepta los gestos del hijo.
class Pulsa extends StatefulWidget {
  const Pulsa({
    super.key,
    required this.child,
    this.activo = true,
    this.escala = 0.97,
  });
  final Widget child;
  final bool activo;
  final double escala;
  @override
  State<Pulsa> createState() => _PulsaState();
}

class _PulsaState extends State<Pulsa> {
  bool _abajo = false;
  void _set(bool v) {
    if (_abajo != v && mounted) setState(() => _abajo = v);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.activo || sinMovimiento(context)) return widget.child;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _abajo ? widget.escala : 1,
        duration: Duration(milliseconds: _abajo ? 80 : 160),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

// ---------------------------------------------------------------- entrada escalonada
/// Aparece con fade y un deslizamiento corto; [i] escalona (máx. 8 pasos).
class Aparece extends StatefulWidget {
  const Aparece({super.key, required this.child, this.i = 0});
  final Widget child;
  final int i;
  @override
  State<Aparece> createState() => _ApareceState();
}

class _ApareceState extends State<Aparece> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 360),
  );
  Timer? _t;
  bool _inicio = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_inicio) return;
    _inicio = true;
    if (sinMovimiento(context)) {
      _c.value = 1;
      return;
    }
    final d = 45 * (widget.i > 8 ? 8 : widget.i);
    if (d == 0) {
      unawaited(_c.forward());
    } else {
      _t = Timer(Duration(milliseconds: d), () {
        if (mounted) unawaited(_c.forward());
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: AnimatedBuilder(
        animation: a,
        builder: (c, ch) => Transform.translate(
          offset: Offset(0, 14 * (1 - a.value)),
          child: ch,
        ),
        child: widget.child,
      ),
    );
  }
}

/// Aplica [Aparece] escalonado a cada elemento de una lista de widgets.
List<Widget> escalona(List<Widget> l) => [
  for (var i = 0; i < l.length; i++) Aparece(i: i, child: l[i]),
];

// ---------------------------------------------------------------- transición de página
/// Duración de la entrada de una pantalla en la maqueta (`.scr`,
/// `@keyframes in`: 0.18 s ease-out).
const duracionEntradaK = Duration(milliseconds: 180);

/// Desplazamiento inicial de la entrada (`translateX(10px)`).
const _desplazamientoEntrada = 10.0;

/// Opacidad inicial de la entrada (`opacity: .4`).
const _opacidadEntrada = 0.4;

/// Dibuja el `@keyframes in` de la maqueta para un avance [t] de 0 a 1.
/// Siempre devuelve el mismo árbol (aunque [t] sea 1) para que el hijo no
/// pierda su estado al terminar la animación.
Widget _entrada(double t, Widget child) => _capa(
  opacidad: _opacidadEntrada + (1 - _opacidadEntrada) * t,
  dx: _desplazamientoEntrada * (1 - t),
  child: child,
);

Widget _capa({
  required double opacidad,
  required double dx,
  required Widget child,
}) => Opacity(
  opacity: opacidad,
  child: Transform.translate(offset: Offset(dx, 0), child: child),
);

/// Transición de página de la maqueta: la pantalla nueva entra con
/// `@keyframes in` (de 0.4 a 1 de opacidad y 10 px a la derecha, 0.18 s); al
/// volver, la de abajo hace la misma entrada y la de arriba se desvanece.
class TransicionKnock extends PageTransitionsBuilder {
  const TransicionKnock();

  /// La ruta dura lo de siempre; la entrada ocupa sus primeros 0.18 s.
  static const _tramo = Interval(0, 0.6, curve: Curves.easeOut);

  @override
  Widget buildTransitions<R>(
    PageRoute<R> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (sinMovimiento(context)) return child;
    return AnimatedBuilder(
      animation: Listenable.merge([animation, secondaryAnimation]),
      child: child,
      builder: (context, child) {
        // Esta pantalla se va (se cierra): solo se desvanece.
        if (animation.status == AnimationStatus.reverse) {
          return _capa(opacidad: animation.value, dx: 0, child: child!);
        }
        // Otra pantalla entra encima: esta se aparta para que la nueva no se
        // vea encimada sobre la anterior (en la maqueta la reemplaza).
        if (secondaryAnimation.status == AnimationStatus.forward) {
          return _capa(
            opacidad: 1 - _tramo.transform(secondaryAnimation.value),
            dx: 0,
            child: child!,
          );
        }
        // La de encima se cierra y esta vuelve a verse: entra como en la
        // maqueta, que vuelve a pintar la pantalla anterior con `in`.
        if (secondaryAnimation.status == AnimationStatus.reverse) {
          return _entrada(
            _tramo.transform(1 - secondaryAnimation.value),
            child!,
          );
        }
        return _entrada(_tramo.transform(animation.value), child!);
      },
    );
  }
}

/// Vuelve a correr [c] desde el principio si el valor cambió y hay movimiento.
void _repetirSiCambia(
  BuildContext context,
  AnimationController c,
  Object? antes,
  Object? ahora,
) {
  if (antes != ahora && !sinMovimiento(context)) unawaited(c.forward(from: 0));
}

/// Repite la entrada de pantalla de la maqueta cada vez que cambia [clave]
/// (por ejemplo, al cambiar de pestaña). Sin movimiento no se anima.
class EntradaK extends StatefulWidget {
  const EntradaK({super.key, required this.clave, required this.child});
  final Object clave;
  final Widget child;
  @override
  State<EntradaK> createState() => _EntradaKState();
}

class _EntradaKState extends State<EntradaK>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: duracionEntradaK,
    value: 1,
  );
  late final Animation<double> _a = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );

  @override
  void didUpdateWidget(EntradaK viejo) {
    super.didUpdateWidget(viejo);
    _repetirSiCambia(context, _c, viejo.clave, widget.clave);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _a,
    child: widget.child,
    builder: (context, child) =>
        _entrada(sinMovimiento(context) ? 1 : _a.value, child!),
  );
}

/// Aparece con un fundido corto (`@keyframes fade` de la maqueta: el cuerpo
/// de un desplegable, 0.18 s). Sin movimiento: ya visible.
class FundidoK extends StatefulWidget {
  const FundidoK({super.key, required this.child});
  final Widget child;
  @override
  State<FundidoK> createState() => _FundidoKState();
}

class _FundidoKState extends State<FundidoK>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: duracionEntradaK,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.value > 0) return;
    if (sinMovimiento(context)) {
      _c.value = 1;
    } else {
      unawaited(_c.forward());
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _c, child: widget.child);
}

/// Animación de las hojas inferiores de la maqueta (`.sheet`: sube en
/// 0.2 s ease-out). Con «reducir movimiento» la hoja aparece sin animar.
AnimationStyle estiloHojaK(BuildContext context) => sinMovimiento(context)
    ? AnimationStyle.noAnimation
    : const AnimationStyle(
        duration: Duration(milliseconds: 200),
        curve: Curves.easeOut,
        reverseDuration: Duration(milliseconds: 150),
      );

const pageTransitionsKnock = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: TransicionKnock(),
    TargetPlatform.iOS: TransicionKnock(),
    TargetPlatform.fuchsia: TransicionKnock(),
    TargetPlatform.linux: TransicionKnock(),
    TargetPlatform.macOS: TransicionKnock(),
    TargetPlatform.windows: TransicionKnock(),
  },
);

// ---------------------------------------------------------------- shimmer
/// Brillo que recorre a sus hijos (esqueletos). Sin movimiento: tono fijo.
class ShimmerK extends StatefulWidget {
  const ShimmerK({super.key, required this.child});
  final Widget child;
  @override
  State<ShimmerK> createState() => _ShimmerKState();
}

class _ShimmerKState extends State<ShimmerK>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  bool _on = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final quieto = sinMovimiento(context);
    if (quieto && _on) {
      _c.stop();
      _on = false;
    } else if (!quieto && !_on) {
      unawaited(_c.repeat());
      _on = true;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = kc(context);
    final base = k.line;
    final hi = k.dark ? const Color(0xFF4A423B) : const Color(0xFFF8F1E4);
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (c, ch) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (r) {
          final x = -1.0 + 3.0 * _c.value;
          return LinearGradient(
            begin: Alignment(x - 1, -0.3),
            end: Alignment(x, 0.3),
            colors: [base, hi, base],
            stops: const [0.25, 0.5, 0.75],
          ).createShader(r);
        },
        child: ch,
      ),
    );
  }
}

/// Bloque de un esqueleto (el color lo pinta [ShimmerK]).
class BoneK extends StatelessWidget {
  const BoneK({
    super.key,
    this.w,
    this.h = 14,
    this.r = 8,
    this.circle = false,
  });
  final double? w;
  final double h, r;
  final bool circle;
  @override
  Widget build(BuildContext context) => Container(
    width: circle ? h : w,
    height: h,
    decoration: BoxDecoration(
      color: kc(context).line,
      borderRadius: circle ? null : BorderRadius.circular(r),
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
    ),
  );
}

/// Esqueleto de una lista de tarjetas (expertos, actividad, mensajes...).
class EsqueletoLista extends StatelessWidget {
  const EsqueletoLista({super.key, this.n = 4, this.fila = false});
  final int n;

  /// `true`: filas con avatar (mensajes, opiniones). `false`: tarjetas.
  final bool fila;
  @override
  Widget build(BuildContext context) {
    Widget item() => Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          BoneK(h: fila ? 48 : 56, circle: true),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 9,
              children: [
                BoneK(w: 150, h: 16),
                BoneK(h: 12),
                BoneK(w: 90, h: 12),
              ],
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label: tr('Cargando'),
      child: ShimmerK(
        child: Column(
          spacing: 12,
          children: [for (var i = 0; i < n; i++) item()],
        ),
      ),
    );
  }
}

/// Muestra un esqueleto unos instantes la primera vez que se abre [clave] en la
/// sesión y después el contenido. Con movimiento reducido salta el esqueleto.
final _vistas = <String>{};

class CargaInicial extends StatefulWidget {
  const CargaInicial({
    super.key,
    required this.clave,
    required this.esqueleto,
    required this.child,
    this.ms = 520,
  });
  final String clave;
  final Widget esqueleto;
  final Widget child;
  final int ms;
  @override
  State<CargaInicial> createState() => _CargaInicialState();
}

class _CargaInicialState extends State<CargaInicial> {
  bool _listo = false;
  bool _init = false;
  Timer? _t;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    if (_vistas.contains(widget.clave) || sinMovimiento(context)) {
      _listo = true;
    } else {
      _vistas.add(widget.clave);
      _t = Timer(Duration(milliseconds: widget.ms), () {
        if (mounted) setState(() => _listo = true);
      });
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 250),
    child: _listo
        ? KeyedSubtree(key: const ValueKey('c'), child: widget.child)
        : KeyedSubtree(key: const ValueKey('e'), child: widget.esqueleto),
  );
}

// ---------------------------------------------------------------- insignia con pulso
/// Pulso breve cuando cambia [valor] (insignias de la barra inferior).
class PulsoInsignia extends StatefulWidget {
  const PulsoInsignia({super.key, required this.valor, required this.child});
  final int valor;
  final Widget child;
  @override
  State<PulsoInsignia> createState() => _PulsoInsigniaState();
}

class _PulsoInsigniaState extends State<PulsoInsignia>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  bool _primera = true;

  @override
  void initState() {
    super.initState();
    _c.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_primera) {
      _primera = false;
      if (!sinMovimiento(context)) unawaited(_c.forward(from: 0));
    }
  }

  @override
  void didUpdateWidget(PulsoInsignia o) {
    super.didUpdateWidget(o);
    _repetirSiCambia(context, _c, o.valor, widget.valor);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    child: widget.child,
    builder: (c, ch) {
      final t = _c.value;
      final s = t >= 1
          ? 1.0
          : 1 +
                0.5 *
                    (t < .35
                        ? Curves.easeOut.transform(t / .35)
                        : 1 - Curves.easeInOut.transform((t - .35) / .65));
      return Transform.scale(scale: s, child: ch);
    },
  );
}

/// Esqueleto de Reputación: tarjeta de nivel, estadísticas y opiniones.
class EsqueletoReputacion extends StatelessWidget {
  const EsqueletoReputacion({super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: tr('Cargando'),
    child: const ShimmerK(
      child: Column(
        spacing: 18,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BoneK(h: 130, r: 22),
          Row(
            spacing: 8,
            children: [
              Expanded(child: BoneK(h: 62, r: 14)),
              Expanded(child: BoneK(h: 62, r: 14)),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(child: BoneK(h: 62, r: 14)),
              Expanded(child: BoneK(h: 62, r: 14)),
            ],
          ),
          EsqueletoLista(n: 2, fila: true),
        ],
      ),
    ),
  );
}
