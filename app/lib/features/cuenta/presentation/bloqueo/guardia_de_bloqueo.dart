import 'package:app/core/sesion/bloqueo_local.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/cuenta/presentation/bloqueo/pantalla_de_bloqueo.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Va por encima del router (`MaterialApp.router(builder:)`): con el bloqueo
/// local puesto y una sesión abierta no construye el contenido, así ninguna
/// pantalla se pinta, ni se abre un enlace o un aviso, ni se llama a `leido`
/// de una conversación hasta desbloquear (spec 048, CA-09). También vigila el
/// tiempo en segundo plano (D-02).
class GuardiaDeBloqueo extends ConsumerStatefulWidget {
  const GuardiaDeBloqueo({required this.child, super.key, this.reloj});

  final Widget child;

  /// Para las pruebas.
  final DateTime Function()? reloj;

  @override
  ConsumerState<GuardiaDeBloqueo> createState() => _GuardiaDeBloqueoState();
}

class _GuardiaDeBloqueoState extends ConsumerState<GuardiaDeBloqueo>
    with WidgetsBindingObserver {
  DateTime? _salio;

  DateTime _ahora() => (widget.reloj ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    if (estado == AppLifecycleState.paused ||
        estado == AppLifecycleState.hidden) {
      _salio ??= _ahora();
    } else if (estado == AppLifecycleState.resumed) {
      final salio = _salio;
      _salio = null;
      if (salio != null) {
        ref
            .read(bloqueoLocalProvider.notifier)
            .alVolver(_ahora().difference(salio));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloqueado = ref.watch(bloqueoLocalProvider).bloqueado;
    final conSesion = ref.watch(sesionIniciadaProvider);
    return bloqueado && conSesion ? const PantallaDeBloqueo() : widget.child;
  }
}
