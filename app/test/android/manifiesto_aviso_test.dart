// Spec 028 (KNOCK-260), R-07: el manifiesto declara la consulta de `https` para
// abrir el aviso de privacidad y no agrega permisos al teléfono. `flutter test`
// corre desde `app/`.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final manifiesto = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();

  test('CA_028_09 declara la consulta de https dentro de queries', () {
    final queries = RegExp(
      r'<queries>(.*?)</queries>',
      dotAll: true,
    ).firstMatch(manifiesto);
    expect(queries, isNotNull, reason: 'debe haber un bloque <queries>');

    final vistas = RegExp(
      r'<intent>(?:(?!</intent>).)*?android\.intent\.action\.VIEW'
      r'(?:(?!</intent>).)*?android:scheme="https"(?:(?!</intent>).)*?</intent>',
      dotAll: true,
    );
    expect(vistas.hasMatch(queries!.group(1)!), isTrue);
  });

  // Lista fijada por la enmienda del 2026-11-29 (CA-E02): `POST_NOTIFICATIONS`
  // lo agrega el adaptador real de la spec 012.
  test('CA_028_09 solo declara los permisos acordados', () {
    final permisos = RegExp(r'<uses-permission\s+android:name="([^"]+)"')
        .allMatches(manifiesto)
        .map((m) => m.group(1))
        .toSet();

    expect(permisos, {
      'android.permission.ACCESS_COARSE_LOCATION',
      'android.permission.INTERNET',
      'android.permission.POST_NOTIFICATIONS',
      // Spec 048 (parte B), CA-E01: único permiso que agrega esa spec.
      'android.permission.USE_BIOMETRIC',
    });
  });

  // CA-E02 sustituye la lista fija de CA-E01: se admite además
  // `USE_BIOMETRIC` (spec 048, parte B) y ningún otro.
  test('CA_028_E02 mantiene la consulta de https y solo permisos de la '
      'lista', () {
    final declarados = RegExp(r'<uses-permission[^>]*android:name="([^"]+)"')
        .allMatches(manifiesto)
        .map((m) => m.group(1))
        .toList();
    expect(declarados, isNotEmpty);
    expect(const [
      'android.permission.ACCESS_COARSE_LOCATION',
      'android.permission.INTERNET',
      'android.permission.USE_BIOMETRIC',
      'android.permission.POST_NOTIFICATIONS',
    ], containsAll(declarados));
    final queries = RegExp(
      r'<queries>(.*?)</queries>',
      dotAll: true,
    ).firstMatch(manifiesto)!.group(1)!;
    expect(queries, contains('android:scheme="https"'));
  });

  test('CA_048_15 CA_048_E01 el único permiso que agrega la spec 048 es '
      'USE_BIOMETRIC y no hay cámara, contactos ni almacenamiento', () {
    final permisos = RegExp(r'<uses-permission[^>]*android:name="([^"]+)"')
        .allMatches(manifiesto)
        .map((m) => m.group(1)!)
        .toSet();
    expect(permisos, contains('android.permission.USE_BIOMETRIC'));
    for (final prohibido in ['CAMERA', 'CONTACTS', 'STORAGE']) {
      expect(permisos.where((p) => p.contains(prohibido)), isEmpty);
    }
  });

  test('CA_024_18 sin enlaces hacia la app y solo la actividad principal '
      'queda exportada', () {
    final filtros = RegExp(
      r'<intent-filter\b[^>]*>(.*?)</intent-filter>',
      dotAll: true,
    ).allMatches(manifiesto).map((m) => m.group(1)!).toList();
    // El único filtro es el de abrir la app: ni App Links ni esquema propio.
    // Lo de <queries> es lo que la app consulta, no lo que ella recibe.
    expect(filtros, hasLength(1));
    expect(filtros.single, contains('android.intent.action.MAIN'));
    expect(filtros.single, isNot(contains('<data')));
    expect(manifiesto, isNot(contains('android:autoVerify')));

    expect('android:exported="true"'.allMatches(manifiesto), hasLength(1));
    final componentes = RegExp(
      r'<(activity|activity-alias|service|receiver|provider)\b([^>]*)>',
    ).allMatches(manifiesto).toList();
    expect(componentes, hasLength(1));
    expect(
      componentes.single.group(2),
      contains('android:name=".MainActivity"'),
    );
  });
}
