import 'package:app/core/validacion/validadores.dart';

import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/asistente/asistente.dart'
    show BorradorCotizacionIa;
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/features/maqueta/bandeja_trabajo_real.dart';
import 'package:app/features/maqueta/reportar_respuesta_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/maqueta/usar_texto_ia.dart';
import 'package:app/features/reportes/reportes.dart' show FuncionDelAsistente;
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// El detalle de una solicitud para el técnico y el envío de su cotización
/// (spec 046). Todo vive en memoria: nada se guarda ni se registra.
class CotizarReal extends ConsumerWidget {
  const CotizarReal({super.key, required this.solicitudId});

  final String solicitudId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final proveedor = solicitudParaCotizarProvider(solicitudId);
    return ref
        .watch(proveedor)
        .when(
          skipLoadingOnRefresh: false,
          loading: () => sMut(t.cotizarCargando),
          error: (e, _) => stack([
            NoteK('red', 'help', mensajeDeError(t, e)),
            if (e is! NoEncontradoFailure && e is! SinPerfilTecnicoFailure)
              BtnK(
                t.bloqueosReintentar,
                () => ref.invalidate(proveedor),
                kind: Bk.sec,
              ),
          ], gap: 8),
          data: (s) => stack([_Detalle(s), _Envio(s)], gap: 16),
        );
  }
}

class _Detalle extends StatelessWidget {
  const _Detalle(this.solicitud);

  final SolicitudParaCotizar solicitud;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CardK(
      child: stack([
        // Como en la maqueta: el oficio en píldora, lo que escribió el
        // cliente y la colonia con su preferencia. Sin nombre ni distancia:
        // el servidor no los manda a quien cotiza (spec 046, CA-01).
        Align(
          alignment: Alignment.centerLeft,
          child: Pill(solicitud.oficio, size: 14),
        ),
        T('“${solicitud.descripcion}”'),
        sMut(
          [
            solicitud.colonia,
            t.cotizarPrefiere(
              t.cotizarCuando(
                fechaLegible(context, solicitud.dia),
                t.cotizarFranja(solicitud.franja),
              ),
            ),
          ].join(' · '),
        ),
        if (solicitud.fotos.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (i, foto) in solicitud.fotos.indexed)
                Image.network(
                  foto.url,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  semanticLabel: t.cotizarFotoDe(i + 1),
                  errorBuilder: (_, _, _) => Semantics(
                    label: t.cotizarFotoDe(i + 1),
                    child: const SizedBox.square(
                      dimension: 96,
                      child: Icon(Icons.image_not_supported_outlined),
                    ),
                  ),
                ),
            ],
          ),
      ], gap: 8),
    );
  }
}

/// El formulario, o lo que lo reemplaza cuando ya no se puede enviar.
class _Envio extends ConsumerStatefulWidget {
  const _Envio(this.solicitud);

  final SolicitudParaCotizar solicitud;

  @override
  ConsumerState<_Envio> createState() => _EnvioState();
}

class _EnvioState extends ConsumerState<_Envio> {
  final _precio = TextEditingController();
  final _minimo = TextEditingController();
  final _maximo = TextEditingController();
  final _hora = TextEditingController();
  TipoPrecio _tipo = TipoPrecio.fijo;
  String? _dia;
  Set<CampoCotizacion> _errores = const {};
  bool _enviando = false;
  Failure? _falla;
  CotizacionPropia? _enviada;

  /// El borrador de IA ya puesto en el formulario (spec 042, USO-02) y si su
  /// precio hubo que ajustarlo a los topes de la app.
  BorradorCotizacionIa? _borradorUsado;
  bool _precioAjustado = false;

