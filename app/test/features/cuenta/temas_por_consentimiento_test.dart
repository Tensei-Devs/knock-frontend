// Spec 012 (enmienda 2026-12-01): temas de FCM según los consentimientos.
import 'package:app/core/notificaciones/servicio_notificaciones.dart';
import 'package:app/core/notificaciones/temas_notificacion.dart';
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/cuenta/cuenta.dart';
import 'package:app/features/cuenta/presentation/temas_por_consentimiento.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/fakes_notificaciones.dart';

class _Privacidad implements PrivacidadRepository {
  _Privacidad(this.vigentes);

  Set<String> vigentes;
  bool falla = false;

  @override
  Future<List<Consentimiento>> consentimientos() async {
    if (falla) throw Exception('sin red');
    return [
      for (final tipo in const ['promociones', 'encuestas', 'recomendaciones'])
        Consentimiento(
          tipo: tipo,
          vigente: vigentes.contains(tipo),
          obligatorio: false,
        ),
      const Consentimiento(tipo: 'terminos', vigente: true, obligatorio: true),
    ];
  }

  @override
  Future<Consentimiento> cambiarConsentimiento(
    String tipo, {
    required bool vigente,
  }) async {
    if (vigente) {
      vigentes.add(tipo);
    } else {
      vigentes.remove(tipo);
    }
    return Consentimiento(tipo: tipo, vigente: vigente, obligatorio: false);
  }

  @override
  Future<void> pedirExportacion() async {}

  @override
  Future<Exportacion?> ultimaExportacion() async => null;
}

({
  ProviderContainer c,
  ServicioNotificacionesFalso servicio,
  _Privacidad privacidad,
  GestorPermisosFalso permiso,
  AlmacenSeguroEnMemoria almacen,
})
_montar({
  Set<String> vigentes = const {'promociones'},
  bool sesion = true,
  EstadoPermiso estado = EstadoPermiso.concedido,
  String prefijo = '',
  AlmacenSeguroEnMemoria? almacen,
}) {
  final servicio = ServicioNotificacionesFalso();
  final privacidad = _Privacidad({...vigentes});
  final permiso = GestorPermisosFalso(estadoInicial: estado);
  final memoria = almacen ?? AlmacenSeguroEnMemoria();
  final c = ProviderContainer(
    overrides: [
      sesionInicialProvider.overrideWithValue(sesion),
      servicioNotificacionesProvider.overrideWithValue(servicio),
      gestorPermisosProvider.overrideWithValue(permiso),
      privacidadRepositoryProvider.overrideWithValue(privacidad),
      almacenSeguroProvider.overrideWithValue(memoria),
      temasPrefijoProvider.overrideWithValue(prefijo),
    ],
  );
  addTearDown(c.dispose);
  return (
    c: c,
    servicio: servicio,
    privacidad: privacidad,
    permiso: permiso,
    almacen: memoria,
  );
}

Future<void> _reconciliar(ProviderContainer c) =>
    c.read(reconciliarTemasProvider)();

void main() {
  test('CA_012_E01 con permiso y promociones vigente queda suscrito solo a '
      'promociones', () async {
    final m = _montar();
    await _reconciliar(m.c);
    expect(m.servicio.temas, {'promociones'});
  });

  test('CA_012_E01 el prefijo de compilación va delante del tema', () async {
    final m = _montar(prefijo: 'pruebas-');
    await _reconciliar(m.c);
    expect(m.servicio.temas, {'pruebas-promociones'});
  });

  test('CA_012_E01 sin permiso o sin sesión no se suscribe a nada', () async {
    final sinPermiso = _montar(estado: EstadoPermiso.denegado);
    await _reconciliar(sinPermiso.c);
    expect(sinPermiso.servicio.temas, isEmpty);

    final sinSesion = _montar(sesion: false);
    await _reconciliar(sinSesion.c);
    expect(sinSesion.servicio.temas, isEmpty);
  });

  test(
    'CA_012_E02 al retirar el consentimiento se desuscribe del tema',
    () async {
      final m = _montar(vigentes: {'promociones', 'encuestas'});
      await _reconciliar(m.c);
      expect(m.servicio.temas, {'promociones', 'encuestas'});

      final falla = await m.c
          .read(consentimientosControllerProvider.notifier)
          .cambiar('promociones', vigente: false);
      expect(falla, isNull);
      await Future<void>.delayed(Duration.zero);
      await m.c.read(temasNotificacionControllerProvider.notifier).reconciliar({
        'encuestas',
      });
      expect(m.servicio.temas, {'encuestas'});
    },
  );

  test(
    'CA_012_E02 el PUT de un consentimiento reconcilia sin más pasos',
    () async {
      final m = _montar(vigentes: const {});
      await m.c.read(consentimientosControllerProvider.future);
      await m.c
          .read(consentimientosControllerProvider.notifier)
          .cambiar('recomendaciones', vigente: true);
      for (var i = 0; i < 10 && m.servicio.temas.isEmpty; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      expect(m.servicio.temas, {'recomendaciones'});
    },
  );

  test(
    'CA_012_E03 al cerrar sesión o eliminar la cuenta no queda ningún tema',
    () async {
      final m = _montar(
        vigentes: {'promociones', 'encuestas', 'recomendaciones'},
      );
      await _reconciliar(m.c);
      expect(m.servicio.temas, hasLength(3));

      await m.c
          .read(temasNotificacionControllerProvider.notifier)
          .desuscribirTodos();
      expect(m.servicio.temas, isEmpty);
      expect(m.almacen.contenido, isNot(contains(claveTemasSuscritos)));
    },
  );

  test('CA_012_E04 sin red la desuscripción se reintenta en la siguiente '
      'apertura (TEM-03)', () async {
    final almacen = AlmacenSeguroEnMemoria();
    final m = _montar(almacen: almacen);
    await _reconciliar(m.c);
    expect(m.servicio.temas, {'promociones'});

    m.servicio.temasFallan = true;
    m.privacidad.vigentes = {};
    await _reconciliar(m.c);
    // Sigue recordado como suscrito: aún no se confirmó el retiro.
    expect(m.c.read(temasNotificacionControllerProvider), {'promociones'});
    expect(almacen.contenido[claveTemasSuscritos], 'promociones');

    // Otra apertura de la app: el contenedor nuevo lee lo guardado.
    final apertura = _montar(vigentes: const {}, almacen: almacen);
    apertura.servicio.temas.add('promociones');
    await _reconciliar(apertura.c);
    expect(apertura.servicio.temas, isEmpty);
    expect(almacen.contenido, isNot(contains(claveTemasSuscritos)));
  });

  test(
    'CA_012_E04 sin poder leer los consentimientos no cambia nada',
    () async {
      final m = _montar();
      await _reconciliar(m.c);
      m.privacidad.falla = true;
      await _reconciliar(m.c);
      expect(m.servicio.temas, {'promociones'});
    },
  );
}
