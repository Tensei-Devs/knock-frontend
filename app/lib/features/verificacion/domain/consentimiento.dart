/// Versión del aviso del consentimiento biométrico que muestra la app (spec
/// 018, D-14). Debe coincidir con `Verificacion:AvisoVersion` del backend; si
/// el texto del aviso cambia, este número cambia con él.
const String versionDelAvisoBiometrico = '1.1';

/// El consentimiento biométrico (spec 018, R-02). La fecha, el texto y el
/// dispositivo los pone el servidor; la app no los guarda.
final class Consentimiento {
  const Consentimiento({
    required this.aceptaBiometria,
    this.versionAviso = versionDelAvisoBiometrico,
  });

  final bool aceptaBiometria;
  final String versionAviso;
}
