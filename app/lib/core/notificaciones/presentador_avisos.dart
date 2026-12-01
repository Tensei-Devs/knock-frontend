import 'package:app/core/notificaciones/avisos_provider.dart';
import 'package:app/core/notificaciones/carga_aviso.dart';
import 'package:app/core/notificaciones/carga_notificacion.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Qué hacer con un aviso recibido con la app abierta.
enum DecisionAviso {
  /// Aviso dentro de la app y refresco de lo afectado.
  mostrar,

  /// Tipo apagado o conversación abierta: solo se refresca.
  soloRefrescar,

  /// Sin sesión o repetido: nada.
  descartar,
}

const _avisosRecordados = 100;

/// Decide qué avisos se muestran (spec 024, R-07 a R-10). Los identificadores
/// de los ya vistos viven solo en memoria y se olvidan al cerrar la sesión.
class PresentadorAvisos extends Notifier<void> {
  var _vistos = <String>{};

  @override
  void build() {
    ref.watch(sesionIniciadaProvider);
    _vistos = <String>{};
  }

  DecisionAviso recibir(CargaAviso carga) {
    if (!ref.read(sesionIniciadaProvider) || !_vistos.add(carga.aviso)) {
      return DecisionAviso.descartar;
    }
    if (_vistos.length > _avisosRecordados) _vistos.remove(_vistos.first);
    final basica = CargaNotificacion(
      tipo: carga.evento.tipo,
      destino: DestinoNotificacion.inicio,
      conversacion: carga.conversacion?.valor,
    );
    return ref.read(debeMostrarNotificacionProvider(basica))
        ? DecisionAviso.mostrar
        : DecisionAviso.soloRefrescar;
  }
}

final presentadorAvisosProvider = NotifierProvider<PresentadorAvisos, void>(
  PresentadorAvisos.new,
);
