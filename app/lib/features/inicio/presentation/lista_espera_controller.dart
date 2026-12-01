import 'package:app/core/errores/failure.dart';
import 'package:app/features/inicio/domain/zona.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// En qué va el registro en la lista de espera (spec 017, R-08).
sealed class EstadoListaEspera {
  const EstadoListaEspera();
}

final class ListaSinEnviar extends EstadoListaEspera {
  const ListaSinEnviar();
}

final class ListaEnviando extends EstadoListaEspera {
  const ListaEnviando();
}

final class ListaRegistrada extends EstadoListaEspera {
  const ListaRegistrada({required this.yaRegistrado});

  final bool yaRegistrado;
}

/// El municipio no cumple la regla (en el teléfono o en el servidor).
final class ListaMunicipioRechazado extends EstadoListaEspera {
  const ListaMunicipioRechazado();
}

final class ListaConFalla extends EstadoListaEspera {
  const ListaConFalla(this.falla);

  final Failure falla;
}

/// Registra el código postal escrito por la persona y, si quiere, el municipio;
/// nunca coordenadas. Con una petición en curso no manda otra (R-15).
class ListaEsperaController extends Notifier<EstadoListaEspera> {
  @override
  EstadoListaEspera build() => const ListaSinEnviar();

  Future<void> registrar({required String cp, String municipio = ''}) async {
    if (state is ListaEnviando) return;
    final limpio = municipio.trim();
    if (limpio.isNotEmpty && !esMunicipioValido(limpio)) {
      state = const ListaMunicipioRechazado();
      return;
    }
    state = const ListaEnviando();
    try {
      final registro = await ref
          .read(listaEsperaRepositoryProvider)
          .registrar(cp: cp, municipio: limpio.isEmpty ? null : limpio);
      if (!ref.mounted) return;
      state = ListaRegistrada(yaRegistrado: registro.yaRegistrado);
    } on Failure catch (falla) {
      if (!ref.mounted) return;
      // El código ya se validó: con municipio, un 422 es del municipio.
      state = falla is DatosRechazadosFailure && limpio.isNotEmpty
          ? const ListaMunicipioRechazado()
          : ListaConFalla(falla);
    }
  }
}

final listaEsperaControllerProvider =
    NotifierProvider.autoDispose<ListaEsperaController, EstadoListaEspera>(
      ListaEsperaController.new,
    );
