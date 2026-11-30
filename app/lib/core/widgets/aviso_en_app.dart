import 'package:flutter/material.dart';

/// Aviso dentro de la app (spec 024, §7): dura 6 s, se puede cerrar y se
/// anuncia como una frase seguida de la acción.
SnackBar avisoEnApp({
  required String titulo,
  required String cuerpo,
  required String accion,
  required VoidCallback alVer,
}) => SnackBar(
  duration: const Duration(seconds: 6),
  persist: false,
  showCloseIcon: true,
  content: Semantics(
    liveRegion: true,
    container: true,
    label: '$titulo. $cuerpo',
    excludeSemantics: true,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(titulo), Text(cuerpo)],
    ),
  ),
  action: SnackBarAction(label: accion, onPressed: alVer),
);
