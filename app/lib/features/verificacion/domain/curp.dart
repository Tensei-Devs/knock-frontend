/// La CURP (spec 018, R-18). Vive solo en memoria: no se guarda, no se registra
/// y [toString] no la muestra.
final class Curp {
  const Curp._(this.valor);

  final String valor;

  /// Cuatro letras, seis dígitos, `H` o `M`, dos letras de entidad, tres
  /// consonantes, un carácter alfanumérico y un dígito (CA-22). El servidor es
  /// el juez final.
  static final RegExp _patron = RegExp(
    r'^[A-Z]{4}\d{6}[HM][A-Z]{2}[B-DF-HJ-NP-TV-Z]{3}[A-Z0-9]\d$',
  );

  /// La CURP en mayúsculas y sin espacios a los lados, o `null` si no cumple
  /// el patrón.
  static Curp? leer(String texto) {
    final limpia = texto.trim().toUpperCase();
    return _patron.hasMatch(limpia) ? Curp._(limpia) : null;
  }

  @override
  String toString() => 'Curp(oculta)';
}
