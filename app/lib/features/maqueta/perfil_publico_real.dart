import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/foto_de_trabajo.dart';
import 'package:app/features/maqueta/solicitudes_reales.dart'
    show coloniaIdDeLaPersona;
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 404 `technician_not_found`: el técnico «no está disponible» (CA-19, CA-23,
/// CA-27 y CA-03 de la spec 037).
String _textoDeFalla(AppLocalizations l, Object falla) =>
    falla is NoEncontradoFailure
    ? l.tecnicoNoDisponible
    : mensajeDeError(l, falla);

/// Carga, error o sin conexión con Reintentar, y datos con aviso si son una
/// copia (CA-52 y CA-14 de la spec 037).
Widget _estados<V>(
  AppLocalizations l,
  AsyncValue<ConFecha<V>> estado, {
  required VoidCallback reintentar,
  required Widget Function(V) datos,
}) => estado.when(
  loading: () => sMut(l.tecnicoCargando),
  error: (error, _) => stack([
    NoteK('red', 'help', _textoDeFalla(l, error)),
    BtnK(l.tecnicoReintentar, reintentar, kind: Bk.sec),
  ], gap: 8),
  data: (vista) => stack([
    if (vista.copiaDel case final fecha?)
      NoteK('amber', 'help', l.tecnicoCopia(fecha)),
    datos(vista.datos),
  ], gap: 8),
);

String _nombreDeOficio(String clave) => cats[clave]?.short ?? clave;

/// Lo que el servidor dice del técnico (TEC-05). Con [conSesion] suma sus
/// servicios (SRV-01), si llega a la colonia (TEC-06) y las fotos de sus
/// trabajos (TEC-07), que piden sesión.
class PerfilPublicoReal extends ConsumerWidget {
  const PerfilPublicoReal({
    super.key,
    required this.tecnicoId,
    required this.conSesion,
  });

  final String tecnicoId;
  final bool conSesion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return stack([
      _estados(
        l,
        ref.watch(perfilPublicoProvider(tecnicoId)),
        reintentar: () => ref.invalidate(perfilPublicoProvider(tecnicoId)),
        datos: _Resumen.new,
      ),
      if (conSesion) ...[
        _Colonia(tecnicoId),
        _Servicios(tecnicoId),
        _Fotos(tecnicoId),
      ],
    ], gap: 12);
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen(this.perfil);

  final PerfilPublico perfil;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final detalle = perfil.detalle;
    final descripcion = detalle?.descripcion ?? perfil.descripcionCorta;
    final atencion = switch (detalle?.atencion) {
      'taller' => l.tecnicoAtiendeTaller,
      'domicilio' => l.tecnicoAtiendeDomicilio,
      'ambos' => l.tecnicoAtiendeAmbos,
      _ => null,
    };
    final k = kc(context);
    final taller = detalle?.atencion == 'taller';
    // El encabezado y «¿Qué hace?» de la maqueta, solo con lo que manda el
    // servidor: sin distancia, sin número de trabajos ni tiempo de respuesta.
    return stack([
      // KNOCK-302: la foto que el técnico subió desde su perfil.
      if (perfil.fotoUrl case final foto?)
        Center(
          child: Semantics(
            image: true,
            label: l.tecnicoFotoDePerfil,
            child: ExcludeSemantics(
              child: Av(
                ini: initials(perfil.nombre),
                color: const Color(0xFF2A5568),
                size: 88,
                photoUrl: foto,
              ),
            ),
          ),
        ),
      if (perfil.nombreNegocio case final negocio?)
        bT(negocio, a: TextAlign.center),
      if (perfil.oficios.isNotEmpty)
        sMut(
          perfil.oficios.map(_nombreDeOficio).join(' · '),
          size: 16,
          a: TextAlign.center,
        ),
      if (perfil.calificacion case final c?)
        T(
          l.tecnicoCalificacion(c.toStringAsFixed(1)),
          w: FontWeight.w900,
          align: TextAlign.center,
        ),
      if (atencion != null || (detalle?.disponibleHoy ?? false))
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            if (atencion != null)
              Pill(atencion, icon: taller ? 'store' : 'house', size: 14),
            if (detalle?.disponibleHoy ?? false)
              Pill(l.tecnicoDisponibleHoy, kind: 'green', size: 14),
          ],
        ),
      if (detalle?.radioKm case final km?)
        sMut(l.tecnicoRadio(km), a: TextAlign.center),
      if (perfil.anios case final a?)
        MergeSemantics(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            decoration: BoxDecoration(
              color: k.bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              spacing: 2,
              children: [
                T(
                  l.tecnicoAniosCifra(a),
                  size: 17,
                  w: FontWeight.w900,
                  align: TextAlign.center,
                ),
                T(
                  l.tecnicoDeExperiencia,
                  size: 12.5,
                  w: FontWeight.w700,
                  color: k.mut,
                  align: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      if (descripcion != null)
        CardK(child: stack([h3(l.tecnicoQueHace), T(descripcion)], gap: 10)),
    ], gap: 10);
  }
}

/// Si atiende la colonia de la persona. Sin colonia conocida no se pregunta.
class _Colonia extends ConsumerStatefulWidget {
  const _Colonia(this.tecnicoId);

  final String tecnicoId;

  @override
  ConsumerState<_Colonia> createState() => _ColoniaState();
}

class _ColoniaState extends ConsumerState<_Colonia> {
  late Future<String> _id = coloniaIdDeLaPersona(ref, maq.user);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return FutureBuilder<String>(
      future: _id,
      builder: (context, colonia) {
        if (colonia.error case final error?) {
          if (error is OpcionNoDisponibleFailure) {
            return sMut(l.tecnicoSinColonia);
          }
          return stack([
            NoteK('red', 'help', _textoDeFalla(l, error)),
            BtnK(l.tecnicoReintentar, () {
              setState(() => _id = coloniaIdDeLaPersona(ref, maq.user));
            }, kind: Bk.sec),
          ], gap: 8);
        }
        final id = colonia.data;
        if (id == null) return sMut(l.tecnicoCargando);
        final consulta = llegaAMiColoniaProvider((widget.tecnicoId, id));
        return _estados(
          l,
          ref.watch(consulta),
          reintentar: () => ref.invalidate(consulta),
          datos: (atiende) => NoteK(
            atiende ? 'green' : 'amber',
            'house',
            atiende
                ? l.tecnicoLlega(maq.user.col)
                : l.tecnicoNoLlega(maq.user.col),
          ),
        );
      },
    );
  }
}

class _Servicios extends ConsumerWidget {
  const _Servicios(this.tecnicoId);

  final String tecnicoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final estado = ref.watch(serviciosPublicosProvider(tecnicoId));
    final lista = estado.asData?.value.datos ?? const <ServicioPublico>[];
    return FoldK(
      k: 'perfil-real-servicios-$tecnicoId',
      title: l.tecnicoServicios,
      icon: 'doc',
      open0: true,
      summary: lista.isEmpty
          ? null
          : l.tecnicoServiciosResumen(
              lista.length,
              money(
                lista
                    .map((s) => s.precioReferencia)
                    .reduce((a, b) => a < b ? a : b),
              ),
            ),
      child: stack([
        _estados(
          l,
          estado,
          reintentar: () =>
              ref.invalidate(serviciosPublicosProvider(tecnicoId)),
          datos: (servicios) => stack([
            if (servicios.isEmpty) ...[
              sMut(l.tecnicoSinServicios),
              BtnK(
                l.tecnicoReintentar,
                () => ref.invalidate(serviciosPublicosProvider(tecnicoId)),
                kind: Bk.ghost,
              ),
            ],
            for (final s in servicios)
              MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          T(s.nombre, w: FontWeight.w800),
                          if (s.detalle case final d?) sMut(d, size: 13.5),
                        ],
                      ),
                    ),
                    T(
                      l.tecnicoDesde(money(s.precioReferencia)),
                      w: FontWeight.w900,
                    ),
                  ],
                ),
              ),
            if (servicios.isNotEmpty) sMut(l.tecnicoPreciosDeReferencia),
          ], gap: 10),
        ),
      ], gap: 8),
    );
  }
}

