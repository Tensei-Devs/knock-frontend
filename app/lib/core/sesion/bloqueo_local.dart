import 'package:app/core/plataforma/autenticador_local.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Preferencia del bloqueo local en el almacén seguro (spec 048, §5). Se borra
/// al cerrar sesión.
const String claveBloqueoLocal = 'knock.bloqueo.activo';

/// Tiempo en segundo plano tras el cual se vuelve a pedir el desbloqueo
/// (spec 048, D-02).
const Duration segundoPlanoParaBloquear = Duration(seconds: 60);

/// Si el bloqueo estaba encendido al arrancar. `main()` lo lee del almacén
/// seguro; por omisión, apagado (spec 048, CA-07).
final bloqueoInicialProvider = Provider<bool>((ref) => false);

/// Estado del bloqueo local: si la persona lo encendió y si la app está
/// bloqueada en este momento.
class EstadoBloqueo {
  const EstadoBloqueo({required this.activo, required this.bloqueado});

  final bool activo;
  final bool bloqueado;
}

/// Bloqueo local opcional con el desbloqueo del teléfono (spec 048, parte B).
/// No sustituye a la sesión: solo tapa la interfaz.
class BloqueoLocalNotifier extends Notifier<EstadoBloqueo> {
  @override
  EstadoBloqueo build() {
    final activo = ref.read(bloqueoInicialProvider);
    // Un arranque cuenta como volver de segundo plano (§5): con el bloqueo
    // encendido y una sesión guardada, la app arranca bloqueada.
    return EstadoBloqueo(
      activo: activo,
      bloqueado: activo && ref.read(sesionIniciadaProvider),
    );
  }

  AutenticadorLocal get _autenticador => ref.read(autenticadorLocalProvider);

  /// Si el teléfono tiene algún desbloqueo (para habilitar el ajuste).
  Future<bool> disponible() => _autenticador.disponible();

  /// Enciende el bloqueo si el teléfono lo admite y la persona se autentica;
  /// si cancela o falla, sigue apagado (CA-08).
  Future<bool> activar(String motivo) async {
    if (state.activo) return true;
    if (!await _autenticador.disponible()) return false;
    if (!await _autenticador.autenticar(motivo)) return false;
    await _guardar(activo: true);
    state = const EstadoBloqueo(activo: true, bloqueado: false);
    return true;
  }

  /// Apaga el bloqueo; también pide autenticarse (CA-08).
  Future<bool> desactivar(String motivo) async {
    if (!state.activo) return true;
    if (!await _autenticador.autenticar(motivo)) return false;
    await apagar();
    return true;
  }

  /// Vuelve de segundo plano tras [fuera]; bloquea si pasó el tiempo de D-02.
  void alVolver(Duration fuera) {
    if (state.activo && fuera >= segundoPlanoParaBloquear) bloquear();
  }

  void bloquear() {
    if (state.activo && !state.bloqueado) {
      state = const EstadoBloqueo(activo: true, bloqueado: true);
    }
  }

  /// Pide el desbloqueo. Un fallo o una cancelación dejan el bloqueo puesto
  /// y no se repite solo (CA-10).
  Future<bool> desbloquear(String motivo) async {
    if (!state.bloqueado) return true;
    if (!await _autenticador.autenticar(motivo)) return false;
    state = const EstadoBloqueo(activo: true, bloqueado: false);
    return true;
  }

  /// Apaga y borra la preferencia (al cerrar sesión, CA-11). Nunca lanza.
  Future<void> apagar() async {
    // Sin bloqueo encendido no hay nada que borrar: no se toca el almacén.
    if (!state.activo) return;
    state = const EstadoBloqueo(activo: false, bloqueado: false);
    await _guardar(activo: false);
  }

  Future<void> _guardar({required bool activo}) async {
    try {
      final almacen = ref.read(almacenSeguroProvider);
      if (activo) {
        await almacen.escribir(claveBloqueoLocal, 'true');
      } else {
        await almacen.borrar(claveBloqueoLocal);
      }
    } on Object {
      // Sin registro (spec 009, R-11).
    }
  }
}

final bloqueoLocalProvider =
    NotifierProvider<BloqueoLocalNotifier, EstadoBloqueo>(
      BloqueoLocalNotifier.new,
    );

/// Lee la preferencia del almacén seguro al arrancar. Un fallo cuenta como
/// apagado, nunca bloquea la entrada a la app.
Future<bool> leerBloqueoGuardado(AlmacenSeguro almacen) async {
  try {
    return await almacen.leer(claveBloqueoLocal) == 'true';
  } on Object {
    return false;
  }
}
