import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/cuenta/domain/perfil.dart';
import 'package:app/features/cuenta/domain/perfil_repository.dart';
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/core/notificaciones/registro_dispositivo_controller.dart';
import 'package:app/core/notificaciones/registro_dispositivos.dart';
import 'package:app/core/notificaciones/registro_dispositivos_provider.dart';
import 'package:app/core/notificaciones/servicio_notificaciones.dart';
import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/identificador_dispositivo.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/fakes_notificaciones.dart';

({
  AlmacenSeguroEnMemoria almacen,
  ProviderContainer contenedor,
  RegistroDispositivosSimulado servidor,
  ServicioNotificacionesFalso servicio,
})
_preparar({EstadoPermiso permiso = EstadoPermiso.concedido}) {
  final servidor = RegistroDispositivosSimulado();
  final servicio = ServicioNotificacionesFalso();
  final almacen = AlmacenSeguroEnMemoria();
  final contenedor = ProviderContainer(
    overrides: [
      registroDispositivosRepositoryProvider.overrideWithValue(servidor),
      servicioNotificacionesProvider.overrideWithValue(servicio),
      almacenSeguroProvider.overrideWithValue(almacen),
      gestorPermisosProvider.overrideWithValue(
        GestorPermisosFalso(estadoInicial: permiso),
      ),
    ],
  );
  addTearDown(contenedor.dispose);
  return (
    almacen: almacen,
    contenedor: contenedor,
    servidor: servidor,
    servicio: servicio,
  );
}

EstadoRegistro _estado(ProviderContainer c) =>
    c.read(registroDispositivoControllerProvider);

/// Anota qué dispositivos seguían registrados cuando se descartó la sesión.
class _PerfilQueMiraElServidor implements PerfilRepository {
  _PerfilQueMiraElServidor(this._servidor);

  final RegistroDispositivosSimulado _servidor;
  Set<String>? registradosAlCerrar;

  @override
  Future<Perfil> obtener() async => Perfil.nuevo;

  @override
  Future<Perfil> guardarNombre(
    String nombre, {
    ZonaDelPerfil? zona,
    String? fotoUrl,
    bool quitarFoto = false,
  }) async => Perfil.nuevo;

  @override
  Future<void> cerrarSesion() async =>
      registradosAlCerrar = {..._servidor.registrados};
}