class _Fotos extends ConsumerWidget {
  const _Fotos(this.tecnicoId);

  final String tecnicoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final consulta = fotosDeTrabajosProvider(tecnicoId);
    final control = ref.read(consulta.notifier);
    final estado = ref.watch(consulta);
    final pagina = estado.asData?.value.datos;
    return FoldK(
      k: 'perfil-real-fotos-$tecnicoId',
      title: l.tecnicoFotos,
      icon: 'camera',
      open0: true,
      // Solo con todas las fotos cargadas se sabe cuántas son.
      summary:
          pagina == null || pagina.siguiente != null || pagina.fotos.isEmpty
          ? null
          : l.solicitudTotalFotos(pagina.fotos.length),
      child: stack([
        _estados(
          l,
          estado,
          reintentar: control.reintentar,
          datos: (pagina) => stack([
            if (pagina.fotos.isEmpty) ...[
              sMut(l.tecnicoSinFotos),
              BtnK(l.tecnicoReintentar, control.reintentar, kind: Bk.ghost),
            ],
            if (pagina.fotos.isNotEmpty)
              LayoutBuilder(
                builder: (context, medida) {
                  final ancho = (medida.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 12,
                    children: [
                      for (final f in pagina.fotos)
                        SizedBox(
                          width: ancho,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              FotoDeTrabajoVista(f.url, alto: 140),
                              if (f.titulo case final titulo?)
                                T(
                                  titulo,
                                  size: 13.5,
                                  w: FontWeight.w800,
                                  maxLines: 3,
                                ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            if (pagina.siguiente != null)
              BtnK(l.tecnicoVerMasFotos, () async {
                final falla = await control.cargarMas();
                if (falla != null && context.mounted) {
                  maq.toast(_textoDeFalla(l, falla));
                }
              }, kind: Bk.ghost),
          ], gap: 10),
        ),
      ], gap: 8),
    );
  }
}
