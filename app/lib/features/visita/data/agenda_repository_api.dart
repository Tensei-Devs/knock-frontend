import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/contrato_json.dart';
import 'package:app/features/visita/domain/agenda.dart';
import 'package:http/http.dart' as http;

class AgendaRepositoryApi implements AgendaRepository {
  const AgendaRepositoryApi({required this.transporte, required this.url});
  final http.Client transporte;
  final String url;

  @override
  Future<PaginaAgenda> listar({String? cursor}) async {
    final respuesta = await enviarJsonONoEncontrado(
      transporte,
      url,
      'GET',
      'agenda',
      consulta: cursor == null ? null : {'Cursor': cursor},
    );
    final m = objetoDelContrato(respuesta.json);
    return PaginaAgenda([
      for (final item in listaDelContrato(m['items']))
        _visita(objetoDelContrato(item)),
    ], textoOpcional(m['nextCursor']));
  }

  static VisitaAgenda _visita(Map<Object?, Object?> m) {
    final precio = m['precio'];
    final numero = precio is int ? precio : int.tryParse('$precio');
    if (!m.containsKey('precio') || (precio != null && numero == null)) {
      throw const DatosInvalidosFailure();
    }
    return VisitaAgenda(
      id: textoObligatorio(m['id']),
      estado: textoObligatorio(m['estado']),
      modalidad: textoObligatorio(m['modalidad']),
      fechaHora: fechaHoraObligatoria(m['fechaHora']),
      dia: textoObligatorio(m['dia']),
      hora: textoObligatorio(m['hora']),
      precio: numero,
      zona: _zona(m['zona']),
    );
  }

  /// Sin `zona`, o con una que no sirve para el mapa, la visita queda solo en
  /// la lista (spec 040, CA-E02).
  static ZonaDeAgenda? _zona(Object? valor) {
    if (valor is! Map) return null;
    final lat = _numero(valor['lat']);
    final lng = _numero(valor['lng']);
    if (lat == null || lng == null) return null;
    if (lat.abs() > 90 || lng.abs() > 180) return null;
    return ZonaDeAgenda(lat: lat, lng: lng);
  }

  static double? _numero(Object? valor) {
    final numero = valor is num ? valor.toDouble() : double.tryParse('$valor');
    return numero != null && numero.isFinite ? numero : null;
  }
}
