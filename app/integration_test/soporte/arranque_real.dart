import 'dart:io';

import 'package:app/app.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/ui.dart';
import 'package:app/main.dart' as knock;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';

/// Arranque y manejo de pantallas del recorrido real (KNOCK-100): la app sin
/// ningún reemplazo, contra el backend de la compilación. La red real tarda y
/// hay animaciones que no terminan, así que aquí se espera por lo que debe
/// aparecer y no con `pumpAndSettle`.

const esperaMaxima = Duration(seconds: 60);

/// Cierra la app que hubiera y abre una nueva, como al volver a abrirla: la
/// sesión guardada se conserva y la memoria se vacía.
Future<void> lanzar(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 300));
  maq.resetAll();
  maq.jobs = [];
  maq.user
    ..name = ''
    ..first = ''
    ..phone = ''
    ..col = 'Col. La Malinche'
    ..cp = ''
    ..addr = ''
    ..photoPath = null;
  await knock.arrancar();
  // Solo para el arnés: con los números de prueba no hay SMS ni reCAPTCHA.
  // Este ajuste no existe en el código de la app.
  try {
    await FirebaseAuth.instance.setSettings(
      appVerificationDisabledForTesting: true,
    );
  } on FirebaseException {
    fail('Firebase no inició: falta android/app/google-services.json.');
  }
  await pausa(tester, const Duration(seconds: 2));
}

Future<void> pausa(
  WidgetTester tester, [
  Duration tiempo = const Duration(milliseconds: 600),
]) async {
  final fin = DateTime.now().add(tiempo);
  do {
    await tester.pump(const Duration(milliseconds: 100));
  } while (DateTime.now().isBefore(fin));
}

ProviderContainer contenedor(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(KnockApp)));

/// Los avisos de error que se ven, para explicar una falla. Solo avisos: el
/// resto de la pantalla puede traer datos de personas.
String _avisos(WidgetTester tester) {
  final textos = <String>{
    for (final w in tester.widgetList<NoteK>(find.byType(NoteK)))
      if (w.kind == 'red') w.text,
    for (final w in tester.widgetList<FieldK>(find.byType(FieldK))) ?w.err,
  };
  return textos.isEmpty ? '' : ' Avisos en pantalla: ${textos.join(' | ')}';
}

/// Espera a que [condicion] se cumpla, o falla diciendo [que] no pasó.
Future<void> esperarA(
  WidgetTester tester,
  bool Function() condicion,
  String que, {
  Duration max = esperaMaxima,
}) async {
  final fin = DateTime.now().add(max);
  while (!condicion()) {
    if (DateTime.now().isAfter(fin)) {
      fail('No ocurrió: $que.${_avisos(tester)}');
    }
    await tester.pump(const Duration(milliseconds: 200));
  }
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> esperar(
  WidgetTester tester,
  Finder f,
  String que, {
  Duration max = esperaMaxima,
}) => esperarA(tester, () => f.evaluate().isNotEmpty, que, max: max);

/// Desplaza hasta [f], espera a que nada lo tape y lo toca.
Future<void> tocar(WidgetTester tester, Finder f, String que) async {
  await esperar(tester, f, que);
  await tester.ensureVisible(f.first);
  await pausa(tester);
  await esperar(tester, f.hitTestable(), '$que (a la vista)');
  await tester.tap(f.hitTestable().first);
  await pausa(tester);
}

Future<void> escribir(
  WidgetTester tester,
  Finder f,
  String texto,
  String que,
) async {
  await esperar(tester, f, que);
  await tester.ensureVisible(f.first);
  await pausa(tester, const Duration(milliseconds: 300));
  await tester.enterText(f.first, texto);
  await pausa(tester);
}

/// Un botón de la app con ese texto y habilitado.
Finder boton(String texto) => botonQue((t) => t == texto);

Finder botonQue(bool Function(String texto) cumple) => find.byWidgetPredicate(
  (w) =>
      w is BtnK && cumple(w.label) && w.onTap != null && w.enabled && !w.busy,
);

/// El campo de texto bajo la etiqueta [etiqueta].
Finder campo(String etiqueta) => find.descendant(
  of: find.byWidgetPredicate((w) => w is FieldK && w.label == etiqueta),
  matching: find.byType(TextField),
);

/// Un `TextField` de Material por la etiqueta de su decoración.
Finder campoMaterial(String etiqueta) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.labelText == etiqueta,
);

Finder opcion(String titulo) =>
    find.byWidgetPredicate((w) => w is ChoiceK && w.title == titulo);

Finder chip(String texto) =>
    find.byWidgetPredicate((w) => w is ChipK && w.label == texto);

Finder renglon(String texto) =>
    find.byWidgetPredicate((w) => w is LiK && w.label == texto);

Finder enLaBarra(String etiqueta) => find.descendant(
  of: find.byType(NavigationBar),
  matching: find.text(etiqueta),
);

/// Entrega siempre la misma imagen generada en lugar de abrir la galería del
/// sistema, que una prueba no puede manejar. La subida sí es la real.
final class _SelectorDePrueba extends ImagePickerPlatform {
  _SelectorDePrueba(this.ruta);

  final String ruta;

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async => [XFile(ruta)];

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => XFile(ruta);
}

/// Genera una foto de prueba (una pared con una tubería) y la deja como
/// respuesta del selector hasta que termine la prueba.
Future<void> usarFotoDePrueba() async {
  final foto = img.Image(width: 800, height: 600);
  img.fill(foto, color: img.ColorRgb8(214, 205, 190));
  img.fillRect(
    foto,
    x1: 0,
    y1: 260,
    x2: 800,
    y2: 330,
    color: img.ColorRgb8(120, 130, 140),
  );
  img.fillCircle(
    foto,
    x: 400,
    y: 400,
    radius: 28,
    color: img.ColorRgb8(70, 130, 190),
  );
  final archivo = File('${Directory.systemTemp.path}/knock_e2e_foto.jpg');
  await archivo.writeAsBytes(img.encodeJpg(foto, quality: 85), flush: true);
  final anterior = ImagePickerPlatform.instance;
  ImagePickerPlatform.instance = _SelectorDePrueba(archivo.path);
  addTearDown(() => ImagePickerPlatform.instance = anterior);
}
