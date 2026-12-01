import 'package:app/core/config/asistente_ia.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/config/sugerencia_oficio.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/cuenta/presentation/perfil_controller.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/campo_buscar.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/datos_reales.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/opiniones_reales.dart';
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/features/maqueta/terminar_servicio_real.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/features/visita/visita.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'soporte/arranque_real.dart';
import 'soporte/config_recorrido_real.dart';
import 'soporte/entrada_ficticia.dart' show sinSesionGuardada;

/// Recorrido automático de punta a punta en un teléfono contra el backend de
/// **desarrollo** (KNOCK-100): sin API falsa, sin entrada ficticia. Es
/// opcional: sin los cuatro `E2E_*` se omite (así queda en el CI).
///
/// ```powershell
/// cd app
/// flutter test integration_test/recorrido_real_test.dart -d <id> `
///   --dart-define-from-file=<ruta>\e2e.json
/// ```
///
/// Solo crea datos con las dos cuentas de números de prueba de Firebase, marca
/// los textos con «[prueba automatizada]» y al final cancela lo que quedó
/// abierto. Cada paso anota OK, FALLO u OMITIDO y al terminar se imprime el
/// resumen. Ningún mensaje lleva números ni códigos.
const _config = ConfigRecorrido.deCompilacion;

enum _Cuenta { cliente, tecnico }

const _nombresDeCliente = [
  'Cliente Prueba Automatizada',
  'Cliente Prueba Automatica',
];
const _nombreDeTecnico = 'Tecnico Prueba Automatizada';
const _oficio = 'plo';

final _l = lookupAppLocalizations(const Locale('es'));
final _corrida = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
final _descripcion = '$marca Fuga de agua bajo el fregadero. Ref $_corrida';
final _mensajeDelTecnico = '$marca Hola, puedo revisarlo hoy. $_corrida';
final _mensajeDelCliente = '$marca Perfecto, te espero. $_corrida';

// Lo que un paso deja para los siguientes. Solo vive en memoria.
_Cuenta? _cuenta;
String? _colonia;
String? _solicitudId;
String? _visitaId;
String? _codigoDeVisita;

/// Nombre público del técnico de prueba, según el servidor.
String? _tecnico;
bool _hayCotizacion = false;
bool _elegida = false;
bool _hayMensajeDelTecnico = false;
bool _llegadaConfirmada = false;
bool _terminada = false;

final _resultados = <String>[];

void _anotar(String paso, String estado, [String detalle = '']) {
  final linea = 'E2E [$estado] $paso${detalle.isEmpty ? '' : ' — $detalle'}';
  _resultados.add(_config.ocultar(linea));
  debugPrint(_resultados.last);
}

/// Un paso independiente: abre la app por su cuenta, anota su resultado y se
/// omite (sin fallar) si falta lo que otro paso debía dejar.
void _paso(
  String nombre,
  Future<void> Function(WidgetTester tester) cuerpo, {
  String? Function()? falta,
}) {
  testWidgets(nombre, (tester) async {
    final motivo = falta?.call();
    if (motivo != null) {
      _anotar(nombre, 'OMITIDO', motivo);
      markTestSkipped(motivo);
      return;
    }
    try {
      await cuerpo(tester);
      final suelta = tester.takeException();
      if (suelta != null) fail('Excepción sin atrapar: $suelta');
      _anotar(nombre, 'OK');
    } on Object catch (error) {
      final texto = _config.ocultar('$error');
      _anotar(nombre, 'FALLO', texto.split('\n').take(4).join(' '));
      // Sin la traza original: podría llevar datos de la entrada.
      fail(texto);
    }
  }, timeout: const Timeout(Duration(minutes: 6)));
}

// ------------------------------------------------------------ ayudas

Future<void> _ir(WidgetTester tester, String ruta) async {
  contenedor(tester).read(appRouterProvider).go(ruta);
  await pausa(tester, const Duration(seconds: 1));
}

Future<void> _abrir(WidgetTester tester, String ruta) async {
  // La respuesta de `push` llega al cerrar la pantalla: no se espera.
  contenedor(tester).read(appRouterProvider).push<void>(ruta).ignore();
  await pausa(tester, const Duration(seconds: 1));
}

