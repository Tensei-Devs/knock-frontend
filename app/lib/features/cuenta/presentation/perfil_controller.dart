import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/notificaciones/registro_dispositivo_controller.dart';
import 'package:app/core/notificaciones/temas_notificacion.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/sesion/bloqueo_local.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/core/sesion/sesion_provider.dart'
    show sesionIniciadaProvider;
import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/cuenta/domain/perfil.dart';
import 'package:app/features/cuenta/domain/perfil_repository.dart';
import 'package:app/features/inicio/inicio.dart' show Colonia;
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/inicio/presentation/colonia_controller.dart';
import 'package:app/features/oficios/presentation/oficios_controller.dart';
import 'package:app/features/tecnico/tecnico.dart'
    show miPerfilRepositoryProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'package:app/features/cuenta/domain/perfil_repository.dart'
    show ZonaDelPerfil;

/// Perfil de la cuenta: cargando, datos o error.
class PerfilController extends AsyncNotifier<Perfil> {
  @override
  Future<Perfil> build() async {
    // Vuelve a pedir el perfil cuando se abre o se cierra una sesión (no en
    // cada renovación del token).
    ref.watch(sesionProvider.select((tokens) => tokens != null));
    final real = usaApiReal(ref);
    // La de esta lectura: una nueva (otra sesión o Reintentar) la deja atrás.
    final lectura = ref;
    final perfil = await ref.watch(perfilRepositoryProvider).obtener();
    // Con la API real, el rol de técnico lo dice el servidor: así la pestaña
    // Trabajo sigue ahí al volver a abrir la app.
    if (real && lectura.mounted) {
      if (perfil.esTecnico) {
        lectura.read(esTecnicoProvider.notifier).cambiar(esTecnico: true);
      } else {
        unawaited(_confirmarRolDeTecnico(lectura));
      }
    }
    return perfil;
  }

  /// El perfil de técnico vive en Mercado y el `esTecnico` de `GET /me` puede
  /// seguir en falso después del alta: antes de quitar la pestaña Trabajo se
  /// pregunta por él (`GET /tecnicos/me`). Si la consulta falla, el rol no
  /// cambia. El perfil de la cuenta no espera esta respuesta.
  Future<void> _confirmarRolDeTecnico(Ref lectura) async {
    var tienePerfil = true;
    try {
      await lectura.read(miPerfilRepositoryProvider).leer();
    } on NoEncontradoFailure {
      tienePerfil = false;
    } on Object {
      // Sin registro: la respuesta podría llevar datos de la persona.
      return;
    }
    if (!lectura.mounted) return;
    lectura.read(esTecnicoProvider.notifier).cambiar(esTecnico: tienePerfil);
  }

  /// Guarda el nombre (HU-002) y, si la persona la confirmó, su [zona] (spec
  /// 017, R-06). Devuelve el error si falla (`null` si salió bien); en ese caso
  /// el estado no cambia y el perfil que se mostraba sigue igual (spec 026,
  /// CA-04).
  ///
  /// [fotoUrl] es la foto ya subida con el propósito `perfil`; [quitarFoto]
  /// la borra del perfil (spec 045, REAL-05).
  Future<Object?> guardarNombre(
    String nombre, {
    ZonaDelPerfil? zona,
    String? fotoUrl,
    bool quitarFoto = false,
  }) async {
    try {
      final repositorio = ref.read(perfilRepositoryProvider);
      final guardado = await repositorio.guardarNombre(
        nombre,
        zona: zona,
        fotoUrl: fotoUrl,
        quitarFoto: quitarFoto,
      );
      state = AsyncData(guardado);
      return null;
    } on Object catch (error) {
      return error;
    }
  }

  /// La persona confirmó su [colonia] (spec 017, R-06, R-10 y D-09): se
  /// guarda en el perfil y, solo si el servidor la aceptó, en el teléfono, para
  /// que las dos copias digan lo mismo. Devuelve el error del perfil o `null`.
  Future<Object?> guardarZonaElegida(
    String nombre,
    Colonia colonia, {
    String? fotoUrl,
    bool quitarFoto = false,
  }) async {
    final habiaSesion = ref.read(sesionIniciadaProvider);
    final error = await guardarNombre(
      nombre,
      zona: (colonia: colonia.nombre, codigoPostal: colonia.cp),
      fotoUrl: fotoUrl,
      quitarFoto: quitarFoto,
    );
    // Si la sesión se cerró mientras tanto, la zona no se queda en el
    // teléfono (CA-13).
    if (error != null || !ref.mounted) return error;
    if (habiaSesion && !ref.read(sesionIniciadaProvider)) return null;
    try {
      await ref.read(zonaLocalRepositoryProvider).guardar(colonia);
    } on Object {
      // El perfil ya quedó guardado; sin registro: es un dato de la persona.
    }
    if (!ref.mounted) return null;
    ref.invalidate(coloniaControllerProvider);
    ref.read(zonaRevisionProvider.notifier).avanzar();
    return null;
  }

  /// Cierra la sesión (HU-004): revoca, borra el perfil y reinicia lo que
  /// dependía de la cuenta (spec 001 §6: sin datos de la sesión anterior). La
  /// bandera de sesión pasa a falso y el router lleva a `/entrar` (spec 026).
  Future<void> cerrarSesion() async {
    // Spec 012, TEM-02: al cerrar la sesión no queda ningún tema suscrito.
    try {
      await ref
          .read(temasNotificacionControllerProvider.notifier)
          .desuscribirTodos();
    } on Object {
      // El cierre de sesión sigue; la desuscripción se reintenta al abrir.
    }
    // Con la sesión aún válida se da de baja el dispositivo (spec 012, R-01).
    // No lanza y no bloquea el cierre si el servidor falla.
    try {
      await ref
          .read(registroDispositivoControllerProvider.notifier)
          .alCerrarSesion();
    } on Object {
      // El cierre de sesión sigue.
    }
    await ref.read(perfilRepositoryProvider).cerrarSesion();
    ref.read(sesionIniciadaProvider.notifier).cerrar();
    // Spec 048, CA-11: el bloqueo local se apaga con el cierre de sesión.
    await ref.read(bloqueoLocalProvider.notifier).apagar();
    ref.read(esTecnicoProvider.notifier).cambiar(esTecnico: false);
    ref.invalidate(coloniaControllerProvider);
    ref.invalidate(oficiosControllerProvider);
    ref.invalidateSelf();
  }

  /// Vuelve a pedir el perfil (Reintentar).
  void reintentar() => ref.invalidateSelf();
}

/// Sin reintento automático: la persona decide con Reintentar.
final perfilControllerProvider =
    AsyncNotifierProvider<PerfilController, Perfil>(
      PerfilController.new,
      retry: (_, _) => null,
    );

/// Cuenta nueva: el perfil ya cargó y aún no tiene nombre. Mientras carga o si
/// falla es falso, para no atrapar a la persona en «completar perfil».
final perfilPendienteProvider = Provider<bool>(
  (ref) =>
      perfilCargado(ref.watch(perfilControllerProvider))?.completo == false,
);

/// El perfil solo si ya cargó. Riverpod conserva el valor anterior mientras
/// se vuelve a cargar o tras un error; ese valor puede ser de la cuenta que
/// cerró sesión, así que nunca se muestra (spec 026, CA-26).
Perfil? perfilCargado(AsyncValue<Perfil> estado) =>
    estado.isLoading || estado.hasError ? null : estado.value;
