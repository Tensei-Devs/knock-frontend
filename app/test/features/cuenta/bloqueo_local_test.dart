// Spec 048, parte B (KNOCK-288): bloqueo local con el desbloqueo del teléfono.
// El autenticador es falso: la app solo recibe sí o no (CA-13).
import 'package:app/core/plataforma/autenticador_local.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/bloqueo_local.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/cuenta/presentation/bloqueo/guardia_de_bloqueo.dart';
import 'package:app/features/cuenta/presentation/widgets/seccion_bloqueo.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _AutenticadorFalso implements AutenticadorLocal {
  _AutenticadorFalso({this.hayDesbloqueo = true, this.acepta = true});

  bool hayDesbloqueo;
  bool acepta;
  int pedidos = 0;
  final motivos = <String>[];

  @override
  Future<bool> disponible() async => hayDesbloqueo;

  @override
  Future<bool> autenticar(String motivo) async {
    pedidos++;
    motivos.add(motivo);
    return acepta;
  }
}

final _es = lookupAppLocalizations(const Locale('es'));
final _en = lookupAppLocalizations(const Locale('en'));

class _Contenido extends StatefulWidget {
  const _Contenido(this.alConstruir);

  final VoidCallback alConstruir;

  @override
  State<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends State<_Contenido> {
  @override
  void initState() {
    super.initState();
    widget.alConstruir();
  }

  @override
  Widget build(BuildContext context) => const Text('contenido de la app');
}

Future<ProviderContainer> _montar(
  WidgetTester tester, {
  required _AutenticadorFalso autenticador,
  bool bloqueoGuardado = false,
  bool conSesion = true,
  AlmacenSeguroEnMemoria? almacen,
  DateTime Function()? reloj,
  VoidCallback? alConstruir,
  Locale locale = const Locale('es'),
  double escala = 1,
}) async {
  final c = ProviderContainer(
    overrides: [
      autenticadorLocalProvider.overrideWithValue(autenticador),
      bloqueoInicialProvider.overrideWithValue(bloqueoGuardado),
      sesionInicialProvider.overrideWithValue(conSesion),
      almacenSeguroProvider.overrideWithValue(
        almacen ?? AlmacenSeguroEnMemoria(),
      ),
    ],
  );
  addTearDown(c.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(escala)),
          child: GuardiaDeBloqueo(reloj: reloj, child: child!),
        ),
        home: Scaffold(
          body: Column(
            children: [
              _Contenido(alConstruir ?? () {}),
              const SeccionBloqueo(),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

void main() {
  testWidgets('CA_048_07 recién instalada: apagado y sin pedir autenticación', (
    tester,
  ) async {
    final auth = _AutenticadorFalso();
    final c = await _montar(tester, autenticador: auth);

    expect(c.read(bloqueoLocalProvider).activo, isFalse);
    expect(c.read(bloqueoLocalProvider).bloqueado, isFalse);
    expect(auth.pedidos, 0);
    expect(find.text('contenido de la app'), findsOneWidget);
  });

  testWidgets('CA_048_08 encender y apagar piden autenticarse; cancelar deja '
      'el estado', (tester) async {
    final auth = _AutenticadorFalso(acepta: false);
    final almacen = AlmacenSeguroEnMemoria();
    final c = await _montar(tester, autenticador: auth, almacen: almacen);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(auth.pedidos, 1);
    expect(auth.motivos.single, _es.bloqueoMotivo);
    expect(c.read(bloqueoLocalProvider).activo, isFalse);
    expect(almacen.contenido, isEmpty);

    auth.acepta = true;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.read(bloqueoLocalProvider).activo, isTrue);
    expect(almacen.contenido, {claveBloqueoLocal: 'true'});

    // Apagarlo también pide autenticarse; si falla, sigue encendido.
    auth.acepta = false;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.read(bloqueoLocalProvider).activo, isTrue);

    auth.acepta = true;
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.read(bloqueoLocalProvider).activo, isFalse);
    expect(almacen.contenido, isEmpty);
  });

  testWidgets('CA_048_09 arranca bloqueada: no pinta contenido hasta '
      'desbloquear', (tester) async {
    final auth = _AutenticadorFalso(acepta: false);
    var construcciones = 0;
    final c = await _montar(
      tester,
      autenticador: auth,
      bloqueoGuardado: true,
      alConstruir: () => construcciones++,
    );

    expect(c.read(bloqueoLocalProvider).bloqueado, isTrue);
    expect(find.text(_es.bloqueoTitulo), findsOneWidget);
    expect(find.text('contenido de la app'), findsNothing);
    expect(construcciones, 0, reason: 'ninguna pantalla se construye');
    expect(auth.pedidos, 1);

    auth.acepta = true;
    await tester.tap(find.text(_es.bloqueoDesbloquear));
    await tester.pumpAndSettle();
    expect(find.text('contenido de la app'), findsOneWidget);
    expect(construcciones, 1);
  });

  testWidgets('CA_048_09 tras 60 segundos en segundo plano vuelve a pedirlo; '
      'antes no', (tester) async {
    final auth = _AutenticadorFalso();
    var ahora = DateTime(2026, 12, 2, 10);
    final c = await _montar(
      tester,
      autenticador: auth,
      bloqueoGuardado: true,
      reloj: () => ahora,
    );
    expect(find.text('contenido de la app'), findsOneWidget);
    expect(auth.pedidos, 1);

    Future<void> ir(AppLifecycleState a) async {
      tester.binding.handleAppLifecycleStateChanged(a);
      await tester.pumpAndSettle();
    }

    await ir(AppLifecycleState.inactive);
    await ir(AppLifecycleState.hidden);
    await ir(AppLifecycleState.paused);
    ahora = ahora.add(const Duration(seconds: 59));
    await ir(AppLifecycleState.resumed);
    expect(c.read(bloqueoLocalProvider).bloqueado, isFalse);

    await ir(AppLifecycleState.paused);
    ahora = ahora.add(const Duration(seconds: 60));
    auth.acepta = false;
    await ir(AppLifecycleState.resumed);
    expect(c.read(bloqueoLocalProvider).bloqueado, isTrue);
    expect(find.text(_es.bloqueoTitulo), findsOneWidget);
    expect(find.text('contenido de la app'), findsNothing);
  });

  testWidgets('CA_048_09 sin sesión no bloquea aunque la preferencia exista', (
    tester,
  ) async {
    final auth = _AutenticadorFalso();
    await _montar(
      tester,
      autenticador: auth,
      bloqueoGuardado: true,
      conSesion: false,
    );
    expect(find.text('contenido de la app'), findsOneWidget);
    expect(auth.pedidos, 0);
  });

  testWidgets('CA_048_10 fallo o cancelación: se queda, sin pedir en bucle', (
    tester,
  ) async {
    final auth = _AutenticadorFalso(acepta: false);
    await _montar(tester, autenticador: auth, bloqueoGuardado: true);
    await tester.pump(const Duration(seconds: 5));

    expect(auth.pedidos, 1, reason: 'una sola vez al aparecer');
    expect(find.text(_es.bloqueoDesbloquear), findsOneWidget);
    expect(find.text(_es.cuentaCerrarSesion), findsOneWidget);
    expect(find.text('contenido de la app'), findsNothing);
  });

  testWidgets('CA_048_11 Cerrar sesión desde el bloqueo apaga el bloqueo y '
      'borra la preferencia', (tester) async {
    final auth = _AutenticadorFalso(acepta: false);
    final almacen = AlmacenSeguroEnMemoria();
    await almacen.escribir(claveBloqueoLocal, 'true');
    final c = await _montar(
      tester,
      autenticador: auth,
      bloqueoGuardado: true,
      almacen: almacen,
    );

    await tester.tap(find.text(_es.cuentaCerrarSesion));
    await tester.pumpAndSettle();

    expect(c.read(bloqueoLocalProvider).activo, isFalse);
    expect(c.read(bloqueoLocalProvider).bloqueado, isFalse);
    expect(c.read(sesionIniciadaProvider), isFalse);
    expect(almacen.contenido, isEmpty);
  });

  testWidgets('CA_048_12 sin desbloqueo en el teléfono: ajuste deshabilitado '
      'con su explicación', (tester) async {
    final auth = _AutenticadorFalso(hayDesbloqueo: false);
    await _montar(tester, autenticador: auth);

    expect(find.text(_es.bloqueoSinDesbloqueo), findsOneWidget);
    final interruptor = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(interruptor.onChanged, isNull);
  });

  testWidgets('CA_048_12 si lo quitan después de encender el bloqueo, solo '
      'ofrece Cerrar sesión', (tester) async {
    final auth = _AutenticadorFalso(hayDesbloqueo: false, acepta: false);
    await _montar(tester, autenticador: auth, bloqueoGuardado: true);

    expect(find.text(_es.bloqueoSinDesbloqueo), findsOneWidget);
    expect(find.text(_es.cuentaCerrarSesion), findsOneWidget);
    expect(find.text(_es.bloqueoDesbloquear), findsNothing);
    expect(find.text('contenido de la app'), findsNothing);
    expect(auth.pedidos, 0);
  });

  test('CA_048_13 solo se guarda la preferencia y el autenticador devuelve '
      'sí o no', () async {
    final almacen = AlmacenSeguroEnMemoria();
    final c = ProviderContainer(
      overrides: [
        autenticadorLocalProvider.overrideWithValue(_AutenticadorFalso()),
        almacenSeguroProvider.overrideWithValue(almacen),
      ],
    );
    addTearDown(c.dispose);

    expect(await c.read(bloqueoLocalProvider.notifier).activar('m'), isTrue);
    expect(almacen.contenido, {claveBloqueoLocal: 'true'});
    // El puerto solo expone `Future<bool>`: no hay forma de recibir datos.
    expect(await leerBloqueoGuardado(almacen), isTrue);
  });

  test(
    'CA_048_13 un fallo del almacén cuenta como apagado y no lanza',
    () async {
      final roto = _AlmacenRoto();
      expect(await leerBloqueoGuardado(roto), isFalse);
    },
  );

  for (final (locale, textos) in [
    (const Locale('es'), _es),
    (const Locale('en'), _en),
  ]) {
    testWidgets('CA_048_14 ${locale.languageCode} al 200 %: textos del ARB y '
        'controles de 48 dp', (tester) async {
      final auth = _AutenticadorFalso(acepta: false);
      await _montar(
        tester,
        autenticador: auth,
        bloqueoGuardado: true,
        locale: locale,
        escala: 2,
      );
      expect(find.text(textos.bloqueoTitulo), findsOneWidget);
      for (final texto in [
        textos.bloqueoDesbloquear,
        textos.cuentaCerrarSesion,
      ]) {
        final tamano = tester.getSize(
          find.ancestor(
            of: find.text(texto),
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
          ),
        );
        expect(tamano.height, greaterThanOrEqualTo(48));
      }
      expect(tester.takeException(), isNull);
    });
  }
}

class _AlmacenRoto implements AlmacenSeguro {
  @override
  Future<String?> leer(String clave) async => throw StateError('roto');

  @override
  Future<void> escribir(String clave, String valor) async =>
      throw StateError('roto');

  @override
  Future<void> borrar(String clave) async => throw StateError('roto');
}
