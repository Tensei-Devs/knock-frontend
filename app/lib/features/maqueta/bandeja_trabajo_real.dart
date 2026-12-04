import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/maqueta/anim_k.dart';
import 'package:app/features/maqueta/lista_paginada_real.dart';
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/trabajo/trabajo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:app/features/maqueta/boton_conversacion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// El precio de una cotización propia, según su tipo.
String precioDeCotizacion(AppLocalizations t, CotizacionPropia c) {
  final tipo = t.cotizarTipo(c.tipoPrecio);
  final min = c.precioMin;
  final max = c.precioMax;
  if (min != null && max != null) return '$tipo · ${t.cotizarRango(min, max)}';
  return '$tipo · ${t.cotizarMonto(c.precio ?? c.tope)}';
}

/// Una cotización propia (spec 038 y 046, §13).
class TarjetaDeCotizacionPropia extends StatelessWidget {
  const TarjetaDeCotizacionPropia(this.cotizacion, {super.key});

  final CotizacionPropia cotizacion;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return CardK(
      child: stack([
        bT(precioDeCotizacion(t, cotizacion)),
        sMut('${fechaLegible(context, cotizacion.dia)} · ${cotizacion.hora}'),
        sMut(t.cotizarTope(cotizacion.tope)),
        sMut(t.cotizarEstado(cotizacion.estado)),
      ], gap: 4),
    );
  }
}

String _errorDeTrabajo(AppLocalizations t, Object error) => switch (error) {
  ServicioNoDisponibleFailure() => t.errorSinConexion,
  SinPerfilTecnicoFailure() => t.cotizarSinPerfil,
  AccesoDenegadoFailure() => t.errorAccesoDenegado,
  DemasiadosIntentosFailure() => t.errorDemasiadosIntentos,
  _ => t.errorInesperado,
};

/// «Solicitudes nuevas» (spec 019), la entrada a cotizar (spec 046, §13).
class SolicitudesNuevasReal extends ListaPaginadaReal<PaginaDeSolicitudes> {
  const SolicitudesNuevasReal({super.key});

  @override
  TextosDeLista textosDeLista(AppLocalizations t) => (
    titulo: t.cotizarNuevas,
    cargando: t.cotizarCargando,
    error: t.errorInesperado,
    vacio: t.cotizarNuevasVacio,
  );

  @override
  String textoDeError(AppLocalizations t, Object error) =>
      _errorDeTrabajo(t, error);

  @override
  String titulo(AppLocalizations t, PaginaDeSolicitudes? pagina) =>
      switch (pagina?.items.length) {
        final int total when total > 0 => t.trabajoSeccionConTotal(
          t.cotizarNuevas,
          total,
        ),
        _ => t.cotizarNuevas,
      };

  @override
  AsyncValue<PaginaDeSolicitudes> observar(WidgetRef ref) =>
      ref.watch(solicitudesRecibidasProvider);

  /// Como en la maqueta: el consejo, las tarjetas y el aviso de privacidad.
  @override
  List<Widget> filas(PaginaDeSolicitudes pagina) => [
    if (pagina.items.isNotEmpty) const _ConsejoDeRespuesta(),
    for (final s in pagina.items)
      _TarjetaDeSolicitud(s, key: ValueKey(s.solicitudId)),
    if (pagina.items.isNotEmpty) const _AvisoDeColonia(),
  ];

  @override
  bool hayMas(PaginaDeSolicitudes pagina) => pagina.siguiente != null;

  @override
  void reintentar(WidgetRef ref) =>
      ref.read(solicitudesRecibidasProvider.notifier).reintentar();

  @override
  Future<Failure?> cargarMas(WidgetRef ref) =>
      ref.read(solicitudesRecibidasProvider.notifier).cargarMas();
}

class _TarjetaDeSolicitud extends ConsumerStatefulWidget {
  const _TarjetaDeSolicitud(this.solicitud, {super.key});

  final SolicitudRecibida solicitud;

  @override
  ConsumerState<_TarjetaDeSolicitud> createState() =>
      _TarjetaDeSolicitudState();
}

class _TarjetaDeSolicitudState extends ConsumerState<_TarjetaDeSolicitud> {
  var _ocupada = false;
  var _enviando = false;

