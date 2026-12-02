import 'dart:async';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/preferencias/almacen_observacion.dart';
import 'package:app/core/preferencias/almacen_preferencias.dart';
import 'package:app/core/preferencias/almacen_zona.dart';
import 'package:app/core/preferencias/directorio_fotos_borrador.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/enviar_json.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/datos_de_visita.dart';
import 'package:app/core/sesion/identificador_dispositivo.dart';
import 'package:app/core/red/cache_respuestas.dart';
import 'package:app/core/sesion/almacen_sesion.dart';
import 'package:app/core/sesion/bloqueo_local.dart';
import 'package:app/core/sesion/renovador_sesion_api.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Credenciales de la sesión. No se imprimen: `toString` no las muestra.
@immutable
class TokensSesion {
  const TokensSesion({required this.accessToken, required this.refreshToken});

  final String accessToken;
  final String refreshToken;

  @override
  bool operator ==(Object other) =>
      other is TokensSesion &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken;

  @override
  int get hashCode => Object.hash(accessToken, refreshToken);

  @override
  String toString() => 'TokensSesion(***)';
}

/// Pide al servidor un par de tokens nuevo (`POST /auth/refresh`).
///
/// Devuelve `null` solo si la API **rechazó** la credencial de renovación
/// (400 o 401): la sesión ya no sirve. Un fallo transitorio (sin red, 429,
/// 5xx) lanza un `Failure` y la sesión se conserva (spec 026, D-03).
abstract interface class RenovadorSesion {
  Future<TokensSesion?> renovar(String refreshToken);
}

/// Doble de pruebas: toda renovación es rechazada.
class RenovadorNoDisponible implements RenovadorSesion {
  const RenovadorNoDisponible();

  @override
  Future<TokensSesion?> renovar(String refreshToken) async => null;
}

/// Tokens que había en el almacenamiento seguro al arrancar. `main()` los
/// fija (spec 026, R-05); por defecto, sin sesión.
final tokensInicialesProvider = Provider<TokensSesion?>((ref) => null);

/// Estado de la sesión (spec 002, R-02; spec 026): `null` si no hay sesión.
///
/// Los tokens viven en memoria mientras dura la sesión y en el
/// almacenamiento seguro ([AlmacenSesion]); no hay ningún otro almacén.
class SesionNotifier extends Notifier<TokensSesion?> {
  Future<TokensSesion?>? _renovando;

  @override
  TokensSesion? build() => ref.read(tokensInicialesProvider);

  /// Guarda la sesión nueva. Vacía la caché por si quedaba algo de otra cuenta.
  Future<void> iniciar(TokensSesion tokens) async {
    ref.read(cacheRespuestasProvider).borrarTodo();
    await ref
        .read(almacenSesionProvider)
        .guardar(acceso: tokens.accessToken, refresco: tokens.refreshToken);
    state = tokens;
  }

  /// Cierra la sesión en el teléfono: borra tokens, caché y el borrador de
  /// solicitud (spec 015) y deja la bandera
  /// de interfaz en falso para que el router lleve a `/entrar` (R-03, R-07).
  ///
  /// Nunca lanza: si el almacenamiento seguro falla al borrar, la sesión en
  /// memoria y la interfaz ya quedaron cerradas y la persona vuelve al login.
  Future<void> cerrar() async {
    ref.read(cacheRespuestasProvider).borrarTodo();
    state = null;
    ref.read(sesionIniciadaProvider.notifier).cerrar();
    try {
      await ref.read(almacenSesionProvider).cerrarSesion();
    } on Object {
      // Sin registro (R-11): el error del almacén podría llevar datos.
    }
    // Spec 015, CA-19: no quedan textos ni fotos del borrador de la cuenta.
    await borrarBorradorDeSolicitud(ref);
    // Spec 017, CA-13 y R-10: ni la zona ni su caché pasan a la cuenta nueva.
    await _borrarZonaDeLaCuenta();
    // Spec 016, CA-16 y R-17: no quedan códigos de visita de la cuenta.
    await borrarDatosDeVisita(ref.read(almacenSeguroProvider));
    // Spec 012, enmienda 2026-11-27: el id del dispositivo en el servidor se
    // borra con la sesión, termine como termine.
    await borrarIdDispositivoEnServidor(ref.read(almacenSeguroProvider));
    // Spec 048, CA-11: el bloqueo local se apaga con la sesión.
    await ref.read(bloqueoLocalProvider.notifier).apagar();
    // Spec 049, §5: lo observado se borra con la sesión.
    try {
      await ref.read(almacenObservacionProvider).borrar();
    } on Object {
      // Sin registro (spec 009, R-11).
    }
    // Ya con todo borrado: lo que muestra datos locales de la cuenta se vuelve
    // a leer (spec 022, CA-13).
    ref.read(cierresDeSesionProvider.notifier).registrar();
  }

