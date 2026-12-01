import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/verificacion/domain/consentimiento.dart';
import 'package:app/features/verificacion/domain/curp.dart';
import 'package:app/features/verificacion/domain/envio.dart';
import 'package:app/features/verificacion/domain/foto_de_verificacion.dart';
import 'package:app/features/verificacion/domain/revision_foto.dart';
import 'package:app/features/verificacion/domain/verificacion.dart';
import 'package:app/features/verificacion/presentation/estado_de_envio.dart';
import 'package:app/features/verificacion/presentation/verificacion_controller.dart';
import 'package:app/features/verificacion/verificacion_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// El envío de la verificación (spec 018). Todo vive en memoria y se descarta
/// al salir o al cambiar la sesión (R-06 y CA-19). Nada se reintenta solo.
class EnvioDeVerificacionController extends Notifier<EstadoDeEnvio> {
  Consentimiento? _consentimiento;

  /// Solo hasta que el servidor responde a la creación (R-18).
  Curp? _curp;
  CapturaCreada? _captura;
  final _subidas = <TipoDeFoto>{};
  final _confirmadas = <TipoDeFoto>{};
  TipoDeFoto? _enCurso;

  @override
  EstadoDeEnvio build() {
    ref.watch(sesionProvider.select((tokens) => tokens != null));
    final fotos = ref.watch(fotosDeVerificacionProvider);
    ref.onDispose(() {
      _consentimiento = null;
      _curp = null;
      _olvidarCaptura();
      unawaited(fotos.borrarTodas());
    });
    return const EstadoDeEnvio();
  }

  /// Termina el paso 1. Sin el envío disponible o sin consentimiento no pasa
  /// nada.
  void continuar(
    NivelDeVerificacion nivel,
    Consentimiento consentimiento,
    Curp curp,
  ) {
    if (!ref.read(envioDeVerificacionDisponibleProvider)) return;
    if (!consentimiento.aceptaBiometria) return;
    _consentimiento = consentimiento;
    _curp = curp;
    _mostrarFotos(nivel, state.nivel == nivel ? state.fotos : const {});
  }

  /// Abre la cámara para la foto que toca.
  Future<void> tomarFoto() async {
    final tipo = state.actual;
    if (_consentimiento == null || tipo == null || state.tomando) return;
    final ref = this.ref;
    state = _capturando(tipo, tomando: true);
    final resultado = await ref.read(fotosDeVerificacionProvider).tomar(tipo);
    if (!ref.mounted) return;
    switch (resultado) {
      case FotoTomada(:final foto):
        _mostrarFotos(state.nivel, {...state.fotos, tipo: foto});
      case FotoNoAceptada(:final codigo):
        state = _capturando(tipo, rechazo: codigo);
      case SinCamara():
        state = _capturando(tipo, sinCamara: true);
      case CapturaCancelada():
        state = _capturando(tipo);
    }
  }

  /// Vuelve a pedir una foto que el servidor todavía no confirmó.
  void repetir(TipoDeFoto tipo) {
    if (state.enviando || _confirmadas.contains(tipo)) return;
    _subidas.remove(tipo);
    _mostrarFotos(state.nivel, {...state.fotos}..remove(tipo));
  }

  /// Crea (si hace falta), sube y confirma cada foto y envía (CA-04). Un
  /// segundo toque no hace nada (R-16).
  Future<void> enviar() async {
    if (state.enviando || state.paso != PasoDeEnvio.revision) return;
    final ref = this.ref;
    final subida = ref.read(subidaDeVerificacionProvider);
    if (subida == null) return;
    final repositorio = ref.read(verificacionRepositoryProvider);
    state = _revision(enviando: true);
    try {
      final captura = _captura ?? await _crear(ref, repositorio);
      if (captura == null) return;
      for (final (i, tipo) in state.nivel.fotos.indexed) {
        if (_confirmadas.contains(tipo)) continue;
        _enCurso = tipo;
        state = _revision(enviando: true, subiendo: i + 1);
        await _subirYConfirmar(ref, repositorio, subida, captura, tipo);
        if (!ref.mounted) return;
      }
      await repositorio.enviar(captura.id);
      if (!ref.mounted) return;
      _olvidarCaptura();
      state = EstadoDeEnvio(paso: PasoDeEnvio.enviada, nivel: state.nivel);
      ref.invalidate(verificacionControllerProvider);
    } on Failure catch (falla) {
      if (ref.mounted) await _resolver(ref, falla);
    }
  }

  /// La CURP se descarta en cuanto el servidor responde, bien o mal. Solo sin
  /// respuesta (sin conexión) se conserva para que la persona reintente.
  /// Devuelve `null` si la pantalla ya se cerró.
  Future<CapturaCreada?> _crear(
    Ref ref,
    VerificacionRepository repositorio,
  ) async {
    final consentimiento = _consentimiento;
    final curp = _curp;
    if (consentimiento == null || curp == null) {
      throw const AvisoNoAceptadoFailure();
    }
    try {
      final captura = await repositorio.crear(
        state.nivel,
        consentimiento,
        curp,
      );
      if (!ref.mounted) return null;
      _curp = null;
      return _captura = captura;
    } on ServicioNoDisponibleFailure {
      rethrow;
    } on Failure {
      if (ref.mounted) _curp = null;
      rethrow;
    }
  }

