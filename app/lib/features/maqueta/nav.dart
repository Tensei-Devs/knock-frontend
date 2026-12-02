import 'dart:async';

import 'package:app/core/config/aviso_de_privacidad.dart';
import 'package:app/core/config/terminos.dart';
import 'package:app/core/enlaces/abridor_de_enlaces.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart'
    show ScaffoldMessenger, ScaffoldMessengerState, SnackBar;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

/// Mensajero global para los avisos emergentes de la maqueta.
final mensajeroMaqueta = GlobalKey<ScaffoldMessengerState>();

/// Rutas de las pantallas de la maqueta (fuera de la barra inferior).
abstract final class RM {
  static const base = '/m';
  static const buscar = '/m/buscar';
  static String experto(String id) => '/m/experto/$id';
  static String opiniones(String id) => '/m/experto/$id/opiniones';
  static const asistente = '/m/asistente';
  static const solicitar = '/m/solicitar';
  static String enviada(String job) => '/m/enviada/$job';
  static String comparar(String job) => '/m/comparar/$job';
  static String visita(String job) => '/m/visita/$job';
  static String cita(String job) => '/m/cita/$job';
  static String calificar(String job) => '/m/calificar/$job';
  static String reportar(String job, {String? pid, bool noTermino = false}) =>
      '/m/reportar/$job?pid=${pid ?? ''}&nodone=${noTermino ? 1 : 0}';
  static String bloquear(String job) => '/m/bloquear/$job';
  static String compartir(String job) => '/m/compartir/$job';
  static const mensajes = '/m/mensajes';
  static String chat(String id) => '/m/chat/$id';
  static const miCasa = '/m/mi-casa';
  static const confianza = '/m/confianza';
  static const avisos = '/m/avisos';
  static const avisosConfig = '/m/avisos-config';
  static const aviso = '/m/aviso-privacidad';
  static const terminos = '/m/terminos';
  static const privacidad = '/m/privacidad';
  static const sesiones = '/m/privacidad?s=1';
  static const eliminar1 = '/m/eliminar/1';
  static const eliminar2 = '/m/eliminar/2';
  static const eliminado = '/m/eliminado';
  static String ayuda([int t = 1]) => '/m/ayuda?t=$t';
  static const sinConexion = '/m/sin-conexion';
}

bool hayCuenta(BuildContext c) =>
    ProviderScope.containerOf(c, listen: false).read(sesionIniciadaProvider);

/// Abre [direccion] en el navegador externo con el mismo mecanismo del aviso de
/// privacidad; si no abre, lo dice sin bloquear.
Future<void> _abrirEnNavegador(BuildContext c, Uri direccion) async {
  final contenedor = ProviderScope.containerOf(c, listen: false);
  // Se toma antes del `await`: el mensaje sale aunque la pantalla cambie.
  final mensajero = ScaffoldMessenger.of(c);
  final mensaje = AppLocalizations.of(c).entradaAvisoNoSeAbrio;
  final abierto = await contenedor
      .read(abridorDeEnlacesProvider)
      .abrir(direccion);
  if (!abierto) mensajero.showSnackBar(SnackBar(content: Text(mensaje)));
}

/// Abre el aviso de privacidad vigente. Con API configurada es la página
/// `/privacidad/` de la landing (el mismo mecanismo de la entrada anterior);
/// sin ella, el texto de ejemplo de la maqueta (KNOCK-288).
Future<void> abrirAvisoDePrivacidad(BuildContext c) async {
  if (!ProviderScope.containerOf(
    c,
    listen: false,
  ).read(apiConfiguradaProvider)) {
    unawaited(c.push(RM.aviso));
    return;
  }
  await _abrirEnNavegador(c, urlDelAvisoDePrivacidad);
}

/// Abre los términos y condiciones. Con API configurada es la página
/// `/terminos/` de la landing (spec 028, TER-A2); la pantalla con texto de la
/// maqueta solo queda sin API.
Future<void> abrirTerminos(BuildContext c) async {
  if (!ProviderScope.containerOf(
    c,
    listen: false,
  ).read(apiConfiguradaProvider)) {
    unawaited(c.push(RM.terminos));
    return;
  }
  await _abrirEnNavegador(c, urlDeLosTerminos);
}

/// Si no hay sesión, lleva a entrar y regresa a [destino]; devuelve `true`
/// si ya había sesión y se puede continuar.
bool pedirCuenta(BuildContext c, String destino) {
  if (hayCuenta(c)) return true;
  c.go(
    '${Rutas.entrar}?${Rutas.parametroVolver}=${Uri.encodeQueryComponent(destino)}',
  );
  return false;
}

/// Atajos de navegación de los avisos con acción.
void registrarIrA(GoRouter router) {
  maq.irA = (destino, id) => router.push(switch (destino) {
    'comparar' => RM.comparar(id),
    'visita' => RM.visita(id),
    'cita' => RM.cita(id),
    'calificar' => RM.calificar(id),
    _ => RM.avisos,
  });
}

Future<List<String>> elegirFotos({bool varias = true, int max = 5}) async {
  final p = ImagePicker();
  try {
    // El selector múltiple exige un límite de 2 o más: con un solo hueco libre
    // (la quinta foto) se usa el de una foto, con el mismo tamaño.
    if (varias && max > 1) {
      final l = await p.pickMultiImage(
        limit: max,
        maxWidth: 1600,
        imageQuality: 75,
      );
      return [for (final x in l) x.path];
    }
    final x = await p.pickImage(
      source: ImageSource.gallery,
      maxWidth: varias ? 1600 : 800,
      imageQuality: varias ? 75 : 80,
    );
    return x == null ? [] : [x.path];
  } on Object {
    return [];
  }
}
