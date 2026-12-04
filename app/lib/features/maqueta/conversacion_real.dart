import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/core/notificaciones/avisos_provider.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/core/config/bloqueo_en_chat.dart';
import 'package:app/core/config/modo_maqueta.dart';
import 'package:app/features/maqueta/asistente_real.dart';
import 'package:app/features/maqueta/bloqueo_de_chat_real.dart';
import 'package:app/features/maqueta/bloqueos_reales.dart';
import 'package:app/features/maqueta/datos.dart' show initials;
import 'package:app/features/maqueta/perfil_publico_real.dart';
import 'package:app/features/maqueta/reportes_reales.dart';
import 'package:app/features/maqueta/reportar_respuesta_real.dart';
import 'package:app/features/maqueta/sugerir_respuesta_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/maqueta/usar_texto_ia.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/features/reportes/reportes.dart' show FuncionDelAsistente;
import 'package:app/core/validacion/limites.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// La conversación de la spec 047. Todo lo que se ve viene del servidor y vive
/// solo en memoria.
class ConversacionReal extends ConsumerStatefulWidget {
  const ConversacionReal({
    super.key,
    required this.conversacionId,
    this.tecnicoId,
  });

  final String conversacionId;

  /// Solo se conoce al entrar desde la comparación: sin él no se ofrece
  /// «Ver su perfil» (CA-15).
  final String? tecnicoId;

  @override
  ConsumerState<ConversacionReal> createState() => _ConversacionRealState();
}