  @override
  void dispose() {
    for (final c in [_precio, _minimo, _maximo, _hora]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando) return;
    final revision = revisarCotizacion(
      tipo: _tipo,
      precio: _precio.text,
      precioMin: _minimo.text,
      precioMax: _maximo.text,
      dia: _dia,
      hora: _hora.text,
    );
    final nueva = revision.cotizacion;
    setState(() {
      _errores = revision.errores;
      _falla = null;
      _enviando = nueva != null;
    });
    if (nueva == null) return;
    // El contenedor sigue vivo aunque la persona salga antes de la respuesta.
    final contenedor = ProviderScope.containerOf(context, listen: false);
    try {
      final enviada = await ref
          .read(cotizarRepositoryProvider)
          .enviar(widget.solicitud.id, nueva);
      _refrescarListas(contenedor);
      contenedor.read(borradorParaCotizarProvider.notifier).olvidar();
      if (mounted) setState(() => _enviada = enviada);
    } on Failure catch (falla) {
      // El servidor dice que las listas que se ven ya no son ciertas.
      if (falla is CotizacionNoPermitidaFailure ||
          falla is NoEncontradoFailure) {
        _refrescarListas(contenedor);
      }
      if (mounted) setState(() => _falla = falla);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  /// «Usar este rango»: cambia el formulario a rango con esos montos. No
  /// envía nada (spec 038, enmienda 2026-11-27).
  void _usarRango(int minimo, int maximo) => setState(() {
    _tipo = TipoPrecio.rango;
    _minimo.text = '$minimo';
    _maximo.text = '$maximo';
  });

  /// USO-02: el precio del borrador va al formulario, dentro de los topes de
  /// la app (de la visita si el tipo es visita); el tiempo, el día y la nota no
  /// tienen campo y se muestran aparte. No envía nada.
  void _usarBorrador(BorradorCotizacionIa borrador) {
    final visita = _tipo == TipoPrecio.visita;
    final pedido = borrador.precioSugerido.round();
    final precio = pedido.clamp(
      visita ? visitaMinima : montoMinimo,
      visita ? visitaMaxima : montoMaximo,
    );
    setState(() {
      if (_tipo == TipoPrecio.rango) _tipo = TipoPrecio.fijo;
      _precio.text = '$precio';
      _errores = {..._errores}..remove(CampoCotizacion.precio);
      _borradorUsado = borrador;
      _precioAjustado = precio != pedido;
    });
  }

  void _refrescarListas(ProviderContainer contenedor) => contenedor
    ..invalidate(solicitudesRecibidasProvider)
    ..invalidate(cotizacionesEnviadasProvider)
    ..invalidate(resumenTrabajoProvider);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final propias = ref.watch(cotizacionesEnviadasProvider).value?.items;
    final enviada = _enviada;
    if (enviada != null) {
      return stack([
        NoteK('green', 'check', t.cotizarEnviada),
        TarjetaDeCotizacionPropia(enviada),
        sMut(
          enviada.requiereAprobacion ?? false
              ? t.cotizarRequiereAprobacion
              : t.cotizarSinAprobacion,
        ),
      ], gap: 8);
    }
    final propia = propias
        ?.where((c) => c.solicitudId == widget.solicitud.id)
        .firstOrNull;
    if (propia != null) {
      return stack([
        NoteK('amber', 'help', t.cotizarYaCotizada),
        TarjetaDeCotizacionPropia(propia),
      ], gap: 8);
    }
    final falla = _falla;
    if (falla is CotizacionNoPermitidaFailure ||
        falla is NoEncontradoFailure ||
        falla is SinPerfilTecnicoFailure) {
      return NoteK('red', 'help', mensajeDeError(t, falla!));
    }
    final rango = _tipo == TipoPrecio.rango;
    final visita = _tipo == TipoPrecio.visita;
    final guardado = ref.watch(borradorParaCotizarProvider);
    final borrador = guardado?.solicitudId == widget.solicitud.id
        ? guardado?.borrador
        : null;
    final dias = diasParaCotizar(
      widget.solicitud.dia,
      ref.watch(relojCotizarProvider)(),
    );
    return stack([
      if (borrador != null && ref.watch(asistenteDisponibleProvider))
        BtnK(
          t.usoBorrador,
          () => _usarBorrador(borrador),
          kind: Bk.sec,
          icon: 'sparkle',
        ),
      if (_borradorUsado case final usado?)
        _BorradorUsado(usado, _precioAjustado),
      labT(t.cotizarTipoLabel),
      _opciones([
        for (final tipo in TipoPrecio.values)
          (t.cotizarTipo(tipo.name), _tipo == tipo, () => _tipo = tipo),
      ]),
      if (widget.solicitud.oficioClave.isNotEmpty)
        _ReferenciaDeMercado(
          oficio: widget.solicitud.oficioClave,
          tipo: _tipo,
          alUsarRango: _usarRango,
        ),
      // ASI-04 (spec 042): el rango del oficio y del tipo de precio elegido.
      if (widget.solicitud.oficioClave.isNotEmpty &&
          ref.watch(asistenteDisponibleProvider))
        BtnK(
          t.asistenteRangoTitulo,
          () => unawaited(
            context.push(
              RAsistente.rango(widget.solicitud.oficioClave, _tipo.name),
            ),
          ),
          kind: Bk.sec,
          icon: 'sparkle',
        ),
      if (!rango)
        _monto(
          visita ? t.cotizarPrecioVisita : t.cotizarPrecio,
          _precio,
          CampoCotizacion.precio,
          visita
              ? t.cotizarErrorMontoVisita(visitaMinima, visitaMaxima)
              : t.cotizarErrorMonto,
          ayuda: visita
              ? t.cotizarPrecioVisitaRango(visitaMinima, visitaMaxima)
              : null,
        ),
      if (rango) ...[
        _monto(
          t.cotizarPrecioMin,
          _minimo,
          CampoCotizacion.precioMin,
          t.cotizarErrorMonto,
        ),
        _monto(
          t.cotizarPrecioMax,
          _maximo,
          CampoCotizacion.precioMax,
          t.cotizarErrorMaximo,
        ),
      ],
      labT(t.cotizarDia),
      if (dias.isEmpty) sMut(t.cotizarSinDias),
      _opciones([
        for (final dia in dias)
          (fechaLegible(context, dia), _dia == dia, () => _dia = dia),
      ]),
      if (_errores.contains(CampoCotizacion.dia)) sMut(t.cotizarErrorDia),
      FieldK(
        label: t.cotizarHora,
        tipo: TipoCampo.hora,
        c: _hora,
        help: t.cotizarHoraAyuda,
        keyboard: TextInputType.number,
        maxLen: 5,
        err: _errores.contains(CampoCotizacion.hora)
            ? t.cotizarErrorHora
            : null,
      ),
      if (falla != null) NoteK('red', 'help', mensajeDeError(t, falla)),
      BtnK(t.cotizarEnviar, _enviar, busy: _enviando),
    ], gap: 10);
  }

  Widget _opciones(List<(String, bool, VoidCallback)> opciones) => Wrap(
    spacing: 8,
    children: [
      for (final (texto, elegida, elegir) in opciones)
        ChoiceChip(
          label: Text(texto),
          selected: elegida,
          materialTapTargetSize: MaterialTapTargetSize.padded,
          onSelected: (_) => setState(elegir),
        ),
    ],
  );

  Widget _monto(
    String etiqueta,
    TextEditingController c,
    CampoCotizacion campo,
    String error, {
    String? ayuda,
  }) => FieldK(
    key: ValueKey(campo),
    label: etiqueta,
    tipo: TipoCampo.monto,
    help: ayuda,
    c: c,
    keyboard: TextInputType.number,
    maxLen: 6,
    err: _errores.contains(campo) ? error : null,
  );
}

/// La tarjeta de referencia de mercado dentro del formulario (spec 038, D-03).
/// Una falla nunca impide cotizar: solo se muestra el mensaje (CA-F02).
class _ReferenciaDeMercado extends ConsumerWidget {
  const _ReferenciaDeMercado({
    required this.oficio,
    required this.tipo,
    required this.alUsarRango,
  });

