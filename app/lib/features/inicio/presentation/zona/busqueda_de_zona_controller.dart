import 'package:app/core/errores/failure.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// En qué va la búsqueda de la colonia (spec 017, R-12).
sealed class EstadoBusquedaZona {
  const EstadoBusquedaZona();
}

final class ZonaSinBuscar extends EstadoBusquedaZona {
  const ZonaSinBuscar();
}

final class ZonaBuscando extends EstadoBusquedaZona {
  const ZonaBuscando();
}

/// Colonias que respondió el servidor; [elegida] espera la confirmación.
final class ZonaConColonias extends EstadoBusquedaZona {
  const ZonaConColonias(this.colonias, {this.elegida});

  final List<Colonia> colonias;
  final Colonia? elegida;
}

/// Sin cobertura. Por ubicación no hay [cp] ni [ciudadPiloto]: la consulta del
/// punto no los devuelve.
final class ZonaSinCobertura extends EstadoBusquedaZona {
  const ZonaSinCobertura({this.cp, this.ciudadPiloto});

  final String? cp;
  final String? ciudadPiloto;
}

final class ZonaConFalla extends EstadoBusquedaZona {
  const ZonaConFalla(this.falla);

  final Failure falla;
}

/// Busca la colonia por código postal o por un punto. La cobertura la decide el
/// servidor (R-05). Nunca reintenta solo (CA-10).
class BusquedaDeZonaController extends Notifier<EstadoBusquedaZona> {
  Future<void> Function()? _ultima;

  @override
  EstadoBusquedaZona build() => const ZonaSinBuscar();

  Future<void> porCodigoPostal(String cp) => _buscar(() async {
    final zona = await ref.read(zonasRepositoryProvider).porCodigoPostal(cp);
    if (!zona.enCobertura || zona.colonias.isEmpty) {
      return ZonaSinCobertura(cp: cp, ciudadPiloto: zona.ciudadPiloto);
    }
    return ZonaConColonias(zona.colonias);
  });

  /// Las coordenadas solo viajan en esta consulta (R-03); se olvidan en cuanto
  /// responde bien.
  Future<void> porUbicacion(double latitud, double longitud) =>
      _buscar(() async {
        final resultado = await ref
            .read(coloniasRepositoryProvider)
            .enPunto(latitud: latitud, longitud: longitud);
        final colonia = resultado.colonia;
        if (!resultado.enCobertura || colonia == null) {
          return const ZonaSinCobertura();
        }
        return ZonaConColonias([colonia], elegida: colonia);
      });

  Future<void> reintentar() async => _ultima?.call();

  void elegir(Colonia colonia) {
    if (state case ZonaConColonias(:final colonias)) {
      state = ZonaConColonias(colonias, elegida: colonia);
    }
  }

  /// «Cambiar»: de la colonia elegida a la lista; desde la lista (o con una
  /// sola colonia) a una búsqueda nueva.
  void cambiar() {
    if (state case ZonaConColonias(:final colonias, :final elegida)
        when elegida != null && colonias.length > 1) {
      state = ZonaConColonias(colonias);
      return;
    }
    reiniciar();
  }

  void reiniciar() {
    _ultima = null;
    state = const ZonaSinBuscar();
  }

  Future<void> _buscar(Future<EstadoBusquedaZona> Function() consulta) async {
    if (state is ZonaBuscando) return;
    Future<void> intento() => _buscar(consulta);
    _ultima = intento;
    state = const ZonaBuscando();
    try {
      final resultado = await consulta();
      if (!ref.mounted) return;
      _ultima = null;
      state = resultado;
    } on Failure catch (falla) {
      if (ref.mounted) state = ZonaConFalla(falla);
    }
  }
}

final busquedaDeZonaProvider =
    NotifierProvider.autoDispose<BusquedaDeZonaController, EstadoBusquedaZona>(
      BusquedaDeZonaController.new,
    );