  /// Sube y confirma una foto. Si el servidor dice que no le llegó, la vuelve
  /// a subir **una sola vez**; una ya confirmada cuenta como lista (CA-24).
  Future<void> _subirYConfirmar(
    Ref ref,
    VerificacionRepository repositorio,
    SubidaDeVerificacion subida,
    CapturaCreada captura,
    TipoDeFoto tipo,
  ) async {
    final foto = state.fotos[tipo]!;
    for (var intento = 0; ref.mounted; intento++) {
      if (!_subidas.contains(tipo)) {
        await subida.subir(captura.subidas[tipo]!, foto);
        if (!ref.mounted) return;
        _subidas.add(tipo);
      }
      try {
        await repositorio.confirmarFoto(captura.id, tipo);
        break;
      } on VerificacionRechazadaFailure catch (falla) {
        if (falla.motivo == MotivoDeVerificacion.fotoYaConfirmada) break;
        final repetible = falla.motivo == MotivoDeVerificacion.fotoNoSubida;
        if (!repetible || intento > 0 || !ref.mounted) rethrow;
        _subidas.remove(tipo);
      }
    }
    if (ref.mounted) _confirmadas.add(tipo);
  }

  Future<void> _resolver(Ref ref, Failure falla) async {
    final motivo = falla is VerificacionRechazadaFailure ? falla.motivo : null;
    switch (motivo) {
      case MotivoDeVerificacion.capturaVencida:
        _volverAEmpezar(falla);
      case MotivoDeVerificacion.fotoNoValida:
        _repetirPor(falla, {?_enCurso});
      case MotivoDeVerificacion.faltanFotos:
        await _volverALaQueFalta(ref, falla);
      case MotivoDeVerificacion.enRevision ||
          MotivoDeVerificacion.yaVerificada ||
          MotivoDeVerificacion.yaCompleta ||
          MotivoDeVerificacion.eliminacionProgramada:
        _cerrar(ref, falla);
      case _:
        falla is NoEncontradoFailure
            ? _volverAEmpezar(falla)
            : _quedarse(falla);
    }
  }

  /// Sin captura y sin CURP (o si el aviso ya no vale) hay que pasar otra vez
  /// por el paso 1; las fotos se conservan en memoria.
  void _quedarse(Failure falla) {
    final alPasoUno =
        falla is AvisoNoAceptadoFailure || (_captura == null && _curp == null);
    state = alPasoUno
        ? EstadoDeEnvio(nivel: state.nivel, fotos: state.fotos, error: falla)
        : _revision(error: falla);
  }

  /// La captura venció: se descarta todo y una creación nueva cancela la
  /// anterior en el servidor (R-09).
  void _volverAEmpezar(Failure falla) {
    _olvidarCaptura();
    _curp = null;
    state = EstadoDeEnvio(nivel: state.nivel, error: falla);
  }

  void _cerrar(Ref ref, Failure falla) {
    _olvidarCaptura();
    _curp = null;
    state = EstadoDeEnvio(
      paso: PasoDeEnvio.cerrado,
      nivel: state.nivel,
      error: falla,
    );
    ref.invalidate(verificacionControllerProvider);
  }

  /// Pregunta al servidor qué fotos no tiene cifradas, sin crear otra
  /// verificación.
  Future<void> _volverALaQueFalta(Ref ref, Failure falla) async {
    try {
      final actual = await ref.read(verificacionRepositoryProvider).miEstado();
      if (!ref.mounted) return;
      _repetirPor(falla, {
        for (final tipo in state.nivel.fotos)
          if (actual.fotos[tipo] != EstadoDeFoto.cifrada) tipo,
      });
    } on Failure {
      if (ref.mounted) state = _revision(error: falla);
    }
  }

  void _repetirPor(Failure falla, Set<TipoDeFoto> tipos) {
    if (tipos.isEmpty) {
      state = _revision(error: falla);
      return;
    }
    _subidas.removeAll(tipos);
    _confirmadas.removeAll(tipos);
    final fotos = {...state.fotos}..removeWhere((t, _) => tipos.contains(t));
    _mostrarFotos(state.nivel, fotos, error: falla);
  }

  void _olvidarCaptura() {
    _captura = null;
    _enCurso = null;
    _subidas.clear();
    _confirmadas.clear();
  }

  /// La captura de la foto que falta o, con todas, la revisión.
  void _mostrarFotos(
    NivelDeVerificacion nivel,
    Map<TipoDeFoto, FotoDeVerificacion> fotos, {
    Failure? error,
  }) {
    final falta = nivel.fotos.where((t) => !fotos.containsKey(t)).firstOrNull;
    state = EstadoDeEnvio(
      paso: falta == null ? PasoDeEnvio.revision : PasoDeEnvio.captura,
      nivel: nivel,
      fotos: Map.unmodifiable(fotos),
      confirmadas: Set.unmodifiable(_confirmadas),
      actual: falta,
      error: error,
    );
  }

  EstadoDeEnvio _capturando(
    TipoDeFoto tipo, {
    CodigoDeRevision? rechazo,
    bool sinCamara = false,
    bool tomando = false,
  }) => EstadoDeEnvio(
    paso: PasoDeEnvio.captura,
    nivel: state.nivel,
    fotos: state.fotos,
    confirmadas: state.confirmadas,
    actual: tipo,
    rechazo: rechazo,
    sinCamara: sinCamara,
    tomando: tomando,
  );

  EstadoDeEnvio _revision({
    bool enviando = false,
    int subiendo = 0,
    Failure? error,
  }) => EstadoDeEnvio(
    paso: PasoDeEnvio.revision,
    nivel: state.nivel,
    fotos: state.fotos,
    confirmadas: Set.unmodifiable(_confirmadas),
    enviando: enviando,
    subiendo: subiendo,
    error: error,
  );
}

final envioDeVerificacionControllerProvider =
    NotifierProvider.autoDispose<EnvioDeVerificacionController, EstadoDeEnvio>(
      EnvioDeVerificacionController.new,
    );