Future<void> _pestana(WidgetTester tester, String nombre) =>
    tocar(tester, enLaBarra(nombre), 'la pestaña $nombre');

bool _conSesion(WidgetTester tester) =>
    contenedor(tester).read(sesionIniciadaProvider);

Future<void> _salir(WidgetTester tester) async {
  await _ir(tester, Rutas.cuenta);
  await tocar(tester, boton('Cerrar sesión'), 'Cerrar sesión');
  await esperar(tester, find.text('¿Cerrar sesión?'), 'la confirmación');
  await tocar(
    tester,
    boton('Cerrar sesión').last,
    'confirmar el cierre de sesión',
  );
  await esperarA(tester, () => !_conSesion(tester), 'cerrar la sesión');
  _cuenta = null;
}

/// Entrada por la interfaz con un número de prueba. Si la cuenta es nueva,
/// completa nombre, zona y foto.
Future<void> _entrar(WidgetTester tester, _Cuenta cuenta) async {
  final cliente = cuenta == _Cuenta.cliente;
  await tocar(tester, find.text('Entrar'), 'Entrar en la previa');
  await escribir(
    tester,
    campo('Tu número de celular'),
    cliente ? _config.clienteNumero : _config.tecnicoNumero,
    'el campo del celular',
  );
  await tocar(tester, boton('Enviarme el código'), 'Enviarme el código');
  await esperar(tester, find.text('Escribe el código'), 'el paso del código');
  await escribir(
    tester,
    campo('Código de 6 números'),
    cliente ? _config.clienteCodigo : _config.tecnicoCodigo,
    'el campo del código',
  );
  await tocar(tester, boton('Entrar').last, 'Entrar');
  await esperarA(tester, () => _conSesion(tester), 'iniciar la sesión');
  await esperarA(
    tester,
    () =>
        perfilCargado(contenedor(tester).read(perfilControllerProvider)) !=
        null,
    'cargar el perfil (GET /me)',
  );
  await pausa(tester, const Duration(seconds: 2));
  if (find.text('¿Cómo te llamas?').evaluate().isNotEmpty) {
    await _completarCuentaNueva(
      tester,
      cliente ? _nombresDeCliente.first : _nombreDeTecnico,
    );
  }
  await _ir(tester, Rutas.inicio);
  await esperar(tester, find.byType(NavigationBar), 'la barra de pestañas');
  _cuenta = cuenta;
}

Future<void> _completarCuentaNueva(WidgetTester tester, String nombre) async {
  await escribir(tester, campo('Tu nombre'), nombre, 'tu nombre');
  await tocar(tester, boton('Continuar'), 'Continuar con el nombre');
  await tocar(
    tester,
    boton('O escribir mi código postal'),
    'escribir el código postal',
  );
  await escribir(
    tester,
    campo('Tu código postal'),
    _config.codigoPostal,
    'el código postal',
  );
  await tocar(
    tester,
    boton('Continuar con mi código postal'),
    'buscar la zona',
  );
  await tocar(tester, boton('Continuar'), 'confirmar la colonia');
  await tocar(tester, boton('Usar mis iniciales'), 'seguir sin foto');
  await esperarA(
    tester,
    () =>
        find.text('¡Listo, ya entraste!').evaluate().isNotEmpty ||
        find.byType(NavigationBar).evaluate().isNotEmpty,
    'terminar el alta de la cuenta',
  );
}

/// Abre la app con la sesión de [cuenta], cambiando de cuenta si hace falta, y
/// carga su perfil como lo hace «Mi cuenta».
Future<void> _como(WidgetTester tester, _Cuenta cuenta) async {
  await lanzar(tester);
  if (_cuenta != cuenta || !_conSesion(tester)) {
    if (_conSesion(tester)) {
      try {
        await _salir(tester);
      } on TestFailure {
        await sinSesionGuardada();
        _cuenta = null;
        await lanzar(tester);
      }
    }
    await _entrar(tester, cuenta);
    // Al cambiar de cuenta la maqueta conserva en memoria el nombre y la
    // colonia de la anterior: se abre de nuevo para leer los de esta.
    await lanzar(tester);
  }
  await _cargarCuenta(tester);
}

