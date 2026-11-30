import 'dart:convert';

import 'package:app/core/cache/almacen_cache.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// La zona que la persona confirmó (spec 017, §5): solo la colonia y su código
/// postal. Nunca lleva coordenadas ni la dirección.
typedef ZonaGuardada = ({
  String coloniaId,
  String nombre,
  String cp,
  String municipio,
});

/// Clave de la zona (nombre propio de Knock, excluido de la copia de seguridad
/// junto con el resto de `knock.*`, R-16).
const claveZona = 'knock.zona';

/// Familia de la caché del catálogo por código postal (spec 017, R-09).
const prefijoCacheZonas = 'catalogo/zonas/';

/// Dónde se conserva la zona para que Inicio la muestre sin conexión (spec
/// 017, R-10). Este archivo es el único que toca `shared_preferences` para
/// `knock.zona` (D-10): no es una credencial, pero tampoco está cifrado.
abstract interface class AlmacenZona {
  /// La zona guardada, o `null` si no hay o está dañada.
  ZonaGuardada? leerZona();

  Future<void> guardarZona(ZonaGuardada zona);

  Future<void> borrarZona();
}

mixin ZonaSobreShared implements AlmacenZona {
  SharedPreferences get preferenciasZona;

  @override
  ZonaGuardada? leerZona() {
    final texto = preferenciasZona.get(claveZona);
    if (texto is! String) return null;
    try {
      final json = jsonDecode(texto);
      if (json is! Map<String, Object?>) return null;
      final (id, nombre, cp, municipio) = (
        json['coloniaId'],
        json['nombre'],
        json['cp'],
        json['municipio'],
      );
      if (id is! String ||
          nombre is! String ||
          cp is! String ||
          municipio is! String) {
        return null;
      }
      return (coloniaId: id, nombre: nombre, cp: cp, municipio: municipio);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> guardarZona(ZonaGuardada zona) => preferenciasZona.setString(
    claveZona,
    jsonEncode({
      'coloniaId': zona.coloniaId,
      'nombre': zona.nombre,
      'cp': zona.cp,
      'municipio': zona.municipio,
    }),
  );

  @override
  Future<void> borrarZona() => preferenciasZona.remove(claveZona);
}

mixin ZonaEnMemoria implements AlmacenZona {
  ZonaGuardada? _zona;

  @override
  ZonaGuardada? leerZona() => _zona;

  @override
  Future<void> guardarZona(ZonaGuardada zona) async => _zona = zona;

  @override
  Future<void> borrarZona() async => _zona = null;
}

/// Borra `knock.zona` y las claves `catalogo/zonas/*` (spec 017, R-10 y D-11).
/// Lo llama el cierre de sesión: otra cuenta no debe ver la zona anterior. Deja
/// intactas las demás cachés (oficios, perfil).
Future<void> borrarZonaYCatalogo(AlmacenZona zona, AlmacenCache cache) async {
  await zona.borrarZona();
  await cache.borrarPrefijo(prefijoCacheZonas);
}
