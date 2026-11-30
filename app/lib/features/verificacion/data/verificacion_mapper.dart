import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/contrato_json.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/verificacion.dart';

/// Contrato de backend 025 → dominio. Lo que no cumple el contrato es un
/// [DatosInvalidosFailure].
const _estados = {
  'sin_verificar': EstadoDeVerificacion.sinVerificar,
  'en_captura': EstadoDeVerificacion.enCaptura,
  'en_revision': EstadoDeVerificacion.enRevision,
  'verificada': EstadoDeVerificacion.verificada,
  'no_verificada': EstadoDeVerificacion.noVerificada,
};

T _obligatorio<T>(T? valor) => valor ?? (throw const DatosInvalidosFailure());

TipoDeFoto _tipo(Object? valor) =>
    _obligatorio(TipoDeFoto.values.where((t) => t.codigo == valor).firstOrNull);

EstadoDeFoto _estadoDeFoto(Object? valor) =>
    _obligatorio(EstadoDeFoto.values.where((e) => e.name == valor).firstOrNull);

Verificacion verificacionDelContrato(Object? json) {
  final m = objetoDelContrato(json);
  final enviado = m['enviadoEn'];
  return Verificacion(
    estado: _obligatorio(_estados[m['estado']]),
    motivo: textoOpcional(m['motivo']),
    consejos: [
      for (final c in listaDelContrato(m['consejos'])) textoObligatorio(c),
    ],
    nivel: NivelDeVerificacion.leer(textoOpcional(m['nivel'])),
    nivelOtorgado: textoOpcional(m['nivelOtorgado']),
    fotos: {
      for (final f in listaDelContrato(m['fotos']).map(objetoDelContrato))
        _tipo(f['tipo']): _estadoDeFoto(f['estado']),
    },
    enviadoEn: enviado == null ? null : fechaHoraObligatoria(enviado),
    puedeReintentar: booleanoObligatorio(m['puedeReintentar']),
  );
}

/// El 201 de la creación. Debe traer un enlace `https` por cada foto del
/// [nivel] pedido.
CapturaCreada capturaDelContrato(Object? json, NivelDeVerificacion nivel) {
  final m = objetoDelContrato(json);
  final subidas = {
    for (final s in listaDelContrato(m['fotos']).map(_subida)) s.tipo: s,
  };
  if (!nivel.fotos.every(subidas.containsKey)) {
    throw const DatosInvalidosFailure();
  }
  return CapturaCreada(id: textoObligatorio(m['id']), subidas: subidas);
}

Subida _subida(Object? json) {
  final m = objetoDelContrato(json);
  final url = Uri.tryParse(textoObligatorio(m['urlSubida']));
  if (url == null || url.scheme != 'https' || url.host.isEmpty) {
    throw const DatosInvalidosFailure();
  }
  return Subida(
    tipo: _tipo(m['tipo']),
    url: url,
    venceEn: fechaHoraObligatoria(m['venceEn']),
    encabezados: {
      for (final MapEntry(:key, :value) in objetoDelContrato(
        m['encabezados'],
      ).entries)
        '$key': textoObligatorio(value),
    },
  );
}
