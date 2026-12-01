import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/verificacion/domain/consentimiento.dart';
import 'package:app/features/verificacion/domain/curp.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// La casilla y el aviso de la CURP. La CURP no se guarda en este estado.
final class EstadoDeConsentimiento {
  const EstadoDeConsentimiento({
    this.aceptado = false,
    this.curpInvalida = false,
  });

  final bool aceptado;
  final bool curpInvalida;
}

/// Paso 1. Se descarta al salir del paso: la casilla vuelve siempre sin marcar
/// (D-02).
class ConsentimientoController extends Notifier<EstadoDeConsentimiento> {
  @override
  EstadoDeConsentimiento build() {
    ref.watch(sesionProvider.select((tokens) => tokens != null));
    return const EstadoDeConsentimiento();
  }

  void marcar({required bool aceptado}) =>
      state = EstadoDeConsentimiento(aceptado: aceptado);

  /// Lo necesario para continuar, o `null` si falta la casilla o la CURP no
  /// cumple el formato (CA-01 y CA-22). No llama a la API.
  ({Consentimiento consentimiento, Curp curp})? validar(String texto) {
    if (!state.aceptado) return null;
    final curp = Curp.leer(texto);
    if (curp == null) {
      state = const EstadoDeConsentimiento(aceptado: true, curpInvalida: true);
      return null;
    }
    return (
      consentimiento: const Consentimiento(aceptaBiometria: true),
      curp: curp,
    );
  }
}

final consentimientoControllerProvider =
    NotifierProvider.autoDispose<
      ConsentimientoController,
      EstadoDeConsentimiento
    >(ConsentimientoController.new);
