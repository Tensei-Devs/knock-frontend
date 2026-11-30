import 'dart:async';

import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/presentation/zona/busqueda_de_zona_controller.dart';
import 'package:app/features/inicio/presentation/zona/selector_de_zona.dart';
import 'package:app/features/inicio/presentation/zona/sin_cobertura.dart';
import 'package:app/features/inicio/presentation/zona/texto_de_error_de_zona.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:app/core/errores/failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Elegir la colonia (spec 017, §7): paso 2 de «Completar perfil» y hoja de
/// «Cambiar zona» en Inicio (D-02 y D-09). No guarda nada: entrega la colonia
/// confirmada a quien lo usa. Va dentro de una vista que se desplaza.
class PasoDeZona extends ConsumerWidget {
  const PasoDeZona({
    required this.alConfirmar,
    this.alOmitir,
    this.ocupado = false,
    this.error,
    super.key,
  });

  final ValueChanged<Colonia> alConfirmar;

  /// «Ahora no» (R-07); sin él no se ofrece.
  final VoidCallback? alOmitir;

  /// Se está guardando.
  final bool ocupado;

  /// Por qué no se pudo guardar.
  final String? error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    final tema = Theme.of(context);
    final estado = ref.watch(busquedaDeZonaProvider);
    final busqueda = ref.read(busquedaDeZonaProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(textos.zonaTitulo, style: tema.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(textos.zonaDetalle),
        const SizedBox(height: 8),
        if (error case final texto?)
          Semantics(
            liveRegion: true,
            child: Text(texto, style: TextStyle(color: tema.colorScheme.error)),
          ),
        ...switch (estado) {
          ZonaSinBuscar() ||
          ZonaBuscando() ||
          ZonaConFalla() => _busqueda(context, textos, estado, busqueda),
          ZonaConColonias(:final elegida?) => _resumen(
            textos,
            elegida,
            busqueda,
          ),
          ZonaConColonias(:final colonias) => _lista(
            context,
            textos,
            colonias,
            busqueda,
          ),
          ZonaSinCobertura(:final cp) => [
            SinCobertura(cp: cp),
            const SizedBox(height: 8),
            _botonCambiar(textos, busqueda),
          ],
        },
        if (ocupado) const LinearProgressIndicator(),
        const SizedBox(height: 8),
        Text(textos.zonaAtribucion, style: tema.textTheme.bodySmall),
        if (alOmitir != null) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: ocupado ? null : alOmitir,
            child: Text(textos.zonaAhoraNo),
          ),
        ],
      ],
    );
  }

  List<Widget> _busqueda(
    BuildContext context,
    AppLocalizations textos,
    EstadoBusquedaZona estado,
    BusquedaDeZonaController busqueda,
  ) => [
    SelectorDeZona(
      codigoSiempre: true,
      etiquetaDelCodigo: textos.zonaBuscar,
      ocupado: ocupado || estado is ZonaBuscando,
      alUbicar: (latitud, longitud) =>
          unawaited(busqueda.porUbicacion(latitud, longitud)),
      alCodigo: (cp) => unawaited(busqueda.porCodigoPostal(cp)),
    ),
    if (estado is ZonaBuscando)
      LinearProgressIndicator(semanticsLabel: textos.inicioZonaBuscando),
    if (estado case ZonaConFalla(:final falla)) ...[
      Semantics(
        liveRegion: true,
        child: Text(
          textoDeErrorDeZona(textos, falla),
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      if (falla is! DatosRechazadosFailure)
        TextButton(
          onPressed: () => unawaited(busqueda.reintentar()),
          child: Text(textos.inicioReintentar),
        ),
    ],
  ];

  /// Con más de un municipio, la lista se agrupa por municipio.
  List<Widget> _lista(
    BuildContext context,
    AppLocalizations textos,
    List<Colonia> colonias,
    BusquedaDeZonaController busqueda,
  ) {
    final municipios = {for (final c in colonias) c.municipio};
    return [
      Text(textos.zonaColonias, style: Theme.of(context).textTheme.titleMedium),
      for (final municipio in municipios) ...[
        if (municipios.length > 1)
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                municipio,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        for (final c in colonias.where((c) => c.municipio == municipio))
          ListTile(
            title: Text(c.nombre),
            subtitle: Text(textos.zonaCodigoPostalCorto(c.cp)),
            onTap: () => busqueda.elegir(c),
          ),
      ],
      _botonCambiar(textos, busqueda),
    ];
  }

  List<Widget> _resumen(
    AppLocalizations textos,
    Colonia elegida,
    BusquedaDeZonaController busqueda,
  ) => [
    ListTile(
      leading: const Icon(Icons.place_outlined),
      title: Text(textos.zonaResumen(elegida.nombre, elegida.cp)),
      subtitle: Text(elegida.municipio),
    ),
    FilledButton(
      onPressed: ocupado ? null : () => alConfirmar(elegida),
      child: Text(textos.zonaConfirmar),
    ),
    const SizedBox(height: 8),
    _botonCambiar(textos, busqueda),
  ];

  Widget _botonCambiar(
    AppLocalizations textos,
    BusquedaDeZonaController busqueda,
  ) => OutlinedButton(
    onPressed: ocupado ? null : busqueda.cambiar,
    child: Text(textos.zonaCambiar),
  );
}
