import 'dart:async';

import 'package:app/features/asistente/asistente.dart'
    show BorradorCotizacionIa;
import 'package:app/features/maqueta/ui.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Qué hacer con un texto de IA cuando el campo ya tiene algo escrito
/// (spec 042, USO-01).
enum UsoDeTexto { reemplazar, agregar }

/// El texto del campo con [nuevo], sin pasar de [maximo] caracteres. Con
/// [agregar] va al final, en otra línea; si no cabe todo se recorta el final
/// del texto de IA, nunca lo que la persona ya escribió.
String combinarTextoDeIa({
  required String actual,
  required String nuevo,
  required UsoDeTexto uso,
  required int maximo,
}) {
  final base = actual.trimRight();
  final texto = uso == UsoDeTexto.agregar && base.isNotEmpty
      ? '$base\n${nuevo.trim()}'
      : nuevo.trim();
  return texto.length <= maximo ? texto : texto.substring(0, maximo);
}

/// Pregunta si el texto de IA reemplaza o se agrega a lo escrito. `null` si la
/// persona cancela: entonces no se cambia nada.
Future<UsoDeTexto?> preguntarReemplazarOAgregar(BuildContext context) {
  final t = AppLocalizations.of(context);
  return hoja<UsoDeTexto>(
    context,
    (ctx, _) => stack([
      h2(t.usoYaHayTexto),
      mutT(t.usoYaHayTextoDetalle),
      BtnK(
        t.usoReemplazar,
        () => Navigator.pop(ctx, UsoDeTexto.reemplazar),
        kind: Bk.dark,
      ),
      BtnK(
        t.usoAgregar,
        () => Navigator.pop(ctx, UsoDeTexto.agregar),
        kind: Bk.sec,
      ),
      BtnK(t.usoCancelar, () => Navigator.pop(ctx), kind: Bk.ghost),
    ]),
  );
}

/// El último texto de IA que se puso en la descripción de la solicitud, para
/// seguir ofreciendo «Reportar respuesta» hasta que se envía (USO-04).
class TextoDeIaEnSolicitud extends Notifier<String?> {
  @override
  String? build() => null;

  void usar(String texto) => state = texto;

  void olvidar() => state = null;
}

final textoDeIaEnSolicitudProvider =
    NotifierProvider<TextoDeIaEnSolicitud, String?>(TextoDeIaEnSolicitud.new);

/// De qué solicitud es la conversación cuyo borrador se mira: el chat lo fija
/// al abrir «Borrador de cotización» (spec 042, USO-02).
typedef OrigenDeBorrador = ({String conversacionId, String solicitudId});

class OrigenDelBorrador extends Notifier<OrigenDeBorrador?> {
  @override
  OrigenDeBorrador? build() => null;

  void fijar(String conversacionId, String solicitudId) =>
      state = (conversacionId: conversacionId, solicitudId: solicitudId);
}

final origenDelBorradorProvider =
    NotifierProvider<OrigenDelBorrador, OrigenDeBorrador?>(
      OrigenDelBorrador.new,
    );

/// El borrador que la persona mandó a «Cotizar» de [solicitudId]. «Usar
/// borrador» lo pone en el formulario; se olvida al enviar la cotización.
typedef BorradorParaCotizar = ({
  String solicitudId,
  BorradorCotizacionIa borrador,
});

class BorradorDeCotizar extends Notifier<BorradorParaCotizar?> {
  @override
  BorradorParaCotizar? build() => null;

  void guardar(String solicitudId, BorradorCotizacionIa borrador) =>
      state = (solicitudId: solicitudId, borrador: borrador);

  void olvidar() => state = null;
}

final borradorParaCotizarProvider =
    NotifierProvider<BorradorDeCotizar, BorradorParaCotizar?>(
      BorradorDeCotizar.new,
    );