Future<void> _cargarCuenta(WidgetTester tester) async {
  await _pestana(tester, _l.tabCuenta);
  await esperarA(
    tester,
    () => maq.user.name.isNotEmpty,
    'mostrar el perfil en Mi cuenta',
  );
}

/// La colonia del recorrido: la primera del código postal, según el servidor.
Future<String> _coloniaDePrueba(WidgetTester tester) async {
  if (_colonia case final colonia?) return colonia;
  final zona = await contenedor(tester)
      .read(zonasRepositoryProvider)
      .porCodigoPostal(_config.codigoPostal);
  if (!zona.enCobertura || zona.colonias.isEmpty) {
    fail('El código postal de E2E_CP no tiene cobertura en el backend.');
  }
  return _colonia = zona.colonias.first.nombre;
}

/// «Mis datos»: nombre y colonia, guardados con `PUT /me`.
Future<void> _guardarDatos(WidgetTester tester, String nombre) async {
  final colonia = await _coloniaDePrueba(tester);
  await _ir(tester, Rutas.cuenta);
  await tocar(tester, renglon('Mis datos'), 'Mis datos');
  await escribir(tester, campo('Nombre'), nombre, 'el nombre');
  await escribir(
    tester,
    campo(_l.zonaCodigoPostal),
    _config.codigoPostal,
    'el código postal',
  );
  await tocar(tester, boton(_l.zonaBuscar), 'buscar la zona');
  await tocar(tester, chip(colonia), 'la colonia');
  await tocar(tester, boton('Guardar cambios'), 'Guardar cambios');
  await esperarA(
    tester,
    () => find.byType(ColoniaYGuardarReal).evaluate().isEmpty,
    'guardar los datos (PUT /me)',
  );
}

/// La solicitud de esta corrida, ya traída por la lista del servidor.
Future<void> _cargarSolicitud(WidgetTester tester) async {
  await _pestana(tester, _l.tabActividad);
  await esperarA(
    tester,
    () => maq.job(_solicitudId!) != null,
    'ver la solicitud en la lista del servidor',
  );
}

