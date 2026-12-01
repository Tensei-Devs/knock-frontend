import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/notificaciones_locales.dart';
import 'package:app/core/preferencias/almacen_avisos.dart';
import 'package:app/l10n/generado/app_localizations.dart';

/// Qué pasó con un mensaje de datos recibido con la app en segundo plano o
/// cerrada. Es lo único que se puede registrar (spec 024, R-12).
enum ResultadoSegundoPlano {
  mostrada,
  invalida,
  sinSesion,
  apagada,
  repetida,
  error,
}

const _avisosRecordados = 100;

/// Avisos ya mostrados por este proceso (R-08, D-09: solo en memoria).
final _vistosDelProceso = <String>{};

/// Muestra la notificación del sistema de un mensaje de datos (spec 024, R-02,
/// R-08 a R-10).
///
/// Corre en el aislado de segundo plano de Firebase: no hay árbol de widgets
/// ni Riverpod, así que la sesión y la preferencia llegan ya resueltas.
/// Nunca lanza: un fallo del plugin es [ResultadoSegundoPlano.error] y no se
/// escribe nada de la carga.
Future<ResultadoSegundoPlano> mostrarAvisoEnSegundoPlano({
  required Map<String, Object?> datos,
  required AppLocalizations textos,
  required bool haySesion,
  required bool Function(TipoAviso tipo) recibe,
  required NotificacionesLocales locales,
  Set<String>? vistos,
}) async {
  final recordados = vistos ?? _vistosDelProceso;
  final carga = CargaAviso.desde(datos);
  if (carga == null) return ResultadoSegundoPlano.invalida;
  if (!haySesion) return ResultadoSegundoPlano.sinSesion;
  if (!recibe(carga.evento.tipo)) return ResultadoSegundoPlano.apagada;
  if (!recordados.add(carga.aviso)) return ResultadoSegundoPlano.repetida;
  if (recordados.length > _avisosRecordados) {
    recordados.remove(recordados.first);
  }
  try {
    await locales.mostrar(armarNotificacionLocal(textos, carga, datos));
    return ResultadoSegundoPlano.mostrada;
    // Sin registro: el texto de un error podría traer la carga.
  } on Object {
    return ResultadoSegundoPlano.error;
  }
}
