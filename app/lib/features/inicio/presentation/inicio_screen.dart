import 'dart:async';

import 'package:app/core/errores/failure.dart';
import 'package:app/core/errores/mensajes_failure.dart';
import 'package:app/core/permisos/explicacion_permiso.dart';
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/tema/tokens.dart';
import 'package:app/core/widgets/fila_knock.dart';
import 'package:app/core/widgets/pantalla_titulada.dart';
import 'package:app/core/widgets/tarjeta_knock.dart';
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/inicio/presentation/colonia_controller.dart';
import 'package:app/features/inicio/presentation/zona/hoja_de_zona.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Pestaña Inicio: saludo, la colonia de la persona (`GET /colonias/en-punto`,
/// real con `KNOCK_API_URL`, simulada sin ella) y acceso a Explorar.
class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    final nombre = ref.watch(perfilControllerProvider).value?.nombre ?? '';
    return PantallaTitulada(
      titulo: AppLocalizations.of(context).tabInicio,
      cuerpo: ListView(
        padding: const EdgeInsets.all(Espaciado.cuerpo),
        children: [
          Text(
            textos.inicioSaludo,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          if (nombre.isNotEmpty)
            Text(nombre, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: Espaciado.bloque),
          _BarraBusqueda(
            etiqueta: textos.busquedaEtiqueta,
            placeholder: textos.busquedaPlaceholder,
            alTocar: () => context.go(Rutas.buscar),
          ),
          const SizedBox(height: Espaciado.bloque),
          const _TarjetaColonia(),
          const SizedBox(height: Espaciado.bloque),
          GrupoDeFilas(
            filas: [
              FilaKnock(
                icono: Icons.handyman_outlined,
                titulo: textos.inicioExplorarOficios,
                detalle: textos.inicioExplorarOficiosDetalle,
                alTocar: () => context.go(Rutas.oficios),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TarjetaColonia extends ConsumerWidget {
  const _TarjetaColonia();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textos = AppLocalizations.of(context);
    final estado = ref.watch(coloniaControllerProvider);
    void consultar() => unawaited(
      ref
          .read(coloniaControllerProvider.notifier)
          .consultar(explicar: avisoPrevioDe(context, PermisoApp.ubicacion)),
    );
    // La zona que la persona ya eligió se ve aunque no haya conexión (R-10).
    ref.watch(zonaRevisionProvider);
    final guardada = ref.watch(zonaLocalRepositoryProvider).leer();
    // La del perfil manda si el teléfono no tiene nada o tiene otra (CA-07).
    final perfil = perfilCargado(ref.watch(perfilControllerProvider));
    final elegida =
        _delPerfil(perfil?.colonia, perfil?.codigoPostal, guardada) ??
        (guardada == null ? null : _descripcion(guardada));
    final (String texto, String? boton) = switch (estado) {
      ColoniaSinPedir() when elegida != null => (
        elegida,
        textos.inicioActualizar,
      ),
      ColoniaSinPedir() => (
        textos.inicioTuZonaSinElegir,
        textos.inicioVerColonia,
      ),
      ColoniaConsultando() => (textos.inicioZonaBuscando, null),
      ColoniaEncontrada(:final colonia) => (
        _descripcion(colonia),
        textos.inicioActualizar,
      ),
      ColoniaFueraDeCobertura() => (
        textos.inicioZonaFuera,
        textos.inicioReintentar,
      ),
      ColoniaSinUbicacion() => (
        textos.inicioZonaSinUbicacion,
        textos.inicioReintentar,
      ),
      ColoniaConError(:final falla) => (
        _textoDeError(textos, falla),
        textos.inicioReintentar,
      ),
    };
    return TarjetaKnock(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            textos.inicioZonaTitulo,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (estado is ColoniaConsultando)
            LinearProgressIndicator(semanticsLabel: textos.inicioZonaBuscando),
          Text(texto),
          if (boton != null) ...[
            const SizedBox(height: 8),
            FilledButton(onPressed: consultar, child: Text(boton)),
          ],
          // Cambiar la zona reabre el mismo selector (D-09).
          TextButton(
            onPressed: () => unawaited(elegirZonaEnHoja(context)),
            child: Text(textos.inicioTuZonaCambiar),
          ),
        ],
      ),
    );
  }
}

String _descripcion(Colonia colonia) =>
    '${colonia.nombre}, ${colonia.municipio} (C.P. ${colonia.cp})';

/// La zona del perfil cuando no coincide con la del teléfono (que además dice
/// el municipio).
String? _delPerfil(String? colonia, String? cp, Colonia? guardada) {
  if (colonia == null || colonia.isEmpty) return null;
  if (guardada?.nombre == colonia && guardada?.cp == cp) return null;
  return cp == null || cp.isEmpty ? colonia : '$colonia (C.P. $cp)';
}

/// Sin señal y fallo del servidor se dicen distinto (spec 017, CA-10); el
/// resto de los errores conserva su mensaje común.
String _textoDeError(AppLocalizations textos, Failure falla) => switch (falla) {
  ServicioNoDisponibleFailure(sinConexion: true) => textos.zonaSinConexion,
  ServicioNoDisponibleFailure() => textos.zonaError,
  _ => mensajeDeFailure(falla),
};

/// Barra de búsqueda en Inicio que abre `/inicio/buscar` (spec 021, §7, R-11).
class _BarraBusqueda extends StatelessWidget {
  const _BarraBusqueda({
    required this.etiqueta,
    required this.placeholder,
    required this.alTocar,
  });

  final String etiqueta;
  final String placeholder;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: etiqueta,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Material(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(Radios.grande),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: alTocar,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.search, color: cs.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      placeholder,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
