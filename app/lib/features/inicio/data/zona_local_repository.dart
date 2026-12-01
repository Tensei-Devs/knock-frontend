import 'package:app/core/cache/almacen_cache.dart';
import 'package:app/core/preferencias/almacen_zona.dart';
import 'package:app/features/inicio/domain/colonia.dart';

/// La zona guardada en el teléfono (spec 017, R-10): la colonia y el código
/// postal que la persona confirmó, para que Inicio los muestre sin conexión.
///
/// Solo guarda lo que el almacén de `core/preferencias/` admite (D-10): nada de
/// coordenadas ni dirección.
class ZonaLocalRepository {
  const ZonaLocalRepository({required this.almacen, required this.cache});

  final AlmacenZona almacen;
  final AlmacenCache cache;

  /// La colonia guardada, o `null` si aún no se eligió o está dañada.
  Colonia? leer() {
    final zona = almacen.leerZona();
    if (zona == null) return null;
    return Colonia(
      id: zona.coloniaId,
      nombre: zona.nombre,
      cp: zona.cp,
      municipio: zona.municipio,
    );
  }

  Future<void> guardar(Colonia colonia) => almacen.guardarZona((
    coloniaId: colonia.id,
    nombre: colonia.nombre,
    cp: colonia.cp,
    municipio: colonia.municipio,
  ));

  /// Borra `knock.zona` y `catalogo/zonas/*` (R-10, D-11).
  Future<void> borrarZonaLocal() => borrarZonaYCatalogo(almacen, cache);
}
