// Spec 017 (D-09, R-10): cambiar la zona desde la tarjeta «Tu zona» de Inicio.
import 'package:app/core/errores/failure.dart';
import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/cuenta/domain/perfil.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../soporte/montar_app.dart';
import '../../../soporte/montar_paso_de_zona.dart' show buscarCp, tocar;
import '../../../soporte/zona_falsa.dart';

Future<(ProviderContainer, PerfilConZonaFalso)> _enInicio(
  WidgetTester tester, {
  Perfil perfil = const Perfil(nombre: 'Ana'),
}) async {
  final repo = PerfilConZonaFalso(perfil);
  final c = await montarApp(
    tester,
    esTecnico: false,
    extra: [
      perfilRepositoryProvider.overrideWithValue(repo),
      zonasRepositoryProvider.overrideWithValue(ZonasFalsas()),
    ],
  );
  return (c, repo);
}

Future<void> _elegir(WidgetTester tester, String colonia) async {
  await tocar(tester, 'Cambiar zona');
  await buscarCp(tester, '42800');
  await tocar(tester, colonia);
  await tocar(tester, 'Confirmar');
}

void main() {
  testWidgets('CA_017_07 cambiar la zona desde Inicio la guarda en el perfil '
      'y en el teléfono', (tester) async {
    final (c, perfil) = await _enInicio(tester);

    await _elegir(tester, 'Centro');
    expect(find.textContaining('Centro, Tula de Allende'), findsOneWidget);
    await _elegir(tester, 'San Marcos');

    expect(perfil.guardados.last, (
      nombre: 'Ana',
      zona: (colonia: 'San Marcos', codigoPostal: '42800'),
    ));
    expect(c.read(zonaLocalRepositoryProvider).leer()!.id, 'col-2');
    expect(find.textContaining('San Marcos, Tula de Allende'), findsOneWidget);
    expect(find.text('¿Dónde buscas expertos?'), findsNothing);
  });

  testWidgets('CA_017_07 sin nada en el teléfono la tarjeta muestra la zona '
      'del perfil', (tester) async {
    await _enInicio(
      tester,
      perfil: const Perfil(
        nombre: 'Ana',
        colonia: 'Centro',
        codigoPostal: '42800',
      ),
    );

    expect(find.text('Centro (C.P. 42800)'), findsOneWidget);
  });

  testWidgets('CA_017_10 si no se puede guardar, la hoja lo dice y la zona no '
      'cambia', (tester) async {
    final (c, perfil) = await _enInicio(tester);
    perfil.errorAlGuardarZona = const ServicioNoDisponibleFailure(
      sinConexion: true,
    );

    await _elegir(tester, 'Centro');

    expect(
      find.text('Sin conexión. Intenta de nuevo cuando tengas señal.'),
      findsOneWidget,
    );
    expect(c.read(zonaLocalRepositoryProvider).leer(), isNull);
    perfil.errorAlGuardarZona = null;
    await tocar(tester, 'Confirmar');
    expect(c.read(zonaLocalRepositoryProvider).leer()!.id, 'col-1');
  });
}