// ------------------------------------------------------------ recorrido

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final omision = _config.motivoDeOmision;
  if (omision != null) {
    group('Recorrido real (KNOCK-100)', () {
      testWidgets('recorrido de punta a punta', (_) async {});
    }, skip: omision);
    return;
  }
  final rechazo = _config.motivoDeRechazo;
  if (rechazo != null) {
    test('Recorrido real (KNOCK-100): se niega a correr', () => fail(rechazo));
    return;
  }

  setUpAll(sinSesionGuardada);
  tearDownAll(() async {
    debugPrint('E2E ===== RESUMEN (${_resultados.length}) =====');
    _resultados.forEach(debugPrint);
    await sinSesionGuardada();
  });

  _paso('01 cliente: entra con su número de prueba', (tester) async {
    await lanzar(tester);
    if (_conSesion(tester)) await _salir(tester);
    await _entrar(tester, _Cuenta.cliente);
  });

  _paso('02 cliente: edita nombre y colonia y se conservan al reabrir', (
    tester,
  ) async {
    await _como(tester, _Cuenta.cliente);
    final nombre = _nombresDeCliente.firstWhere((n) => n != maq.user.name);
    await _guardarDatos(tester, nombre);
    await lanzar(tester);
    await _cargarCuenta(tester);
    expect(maq.user.name, nombre);
    expect(maq.user.col, _colonia);
    expect(find.text(nombre), findsWidgets);
  });

  _paso('03 cliente: explorar y buscar un experto', (tester) async {
    await _como(tester, _Cuenta.cliente);
    await _pestana(tester, _l.tabExplorar);
    await esperarA(
      tester,
      () => find.text('Cargando lo que hay cerca de ti…').evaluate().isEmpty,
      'cargar Explorar',
    );
    expect(find.textContaining('No pudimos cargar Explorar'), findsNothing);
    await tocar(tester, find.byType(CampoBuscarK), 'el buscador');
    final texto = find.byWidgetPredicate(
      (w) => w is TextField && w.decoration?.hintText == _l.busquedaPlaceholder,
    );
    await escribir(tester, texto, 'fuga de agua', 'el campo de búsqueda');
    final respuestas = [
      for (var n = 1; n <= 100; n++) _l.busquedaTotal(n),
      _l.busquedaNoEntendimos,
      _l.busquedaSinResultados,
      _l.busquedaPedirCotizacion,
    ];
    await esperarA(
      tester,
      () => respuestas.any((t) => find.text(t).evaluate().isNotEmpty),
      'recibir resultados de la búsqueda',
    );
  });

  _paso(
    '04 cliente: asistente responde',
    (tester) async {
      await _como(tester, _Cuenta.cliente);
      await _abrir(tester, RM.asistente);
      await escribir(
        tester,
        campoMaterial(_l.asistenteEscribe),
        '$marca Gotea la llave de la cocina desde ayer',
        'el campo del asistente',
      );
      await tocar(tester, boton(_l.asistenteEnviar), 'enviar al asistente');
      await esperarA(
        tester,
        () =>
            find.text(_l.asistenteGeneradoPorIa).evaluate().isNotEmpty ||
            find.text(_l.asistenteDePlantilla).evaluate().isNotEmpty,
        'la respuesta del asistente',
      );
      _anotar(
        '04 origen de la respuesta',
        'DATO',
        find.text(_l.asistenteDePlantilla).evaluate().isEmpty
            ? 'IA'
            : 'plantilla (no la generó una IA)',
      );
    },
    falta: () => asistenteIaDeCompilacion ? null : 'ASISTENTE_IA está apagado',
  );

  // El técnico va antes que la solicitud: el reparto por oleadas (spec 028)
  // solo envía a quien ya está registrado y «Disponible hoy» al crearla.
  _paso('05 técnico: cierra la sesión del cliente y entra', (tester) async {
    await lanzar(tester);
    if (_conSesion(tester)) await _salir(tester);
    await _entrar(tester, _Cuenta.tecnico);
  });

  _paso('06 técnico: tiene perfil y está disponible hoy', (tester) async {
    await _como(tester, _Cuenta.tecnico);
    await _guardarDatos(tester, _nombreDeTecnico);
    final perfil = await _perfilDeTecnico(tester);
    if (perfil == null) {
      await _registrarTecnico(tester);
    } else {
      if (!perfil.oficios.contains(_oficio)) {
        fail('El técnico de prueba ya existe y no atiende plomería.');
      }
      _anotar('06 perfil de técnico', 'DATO', 'ya estaba registrado');
    }
    await _encenderDisponibleHoy(tester);
  });

  _paso(
    '07 cliente: crea una solicitud con foto por la subida real',
    (tester) async {
      await _como(tester, _Cuenta.cliente);
      await usarFotoDePrueba();
      final colonia = await _coloniaDePrueba(tester);
      if (maq.user.col != colonia) {
        await _guardarDatos(tester, maq.user.name);
      }
      await _pestana(tester, _l.tabActividad);
      maq.startReq();
      await _abrir(tester, RM.solicitar);
      await tocar(tester, opcion(cats[_oficio]!.plain), 'el oficio');
      await tocar(tester, boton('Siguiente'), 'Siguiente (oficio)');
      await escribir(
        tester,
        campo('¿Qué pasa y desde cuándo?'),
        _descripcion,
        'la descripción',
      );
      await tocar(tester, find.byType(AddPhoto), 'agregar una foto');
      await esperar(tester, find.byType(PhotoTile), 'ver la foto elegida');
      if (sugerenciaOficioDeCompilacion) {
        await _sugerencia(tester);
      } else {
        _anotar(
          '07 sugerencia de oficio',
          'OMITIDO',
          'SUGERENCIA_OFICIO está apagado',
        );
      }
      await tocar(tester, boton('Siguiente'), 'Siguiente (descripción)');
      final hora = DateTime.now().hour;
      await tocar(
        tester,
        opcion(slots[hora < 12 ? 0 : (hora < 16 ? 1 : 2)].$1),
        'el horario',
      );
      await esperarA(
        tester,
        () => find.text(_l.direccionesCargando).evaluate().isEmpty,
        'cargar las direcciones',
      );
      if (opcion(colonia).evaluate().isEmpty) {
        await tocar(
          tester,
          boton(_l.direccionesAgregar),
          'agregar una dirección',
        );
        await escribir(
          tester,
          campo(_l.direccionesCalle),
          'Calle Prueba Automatizada s/n',
          'calle y número',
        );
        await tocar(
          tester,
          boton(_l.direccionesGuardar),
          'guardar la dirección',
        );
      }
      await tocar(tester, opcion(colonia), 'elegir la dirección');
      await tocar(tester, boton('Enviar solicitud'), 'Enviar solicitud');
      Uri ubicacion() =>
          contenedor(tester)
              .read(appRouterProvider)
              .routerDelegate
              .currentConfiguration
              .uri;
      await esperarA(
        tester,
        () => ubicacion().path.startsWith('/m/enviada/'),
        'crear la solicitud (subida de la foto y POST /solicitudes)',
        max: const Duration(minutes: 2),
      );
      _solicitudId = ubicacion().pathSegments.last;
    },
    falta: () =>
        subidaDeFotosDeCompilacion ? null : 'SUBIDA_DE_FOTOS está apagado',
  );

  _paso('08 cliente: Actividad muestra la solicitud', (tester) async {
    await _como(tester, _Cuenta.cliente);
    await _cargarSolicitud(tester);
    await esperar(tester, find.text(_l.actividadEnCurso), '«En curso»');
    await _abrir(tester, RM.comparar(_solicitudId!));
    await esperar(
      tester,
      find.textContaining(_corrida),
      'ver la descripción en el detalle',
    );
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  _paso('09 técnico: ve la solicitud en Trabajo', (tester) async {
    await _como(tester, _Cuenta.tecnico);
    await _tarjetaDeSolicitud(tester);
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  _paso('10 chat: el técnico escribe al cliente', (tester) async {
    await _como(tester, _Cuenta.tecnico);
    final tarjeta = await _tarjetaDeSolicitud(tester);
    await tocar(
      tester,
      find.descendant(of: tarjeta, matching: boton(_l.conversacionChatear)),
      'Chatear',
    );
    await _enviarMensaje(tester, _mensajeDelTecnico);
    _hayMensajeDelTecnico = true;
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  _paso('11 técnico: envía una cotización', (tester) async {
    await _como(tester, _Cuenta.tecnico);
    final tarjeta = await _tarjetaDeSolicitud(tester);
    final perfil = await contenedor(tester)
        .read(miPerfilRepositoryProvider)
        .leer();
    _tecnico = perfil.nombre;
    await tocar(
      tester,
      find.descendant(
        of: tarjeta,
        matching: botonQue(
          (t) => t == _l.cotizarVer || t == _l.cotizarVerPropia,
        ),
      ),
      'Ver y cotizar',
    );
    await esperar(tester, campo(_l.cotizarPrecio), 'el formulario');
    final tipos = {
      for (final t in ['fijo', 'rango', 'visita']) _l.cotizarTipo(t),
    };
    // El primer día disponible es el pedido: hoy. La llegada solo se puede
    // confirmar el día de la cita.
    await tocar(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is ChoiceChip &&
            w.label is Text &&
            !tipos.contains((w.label as Text).data),
      ),
      'el día',
    );
    await escribir(tester, campo(_l.cotizarPrecio), '500', 'el precio');
    final ahora = DateTime.now();
    final pronto = ahora.add(const Duration(minutes: 30));
    final cita = pronto.day == ahora.day
        ? pronto
        : DateTime(ahora.year, ahora.month, ahora.day, 23, 55);
    String dos(int n) => n.toString().padLeft(2, '0');
    await escribir(
      tester,
      campo(_l.cotizarHora),
      '${dos(cita.hour)}:${dos(cita.minute)}',
      'la hora',
    );
    await tocar(tester, boton(_l.cotizarEnviar), 'Enviar cotización');
    await esperar(tester, find.text(_l.cotizarEnviada), 'enviar la cotización');
    _hayCotizacion = true;
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  _paso('12 cliente: compara y elige la cotización del técnico de prueba', (
    tester,
  ) async {
    await _como(tester, _Cuenta.cliente);
    await _cargarSolicitud(tester);
    await _abrir(tester, RM.comparar(_solicitudId!));
    // Solo el técnico de prueba: en dev puede haber cotizaciones de otros.
    await esperar(
      tester,
      find.text(_tecnico!),
      'ver la cotización del técnico de prueba',
    );
    final tarjeta = find
        .ancestor(of: find.text(_tecnico!), matching: find.byType(CardK))
        .first;
    final nombre = _tecnico!.split(' ').first;
    await tocar(
      tester,
      find.descendant(of: tarjeta, matching: boton('Elegir a $nombre')),
      'elegir su cotización',
    );
    await tocar(tester, boton('Sí, elegir a $nombre'), 'confirmar');
    await esperar(tester, find.text('Cita confirmada'), 'confirmar la cita');
    _elegida = true;
    await tocar(tester, boton('Listo'), 'Listo');
  }, falta: () => _hayCotizacion ? null : 'no hay cotización del técnico');

  _paso('13 cliente: ve el código de la visita', (tester) async {
    await _como(tester, _Cuenta.cliente);
    await _cargarSolicitud(tester);
    await esperarA(
      tester,
      () => maq.job(_solicitudId!)?.visitaId != null,
      'recibir la visita',
    );
    _visitaId = maq.job(_solicitudId!)!.visitaId;
    await _abrir(tester, RM.visita(_solicitudId!));
    await esperar(
      tester,
      find.text('Tu código para cuando llegue'),
      'mostrar el código',
    );
    final codigo = maq.job(_solicitudId!)!.code;
    if (!RegExp(r'^\d{4}$').hasMatch(codigo)) {
      fail('La visita no trae un código de 4 dígitos.');
    }
    _codigoDeVisita = codigo;
  }, falta: () => _elegida ? null : 'no se eligió cotización');

  _paso('14 chat: el cliente lee el mensaje y contesta', (tester) async {
    await _como(tester, _Cuenta.cliente);
    await _cargarSolicitud(tester);
    await tocar(
      tester,
      find.textContaining(_corrida),
      'el último mensaje en Actividad',
    );
    await esperar(
      tester,
      find.text(_mensajeDelTecnico),
      'leer el mensaje del técnico',
    );
    await _enviarMensaje(tester, _mensajeDelCliente);
  }, falta: () => _hayMensajeDelTecnico ? null : 'no hay mensaje del técnico');

  _paso('15 técnico: confirma la llegada con el código', (tester) async {
    await _como(tester, _Cuenta.tecnico);
    await _irATrabajo(tester);
    await _abrir(tester, RT.iniciar(_visitaId!));
    await escribir(
      tester,
      campo(_l.llegadaCodigo),
      _codigoDeVisita!,
      'el campo del código',
    );
    await tocar(tester, boton(_l.llegadaConfirmar), 'Ya llegué');
    await esperar(
      tester,
      find.textContaining(_l.llegadaConfirmada),
      'confirmar la llegada',
    );
    _llegadaConfirmada = true;
  }, falta: () => _codigoDeVisita == null ? 'no hay código de visita' : null);

  _paso(
    '16 técnico: termina el servicio con foto',
    (tester) async {
      await _como(tester, _Cuenta.tecnico);
      await usarFotoDePrueba();
      await _irATrabajo(tester);
      await _abrir(tester, RT.cerrar(_visitaId!));
      await tocar(tester, find.byType(AddPhoto), 'agregar la foto');
      await escribir(
        tester,
        campo(_l.visitaTerminarDescripcion),
        '$marca Se cambió el empaque de la llave.',
        'qué hiciste',
      );
      await tocar(tester, boton(_l.visitaTerminarBoton), 'Terminar servicio');
      await esperarA(
        tester,
        () => find.byType(TerminarServicioReal).evaluate().isEmpty,
        'terminar el servicio',
        max: const Duration(minutes: 2),
      );
      _terminada = true;
    },
    falta: () => !_llegadaConfirmada
        ? 'no se confirmó la llegada'
        : subidaDeFotosDeCompilacion
        ? null
        : 'SUBIDA_DE_FOTOS está apagado',
  );

  _paso('17 cliente: califica el servicio', (tester) async {
    await _como(tester, _Cuenta.cliente);
    await _cargarSolicitud(tester);
    await _abrir(tester, RM.calificar(_solicitudId!));
    await tocar(
      tester,
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == _l.opinionesEstrellaBoton(5),
      ),
      'cinco estrellas',
    );
    await escribir(
      tester,
      campo(_l.opinionesComentario),
      '$marca Opinión de prueba.',
      'el comentario',
    );
    await tocar(tester, boton(_l.opinionesPublicar), 'Publicar opinión');
    await esperarA(
      tester,
      () => find.byType(CalificarReal).evaluate().isEmpty,
      'publicar la opinión',
    );
  }, falta: () => _terminada ? null : 'no se terminó el servicio');

  _paso('18 limpieza: cancela lo que quedó abierto', (tester) async {
    await _como(tester, _Cuenta.cliente);
    await _cargarSolicitud(tester);
    final job = maq.job(_solicitudId!)!;
    final estado = job.estadoServidor;
    if (estado == act.EstadoSolicitud.enviada ||
        estado == act.EstadoSolicitud.cotizando) {
      await _abrir(tester, RM.comparar(job.id));
      await tocar(
        tester,
        find.widgetWithText(TextButton, _l.solicitudCancelar),
        'Cancelar solicitud',
      );
      await tocar(
        tester,
        find.widgetWithText(FilledButton, _l.solicitudCancelarConfirmar),
        'confirmar la cancelación',
      );
      await esperar(
        tester,
        find.text(_l.solicitudCanceladaDetalle),
        'cancelar la solicitud',
      );
      _anotar('18 limpieza', 'DATO', 'solicitud cancelada');
    } else if (estado == act.EstadoSolicitud.citaConfirmada &&
        job.visitaId != null &&
        !_llegadaConfirmada) {
      await contenedor(tester)
          .read(accionesVisitaRepositoryProvider)
          .cancelar(job.visitaId!, _l.visitaMotivoOtro);
      _anotar('18 limpieza', 'DATO', 'visita cancelada');
    } else if (estado == act.EstadoSolicitud.citaConfirmada) {
      _anotar(
        '18 limpieza',
        'DATO',
        'quedó una visita en curso: ya no se puede cancelar desde la app',
      );
    } else {
      _anotar('18 limpieza', 'DATO', 'no quedó nada abierto que cancelar');
    }
    await _salir(tester);
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);
}

/// Pide la sugerencia de oficio con la foto (spec 051). Su falla se anota
/// aparte y no detiene la creación de la solicitud.
Future<void> _sugerencia(WidgetTester tester) async {
  const nombre = '07 sugerencia de oficio';
  try {
    await tocar(
      tester,
      boton(_l.sugerenciaOficioBoton),
      'Sugerir oficio con mi foto',
    );
    await tocar(
      tester,
      find.widgetWithText(FilledButton, _l.sugerenciaOficioEnviar),
      'aceptar el envío de la foto',
    );
    final respuestas = {
      _l.sugerenciaOficioRotuloAzure: 'respondió Azure',
      _l.sugerenciaOficioRotuloReglas: 'coincidencia por palabras',
      _l.sugerenciaOficioSinSugerencia: 'sin sugerencia',
    };
    String? vista() => respuestas.keys
        .where((t) => find.text(t).evaluate().isNotEmpty)
        .firstOrNull;
    await esperarA(tester, () => vista() != null, 'recibir la sugerencia');
    _anotar(nombre, 'OK', respuestas[vista()]!);
  } on TestFailure catch (falla) {
    _anotar(nombre, 'FALLO', falla.message ?? '');
  }
}

/// El perfil de técnico de la cuenta según el servidor, o `null` si no tiene.
Future<MiPerfilTecnico?> _perfilDeTecnico(WidgetTester tester) async {
  try {
    return await contenedor(tester).read(miPerfilRepositoryProvider).leer();
  } on NoEncontradoFailure {
    return null;
  }
}

Future<void> _registrarTecnico(WidgetTester tester) async {
  await tocar(
    tester,
    renglon('Ofrece tus servicios en Knock'),
    'Ofrece tus servicios',
  );
  await escribir(
    tester,
    campo('Tu nombre completo'),
    _nombreDeTecnico,
    'el nombre del técnico',
  );
  await tocar(tester, opcion(cats[_oficio]!.name), 'el oficio');
  await tocar(tester, chip('12 km'), 'el radio');
  await tocar(
    tester,
    opcion('Acepto los Términos y el Aviso de privacidad de Knock.'),
    'aceptar los términos',
  );
  await tocar(tester, boton('Continuar'), 'crear la cuenta de técnico');
  await esperar(
    tester,
    find.textContaining('Cuenta creada'),
    'registrar al técnico',
  );
  await tocar(tester, boton('Ver solicitudes cercanas'), 'ver solicitudes');
}

/// La pestaña Trabajo, cuando la app ya sabe que la cuenta es de técnico (sin
/// eso, la ruta regresa a Inicio y no se pide nada).
Future<void> _irATrabajo(WidgetTester tester) async {
  await esperarA(
    tester,
    () => contenedor(tester).read(esTecnicoProvider),
    'tener la pestaña Trabajo',
  );
  await _ir(tester, Rutas.trabajo);
}

Future<void> _encenderDisponibleHoy(WidgetTester tester) async {
  await _irATrabajo(tester);
  final interruptor = find.widgetWithText(
    SwitchListTile,
    _l.trabajoDisponibleHoy,
  );
  await esperar(tester, interruptor, '«Disponible hoy» en Trabajo');
  bool encendido() => tester.widget<SwitchListTile>(interruptor).value;
  if (!encendido()) {
    await tocar(tester, interruptor, 'encender «Disponible hoy»');
    await esperarA(tester, encendido, 'quedar disponible hoy');
  }
}

/// La tarjeta de la solicitud de esta corrida en «Solicitudes nuevas», pasando
/// de página si hace falta.
Future<Finder> _tarjetaDeSolicitud(WidgetTester tester) async {
  await _irATrabajo(tester);
  await esperarA(
    tester,
    () => find.text(_l.cotizarCargando).evaluate().isEmpty,
    'cargar las solicitudes del técnico',
  );
  await pausa(tester, const Duration(seconds: 3));
  final texto = find.text(_descripcion);
  final masPaginas = boton(_l.bloqueosVerMas);
  for (var i = 0; i < 5 && texto.evaluate().isEmpty; i++) {
    if (masPaginas.evaluate().isEmpty) break;
    await tocar(tester, masPaginas, 'cargar más solicitudes');
    await pausa(tester, const Duration(seconds: 3));
  }
  await esperar(
    tester,
    texto,
    'ver la solicitud (revisa que el técnico atienda plomería en la misma '
    'colonia y estuviera disponible hoy al crearla)',
  );
  await tester.ensureVisible(texto.first);
  await pausa(tester);
  return find.ancestor(of: texto, matching: find.byType(CardK)).first;
}

/// Escribe y envía en la conversación abierta, y espera a que el servidor la
/// acepte.
Future<void> _enviarMensaje(WidgetTester tester, String mensaje) async {
  await escribir(
    tester,
    campoMaterial(_l.chatEnvioCampo),
    mensaje,
    'el campo del chat',
  );
  await tocar(tester, find.byTooltip(_l.chatEnvioEnviar), 'Enviar el mensaje');
  await esperarA(
    tester,
    () =>
        find.text(_l.chatEnvioPendiente).evaluate().isEmpty &&
        find.text(_l.chatEnvioFallido).evaluate().isEmpty &&
        find.text(mensaje).evaluate().isNotEmpty,
    'enviar el mensaje',
  );
}
