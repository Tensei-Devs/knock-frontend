import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Vuelve a pedir lo que un aviso afecta. La raíz de composición lo sustituye
/// con los proveedores de cada función; por omisión no hace nada.
final refrescoPorAvisoProvider = Provider<void Function(CargaAviso)>(
  (ref) => (_) {},
);
