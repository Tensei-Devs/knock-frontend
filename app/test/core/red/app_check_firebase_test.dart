// Spec 050 (T-02, CA-01, CA-04, CA-06): proveedores de App Check con Firebase.
// Sin Firebase real: se inyectan las llamadas a la biblioteca.
import 'package:app/core/red/app_check_firebase.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('proveedorAndroidSegunModo', () {
    test('CA_050_06 publicación usa Play Integrity', () {
      expect(
        proveedorAndroidSegunModo(depuracion: false),
        isA<AndroidPlayIntegrityProvider>(),
      );
    });

    test('CA_050_06 depuración usa el proveedor de depuración sin token', () {
      final proveedor = proveedorAndroidSegunModo(depuracion: true);
      expect(proveedor, isA<AndroidDebugProvider>());
      expect((proveedor as AndroidDebugProvider).debugToken, isNull);
    });
  });

  group('iniciarAppCheck', () {
    var activaciones = 0;
    AndroidAppCheckProvider? usado;

    Future<void> activar(AndroidAppCheckProvider p) async {
      activaciones++;
      usado = p;
    }

    setUp(() {
      activaciones = 0;
      usado = null;
    });

    test('CA_050_01 apagado no activa nada ni entrega proveedor', () async {
      final r = await iniciarAppCheck(
        activo: false,
        firebaseListo: true,
        depuracion: false,
        activar: activar,
        obtenerToken: () async => 'x',
      );
      expect(r, isNull);
      expect(activaciones, 0);
    });

    test('CA_050_04 sin Firebase configurado no activa nada', () async {
      final r = await iniciarAppCheck(
        activo: true,
        firebaseListo: false,
        depuracion: false,
        activar: activar,
        obtenerToken: () async => 'x',
      );
      expect(r, isNull);
      expect(activaciones, 0);
    });

    test('CA_050_04 si activar falla la app sigue sin proveedor', () async {
      final r = await iniciarAppCheck(
        activo: true,
        firebaseListo: true,
        depuracion: false,
        activar: (_) async => throw Exception('sin servicios de Google'),
        obtenerToken: () async => 'x',
      );
      expect(r, isNull);
    });

    test(
      'encendido activa con el proveedor del modo y entrega el token',
      () async {
        final r = await iniciarAppCheck(
          activo: true,
          firebaseListo: true,
          depuracion: false,
          activar: activar,
          obtenerToken: () async => 'token-ficticio',
        );
        expect(activaciones, 1);
        expect(usado, isA<AndroidPlayIntegrityProvider>());
        expect(await r!.token(), 'token-ficticio');
      },
    );

    test('CA_050_06 en depuración activa el proveedor de depuración', () async {
      await iniciarAppCheck(
        activo: true,
        firebaseListo: true,
        depuracion: true,
        activar: activar,
        obtenerToken: () async => null,
      );
      expect(usado, isA<AndroidDebugProvider>());
    });
  });
}
