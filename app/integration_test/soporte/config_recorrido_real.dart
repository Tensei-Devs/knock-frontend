/// Configuración y candados del recorrido contra el backend real (KNOCK-100).
///
/// Todo llega por `--dart-define`; los números y códigos nunca se escriben en
/// el repositorio ni en los mensajes. Sin Flutter, para probarlo en
/// `flutter test`.
library;

/// Backend de desarrollo, el único remoto contra el que se permite correr.
const urlDeDesarrollo =
    'https://knock-gateway.happyground-f62473c9.westus.azurecontainerapps.io';

/// Rango ficticio de los números de prueba de Firebase.
const prefijoFicticio = '55555550';

/// Marca de todo texto que el recorrido deja en el backend.
const marca = '«[prueba automatizada]»';

final class ConfigRecorrido {
  const ConfigRecorrido({
    required this.clienteNumero,
    required this.clienteCodigo,
    required this.tecnicoNumero,
    required this.tecnicoCodigo,
    required this.urlApi,
    this.nuevoNumero = '',
    this.nuevoCodigo = '',
    this.codigoPostal = '42800',
    this.modoMaqueta = true,
  });

  /// Lo que trae la compilación.
  static const deCompilacion = ConfigRecorrido(
    clienteNumero: String.fromEnvironment('E2E_CLIENTE_NUMERO'),
    clienteCodigo: String.fromEnvironment('E2E_CLIENTE_CODIGO'),
    tecnicoNumero: String.fromEnvironment('E2E_TECNICO_NUMERO'),
    tecnicoCodigo: String.fromEnvironment('E2E_TECNICO_CODIGO'),
    urlApi: String.fromEnvironment('KNOCK_API_URL'),
    nuevoNumero: String.fromEnvironment('E2E_NUEVO_NUMERO'),
    nuevoCodigo: String.fromEnvironment('E2E_NUEVO_CODIGO'),
    codigoPostal: String.fromEnvironment('E2E_CP', defaultValue: '42800'),
    modoMaqueta: bool.fromEnvironment('MODO_MAQUETA', defaultValue: true),
  );

  final String clienteNumero;
  final String clienteCodigo;
  final String tecnicoNumero;
  final String tecnicoCodigo;
  final String urlApi;

  /// Tercer número de prueba, opcional: solo para la cuenta desechable que el
  /// recorrido registra y elimina. Sin él, esos pasos se omiten.
  final String nuevoNumero;
  final String nuevoCodigo;
  final String codigoPostal;
  final bool modoMaqueta;

  List<String> get _secretos => [
    clienteNumero,
    clienteCodigo,
    tecnicoNumero,
    tecnicoCodigo,
    nuevoNumero,
    nuevoCodigo,
  ];

  /// Si hay un número de prueba libre para la cuenta desechable.
  bool get hayNumeroNuevo => nuevoNumero.isNotEmpty && nuevoCodigo.isNotEmpty;

  /// Por qué no corre (se omite), o `null` si se pidió correrlo. Solo se omite
  /// cuando no llega ninguno de los cuatro datos, como en el CI.
  String? get motivoDeOmision => _secretos.take(4).every((s) => s.isEmpty)
      ? 'Recorrido real omitido: es opcional. Faltan E2E_CLIENTE_NUMERO, '
            'E2E_CLIENTE_CODIGO, E2E_TECNICO_NUMERO y E2E_TECNICO_CODIGO '
            '(--dart-define-from-file).'
      : null;

  /// Por qué se niega a correr, sin repetir ningún valor, o `null`.
  String? get motivoDeRechazo {
    final numero = RegExp('^$prefijoFicticio\\d{2}\$');
    final codigo = RegExp(r'^\d{6}$');
    if (!numero.hasMatch(clienteNumero) || !numero.hasMatch(tecnicoNumero)) {
      return 'Los dos números deben ser de 10 dígitos del rango ficticio '
          '$prefijoFicticio.. de los números de prueba de Firebase.';
    }
    if (clienteNumero == tecnicoNumero) {
      return 'El cliente y el técnico deben usar números distintos.';
    }
    if (!codigo.hasMatch(clienteCodigo) || !codigo.hasMatch(tecnicoCodigo)) {
      return 'Los dos códigos de prueba deben tener 6 dígitos.';
    }
    if (nuevoNumero.isNotEmpty || nuevoCodigo.isNotEmpty) {
      if (!numero.hasMatch(nuevoNumero) || !codigo.hasMatch(nuevoCodigo)) {
        return 'El número y el código de la cuenta desechable deben ser de '
            'prueba (rango $prefijoFicticio.., código de 6 dígitos).';
      }
      if ({clienteNumero, tecnicoNumero}.contains(nuevoNumero)) {
        return 'La cuenta desechable necesita un número que no usen el cliente '
            'ni el técnico: se elimina al final.';
      }
    }
    final url = urlApi.endsWith('/')
        ? urlApi.substring(0, urlApi.length - 1)
        : urlApi;
    if (url != urlDeDesarrollo) {
      return 'KNOCK_API_URL debe ser el backend de desarrollo.';
    }
    if (!RegExp(r'^\d{5}$').hasMatch(codigoPostal)) {
      return 'E2E_CP debe tener 5 dígitos.';
    }
    if (!modoMaqueta) {
      return 'El recorrido es de la interfaz por omisión: quita MODO_MAQUETA.';
    }
    return null;
  }

  /// Quita de [texto] los números y códigos de prueba y cualquier otra
  /// secuencia de 4 o más dígitos (códigos de visita, teléfonos).
  String ocultar(String texto) {
    var limpio = texto;
    for (final s in _secretos) {
      if (s.isNotEmpty) limpio = limpio.replaceAll(s, '•••');
    }
    return limpio.replaceAll(RegExp(r'\d(?:[\s-]?\d){3,}'), '•••');
  }
}