void main() {
  group('CA-012-01 el identificador se registra al aceptar', () {
    test('CA_012_01 con el permiso concedido queda registrado', () async {
      final t = _preparar();
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      expect(_estado(t.contenedor), isA<Registrado>());
      expect(t.servidor.registrados, {'id-prueba-1'});
    });

    test('CA_012_01 sin aceptar las notificaciones no se registra', () async {
      final t = _preparar(permiso: EstadoPermiso.denegado);
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      expect(_estado(t.contenedor), isA<SinPermisoDeNotificaciones>());
      expect(t.servidor.registrados, isEmpty);
    });

    test('CA_012_01 sin identificador del servicio no registra nada', () async {
      final t = _preparar();
      t.servicio.identificador = null;
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      expect(_estado(t.contenedor), isA<SinIdentificador>());
      expect(t.servidor.registrados, isEmpty);
    });

    test('CA_012_01 si el servidor falla queda RegistroFallido', () async {
      final t = _preparar();
      t.servidor.fallo = Exception('x');
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      expect(_estado(t.contenedor), isA<RegistroFallido>());
    });

    test('CA_012_01 el estado no imprime el identificador', () async {
      final t = _preparar();
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      expect('${_estado(t.contenedor)}', isNot(contains('id-prueba-1')));
    });
  });

  group('CA-012-02 el identificador se desregistra al cerrar sesión', () {
    test('CA_012_02 se desregistra y se invalida en el teléfono', () async {
      final t = _preparar();
      final control = t.contenedor.read(
        registroDispositivoControllerProvider.notifier,
      );
      await control.alIniciarSesion();

      final confirmado = await control.alCerrarSesion();

      expect(confirmado, isTrue);
      expect(t.servidor.registrados, isEmpty);
      expect(t.servicio.borrados, 1);
      expect(_estado(t.contenedor), isA<SinRegistrar>());
    });

    test('CA_012_02 seguridad negativa: si el servidor falla, el identificador '
        'se invalida igual en el teléfono', () async {
      final t = _preparar();
      final control = t.contenedor.read(
        registroDispositivoControllerProvider.notifier,
      );
      await control.alIniciarSesion();
      t.servidor.fallo = Exception('sin red');

      final confirmado = await control.alCerrarSesion();

      expect(confirmado, isFalse);
      expect(t.servicio.borrados, 1);
      expect(t.servicio.identificador, isNull);
      expect(_estado(t.contenedor), isA<SinRegistrar>());
    });

    test('CA_012_02 cerrar sesión sin haber registrado no falla', () async {
      final t = _preparar(permiso: EstadoPermiso.denegado);
      final confirmado = await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alCerrarSesion();

      expect(confirmado, isTrue);
      expect(t.servicio.borrados, 1);
    });
  });

  group('503 y reinicio de la app', () {
    test('CA_012_01 con 503 queda NotificacionesNoDisponibles', () async {
      final t = _preparar();
      t.servidor.fallo = const NotificacionesNoDisponiblesException();
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      expect(_estado(t.contenedor), isA<NotificacionesNoDisponibles>());
      expect(t.almacen.contenido, isEmpty);
    });

    test(
      'CA_012_02 tras reiniciar la app se da de baja con el id guardado',
      () async {
        final t = _preparar();
        await t.contenedor
            .read(registroDispositivoControllerProvider.notifier)
            .alIniciarSesion();
        expect(t.almacen.contenido[claveIdDispositivoEnServidor], isNotNull);

        // Otro contenedor: la app se reinició y el estado en memoria se perdió.
        final c2 = ProviderContainer(
          overrides: [
            registroDispositivosRepositoryProvider.overrideWithValue(
              t.servidor,
            ),
            servicioNotificacionesProvider.overrideWithValue(t.servicio),
            almacenSeguroProvider.overrideWithValue(t.almacen),
            gestorPermisosProvider.overrideWithValue(GestorPermisosFalso()),
          ],
        );
        addTearDown(c2.dispose);
        final confirmado = await c2
            .read(registroDispositivoControllerProvider.notifier)
            .alCerrarSesion();

        expect(confirmado, isTrue);
        expect(t.servidor.registrados, isEmpty);
        expect(t.almacen.contenido, isEmpty);
      },
    );

    test('CA_012_E01 al cerrar sesión pide el borrado con el id antes de '
        'descartar la sesión local', () async {
      final t = _preparar();
      final perfil = _PerfilQueMiraElServidor(t.servidor);
      final c = ProviderContainer(
        overrides: [
          registroDispositivosRepositoryProvider.overrideWithValue(t.servidor),
          servicioNotificacionesProvider.overrideWithValue(t.servicio),
          almacenSeguroProvider.overrideWithValue(t.almacen),
          gestorPermisosProvider.overrideWithValue(
            GestorPermisosFalso(estadoInicial: EstadoPermiso.concedido),
          ),
          perfilRepositoryProvider.overrideWithValue(perfil),
        ],
      );
      addTearDown(c.dispose);
      await c
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();
      expect(t.servidor.registrados, {'id-prueba-1'});

      await c.read(perfilControllerProvider.notifier).cerrarSesion();

      expect(perfil.registradosAlCerrar, isEmpty);
      expect(t.servidor.registrados, isEmpty);
    });

    test('CA_012_B01 si la baja falla no queda el id guardado', () async {
      final t = _preparar();
      final control = t.contenedor.read(
        registroDispositivoControllerProvider.notifier,
      );
      await control.alIniciarSesion();
      t.servidor.fallo = const NotificacionesNoDisponiblesException();

      expect(await control.alCerrarSesion(), isFalse);
      expect(t.almacen.contenido, isEmpty);
    });

    test('CA_012_B02 el id del servidor no pisa el identificador de la '
        'instalación', () async {
      final t = _preparar();
      final instalacion = IdentificadorDispositivo(t.almacen);
      final uuid = await instalacion.obtener();
      final control = t.contenedor.read(
        registroDispositivoControllerProvider.notifier,
      );

      await control.alIniciarSesion();
      expect(await instalacion.obtener(), uuid);
      expect(t.almacen.contenido[claveIdDispositivoEnServidor], isNot(uuid));

      await control.alCerrarSesion();
      expect(await instalacion.obtener(), uuid);
      expect(t.almacen.contenido.keys, [IdentificadorDispositivo.clave]);
    });

    test('CA_012_B01 una sesión que termina sin pasar por la baja también '
        'borra el id', () async {
      final t = _preparar();
      await t.contenedor
          .read(registroDispositivoControllerProvider.notifier)
          .alIniciarSesion();

      await t.contenedor.read(sesionProvider.notifier).cerrar();

      expect(
        t.almacen.contenido,
        isNot(contains(claveIdDispositivoEnServidor)),
      );
    });
  });
}