  Future<void> _descartar() async {
    if (_ocupada) return;
    setState(() => _ocupada = true);
    final t = AppLocalizations.of(context);
    try {
      final confirma = await showModalBottomSheet<bool>(
        context: context,
        sheetAnimationStyle: estiloHojaK(context),
        builder: (hoja) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: stack([
              h2(t.trabajoDescartarTitulo),
              T(t.trabajoDescartarExplicacion),
              BtnK(
                t.trabajoConservarSolicitud,
                () => Navigator.pop(hoja, false),
                kind: Bk.sec,
              ),
              BtnK(
                t.trabajoConfirmarDescarte,
                () => Navigator.pop(hoja, true),
                kind: Bk.danger,
              ),
            ], gap: 8),
          ),
        ),
      );
      if (!mounted || confirma != true) return;
      setState(() => _enviando = true);
      final resultado = await ref
          .read(cotizarRepositoryProvider)
          .descartar(widget.solicitud.solicitudId);
      if (!mounted) return;
      final mensaje = switch (resultado) {
        ResultadoDescarte.descartada => null,
        ResultadoDescarte.noDisponible => t.solicitudNoDisponible,
        ResultadoDescarte.noDescartable => t.trabajoNoDescartable,
      };
      if (mensaje != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(mensaje)));
      }
      ref
          .read(solicitudesRecibidasProvider.notifier)
          .retirar(widget.solicitud.solicitudId);
    } on Failure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(mensajeDeError(t, error))));
    } finally {
      if (mounted) {
        setState(() {
          _ocupada = false;
          _enviando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final k = kc(context);
    final solicitud = widget.solicitud;
    final hace = switch (solicitud.recibidaEn) {
      final DateTime fecha => haceRecibida(t, fecha, DateTime.now()),
      null => null,
    };
    return CardK(
      child: stack([
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            Pill(
              solicitud.yaCotizo ? t.cotizarEstado('enviada') : t.trabajoNueva,
              kind: solicitud.yaCotizo ? 'navy' : 'amber',
            ),
            if (hace != null) sMut(hace),
          ],
        ),
        h3(solicitud.oficio),
        T(solicitud.descripcion),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Icon(icn('pin'), size: 15, color: k.mut),
            Expanded(
              child: sMut(
                [
                  solicitud.colonia,
                  t.cotizarCuando(
                    fechaLegible(context, solicitud.dia),
                    t.cotizarFranja(solicitud.franja),
                  ),
                ].join(' · '),
              ),
            ),
          ],
        ),
        if (solicitud.totalFotos > 0)
          sMut(t.solicitudTotalFotos(solicitud.totalFotos)),
        Row(
          spacing: 10,
          children: [
            if (!solicitud.yaCotizo)
              BtnK(
                t.trabajoDescartar,
                _descartar,
                kind: Bk.ghost,
                auto: true,
                enabled: !_ocupada,
                busy: _enviando,
              ),
            Expanded(
              child: BtnK(
                solicitud.yaCotizo ? t.cotizarVerPropia : t.cotizarVer,
                () => context.push(RT.cotizar(solicitud.solicitudId)),
                kind: solicitud.yaCotizo ? Bk.sec : Bk.pri,
                sm: true,
              ),
            ),
          ],
        ),
        BotonConversacion(
          etiqueta: t.conversacionChatear,
          solicitudId: solicitud.solicitudId,
          sm: true,
        ),
      ], gap: 10),
    );
  }
}

/// «Hace 8 min» desde que llegó la solicitud.
String haceRecibida(AppLocalizations t, DateTime recibida, DateTime ahora) {
  final d = ahora.difference(recibida);
  if (d.inMinutes < 60) return t.trabajoHaceMinutos(d.inMinutes.clamp(0, 59));
  if (d.inHours < 24) return t.trabajoHaceHoras(d.inHours);
  return t.trabajoHaceDias(d.inDays);
}

/// El consejo azul de la maqueta; se puede cerrar mientras dure la pantalla.
class _ConsejoDeRespuesta extends StatefulWidget {
  const _ConsejoDeRespuesta();

  @override
  State<_ConsejoDeRespuesta> createState() => _ConsejoDeRespuestaState();
}

class _ConsejoDeRespuestaState extends State<_ConsejoDeRespuesta> {
  var _visible = true;

  @override
  Widget build(BuildContext context) {
    if (!_visible) return const SizedBox.shrink();
    final t = AppLocalizations.of(context);
    final k = kc(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
      decoration: BoxDecoration(
        color: k.navySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 12,
        children: [
          Icon(icn('clock'), color: k.navy),
          Expanded(
            child: T(
              t.trabajoConsejoResponder,
              size: 15,
              w: FontWeight.w700,
              color: k.navy,
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _visible = false),
            icon: Icon(Icons.close, size: 18, color: k.navy),
            tooltip: t.trabajoCerrarConsejo,
          ),
        ],
      ),
    );
  }
}

/// El técnico solo ve la colonia hasta que aceptan su cotización (el
/// servidor no manda la dirección antes).
class _AvisoDeColonia extends StatelessWidget {
  const _AvisoDeColonia();

  @override
  Widget build(BuildContext context) =>
      NoteK('green', 'lock', AppLocalizations.of(context).trabajoSoloColonia);
}

/// «Cotizaciones enviadas» (spec 038, CA-08 a CA-11 y CA-14).
class CotizacionesEnviadasReal extends ListaPaginadaReal<PaginaDeCotizaciones> {
  const CotizacionesEnviadasReal({super.key});

  @override
  TextosDeLista textosDeLista(AppLocalizations t) => (
    titulo: t.cotizarEnviadas,
    cargando: t.cotizarCargando,
    error: t.errorInesperado,
    vacio: t.cotizarEnviadasVacio,
  );

  @override
  String textoDeError(AppLocalizations t, Object error) =>
      _errorDeTrabajo(t, error);

  @override
  AsyncValue<PaginaDeCotizaciones> observar(WidgetRef ref) =>
      ref.watch(cotizacionesEnviadasProvider);

  @override
  List<Widget> filas(PaginaDeCotizaciones pagina) => [
    for (final c in pagina.items) TarjetaDeCotizacionPropia(c),
  ];

  @override
  bool hayMas(PaginaDeCotizaciones pagina) => pagina.siguiente != null;

  @override
  void reintentar(WidgetRef ref) =>
      ref.read(cotizacionesEnviadasProvider.notifier).reintentar();

  @override
  Future<Failure?> cargarMas(WidgetRef ref) =>
      ref.read(cotizacionesEnviadasProvider.notifier).cargarMas();
}
