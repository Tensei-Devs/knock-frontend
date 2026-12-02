import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/actividad/actividad.dart';
import 'package:app/features/maqueta/reportar_respuesta_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/reportes/reportes.dart' show FuncionDelAsistente;
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// «Sugerir oficio con mi foto» en el paso «Qué pasa» (spec 051). Pide
/// permiso antes de cada envío y no lo recuerda (CA-03), sube la foto
/// principal con [subir] (la misma subida que usará la solicitud, sin
/// repetirla, CA-04), llama **una vez** a la ruta y muestra hasta tres
/// oficios con el rótulo de su fuente. La sugerencia no cambia nada hasta que
/// la persona toca un oficio (CA-08). Todo vive en memoria.
class SugerirOficioReal extends ConsumerStatefulWidget {
  const SugerirOficioReal({
    super.key,
    required this.fotoPrincipal,
    required this.descripcion,
    required this.subir,
    required this.oficioElegido,
    required this.alElegir,
    this.elegible,
  });

  /// Ruta local de la primera foto ya preparada (spec 015, R-03).
  final String fotoPrincipal;
  final String descripcion;

  /// Sube la foto y devuelve su `archivoId`, o el que ya tenía.
  final Future<String> Function(String rutaLocal) subir;
  final String? oficioElegido;
  final ValueChanged<String> alElegir;

  /// Si se da, solo se ofrecen los oficios que el formulario puede elegir,
  /// en el orden recibido; sin ninguno se muestra el texto neutro.
  final bool Function(String oficioClave)? elegible;

  @override
  ConsumerState<SugerirOficioReal> createState() => _SugerirOficioRealState();
}

class _SugerirOficioRealState extends ConsumerState<SugerirOficioReal> {
  bool _enviando = false;
  SugerenciaDeOficio? _resultado;
  String? _error;

  Future<void> _pedir() async {
    if (_enviando) return;
    final t = AppLocalizations.of(context);
    final acepta = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        // El aviso es largo: al 200 % se desplaza en vez de desbordarse.
        scrollable: true,
        title: Text(t.sugerenciaOficioAvisoTitulo),
        content: Text(t.sugerenciaOficioAvisoTexto),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.sugerenciaOficioNoEnviar),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.sugerenciaOficioEnviar),
          ),
        ],
      ),
    );
    if (acepta != true || !mounted) return;
    setState(() {
      _enviando = true;
      _error = null;
      _resultado = null;
    });
    final repositorio = ref.read(sugerenciaOficioRepositoryProvider);
    try {
      final archivoId = await widget.subir(widget.fotoPrincipal);
      final resultado = await repositorio.sugerir(
        archivoId: archivoId,
        texto: widget.descripcion,
      );
      if (mounted) setState(() => _resultado = resultado);
    } on Failure catch (falla) {
      if (mounted) setState(() => _error = _textoDeError(t, falla));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  /// Ningún error se reintenta solo ni muestra un resultado local (CA-09).
  static String _textoDeError(AppLocalizations t, Failure falla) =>
      switch (falla) {
        NoEncontradoFailure() => t.sugerenciaOficioFotoNoUsable,
        DatosRechazadosFailure() => t.sugerenciaOficioNoSePudo,
        DemasiadosIntentosFailure(:final espera?) => t.sugerenciaOficioEspera(
          espera.inSeconds.clamp(1, 3600),
        ),
        ServicioNoDisponibleFailure() => t.sugerenciaOficioNoDisponible,
        // La subida falla como en la spec 015 (CA-22), moderación incluida.
        _ => mensajeDeError(t, falla),
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final resultado = _resultado;
    final elegible = widget.elegible;
    final oficios = [
      ...?resultado?.sugerencias.where(
        (o) => elegible == null || elegible(o.oficioClave),
      ),
    ];
    final hay = (resultado?.haySugerencia ?? false) && oficios.isNotEmpty;
    return stack([
      BtnK(
        t.sugerenciaOficioBoton,
        _enviando ? null : () => unawaited(_pedir()),
        kind: Bk.sec,
        icon: 'sparkle',
        busy: _enviando,
      ),
      if (_error case final error?) NoteK('red', 'help', error),
      if (resultado != null)
        // El rótulo y las sugerencias se leen juntos y se anuncian (CA-12).
        Semantics(
          liveRegion: true,
          container: true,
          child: hay
              ? stack([
                  sMut(
                    resultado.fuente == FuenteDeSugerencia.azureVision
                        ? t.sugerenciaOficioRotuloAzure
                        : t.sugerenciaOficioRotuloReglas,
                  ),
                  chipsWrap([
                    for (final o in oficios)
                      ChipK(
                        o.nombre,
                        on: widget.oficioElegido == o.oficioClave,
                        onTap: () => widget.alElegir(o.oficioClave),
                      ),
                  ]),
                  BotonReportarRespuesta(
                    texto: oficios.map((o) => o.nombre).join(', '),
                    funcion: FuncionDelAsistente.sugerenciaDeOficio,
                  ),
                ], gap: 8)
              : sMut(t.sugerenciaOficioSinSugerencia),
        ),
    ], gap: 10);
  }
}