class _ConversacionRealState extends ConsumerState<ConversacionReal>
    with WidgetsBindingObserver {
  late final ConversacionController _controller;
  late final ConversacionAbiertaNotifier _abierta;
  bool _enPrimerPlano = true;
  bool _arriba = true;

  /// El campo del mensaje, para poder poner en él una respuesta sugerida (spec
  /// 042, USO-03), y la sugerencia puesta, que se puede reportar hasta que se
  /// envía el mensaje (USO-04).
  final _campo = TextEditingController();
  String? _sugerida;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final globo = ref.read(globoProvider.notifier);
    _controller = ConversacionController(
      conversacionId: widget.conversacionId,
      lectura: ref.read(lecturaDeConversacionProvider),
      envio: ref.read(envioDeMensajesProvider),
      canal: ref.read(canalMensajesProvider),
      alMarcarLeido: () => unawaited(globo.actualizar()),
    )..addListener(_actualizar);
    // Para no avisar de lo que ya se ve en vivo (specs 012, R-04 y 024).
    _abierta = ref.read(conversacionAbiertaProvider.notifier);
    unawaited(
      Future.microtask(() {
        if (mounted) _abierta.abrir(widget.conversacionId);
      }),
    );
    unawaited(_iniciar());
  }

  Future<void> _iniciar() async {
    await _controller.cargar();
    if (!mounted) return;
    final globo = ref.read(globoProvider);
    if (globo.conectado) {
      await _controller.canalConectado();
    } else if (globo.sinConexion) {
      _controller.canalCaido();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState estado) {
    _enPrimerPlano = estado == AppLifecycleState.resumed;
    _ajustarVisible();
  }

  /// Al volver a verse se marca lo pendiente y, si hay canal, se une de nuevo:
  /// mientras estaba tapada pudo perderse algún cambio.
  void _ajustarVisible() {
    final visible = _enPrimerPlano && _arriba;
    final vuelve = visible && !_controller.visible;
    _controller.visible = visible;
    if (vuelve && ref.read(globoProvider).conectado) {
      unawaited(_controller.canalConectado());
    }
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  void _alCambiarCanal(EstadoGlobo? anterior, EstadoGlobo actual) {
    if (actual.conectado && anterior?.conectado != true) {
      unawaited(_controller.canalConectado());
    } else if (!actual.conectado && actual.sinConexion) {
      _controller.canalCaido();
    }
  }

  Future<void> _refrescar() async {
    unawaited(ref.read(globoProvider.notifier).reintentar());
    await _controller.releer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final abierta = _abierta;
    final id = widget.conversacionId;
    // Fuera del desmontaje: ahí no se puede cambiar un proveedor.
    unawaited(Future.microtask(() => abierta.cerrar(id)));
    _controller
      ..removeListener(_actualizar)
      ..dispose();
    _campo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(globoProvider, _alCambiarCanal);
    final arriba = ModalRoute.isCurrentOf(context) ?? true;
    if (arriba != _arriba) {
      _arriba = arriba;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ajustarVisible();
      });
    }
    ref.listen(sesionProvider.select((s) => s != null), (_, conSesion) {
      if (!conSesion) _controller.limpiar();
    });
    final t = AppLocalizations.of(context);
    final estado = _controller.estado;
    final detalle = estado.detalle;
    if (detalle == null) {
      return Pg(
        backLabel: t.conversacionAtras,
        title: t.conversacionTitulo,
        scroll: false,
        pad: false,
        padBottom: 0,
        body: _sinDetalle(t, estado),
      );
    }
    // El encabezado del chat de la maqueta: volver, iniciales, nombre y
    // servicio.
    return Pg(
      noHeader: true,
      top: _Encabezado(
        nombre: _nombreDe(t, detalle),
        servicio: detalle.servicio,
        fotoUrl: detalle.contraparte.fotoUrl,
        menu: _menu(context, t, detalle),
      ),
      scroll: false,
      pad: false,
      padBottom: 0,
      body: _cuerpo(t, estado),
    );
  }

  Widget _sinDetalle(AppLocalizations t, EstadoDeConversacion estado) {
    final falla = estado.falla;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: stack([
          if (falla == null)
            sMut(t.conversacionCargando)
          else if (falla is NoEncontradoFailure)
            // La misma frase para una ajena o inexistente (CA-13).
            NoteK('amber', 'help', t.chatEnvioConversacionNoDisponible)
          else ...[
            NoteK('red', 'help', mensajeDeError(t, falla)),
            BtnK(t.bloqueosReintentar, _controller.cargar, kind: Bk.sec),
          ],
        ], gap: 12),
      ),
    );
  }

  Widget _cuerpo(AppLocalizations t, EstadoDeConversacion estado) {
    final detalle = estado.detalle!;
    final cerrada = detalle.cerrada || _controller.envio.estado.cerrada;
    final noDisponible = estado.falla is NoEncontradoFailure;
    return LayoutBuilder(
      builder: (context, medidas) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // El aviso del servidor siempre está a la vista (CA-03). Con texto
          // grande, cada franja se desplaza dentro de su límite.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: medidas.maxHeight * 0.3),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: stack([
                NoteK('amber', 'help', detalle.avisoSeguridad),
                if (estado.sinCanal) ...[
                  sMut(t.conversacionSinEnVivo),
                  BtnK(t.conversacionActualizar, _refrescar, kind: Bk.sec),
                ],
                if (noDisponible)
                  NoteK('red', 'help', t.chatEnvioConversacionNoDisponible),
              ], gap: 8),
            ),
          ),
          Expanded(child: _historial(t, estado, detalle)),
          if (!detalle.esCliente) _asistente(t, detalle),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: medidas.maxHeight * 0.45),
            child: SingleChildScrollView(
              reverse: true,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: cerrada || noDisponible
                  ? Semantics(
                      liveRegion: true,
                      child: sMut(_motivoDeCierre(t, detalle.motivoCierre)),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _respuestasRapidas(t, detalle),
                        ListenableBuilder(
                          listenable: _campo,
                          builder: (context, _) =>
                              _sugerida != null && _campo.text.trim().isNotEmpty
                              ? BotonReportarRespuesta(
                                  texto: _sugerida!,
                                  funcion: FuncionDelAsistente.asistente,
                                )
                              : const SizedBox.shrink(),
                        ),
                        CampoEnvioMensaje(
                          controller: _controller.envio,
                          mostrarEnviados: false,
                          texto: _campo,
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _historial(
    AppLocalizations t,
    EstadoDeConversacion estado,
    DetalleDeConversacion detalle,
  ) {
    final mensajes = estado.mensajes;
    if (mensajes.isEmpty) {
      return Center(
        child: SingleChildScrollView(child: sMut(t.conversacionSinMensajes)),
      );
    }
    final hayAnteriores = estado.siguiente != null;
    return NotificationListener<ScrollNotification>(
      onNotification: (aviso) {
        // La lista va invertida: el final del recorrido es lo más antiguo.
        if (aviso is ScrollUpdateNotification &&
            estado.fallaDeAnteriores == null &&
            aviso.metrics.pixels >= aviso.metrics.maxScrollExtent - 80) {
          unawaited(_controller.cargarAnteriores());
        }
        return false;
      },
      child: ListView.builder(
        reverse: true,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: mensajes.length + (hayAnteriores ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == mensajes.length) {
            return stack([
              if (estado.fallaDeAnteriores case final falla?)
                sMut(mensajeDeError(t, falla)),
              BtnK(
                t.conversacionVerAnteriores,
                estado.cargandoAnteriores ? null : _controller.cargarAnteriores,
                kind: Bk.ghost,
              ),
            ], gap: 4);
          }
          return _Burbuja(mensajes[mensajes.length - 1 - i], detalle);
        },
      ),
    );
  }

  /// Entradas del técnico al asistente (spec 042, ASI-02, ASI-03 y ASI-05).
  /// Las rutas son de la maqueta: sin ella no se ofrecen.
  Widget _asistente(AppLocalizations t, DetalleDeConversacion detalle) {
    if (!ref.watch(modoMaquetaProvider) ||
        !ref.watch(asistenteDisponibleProvider)) {
      return const SizedBox.shrink();
    }
    // Resumen y borrador leen el chat: el servidor solo entrega el de una
    // conversación abierta.
    final entradas = [
      if (!detalle.cerrada) ...[
        (t.asistenteResumenTitulo, RAsistente.resumen(widget.conversacionId)),
        (t.asistenteBorradorTitulo, RAsistente.borrador(widget.conversacionId)),
      ],
      (t.asistenteBitacoraTitulo, RAsistente.bitacora(detalle.solicitudId)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final (texto, ruta) in entradas)
            ActionChip(
              avatar: Icon(icn('sparkle'), size: 18),
              label: Text(texto),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onPressed: () {
                if (ruta == RAsistente.borrador(widget.conversacionId)) {
                  ref
                      .read(origenDelBorradorProvider.notifier)
                      .fijar(widget.conversacionId, detalle.solicitudId);
                }
                unawaited(context.push(ruta));
              },
            ),
        ],
      ),
    );
  }

  /// USO-03: pide una respuesta breve al asistente con lo último del chat y la
  /// deja en el campo del mensaje, sin enviarla.
  Future<void> _sugerir(DetalleDeConversacion detalle) async {
    final contexto = contextoDeChatParaSugerir(
      _controller.estado.mensajes,
      rolPropio: detalle.rol,
    );
    await hoja<void>(
      context,
      (ctx, _) => SugerirRespuestaReal(
        contexto: contexto,
        alUsar: (texto) {
          _sugerida = texto;
          _campo.text = combinarTextoDeIa(
            actual: _campo.text,
            nuevo: texto,
            uso: UsoDeTexto.agregar,
            maximo: limiteMensajeChat,
          );
          Navigator.pop(ctx);
          _actualizar();
        },
      ),
    );
  }

  Widget _respuestasRapidas(AppLocalizations t, DetalleDeConversacion detalle) {
    final textos = !detalle.esCliente
        ? [
            t.conversacionRapidaFoto,
            t.conversacionRapidaColonia,
            t.conversacionRapidaDia,
            t.conversacionRapidaMateriales,
          ]
        : detalle.visitaId == null
        ? [
            t.conversacionRapidaCuando,
            t.conversacionRapidaIncluye,
            t.conversacionRapidaTarda,
          ]
        : [
            t.conversacionRapidaEnCamino,
            t.conversacionRapidaIncluye,
            t.conversacionRapidaGracias,
          ];
    final ocupado = _controller.envio.estado.enviando;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          if (ref.watch(asistenteDisponibleProvider))
            ActionChip(
              avatar: Icon(icn('sparkle'), size: 18),
              label: Text(t.usoSugerir),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onPressed: () => unawaited(_sugerir(detalle)),
            ),
          for (final texto in textos)
            ActionChip(
              label: Text(texto),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onPressed: ocupado
                  ? null
                  : () => unawaited(_controller.envio.enviar(texto)),
            ),
        ],
      ),
    );
  }

  /// Solo lo que se puede cumplir; sin opciones no hay menú (spec 047,
  /// CA-15). Con `BLOQUEO_EN_CHAT` encendido, «Bloquear» va por conversación
  /// para los dos roles y sustituye al flujo por visita (spec 052, CA-02 y
  /// CA-12).
  Widget? _menu(
    BuildContext context,
    AppLocalizations t,
    DetalleDeConversacion detalle,
  ) {
    final tecnicoId = widget.tecnicoId;
    final visitaId = detalle.visitaId;
    final enChat = ref.watch(bloqueoEnChatActivoProvider);
    void abrir(WidgetBuilder pantalla) => unawaited(
      Navigator.of(context).push(MaterialPageRoute<void>(builder: pantalla)),
    );
    final opciones = <(String, VoidCallback)>[
      if (detalle.esCliente && tecnicoId != null)
        (
          t.conversacionVerPerfil,
          () => abrir(
            (_) => Pg(
              backLabel: t.conversacionAtras,
              title: _nombreDe(t, detalle),
              body: PerfilPublicoReal(tecnicoId: tecnicoId, conSesion: true),
            ),
          ),
        ),
      if (detalle.esCliente && visitaId != null)
        (
          t.conversacionReportar,
          () => abrir(
            (_) => ReportarReal(visitaId: visitaId, trabajo: detalle.servicio),
          ),
        ),
      if (enChat)
        (
          t.conversacionBloquear,
          () => unawaited(
            bloquearDesdeChat(
              context,
              ref,
              conversacionId: widget.conversacionId,
              alBloquear: () => unawaited(_controller.releer()),
            ),
          ),
        )
      else if (detalle.esCliente && visitaId != null)
        (
          t.conversacionBloquear,
          () => abrir(
            (_) => Pg(
              backLabel: t.conversacionAtras,
              title: t.bloqueosPantallaBloquear,
              body: BloquearReal(visitaId: visitaId, trabajo: detalle.servicio),
            ),
          ),
        ),
    ];
    if (opciones.isEmpty) return null;
    return PopupMenuButton<int>(
      tooltip: t.conversacionMenu,
      onSelected: (i) => opciones[i].$2(),
      itemBuilder: (_) => [
        for (final (i, opcion) in opciones.indexed)
          PopupMenuItem(value: i, child: Text(opcion.$1)),
      ],
    );
  }
}

