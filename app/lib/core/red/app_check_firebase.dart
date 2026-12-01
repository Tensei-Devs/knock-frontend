import 'package:app/core/red/app_check.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

/// Entrega el token de App Check que guarda y renueva la biblioteca de
/// Firebase (spec 050, §5). La app no lo conserva ni lo registra.
class ProveedorDeAppCheckFirebase implements ProveedorDeAppCheck {
  const ProveedorDeAppCheckFirebase(this._obtener);

  final Future<String?> Function() _obtener;

  @override
  Future<String?> token() => _obtener();
}

/// Play Integrity en publicación; el proveedor de depuración solo en
/// compilaciones de depuración y sin token en el repositorio: el SDK genera
/// uno propio que se registra a mano en la consola (spec 050, CA-06).
AndroidAppCheckProvider proveedorAndroidSegunModo({required bool depuracion}) =>
    depuracion
    ? const AndroidDebugProvider()
    : const AndroidPlayIntegrityProvider();

/// Activa App Check y devuelve el proveedor, o `null` si está apagado, Firebase
/// no quedó listo o la activación falla: la app sigue sin el encabezado
/// (CA-01 y CA-04). [activar] y [obtenerToken] se inyectan en las pruebas.
Future<ProveedorDeAppCheck?> iniciarAppCheck({
  required bool activo,
  required bool firebaseListo,
  required bool depuracion,
  Future<void> Function(AndroidAppCheckProvider)? activar,
  Future<String?> Function()? obtenerToken,
}) async {
  if (!activo || !firebaseListo) return null;
  try {
    final proveedor = proveedorAndroidSegunModo(depuracion: depuracion);
    await (activar ??
            (p) => FirebaseAppCheck.instance.activate(providerAndroid: p))(
          proveedor,
        )
        .timeout(esperaMaximaDeAppCheck);
    return ProveedorDeAppCheckFirebase(
      obtenerToken ?? () => FirebaseAppCheck.instance.getToken(),
    );
  } on Object {
    // Falla abierta; no se registra: el error podría traer datos.
    return null;
  }
}