  /// Borra la zona guardada y su caché (spec 017, R-10). Nunca lanza.
  Future<void> _borrarZonaDeLaCuenta() async {
    try {
      await borrarZonaYCatalogo(
        ref.read(almacenPreferenciasProvider),
        ref.read(almacenCacheProvider),
      );
    } on Object {
      // Sin registro (spec 009, R-11): la zona es un dato de la persona.
    }
  }

  /// Renueva el token que la API rechazó ([vencido]). Peticiones simultáneas
  /// comparten una sola renovación (single-flight). Devuelve `null` si la API
  /// rechazó la renovación o si los tokens nuevos no se pudieron guardar (la
  /// sesión ya quedó cerrada), o si no hay sesión; si el fallo es transitorio
  /// lanza un [Failure] y la sesión sigue abierta.
  Future<TokensSesion?> renovar(String vencido) {
    final actual = state;
    if (actual == null) return Future.value();
    if (actual.accessToken != vencido) return Future.value(actual);
    return _renovando ??= _renovar(actual)
        .whenComplete(() => _renovando = null);
  }

  Future<TokensSesion?> _renovar(TokensSesion actual) async {
    final TokensSesion? nuevos;
    try {
      nuevos = await ref
          .read(renovadorSesionProvider)
          .renovar(actual.refreshToken);
    } on Failure {
      rethrow;
    } on Object {
      throw const ServicioNoDisponibleFailure();
    }
    // Se cerró la sesión mientras se renovaba: no se reabre (spec 026 §10).
    if (state != actual) return state;
    if (nuevos == null) {
      await cerrar();
      return null;
    }
    // Los tokens nuevos se guardan antes de repetir cualquier petición: el de
    // renovación anterior ya no sirve (CA-026-13). Si no se pueden guardar, el
    // almacén seguiría con el token de renovación que la API ya rotó y, al
    // reiniciar, su reuso cerraría todas las sesiones de la cuenta (spec 016,
    // backend): se cierra la sesión local y la petición no se repite (R-05, R-07).
    if (!await _guardarConReintento(nuevos)) {
      _revocarSinEsperar(nuevos);
      await cerrar();
      return null;
    }
    state = nuevos;
    return nuevos;
  }

  /// Intenta revocar en la API el par [nuevos], que no se pudo guardar y por
  /// eso quedaría vivo hasta vencer (KNOCK-252): `POST /auth/logout` con su
  /// acceso. Sin esperar la respuesta, sin reintento y sin registro (R-11);
  /// el transporte es el público porque la sesión vigente aún es la vieja.
  void _revocarSinEsperar(TokensSesion nuevos) {
    try {
      unawaited(
        enviarJson(
          ref.read(transporteHttpProvider),
          ref.read(urlApiProvider),
          'POST',
          'auth/logout',
          cabeceras: {'Authorization': 'Bearer ${nuevos.accessToken}'},
        ).then<void>((_) {}, onError: (Object _) {}),
      );
    } on Object {
      // Sin registro: el error podría llevar datos.
    }
  }

  /// Guarda [tokens] y, si falla, lo intenta una sola vez más. `true` si quedó
  /// guardado. No registra el fallo: el error del almacén podría llevar datos.
  Future<bool> _guardarConReintento(TokensSesion tokens) async {
    final almacen = ref.read(almacenSesionProvider);
    for (var intento = 0; intento < 2; intento++) {
      try {
        await almacen.guardar(
          acceso: tokens.accessToken,
          refresco: tokens.refreshToken,
        );
        return true;
      } on Exception {
        // Las fallas del almacén seguro llegan como excepciones; un `Error` de
        // programación no se traga. Se reintenta una vez; el segundo fallo lo
        // resuelve quien llama.
      }
    }
    return false;
  }
}

final sesionProvider = NotifierProvider<SesionNotifier, TokensSesion?>(
  SesionNotifier.new,
);

/// Cuántas veces se cerró la sesión en esta ejecución. Sube **después** de
/// borrar los datos locales de la cuenta: quien muestra datos guardados en el
/// teléfono (contactos de confianza, spec 022) lo observa para volver a leer.
class CierresDeSesion extends Notifier<int> {
  @override
  int build() => 0;

  void registrar() => state++;
}

final cierresDeSesionProvider = NotifierProvider<CierresDeSesion, int>(
  CierresDeSesion.new,
);
