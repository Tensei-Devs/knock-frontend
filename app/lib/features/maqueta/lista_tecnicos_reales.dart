import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensaje_failure.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:app/features/maqueta/mapa_google.dart' show colorDeOficio;
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/solicitudes_reales.dart'
    show provDeTecnico;
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Un 422 y la falta de conexión usan el catálogo de errores (spec 036, CA-06
/// y CA-47); el resto, el texto de la lista.
String _textoDeFalla(AppLocalizations t, Object falla) => switch (falla) {
  DatosRechazadosFailure() ||
  ServicioNoDisponibleFailure(sinConexion: true) => mensajeDeError(t, falla),
  _ => t.busquedaNoDisponible,
};

class ListaTecnicosReales extends ConsumerStatefulWidget {
  const ListaTecnicosReales({
    super.key,
    this.oficio,
    this.ubicacion,
    this.alCargar,
  });
  final String? oficio;

  /// Se llama con la página cargada (encabezado y pines de Inicio).
  final ValueChanged<PaginaTecnicos>? alCargar;

  /// La ubicación de la persona, si la dio: habilita distancia y radio. Solo
  /// sale en la petición (backend 046, R-40).
  final ({double lat, double lng})? ubicacion;

  @override
  ConsumerState<ListaTecnicosReales> createState() =>
      _ListaTecnicosRealesState();
}

class _ListaTecnicosRealesState extends ConsumerState<ListaTecnicosReales> {
  bool _verificados = false;
  bool _disponibles = false;
  String? _orden;
  int? _radio;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final aqui = widget.ubicacion;
    final orden = aqui == null && _orden == 'distancia' ? null : _orden;
    final radio = aqui == null ? null : _radio;
    final conUbicacion = radio != null || orden == 'distancia';
    final filtros = (
      oficio: widget.oficio,
      verificados: _verificados,
      disponibles: _disponibles,
      orden: orden,
      radioKm: radio,
      lat: conUbicacion ? aqui?.lat.toString() : null,
      lng: conUbicacion ? aqui?.lng.toString() : null,
    );
    final provider = listaTecnicosControllerProvider(filtros);
    final controlador = ref.read(provider.notifier);
    final cargada = ref.watch(provider).value?.datos;
    if (cargada != null && widget.alCargar != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.alCargar!(cargada);
      });
    }
    return stack([
      // Una sola fila deslizable: las tarjetas quedan a la vista.
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: 8,
          children: [
            FilterChip(
              label: Text(t.busquedaSoloVerificados),
              selected: _verificados,
              onSelected: (v) => setState(() => _verificados = v),
            ),
            FilterChip(
              label: Text(t.tecnicoDisponibleHoy),
              selected: _disponibles,
              onSelected: (v) => setState(() => _disponibles = v),
            ),
            for (final (valor, texto) in [
              ('recomendadas', t.tecnicosOrdenRecomendados),
              ('calificacion', t.tecnicosOrdenCalificacion),
              if (aqui != null) ('distancia', t.tecnicosOrdenDistancia),
            ])
              FilterChip(
                label: Text(texto),
                selected: orden == valor,
                onSelected: (v) => setState(() => _orden = v ? valor : null),
              ),
            if (aqui != null)
              for (final km in const [3, 5, 8, 12])
                FilterChip(
                  label: Text(t.tecnicosRadio(km)),
                  selected: radio == km,
                  onSelected: (v) => setState(() => _radio = v ? km : null),
                ),
          ],
        ),
      ),
      ref
          .watch(provider)
          .when(
            skipLoadingOnRefresh: false,
            loading: () => sMut(t.busquedaCargando),
            error: (error, _) => stack([
              sMut(_textoDeFalla(t, error)),
              BtnK(t.busquedaReintentar, controlador.reintentar, kind: Bk.sec),
            ], gap: 8),
            data: (vista) => stack([
              if (vista.copiaDel case final fecha?) sMut(t.tecnicoCopia(fecha)),
              if (vista.datos.items.isEmpty)
                sMut(
                  _verificados || _disponibles || radio != null
                      ? t.busquedaSinResultados
                      : t.tecnicosSinZona,
                ),
              if (vista.copiaDel != null || vista.datos.items.isEmpty)
                BtnK(
                  t.busquedaReintentar,
                  controlador.reintentar,
                  kind: Bk.sec,
                ),
              for (final tecnico in vista.datos.items) _TarjetaTecnico(tecnico),
              if (vista.copiaDel == null && vista.datos.siguiente != null)
                BtnK(t.busquedaCargarMas, () async {
                  final falla = await controlador.cargarMas();
                  if (falla != null && context.mounted) {
                    maq.toast(mensajeDeError(t, falla));
                  }
                }, kind: Bk.sec),
            ], gap: 8),
          ),
    ], gap: 8);
  }
}

/// La tarjeta de experto de la maqueta, solo con lo que devuelve el servidor.
class _TarjetaTecnico extends StatelessWidget {
  const _TarjetaTecnico(this.tecnico);
  final TecnicoEncontrado tecnico;

  @override
  Widget build(BuildContext context) {
    final k = kc(context);
    final conocidos = tecnico.oficios.where(cats.containsKey).toList();
    final verificado =
        tecnico.verificacion == 'basica' || tecnico.verificacion == 'completa';
    final nota = tecnico.calificacion;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: conocidos.isEmpty
          ? null
          : () {
              final prov = provDeTecnico(
                act.TecnicoResumen(
                  id: tecnico.id,
                  nombre: tecnico.nombre,
                  verificado: verificado,
                  calificacion: nota,
                ),
                conocidos.first,
              );
              provs[prov.id] = prov;
              unawaited(context.push(RM.experto(prov.id)));
            },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: k.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: k.line2),
        ),
        child: Row(
          spacing: 12,
          children: [
            Av(
              ini: initials(tecnico.nombre),
              color: colorDeOficio(conocidos.firstOrNull ?? ''),
              size: 46,
              verified: verificado,
              photoUrl: tecnico.fotoUrl,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T(tecnico.nombre, w: FontWeight.w900),
                  sMut(
                    [
                      ...conocidos.map((c) => cats[c]!.short),
                      ?tecnico.nombreNegocio,
                    ].join(' · '),
                    size: 13.5,
                  ),
                  if (nota == null)
                    T('Nuevo', size: 13.5, w: FontWeight.w700, color: k.mut)
                  else
                    T(
                      '★ ${nota.toStringAsFixed(1)}',
                      size: 13.5,
                      w: FontWeight.w800,
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: k.mut),
          ],
        ),
      ),
    );
  }
}
