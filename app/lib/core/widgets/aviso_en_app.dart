import 'package:flutter/material.dart';

/// Aviso dentro de la app (spec 024, §7): dura 6 s, se puede cerrar y se
/// anuncia como una frase seguida de la acción. Con el aspecto del `.toast`
/// de la maqueta (campana, título en negritas, esquinas redondeadas) pero con
/// los colores del tema y fijo abajo, para que el texto al 200 % no se corte
/// (CA-024-17) ni haya colores sueltos (R-05).
SnackBar avisoEnApp({
  required String titulo,
  required String cuerpo,
  required String accion,
  required VoidCallback alVer,
}) => SnackBar(
  duration: const Duration(seconds: 6),
  persist: false,
  showCloseIcon: true,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  content: Semantics(
    liveRegion: true,
    container: true,
    label: '$titulo. $cuerpo',
    excludeSemantics: true,
    child: Builder(
      builder: (context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            // El color del texto del aviso, que el tema ya hace contrastar.
            color: DefaultTextStyle.of(context).style.color,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(cuerpo),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
  action: SnackBarAction(label: accion, onPressed: alVer),
);