  final String oficio;
  final TipoPrecio tipo;
  final void Function(int minimo, int maximo) alUsarRango;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final proveedor = referenciaDeMercadoProvider((oficio: oficio, tipo: tipo));
    final contenido = ref
        .watch(proveedor)
        .when(
          loading: () => <Widget>[],
          // CA-13: con una falla o sin conexión se puede volver a pedir. Un
          // 403 o un 404 no cambian al repetir, así que ahí no se ofrece.
          error: (e, _) => [
            sMut(mensajeDeError(t, e)),
            if (e is! AccesoDenegadoFailure && e is! NoEncontradoFailure)
              BtnK(
                t.bloqueosReintentar,
                () => ref.invalidate(proveedor),
                kind: Bk.sec,
                sm: true,
                auto: true,
              ),
          ],
          data: (r) => _textos(t, r),
        );
    if (contenido.isEmpty) return const SizedBox.shrink();
    return CardK(
      child: stack([labT(t.cotizarReferenciaTitulo), ...contenido], gap: 6),
    );
  }

  List<Widget> _textos(AppLocalizations t, ReferenciaDeMercado r) {
    final p25 = r.p25, mediana = r.mediana, p75 = r.p75;
    if (r.origen == OrigenReferencia.sinDatos ||
        p25 == null ||
        mediana == null ||
        p75 == null) {
      return [T(t.cotizarReferenciaSinDatos)];
    }
    return [
      if (r.origen == OrigenReferencia.categoria)
        sMut(t.cotizarReferenciaCategoria),
      T(t.cotizarReferenciaRango(p25, p75, mediana)),
      if (r.tieneRango)
        BtnK(
          t.cotizarReferenciaUsarRango,
          () => alUsarRango(p25, p75),
          kind: Bk.sec,
          sm: true,
          auto: true,
        ),
    ];
  }
}

/// Lo del borrador que el formulario no tiene como campo (tiempo, día y nota),
/// a la vista mientras se arma la cotización. Se puede reportar (USO-04).
class _BorradorUsado extends StatelessWidget {
  const _BorradorUsado(this.borrador, this.precioAjustado);

  final BorradorCotizacionIa borrador;
  final bool precioAjustado;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CardK(
      child: stack([
        NoteK('blue', 'check', t.usoBorradorListo),
        if (precioAjustado) NoteK('amber', 'help', t.usoBorradorAjustado),
        labT(t.usoBorradorReferencia),
        T('${t.asistenteTiempo}: ${borrador.tiempoEstimado}'),
        T('${t.asistenteDia}: ${borrador.dia}'),
        T('${t.asistenteNota}: ${borrador.nota}'),
        BotonReportarRespuesta(
          texto: [
            borrador.explicacion,
            '${t.asistentePrecio}: ${borrador.precioSugerido}',
            '${t.asistenteTiempo}: ${borrador.tiempoEstimado}',
            '${t.asistenteDia}: ${borrador.dia}',
            '${t.asistenteNota}: ${borrador.nota}',
          ].join('\n'),
          funcion: FuncionDelAsistente.borrador,
        ),
      ], gap: 6),
    );
  }
}
