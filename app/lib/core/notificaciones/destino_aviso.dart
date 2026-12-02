import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/carga_notificacion.dart';

/// A dónde lleva tocar un aviso. [carga] solo está con un evento reconocido.
typedef DestinoAviso = ({String ruta, CargaAviso? carga});

/// Resuelve el destino de los datos de un toque (spec 024, R-04); `null` si el
/// aviso se ignora.
///
/// Una carga con `v` o `evento` que no cumple §4.1 cae en la pestaña natural
/// de su tipo (CA-08): su `destino` no se usa. Sin esos campos es la carga de
/// la spec 012.
DestinoAviso? destinoDeAviso(
  Map<String, Object?> datos, {
  bool maqueta = false,
}) {
  final carga = CargaAviso.desde(datos);
  if (carga != null) {
    return (
      ruta: carga.evento.ruta(carga.recurso.valor, maqueta: maqueta),
      carga: carga,
    );
  }
  final esDeEvento = datos.containsKey('v') || datos.containsKey('evento');
  final basica = CargaNotificacion.desde(
    esDeEvento ? {'tipo': datos['tipo']} : datos,
  );
  return basica == null ? null : (ruta: basica.ruta, carga: null);
}
