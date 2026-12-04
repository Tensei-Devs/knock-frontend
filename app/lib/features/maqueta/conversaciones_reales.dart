import 'dart:async';

import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/features/maqueta/datos.dart' show initials;
import 'package:app/features/maqueta/falla_de_lista.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/mensajes/mensajes.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ConversacionesReales extends ConsumerStatefulWidget {
  const ConversacionesReales({super.key});

  @override
  ConsumerState<ConversacionesReales> createState() =>
      _ConversacionesRealesState();
}

class _ConversacionesRealesState extends ConsumerState<ConversacionesReales> {
  late final ConversacionesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConversacionesController(
      ref.read(conversacionesRepositoryProvider),
    );
    _controller.addListener(_actualizar);
    if (ref.read(globoProvider).conectado) _controller.canalConectado();
    unawaited(_controller.reintentar());
  }

  /// El canal manda: al cambiar el contador se vuelve a pedir la lista y al
  /// caerse se marca sin conexión; nada se calcula en el teléfono.
  void _alCambiarCanal(EstadoGlobo? anterior, EstadoGlobo actual) {
    if (!actual.conectado) {
      if (actual.sinConexion) _controller.canalDesconectado();
      return;
    }
    if (anterior?.conectado != true || anterior?.total != actual.total) {
      _controller.canalConectado();
      unawaited(_controller.reintentar());
    }
  }

  Future<void> _reintentar() async {
    unawaited(ref.read(globoProvider.notifier).reintentar());
    await _controller.reintentar();
  }

  bool _abriendo = false;

  Future<void> _abrir(String id) async {
    if (_abriendo) return;
    _abriendo = true;
    await context.push(Rutas.conversacion(id));
    _abriendo = false;
    if (!mounted) return;
    unawaited(ref.read(globoProvider.notifier).actualizar());
    await _controller.reintentar();
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_actualizar);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(globoProvider, _alCambiarCanal);
    ref.listen(sesionProvider.select((t) => t != null), (_, conSesion) {
      _controller.limpiar();
      if (conSesion) unawaited(_controller.reintentar());
    });
    final t = AppLocalizations.of(context);
    final estado = _controller.estado;
    return stack([
      if (estado.sinConexion) ...[
        sMut(
          estado.falla == null
              ? t.conversacionesSinConexion
              : textoDeFallaDeLista(t, estado.falla),
        ),
        BtnK(t.busquedaReintentar, _reintentar, kind: Bk.sec),
      ],
      if (estado.cargando) sMut(t.conversacionesCargando),
      if (!estado.cargando &&
          estado.conversaciones.isEmpty &&
          estado.totalNoLeidos != null)
        SizedBox(height: 360, child: emptyK('chat', t.conversacionesVacias)),
      if (estado.conversaciones.isNotEmpty)
        GroupK([
          for (final c in estado.conversaciones)
            // Cada conversación se lee como un solo bloque (CA-17).
            MergeSemantics(
              child: InkWell(
                onTap: () => unawaited(_abrir(c.id)),
                child: _Fila(c),
              ),
            ),
        ]),
      if (estado.siguiente != null)
        BtnK(
          t.opinionesVerMas,
          estado.cargando ? null : _controller.cargarMas,
          kind: Bk.sec,
        ),
    ], gap: 8);
  }
}

/// Una fila de «Mensajes» como en la maqueta: iniciales, nombre y hora, el
/// servicio, el último mensaje y los no leídos.
class _Fila extends StatelessWidget {
  const _Fila(this.c);

  final Conversacion c;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    final nombre = c.contraparte.nombre.isEmpty
        ? t.conversacionCuentaEliminada
        : c.contraparte.nombre;
    final ultimo = c.ultimoMensaje;
    final sinLeer = c.noLeidos > 0;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          ExcludeSemantics(
            child: Av(
              ini: initials(nombre),
              color: const Color(0xFF2A5568),
              size: 48,
              photoUrl: c.contraparte.fotoUrl,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Expanded(child: T(nombre, size: 16, w: FontWeight.w900)),
                    if (ultimo != null)
                      sMut(_hora(context, ultimo.enviadoEn), size: 13.5),
                  ],
                ),
                T(c.servicio, size: 13.5, w: FontWeight.w700, color: k.navy),
                if (ultimo != null)
                  Text(
                    ultimo.texto,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 13.5,
                      fontWeight: sinLeer ? FontWeight.w900 : FontWeight.w700,
                      color: sinLeer ? k.ink : k.mut,
                    ),
                  ),
              ],
            ),
          ),
          if (sinLeer)
            Semantics(
              label: t.conversacionesNoLeidos(c.noLeidos),
              child: ExcludeSemantics(
                child: Pill('${c.noLeidos}', bg: k.red, fg: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  /// La hora si fue hoy; si no, el día.
  static String _hora(BuildContext context, DateTime enviado) {
    final local = enviado.toLocal();
    final ahora = DateTime.now();
    final m = MaterialLocalizations.of(context);
    return local.year == ahora.year &&
            local.month == ahora.month &&
            local.day == ahora.day
        ? m.formatTimeOfDay(TimeOfDay.fromDateTime(local))
        : m.formatShortMonthDay(local);
  }
}
