import 'package:app/features/cuenta/domain/perfil.dart';

/// La zona que la persona confirmó (spec 017, R-06). Nunca lleva coordenadas
/// ni la dirección.
typedef ZonaDelPerfil = ({String colonia, String codigoPostal});

/// Fuente del perfil y de la sesión de la cuenta.
///
/// La implementación real usa `GET/PUT /api/v1/me` y
/// `POST /api/v1/auth/logout` (spec 026); la simulada queda solo para pruebas
/// y para la compilación de desarrollo sin `KNOCK_API_URL`.
/// Falla con un `Failure` de `core/errores`.
abstract interface class PerfilRepository {
  /// `GET /me`.
  Future<Perfil> obtener();

  /// `PUT /me`: guarda el nombre y, si la hay, la [zona] confirmada, y
  /// devuelve el perfil guardado. Sin [zona] se conserva la que ya tenía.
  ///
  /// [fotoUrl] es la dirección `https` de la foto ya subida (propósito
  /// `perfil`); sin ella se conserva la que tenía. [quitarFoto] la borra.
  Future<Perfil> guardarNombre(
    String nombre, {
    ZonaDelPerfil? zona,
    String? fotoUrl,
    bool quitarFoto = false,
  });

  /// Revoca la sesión y borra lo guardado de la cuenta (HU-004 CA2). Pase lo
  /// que pase con la red, la sesión local queda cerrada.
  Future<void> cerrarSesion();
}