String _nombreDe(AppLocalizations t, DetalleDeConversacion detalle) =>
    detalle.contraparte.nombre.isEmpty
    ? t.conversacionCuentaEliminada
    : detalle.contraparte.nombre;

String _motivoDeCierre(AppLocalizations t, String? motivo) => switch (motivo) {
  'cerrada_por_eliminacion' => t.conversacionCerradaPorEliminacion,
  'request_cancelled' => t.conversacionCerradaCancelada,
  'request_expired' => t.conversacionCerradaVencida,
  'other_quote_chosen' => t.conversacionCerradaOtraElegida,
  'dismissed' => t.conversacionCerradaDescartada,
  _ => t.chatEnvioCerrada,
};

class _Burbuja extends StatelessWidget {
  const _Burbuja(this.mensaje, this.detalle);

  final Mensaje mensaje;
  final DetalleDeConversacion detalle;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    final propio = mensaje.autorRol == detalle.rol;
    final autor = propio ? t.conversacionTu : _nombreDe(t, detalle);
    final material = MaterialLocalizations.of(context);
    final local = mensaje.enviadoEn.toLocal();
    final hora =
        '${material.formatShortMonthDay(local)} '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
    // Se lee junto: autor, hora, texto y, si aplica, el aviso (CA-17). Lo
    // propio se distingue por el lado y por el nombre, no solo por el color.
    return MergeSemantics(
      child: Align(
        alignment: propio ? Alignment.centerRight : Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: 0.85,
          child: Column(
            crossAxisAlignment: propio
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              sMut('$autor · $hora', size: 12),
              Container(
                margin: const EdgeInsets.only(top: 2, bottom: 10),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: propio ? k.navySoft : k.surface,
                  border: Border.all(color: k.line2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    T(mensaje.texto),
                    if (mensaje.contactoOculto)
                      sMut(t.chatContactoOculto, size: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({
    required this.nombre,
    required this.servicio,
    required this.fotoUrl,
    required this.menu,
  });

  final String nombre;
  final String servicio;
  final String? fotoUrl;
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: k.surface,
        border: Border(bottom: BorderSide(color: k.line2)),
      ),
      child: Row(
        spacing: 8,
        children: [
          IconButton(
            tooltip: t.conversacionAtras,
            onPressed: () => context.canPop() ? context.pop() : null,
            icon: Icon(Icons.chevron_left, size: 28, color: k.navy),
          ),
          ExcludeSemantics(
            child: Av(
              ini: initials(nombre),
              color: const Color(0xFF2A5568),
              size: 40,
              photoUrl: fotoUrl,
            ),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T(nombre, size: 18, w: FontWeight.w900, maxLines: 1),
                  T(
                    servicio,
                    size: 13,
                    w: FontWeight.w700,
                    color: k.mut,
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
          ?menu,
        ],
      ),
    );
  }
}
