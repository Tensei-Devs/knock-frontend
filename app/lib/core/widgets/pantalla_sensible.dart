import 'package:app/core/plataforma/ventana_segura.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Envuelve una pantalla (o la parte de una pantalla) de la lista de la spec
/// 048, §7: mientras está montada, la ventana queda marcada como segura y no
/// admite capturas ni grabaciones. Al quitarse (regresar, gesto de regresar,
/// cambiar de paso o cerrar sesión) avisa al contador compartido, que desmarca
/// la ventana cuando ya no queda ninguna pantalla sensible.
class PantallaSensible extends ConsumerStatefulWidget {
  const PantallaSensible({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PantallaSensible> createState() => _PantallaSensibleState();
}

class _PantallaSensibleState extends ConsumerState<PantallaSensible> {
  late final ContadorDeVentanaSegura _contador;

  @override
  void initState() {
    super.initState();
    _contador = ref.read(contadorDeVentanaSeguraProvider)..entrar();
  }

  @override
  void dispose() {
    _contador.salir();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
