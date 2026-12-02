import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Pide al sistema el desbloqueo del teléfono (huella, rostro, PIN, patrón o
/// contraseña). La app solo recibe sí o no: nunca datos biométricos (spec 048,
/// CA-13).
abstract interface class AutenticadorLocal {
  /// Si el teléfono tiene algún desbloqueo configurado (spec 048, CA-12).
  Future<bool> disponible();

  /// Muestra el diálogo del sistema con [motivo]. `false` si la persona
  /// cancela, falla o el sistema no puede mostrarlo; nunca lanza.
  Future<bool> autenticar(String motivo);
}

/// Adaptador real sobre `local_auth`, con `biometricOnly` en falso para admitir
/// el PIN del teléfono. Fuera de Android no hay nada que pedir.
class AutenticadorLocalSistema implements AutenticadorLocal {
  const AutenticadorLocalSistema();

  bool get _esAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> disponible() async {
    if (!_esAndroid) return false;
    try {
      return await LocalAuthentication().isDeviceSupported();
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> autenticar(String motivo) async {
    if (!_esAndroid) return false;
    try {
      return await LocalAuthentication().authenticate(localizedReason: motivo);
    } on Object {
      // Cancelar, fallar o un error del sistema dejan el bloqueo puesto.
      return false;
    }
  }
}

final autenticadorLocalProvider = Provider<AutenticadorLocal>(
  (ref) => const AutenticadorLocalSistema(),
);
