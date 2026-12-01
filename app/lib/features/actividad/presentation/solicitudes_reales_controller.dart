import 'package:app/core/errores/failure.dart';
import 'package:app/core/red/cliente_api_provider.dart';
import 'package:app/core/red/configuracion_api.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Si la maqueta debe pedir las solicitudes reales (spec 045, enmienda 1):
/// solo con sesión iniciada y con `KNOCK_API_URL` válida. Sin una de las dos
/// la maqueta no cambia.
final solicitudesRealesActivasProvider = Provider<bool>(
  (ref) =>
      ref.watch(sesionIniciadaProvider) &&
      normalizarUrlApi(ref.watch(urlApiProvider)) != null,
);

/// Las solicitudes de la persona (`GET /solicitudes`), por páginas de 20 (spec
/// 020): cargando, datos o error con Reintentar. No guarda nada en el
/// teléfono.
class SolicitudesRealesController extends AsyncNotifier<List<Solicitud>> {
  String? _siguiente;
  bool _cargandoMas = false;
  Failure? _fallaAlCargarMas;

  /// Quedan páginas por pedir.
  bool get hayMas => _siguiente != null;
  bool get cargandoMas => _cargandoMas;

  /// Por qué no llegó la página siguiente; la lista que ya había se conserva.
  Failure? get fallaAlCargarMas => _fallaAlCargarMas;

  @override
  Future<List<Solicitud>> build() async {
    final repositorio = ref.watch(actividadRepositoryProvider);
    _siguiente = null;
    _cargandoMas = false;
    _fallaAlCargarMas = null;
    final pagina = await repositorio.pagina();
    _siguiente = pagina.siguiente;
    return pagina.items;
  }

  /// Pide la página siguiente y la agrega sin repetir. Sin más páginas, o con
  /// una petición en curso, no hace nada.
  Future<void> cargarMas() async {
    final cursor = _siguiente;
    final actuales = state.value;
    if (cursor == null || actuales == null || _cargandoMas) return;
    _cargandoMas = true;
    _fallaAlCargarMas = null;
    state = AsyncData([...actuales]);
    final repositorio = ref.read(actividadRepositoryProvider);
    var todas = actuales;
    try {
      final pagina = await repositorio.pagina(cursor: cursor);
      // La lista se volvió a pedir mientras tanto: esta página ya no sirve.
      if (!ref.mounted || _siguiente != cursor) return;
      final vistas = {for (final s in actuales) s.id};
      todas = [
        ...actuales,
        for (final s in pagina.items)
          if (vistas.add(s.id)) s,
      ];
      _siguiente = pagina.siguiente;
    } on Failure catch (falla) {
      if (!ref.mounted || _siguiente != cursor) return;
      _fallaAlCargarMas = falla;
    }
    _cargandoMas = false;
    state = AsyncData([...todas]);
  }

  /// Vuelve a pedir las solicitudes (botón Reintentar).
  void reintentar() => ref.invalidateSelf();
}

/// Se descarta al salir de la pantalla. Sin reintento automático: Riverpod
/// reintenta solo los proveedores que fallan y eso escondería el error; la
/// persona decide con Reintentar.
final solicitudesRealesControllerProvider =
    AsyncNotifierProvider.autoDispose<
      SolicitudesRealesController,
      List<Solicitud>
    >(SolicitudesRealesController.new, retry: (_, _) => null);

/// El detalle de una solicitud (`GET /solicitudes/{id}`): la descripción y la
/// clave del oficio, que la lista no trae. Se pide al abrirla.
final solicitudRealDetalleProvider = FutureProvider.autoDispose
    .family<Solicitud, String>(
      (ref, id) => ref.watch(solicitudesRealesRepositoryProvider).obtener(id),
      retry: (_, _) => null,
    );
