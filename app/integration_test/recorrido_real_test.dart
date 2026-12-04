import 'package:app/core/config/asistente_ia.dart';
import 'package:app/core/config/exportacion_de_datos.dart';
import 'package:app/core/errores/failure.dart';
import 'package:app/core/config/subida_de_fotos.dart';
import 'package:app/core/config/sugerencia_oficio.dart';
import 'package:app/core/router/app_router.dart';
import 'package:app/core/router/rutas.dart';
import 'package:app/core/sesion/es_tecnico_provider.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/actividad/actividad.dart' as act;
import 'package:app/features/actividad/actividad_providers.dart'
    show actividadRepositoryProvider;
import 'package:app/features/bandeja_avisos/bandeja_avisos.dart';
import 'package:app/features/cuenta/cuenta.dart';
import 'package:app/features/explorar/explorar.dart';
import 'package:app/features/inicio/inicio_providers.dart';
import 'package:app/features/maqueta/avisos_reales.dart' show textoDeTipo;
import 'package:app/features/maqueta/campo_buscar.dart';
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/datos_reales.dart';
import 'package:app/features/maqueta/estado.dart' show maq;
import 'package:app/features/maqueta/nav.dart';
import 'package:app/features/maqueta/opiniones_reales.dart';
import 'package:app/features/maqueta/rutas_tecnico.dart';
import 'package:app/features/maqueta/terminar_servicio_real.dart';
import 'package:app/features/reportes/reportes.dart';
import 'package:app/features/maqueta/ui.dart';
import 'package:app/features/tecnico/tecnico.dart';
import 'package:app/features/visita/visita.dart';
import 'package:app/l10n/generado/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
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
///
/// Los pasos 19 a 24 prueban avisos, consentimientos, exportación, texto de IA,
/// recordatorio y «Dejar de ser técnico». Los pasos 25 a 28 registran, programan
/// y eliminan una cuenta desechable con un tercer número de prueba
/// (`E2E_NUEVO_NUMERO` y `E2E_NUEVO_CODIGO`); sin él se omiten con su motivo.
///
/// El dispositivo debe estar en la zona horaria de la ciudad piloto
/// (America/Mexico_City): la hora de las citas se captura como hora local y el
/// servidor la interpreta en esa zona. En un emulador:
/// `emulator -avd <nombre> -timezone America/Mexico_City`.
const _config = ConfigRecorrido.deCompilacion;

enum _Cuenta { cliente, tecnico, nuevo }

const _nombresDeCliente = [
  'Cliente Prueba Automatizada',
  'Cliente Prueba Automatica',
];
const _nombreDeTecnico = 'Tecnico Prueba Automatizada';
const _nombreDesechable = 'Cliente Prueba Desechable';
const _oficio = 'plo';

final _l = lookupAppLocalizations(const Locale('es'));
final _corrida = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
final _descripcion = '$marca Fuga de agua bajo el fregadero. Ref $_corrida';
final _mensajeDelTecnico = '$marca Hola, puedo revisarlo hoy. $_corrida';
final _mensajeDelCliente = '$marca Perfecto, te espero. $_corrida';
final _trabajoHecho = '$marca Se cambió el empaque de la llave. $_corrida';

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
bool _nuevaRegistrada = false;
bool _nuevaEliminada = false;

final _resultados = <String>[];

void _anotar(String paso, String estado, [String detalle = '']) {
  final linea = 'E2E [$estado] $paso${detalle.isEmpty ? '' : ' — $detalle'}';
  _resultados.add(_config.ocultar(linea));
  debugPrint(_resultados.last);
}

/// Un paso que descubre durante su ejecución que no puede probarse (no que
/// falló): se anota OMITIDO con el motivo.
final class _Omitir implements Exception {
  const _Omitir(this.motivo);
  final String motivo;
}

/// Un paso independiente: abre la app por su cuenta, anota su resultado y se
/// omite (sin fallar) si falta lo que otro paso debía dejar.
void _paso(
  String nombre,
  Future<void> Function(WidgetTester tester) cuerpo, {
  String? Function()? falta,
  Duration limite = const Duration(minutes: 6),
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
    } on _Omitir catch (omitido) {
      _anotar(nombre, 'OMITIDO', omitido.motivo);
      markTestSkipped(omitido.motivo);
    } on Object catch (error) {
      final texto = _config.ocultar('$error');
      _anotar(nombre, 'FALLO', texto.split('\n').take(4).join(' '));
      // Sin la traza original: podría llevar datos de la entrada.
      fail(texto);
    }
  }, timeout: Timeout(limite));
}

/// Una verificación dentro de otro paso: su falla se anota aparte y no detiene
/// al paso que la contiene. [omitir] es el motivo si no puede correr.
Future<void> _subpaso(
  String nombre,
  Future<String> Function() cuerpo, {
  String? omitir,
}) async {
  if (omitir != null) return _anotar(nombre, 'OMITIDO', omitir);
  try {
    _anotar(nombre, 'OK', await cuerpo());
  } on TestFailure catch (falla) {
    _anotar(nombre, 'FALLO', falla.message ?? '');
  }
}

// ------------------------------------------------------------ ayudas

/// La ruta de la pantalla que se ve arriba. Con `push`, go_router no cambia
/// el `uri` de la configuración (sigue el de la base): se lee la última ruta.
Uri _ruta(WidgetTester tester) {
  final rutas = contenedor(tester)
      .read(appRouterProvider)
      .routerDelegate
      .currentConfiguration;
  final arriba = rutas.lastOrNull;
  return arriba == null ? rutas.uri : Uri(path: arriba.matchedLocation);
}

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

/// Los datos de prueba de [cuenta] y el nombre con que se da de alta.
(String numero, String codigo, String nombre) _datosDe(_Cuenta cuenta) =>
    switch (cuenta) {
      _Cuenta.cliente => (
        _config.clienteNumero,
        _config.clienteCodigo,
        _nombresDeCliente.first,
      ),
      _Cuenta.tecnico => (
        _config.tecnicoNumero,
        _config.tecnicoCodigo,
        _nombreDeTecnico,
      ),
      _Cuenta.nuevo => (
        _config.nuevoNumero,
        _config.nuevoCodigo,
        _nombreDesechable,
      ),
    };

/// De la previa hasta tocar «Entrar» con el código, sin esperar la sesión.
Future<void> _pedirEntrada(WidgetTester tester, _Cuenta cuenta) async {
  final (numero, codigo, _) = _datosDe(cuenta);
  await tocar(tester, find.text('Entrar'), 'Entrar en la previa');
  await escribir(
    tester,
    campo('Tu número de celular'),
    numero,
    'el campo del celular',
  );
  await tocar(tester, boton('Enviarme el código'), 'Enviarme el código');
  await esperar(tester, find.text('Escribe el código'), 'el paso del código');
  await escribir(
    tester,
    campo('Código de 6 números'),
    codigo,
    'el campo del código',
  );
  await tocar(tester, boton('Entrar').last, 'Entrar');
}

/// Entrada por la interfaz con un número de prueba. Si la cuenta es nueva,
/// completa nombre, zona y foto; la cuenta desechable debe llegar sin datos.
Future<void> _entrar(WidgetTester tester, _Cuenta cuenta) async {
  await _pedirEntrada(tester, cuenta);
  await esperarA(tester, () => _conSesion(tester), 'iniciar la sesión');
  await esperarA(
    tester,
    () =>
        perfilCargado(contenedor(tester).read(perfilControllerProvider)) !=
        null,
    'cargar el perfil (GET /me)',
  );
  await pausa(tester, const Duration(seconds: 2));
  final nueva = find.text('¿Cómo te llamas?').evaluate().isNotEmpty;
  if (cuenta == _Cuenta.nuevo && !nueva) {
    fail(
      'El número de la cuenta desechable ya tenía cuenta: el alta debía '
      'empezar sin datos (usa otro número en E2E_NUEVO_NUMERO).',
    );
  }
  if (nueva) {
    await _completarCuentaNueva(
      tester,
      _datosDe(cuenta).$3,
      vacia: cuenta == _Cuenta.nuevo,
    );
  }
  await _ir(tester, Rutas.inicio);
  await esperar(tester, find.byType(NavigationBar), 'la barra de pestañas');
  _cuenta = cuenta;
}

/// Falla si el campo trae algo escrito antes de que la persona lo toque.
void _sinPrecargar(WidgetTester tester, Finder campo, String que) => expect(
  tester.widget<TextField>(campo).controller?.text ?? '',
  isEmpty,
  reason: 'El alta nueva trae precargado $que.',
);

Future<void> _completarCuentaNueva(
  WidgetTester tester,
  String nombre, {
  bool vacia = false,
}) async {
  await esperar(tester, campo('Tu nombre'), 'el campo del nombre');
  if (vacia) _sinPrecargar(tester, campo('Tu nombre'), 'el nombre');
  await escribir(tester, campo('Tu nombre'), nombre, 'tu nombre');
  await tocar(tester, boton('Continuar'), 'Continuar con el nombre');
  await tocar(
    tester,
    boton('O escribir mi código postal'),
    'escribir el código postal',
  );
  if (vacia) _sinPrecargar(tester, campo('Tu código postal'), 'el código');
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
  // En el teléfono, `enterText` cambia el texto solo del lado de Flutter: el
  // teclado de Android conserva el nombre anterior y, al marcar la palabra
  // para sus sugerencias, lo devuelve y borra lo escrito. Esta hoja se llena
  // con el teclado de prueba, que no tiene un texto propio.
  tester.testTextInput.register();
  try {
    await _llenarDatos(tester, nombre, colonia);
  } finally {
    tester.testTextInput.unregister();
  }
}

Future<void> _llenarDatos(
  WidgetTester tester,
  String nombre,
  String colonia,
) async {
  await _ir(tester, Rutas.cuenta);
  await tocar(tester, renglon('Mis datos'), 'Mis datos');
  await escribir(tester, campo('Nombre'), nombre, 'el nombre');
  // «Guardar cambios» envía el nombre de la última vez que se dibujó la hoja.
  await esperarA(
    tester,
    () => tester
        .widgetList<ColoniaYGuardarReal>(find.byType(ColoniaYGuardarReal))
        .any((hoja) => hoja.nombre == nombre),
    'tomar el nombre nuevo en «Mis datos» (la app debe estar a la vista)',
  );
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

/// La solicitud [id] (la de esta corrida si no se dice), ya traída por la
/// lista del servidor.
Future<void> _cargarSolicitud(WidgetTester tester, [String? id]) async {
  final buscada = id ?? _solicitudId!;
  await _pestana(tester, _l.tabActividad);
  await esperarA(
    tester,
    () => maq.job(buscada) != null,
    'ver la solicitud en la lista del servidor',
  );
}

/// Con la sesión del cliente, pide por la interfaz una plomería para hoy con
/// foto, a la dirección de la colonia de prueba, y devuelve su id.
Future<String> _crearSolicitud(
  WidgetTester tester,
  String descripcion, {
  bool conSugerencia = false,
}) async {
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
    descripcion,
    'la descripción',
  );
  await tocar(tester, find.byType(AddPhoto), 'agregar una foto');
  await esperar(tester, find.byType(PhotoTile), 'ver la foto elegida');
  // Solo el paso 07 prueba la sugerencia de oficio.
  if (conSugerencia && sugerenciaOficioDeCompilacion) {
    await _sugerencia(tester);
  } else if (conSugerencia) {
    _anotar(
      '07 sugerencia de oficio',
      'OMITIDO',
      'SUGERENCIA_OFICIO está apagado',
    );
  }
  await tocar(tester, boton('Siguiente'), 'Siguiente (descripción)');
  // El día propuesto es mañana; la llegada (paso 15) solo se confirma desde
  // las 00:00 del día de la cita (spec 022, R-05), así que se pide para hoy.
  await tocar(
    tester,
    find.descendant(of: find.byType(InkWell), matching: find.text('Hoy')),
    'el día (hoy)',
  );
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
    await tocar(tester, boton(_l.direccionesAgregar), 'agregar una dirección');
    await escribir(
      tester,
      campo(_l.direccionesCalle),
      'Calle Prueba Automatizada s/n',
      'calle y número',
    );
    await tocar(tester, boton(_l.direccionesGuardar), 'guardar la dirección');
  }
  await tocar(tester, opcion(colonia), 'elegir la dirección');
  await tocar(tester, boton('Enviar solicitud'), 'Enviar solicitud');
  await esperarA(
    tester,
    () => _ruta(tester).path.startsWith('/m/enviada/'),
    'crear la solicitud (subida de la foto y POST /solicitudes)',
    max: const Duration(minutes: 2),
  );
  return _ruta(tester).pathSegments.last;
}

/// Con la sesión del técnico, cotiza 500 a precio fijo la solicitud de
/// [descripcion] para el día y la hora de [cita], hoy o mañana.
Future<void> _cotizar(
  WidgetTester tester,
  String descripcion,
  DateTime cita,
) async {
  final tarjeta = await _tarjetaDeSolicitud(tester, descripcion);
  final perfil = await contenedor(tester)
      .read(miPerfilRepositoryProvider)
      .leer();
  _tecnico = perfil.nombre;
  await tocar(
    tester,
    find.descendant(
      of: tarjeta,
      matching: botonQue((t) => t == _l.cotizarVer || t == _l.cotizarVerPropia),
    ),
    'Ver y cotizar',
  );
  await esperar(tester, campo(_l.cotizarPrecio), 'el formulario');
  // La solicitud es de hoy y el formulario ofrece desde hoy, en orden: la
  // posición del día son los días que faltan para la cita.
  final ahora = DateTime.now();
  final dias = DateTime.utc(
    cita.year,
    cita.month,
    cita.day,
  ).difference(DateTime.utc(ahora.year, ahora.month, ahora.day)).inDays;
  final tipos = {
    for (final t in ['fijo', 'rango', 'visita']) _l.cotizarTipo(t),
  };
  await tocar(
    tester,
    find
        .byWidgetPredicate(
          (w) =>
              w is ChoiceChip &&
              w.label is Text &&
              !tipos.contains((w.label as Text).data),
        )
        .at(dias),
    'el día',
  );
  await escribir(tester, campo(_l.cotizarPrecio), '500', 'el precio');
  String dos(int n) => n.toString().padLeft(2, '0');
  await escribir(
    tester,
    campo(_l.cotizarHora),
    '${dos(cita.hour)}:${dos(cita.minute)}',
    'la hora',
  );
  await tocar(tester, boton(_l.cotizarEnviar), 'Enviar cotización');
  await esperar(tester, find.text(_l.cotizarEnviada), 'enviar la cotización');
}

/// Con la sesión del cliente, elige la cotización del técnico de prueba en la
/// solicitud [id] y confirma la cita.
Future<void> _elegir(WidgetTester tester, String id) async {
  await _cargarSolicitud(tester, id);
  await _abrir(tester, RM.comparar(id));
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
  await tocar(tester, boton('Listo'), 'Listo');
}

/// La hora de una cita cuyo recordatorio de 1 h (spec 050, REC-01) sale unos
/// 4 minutos después de [desde]: le da tiempo al cliente de elegirla antes de
/// que pase (si ya pasó al elegir, el servidor no lo programa).
DateTime _citaDelRecordatorio(DateTime desde) {
  final cita = desde.add(const Duration(minutes: 64));
  return DateTime(cita.year, cita.month, cita.day, cita.hour, cita.minute + 1);
}

/// Paso 23 con la solicitud [id] ya creada: el técnico la cotiza con
/// la cita poco más de 1 h adelante, el cliente la elige y espera en su
/// bandeja el recordatorio de 1 h de esa visita, que abre la visita.
Future<void> _recordatorioDeVisita(
  WidgetTester tester,
  String id,
  String descripcion,
) async {
  await _como(tester, _Cuenta.tecnico);
  await _tarjetaDeSolicitud(tester, descripcion);
  final cita = _citaDelRecordatorio(DateTime.now());
  await _cotizar(tester, descripcion, cita);
  await _como(tester, _Cuenta.cliente);
  await _elegir(tester, id);
  await esperarA(
    tester,
    () => maq.job(id)?.visitaId != null,
    'recibir la visita del recordatorio',
  );
  final visitaId = maq.job(id)!.visitaId!;
  _anotar('23 cita de prueba', 'DATO', 'poco más de 1 h adelante');
  await _abrir(tester, RM.avisos);
  AvisoEnBandeja? recordatorio() =>
      contenedor(tester)
          .read(bandejaAvisosControllerProvider)
          .value
          ?.items
          .where((a) => a.titulo == 'Recordatorio de visita')
          .where((a) => a.visitaId == visitaId)
          .firstOrNull;
  // El planificador corre cada pocos segundos: se da un margen de 3 minutos
  // después de la hora del recordatorio.
  final fin = cita.subtract(const Duration(minutes: 57));
  while (recordatorio() == null) {
    if (DateTime.now().isAfter(fin)) {
      fail(
        'El recordatorio de 1 h de la visita no llegó a la bandeja 3 minutos '
        'después de su hora.',
      );
    }
    await pausa(tester, const Duration(seconds: 15));
    contenedor(tester).invalidate(bandejaAvisosControllerProvider);
    await pausa(tester, const Duration(seconds: 2));
  }
  await tocar(tester, find.text(recordatorio()!.texto), 'el recordatorio');
  await esperarA(
    tester,
    () => _ruta(tester).path == Rutas.visita(visitaId),
    'abrir la visita desde el recordatorio',
  );
  _anotar('23 recordatorio', 'DATO', 'llegó a la bandeja y abrió la visita');
  // La limpieza parte de las pestañas, no de la pantalla de la visita.
  await _ir(tester, Rutas.inicio);
}

/// Con la sesión del cliente, cancela por la app lo que siga abierto de la
/// solicitud [id] y dice qué hizo. Con la llegada confirmada ([enCurso]) la
/// visita ya no se puede cancelar.
Future<String> _cancelarLoAbierto(
  WidgetTester tester,
  String id, {
  bool enCurso = false,
}) async {
  await _cargarSolicitud(tester, id);
  final job = maq.job(id)!;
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
    return 'solicitud cancelada';
  }
  if (estado == act.EstadoSolicitud.citaConfirmada &&
      job.visitaId != null &&
      !enCurso) {
    await contenedor(tester)
        .read(accionesVisitaRepositoryProvider)
        .cancelar(job.visitaId!, _l.visitaMotivoOtro);
    return 'visita cancelada';
  }
  if (estado == act.EstadoSolicitud.citaConfirmada) {
    return 'quedó una visita en curso: ya no se puede cancelar desde la app';
  }
  return 'no quedó nada abierto que cancelar';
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
      await _preguntarAlAsistente(tester);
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
      _solicitudId = await _crearSolicitud(
        tester,
        _descripcion,
        conSugerencia: true,
      );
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
    await _subpaso('10 técnico, borrador de IA al cotizar', () async {
      await tocar(
        tester,
        find.widgetWithText(ActionChip, _l.asistenteBorradorTitulo),
        'Borrador de cotización del chat',
      );
      await tocar(tester, boton(_l.usoIrACotizar), 'Ir a cotizar');
      await tocar(tester, boton(_l.usoBorrador), 'Usar borrador');
      await esperar(tester, find.text(_l.usoBorradorListo), 'el borrador');
      return 'precio en el formulario y el resto aparte, sin enviar';
    }, omitir: asistenteIaDeCompilacion ? null : 'ASISTENTE_IA está apagado');
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  _paso('11 técnico: envía una cotización', (tester) async {
    await _como(tester, _Cuenta.tecnico);
    final ahora = DateTime.now();
    final pronto = ahora.add(const Duration(minutes: 30));
    await _cotizar(
      tester,
      _descripcion,
      pronto.day == ahora.day
          ? pronto
          : DateTime(ahora.year, ahora.month, ahora.day, 23, 55),
    );
    _hayCotizacion = true;
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  _paso('12 cliente: compara y elige la cotización del técnico de prueba', (
    tester,
  ) async {
    await _como(tester, _Cuenta.cliente);
    await _elegir(tester, _solicitudId!);
    _elegida = true;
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
    await _subpaso('14 cliente, respuesta sugerida por IA', () async {
      await tocar(
        tester,
        find.widgetWithText(ActionChip, _l.usoSugerir),
        'Sugerir respuesta',
      );
      await tocar(tester, boton(_l.usoEnMensaje), 'Usar en el mensaje');
      final texto = tester.widget<TextField>(campoMaterial(_l.chatEnvioCampo));
      expect(texto.controller?.text.trim(), isNotEmpty);
      return 'texto en el campo del mensaje, sin enviar';
    }, omitir: asistenteIaDeCompilacion ? null : 'ASISTENTE_IA está apagado');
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
      await _terminarConFoto(tester, _visitaId!);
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

  _paso(
    '17b fotos: el cliente autoriza, se publican y al retirar desaparecen',
    (tester) async {
      await _como(tester, _Cuenta.cliente);
      await _publicarYRetirarFotos(tester);
    },
    falta: () => _terminada ? null : 'no se terminó el servicio',
    limite: const Duration(minutes: 12),
  );

  _paso('18 limpieza: cancela lo que quedó abierto', (tester) async {
    await _como(tester, _Cuenta.cliente);
    _anotar(
      '18 limpieza',
      'DATO',
      await _cancelarLoAbierto(
        tester,
        _solicitudId!,
        enCurso: _llegadaConfirmada,
      ),
    );
    await _salir(tester);
  }, falta: () => _solicitudId == null ? 'no se creó la solicitud' : null);

  // ---- Cuenta, avisos y datos personales (specs 034, 012, 029, 042 y 036).

  _paso('19 cliente: apaga y vuelve a encender un aviso por categoría', (
    tester,
  ) async {
    await _como(tester, _Cuenta.cliente);
    final repo = contenedor(tester).read(bandejaAvisosRepositoryProvider);
    Future<List<PreferenciaDeAviso>> delServidor() => repo.preferencias();
    final tipo = (await delServidor())
        .where((p) => p.apagable)
        .firstOrNull
        ?.tipo;
    if (tipo == null) {
      fail('El servidor no ofrece avisos que se puedan apagar.');
    }
    final titulo = textoDeTipo(_l, tipo).titulo;
    await _abrir(tester, RM.avisosConfig);
    await _probarInterruptor(
      tester,
      'el aviso «$titulo»',
      find.descendant(
        of: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == titulo,
        ),
        matching: find.byType(Sw),
      ),
      local: () =>
          contenedor(tester)
              .read(preferenciasDeAvisosControllerProvider)
              .value
              ?.where((p) => p.tipo == tipo)
              .firstOrNull
              ?.activo,
      servidor: () async =>
          (await delServidor()).firstWhere((p) => p.tipo == tipo).activo,
    );
  });

  _paso('20 cliente: cambia el consentimiento de promociones y se conserva', (
    tester,
  ) async {
    await _como(tester, _Cuenta.cliente);
    const tipo = 'promociones';
    final repo = contenedor(tester).read(privacidadRepositoryProvider);
    Future<Consentimiento?> delServidor() async =>
        (await repo.consentimientos())
            .where((c) => c.tipo == tipo && !c.obligatorio)
            .firstOrNull;
    if (await delServidor() == null) {
      fail('El servidor no ofrece el consentimiento opcional de $tipo.');
    }
    await _abrir(tester, RM.privacidad);
    await _probarInterruptor(
      tester,
      'el consentimiento de $tipo',
      find.text(_l.cuentaConsentimientoPromociones),
      local: () =>
          contenedor(tester)
              .read(consentimientosControllerProvider)
              .value
              ?.where((c) => c.tipo == tipo)
              .firstOrNull
              ?.vigente,
      servidor: () async => (await delServidor())!.vigente,
    );
  });

  _paso(
    '21 cliente: pide la exportación de sus datos',
    (tester) async {
      await _como(tester, _Cuenta.cliente);
      await _abrir(tester, RM.privacidad);
      Exportacion? ultima() =>
          contenedor(tester).read(exportacionControllerProvider).value;
      await esperarA(
        tester,
        () => find.text(_l.cuentaDescargarCargando).evaluate().isEmpty,
        'consultar la última exportación',
      );
      if (boton(_l.cuentaDescargarPedir).evaluate().isNotEmpty) {
        await tocar(tester, boton(_l.cuentaDescargarPedir), 'Pedir mi archivo');
      } else {
        _anotar('21 exportación', 'DATO', 'ya había una en curso o lista');
      }
      await esperarA(
        tester,
        () => switch (ultima()?.estado) {
          EstadoExportacion.enPreparacion || EstadoExportacion.lista => true,
          _ => false,
        },
        'ver la exportación en preparación o lista',
      );
    },
    falta: () => exportacionDeDatosDeCompilacion
        ? null
        : 'EXPORTACION_DE_DATOS está apagado',
  );

  _paso(
    '22 cliente: usa el texto del asistente en su solicitud',
    (tester) async {
      await _como(tester, _Cuenta.cliente);
      await _preguntarAlAsistente(tester);
      await tocar(tester, boton(_l.usoEnSolicitud), 'Usar en mi solicitud');
      await pausa(tester);
      if (find.text(_l.usoYaHayTexto).evaluate().isNotEmpty) {
        await tocar(tester, boton(_l.usoReemplazar), 'Reemplazar');
      }
      await esperarA(
        tester,
        () => (maq.req?.desc ?? '').trim().isNotEmpty,
        'poner el texto sugerido en la descripción',
      );
      await esperarA(
        tester,
        () => _ruta(tester).path == RM.solicitar,
        'abrir «Pedir cotización» con el texto, sin enviarla',
      );
    },
    falta: () => asistenteIaDeCompilacion ? null : 'ASISTENTE_IA está apagado',
  );

  // Spec 050, REC-01: el servidor recuerda la visita 24 h y 1 h antes. La del
  // recorrido ya empezó en el paso 15, así que este paso arma la suya por la
  // app: una solicitud de hoy cuya cita queda poco más de 1 h adelante, para
  // que el aviso de 1 h salga durante la espera. Al final la cancela.
  _paso(
    '23 cliente: la bandeja abre el recordatorio de su visita',
    (tester) async {
      final descripcion = '$marca Gotea la regadera. Ref $_corrida-r';
      await _como(tester, _Cuenta.cliente);
      final id = await _crearSolicitud(tester, descripcion);
      try {
        await _recordatorioDeVisita(tester, id, descripcion);
      } finally {
        await _como(tester, _Cuenta.cliente);
        _anotar('23 limpieza', 'DATO', await _cancelarLoAbierto(tester, id));
      }
    },
    falta: () =>
        subidaDeFotosDeCompilacion ? null : 'SUBIDA_DE_FOTOS está apagado',
    limite: const Duration(minutes: 14),
  );

  _paso(
    '23b visita bloqueada: tres códigos mal avisan al cliente y abren un reporte',
    (tester) async {
      final descripcion = '$marca No cierra la llave. Ref $_corrida-b';
      await _como(tester, _Cuenta.cliente);
      final id = await _crearSolicitud(tester, descripcion);
      try {
        await _visitaBloqueada(tester, id, descripcion);
      } finally {
        await _ir(tester, Rutas.inicio);
      }
    },
    falta: () =>
        subidaDeFotosDeCompilacion ? null : 'SUBIDA_DE_FOTOS está apagado',
    limite: const Duration(minutes: 14),
  );

  _paso(
    '24 técnico: deja de ser técnico y conserva su cuenta de cliente',
    (tester) async {
      await _cancelarCitasDePrueba(tester);
      await _como(tester, _Cuenta.tecnico);
      await _irATrabajo(tester);
      await _ir(tester, Rutas.cuenta);
      await tocar(
        tester,
        renglon(_l.tecnicoDejarTitulo),
        'Dejar de ser técnico',
      );
      await escribir(
        tester,
        campo(_l.tecnicoDejarEscribe),
        EliminacionRepository.confirmacion,
        'la confirmación escrita',
      );
      await tocar(tester, boton(_l.tecnicoDejarBoton), 'confirmar');
      await esperarA(
        tester,
        () => !contenedor(tester).read(esTecnicoProvider),
        'volver a la vista de cliente',
      );
      expect(
        _conSesion(tester),
        isTrue,
        reason: 'La sesión debe seguir abierta.',
      );
      expect(await _perfilDeTecnico(tester), isNull);
      expect(enLaBarra(_l.tabTrabajo), findsNothing);
    },
    falta: () => _llegadaConfirmada && !_terminada
        ? 'quedó una visita en curso: el servidor no deja dejar de ser técnico'
        : null,
  );

  // La cuenta desechable usa un tercer número y se elimina al final.
  final sinNumero = _config.hayNumeroNuevo
      ? null
      : 'no hay número de prueba libre: faltan E2E_NUEVO_NUMERO y '
            'E2E_NUEVO_CODIGO en la configuración';

  _paso('25 cliente nuevo: se registra sin datos precargados', (tester) async {
    await _como(tester, _Cuenta.nuevo);
    expect(maq.user.name, _nombreDesechable);
    final perfil = await contenedor(tester)
        .read(perfilRepositoryProvider)
        .obtener();
    expect(perfil.nombre, _nombreDesechable);
    _nuevaRegistrada = true;
  }, falta: () => sinNumero);

  _paso(
    '26 cliente nuevo: programa la eliminación y la cancela',
    (tester) async {
      await _como(tester, _Cuenta.nuevo);
      await _abrir(tester, RM.eliminar1);
      await tocar(tester, boton('Continuar'), 'Continuar con la eliminación');
      await _confirmarEliminacion(tester, ahora: false);
      await esperar(
        tester,
        boton(_l.cuentaEliminacionCancelar),
        'la baja programada',
      );
      Future<String> estado() async => (await contenedor(
        tester,
      ).read(perfilRepositoryProvider).obtener()).estado;
      expect(await estado(), Perfil.estadoEliminacionProgramada);
      await tocar(
        tester,
        boton(_l.cuentaEliminacionCancelar),
        'Cancelar la eliminación',
      );
      await esperarA(
        tester,
        () => _ruta(tester).path == Rutas.cuenta,
        'volver a Mi cuenta tras cancelar',
      );
      expect(await estado(), isNot(Perfil.estadoEliminacionProgramada));
    },
    falta: () =>
        sinNumero ?? (_nuevaRegistrada ? null : 'no se registró la cuenta'),
  );

  _paso(
    '27 cliente nuevo: usa «Eliminar ahora» y se cierra su sesión',
    (tester) async {
      await _como(tester, _Cuenta.nuevo);
      await _abrir(tester, RM.eliminar1);
      await tocar(tester, boton('Continuar'), 'Continuar con la eliminación');
      await _confirmarEliminacion(tester, ahora: true);
      await esperarA(tester, () => !_conSesion(tester), 'cerrar la sesión');
      await esperarA(
        tester,
        () => _ruta(tester).path == Rutas.previa,
        'volver a la previa',
      );
      _cuenta = null;
      _nuevaEliminada = true;
    },
    falta: () =>
        sinNumero ?? (_nuevaRegistrada ? null : 'no se registró la cuenta'),
  );

  _paso(
    '28 cliente nuevo: ya no puede iniciar sesión con esa cuenta',
    (tester) async {
      await lanzar(tester);
      expect(_conSesion(tester), isFalse);
      await _pedirEntrada(tester, _Cuenta.nuevo);
      bool rechazada() =>
          tester
              .widgetList<FieldK>(find.byType(FieldK))
              .any((w) => w.err != null) ||
          tester
              .widgetList<NoteK>(find.byType(NoteK))
              .any((w) => w.kind == 'red');
      await esperarA(
        tester,
        () => _conSesion(tester) || rechazada(),
        'ver el rechazo del inicio de sesión',
      );
      expect(_conSesion(tester), isFalse, reason: 'La cuenta eliminada entró.');
    },
    falta: () =>
        sinNumero ?? (_nuevaEliminada ? null : 'no se eliminó la cuenta'),
  );
}

/// El asistente: abre la pantalla, escribe un caso y espera la respuesta.
Future<void> _preguntarAlAsistente(WidgetTester tester) async {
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
}

/// Cambia un interruptor de la pantalla abierta, comprueba con una lectura
/// nueva al servidor que lo conservó y lo deja como estaba.
Future<void> _probarInterruptor(
  WidgetTester tester,
  String que,
  Finder interruptor, {
  required bool? Function() local,
  required Future<bool> Function() servidor,
}) async {
  await esperarA(tester, () => local() != null, 'cargar $que');
  final inicial = local()!;
  for (final esperado in [!inicial, inicial]) {
    await tocar(tester, interruptor, que);
    await esperarA(tester, () => local() == esperado, 'cambiar $que');
    expect(
      await servidor(),
      esperado,
      reason: 'El servidor no conservó el cambio de $que.',
    );
  }
}

/// Eliminar la cuenta desde el paso 2: escribe `ELIMINAR` y confirma.
Future<void> _confirmarEliminacion(
  WidgetTester tester, {
  required bool ahora,
}) async {
  if (ahora) {
    await tocar(tester, opcion(_l.cuentaEliminarOpcionAhora), 'Eliminar ahora');
  }
  await escribir(
    tester,
    campo(_l.cuentaEliminarEscribe),
    EliminacionRepository.confirmacion,
    'la confirmación escrita',
  );
  await tocar(
    tester,
    boton(ahora ? _l.cuentaEliminarAhoraBoton : _l.cuentaEliminarBoton),
    'confirmar la eliminación',
  );
}

/// Pide la sugerencia de oficio con la foto (spec 051). Su falla se anota
/// aparte y no detiene la creación de la solicitud.
Future<void> _sugerencia(WidgetTester tester) =>
    _subpaso('07 sugerencia de oficio', () async {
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
      return respuestas[vista()]!;
    });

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
  // El título del interruptor dice si la cuenta está disponible o no; se
  // busca por cualquiera de los dos y luego se comprueba su valor.
  final interruptor = find.ancestor(
    of: find.byWidgetPredicate(
      (w) =>
          w is Text &&
          {
            _l.trabajoEstasDisponible,
            _l.trabajoNoEstasDisponible,
          }.contains(w.data),
    ),
    matching: find.byType(SwitchListTile),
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
Future<Finder> _tarjetaDeSolicitud(
  WidgetTester tester, [
  String descripcion = '',
]) async {
  await _irATrabajo(tester);
  await esperarA(
    tester,
    () => find.text(_l.cotizarCargando).evaluate().isEmpty,
    'cargar las solicitudes del técnico',
  );
  await pausa(tester, const Duration(seconds: 3));
  final texto = find.text(descripcion.isEmpty ? _descripcion : descripcion);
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

/// Contra el servidor desplegado (specs 040 y 050): sin permiso no hay copia
/// pública; con él la foto sale en Explorar y en el perfil; al retirarlo sale de
/// los dos y su dirección pública deja de responder. Siempre termina sin permiso.
Future<void> _publicarYRetirarFotos(WidgetTester tester) async {
  final app = contenedor(tester);
  final permisos = app.read(permisoFotosRepositoryProvider);
  final visita = _visitaId!;
  final antes = await permisos.consultar(visita);
  expect(antes.permiso, isFalse, reason: 'el permiso nace apagado');
  expect(antes.fotos, isNotEmpty, reason: 'el cliente ve antes de autorizar');
  expect((await _descargar(antes.fotos.first)).statusCode, 200);

  Future<FotoTrabajo?> enExplorar() async {
    final explorar = await app
        .read(explorarRepositoryProvider)
        .cargar(FiltroExplorar.todo);
    for (final foto in explorar.trabajosReales ?? const <FotoTrabajo>[]) {
      if (foto.titulo?.contains(_corrida) ?? false) return foto;
    }
    return null;
  }

  expect(await enExplorar(), isNull, reason: 'sin permiso no se publica');
  FotoTrabajo? publicada;
  try {
    expect(await permisos.guardar(visita, permiso: true), isTrue);
    await _hastaQue(tester, 'publicar la foto en Explorar', () async {
      publicada = await enExplorar();
      return publicada != null;
    });
    final foto = publicada!;
    expect(foto.tecnicoNombre, isNotEmpty);
    final perfil = app.read(perfilPublicoRepositoryProvider);
    final enPerfil = await perfil.fotos(foto.tecnicoId!);
    expect(enPerfil.fotos.map((f) => f.url), contains(foto.url));
    final publica = await _descargar(foto.url);
    expect(publica.statusCode, 200);
    expect(publica.headers['cache-control'], contains('no-cache'));
    _anotar('17b fotos', 'DATO', 'publicada en Explorar y en el perfil');
  } finally {
    expect(await permisos.guardar(visita, permiso: false), isFalse);
  }
  final foto = publicada!;
  await _hastaQue(tester, 'retirar la foto de Explorar y del perfil', () async {
    final enPerfil = await app
        .read(perfilPublicoRepositoryProvider)
        .fotos(foto.tecnicoId!);
    return await enExplorar() == null &&
        !enPerfil.fotos.any((f) => f.url == foto.url);
  });
  await _hastaQue(
    tester,
    'borrar el archivo público',
    () async => (await _descargar(foto.url)).statusCode == 404,
  );
  _anotar('17b fotos', 'DATO', 'retirada de Explorar, perfil y almacenamiento');
}

Future<http.Response> _descargar(String url) => http.get(Uri.parse(url));

/// La publicación y el retiro los entrega una bandeja: se consulta cada poco.
Future<void> _hastaQue(
  WidgetTester tester,
  String que,
  Future<bool> Function() listo,
) async {
  final limite = DateTime.now().add(const Duration(minutes: 4));
  while (!await listo()) {
    if (DateTime.now().isAfter(limite)) fail('No se logró $que');
    await pausa(tester, const Duration(seconds: 10));
  }
}

/// HU-038 CA3 contra el servidor desplegado (spec 022): el técnico captura mal
/// el código tres veces; la visita se bloquea, el cliente recibe el aviso que
/// abre la visita y aparece un reporte suyo. El código no se imprime.
/// Las citas de prueba que quedaron abiertas (también una visita bloqueada, que
/// sigue «confirmada», spec 022) impiden dejar de ser técnico: el cliente cancela
/// las marcadas como prueba y el técnico termina las que ya estaban en curso, que
/// el servidor no deja cancelar. La lista no trae la descripción, así que la
/// marca se comprueba en el detalle; las demás citas no se tocan.
Future<void> _cancelarCitasDePrueba(WidgetTester tester) async {
  await _como(tester, _Cuenta.cliente);
  final lista = contenedor(tester).read(actividadRepositoryProvider);
  final solicitudes = contenedor(tester)
      .read(act.solicitudesRealesRepositoryProvider);
  final visitas = contenedor(tester).read(accionesVisitaRepositoryProvider);
  final enCurso = <String>[];
  var canceladas = 0;
  var ajenas = 0;
  var paginas = 0;
  String? cursor;
  do {
    final pagina = await lista.pagina(cursor: cursor);
    for (final s in pagina.items) {
      if (s.estado != act.EstadoSolicitud.citaConfirmada) continue;
      final detalle = await solicitudes.obtener(s.id);
      if (!detalle.descripcion.startsWith(marca)) {
        ajenas++;
        continue;
      }
      try {
        await visitas.cancelar(s.visitaId!, _l.visitaMotivoOtro);
        canceladas++;
      } on ConflictoFailure {
        enCurso.add(s.visitaId!);
      }
      await pausa(tester, const Duration(seconds: 2));
    }
    cursor = pagina.siguiente;
  } while (cursor != null && ++paginas < 20);
  _anotar(
    '24 limpieza',
    'DATO',
    'citas de prueba canceladas: $canceladas; en curso: ${enCurso.length}; '
        'sin la marca: $ajenas',
  );
  if (enCurso.isNotEmpty) {
    await _como(tester, _Cuenta.tecnico);
    await usarFotoDePrueba();
    for (final visita in enCurso) {
      await _irATrabajo(tester);
      await _terminarConFoto(tester, visita);
    }
  }
}

Future<void> _terminarConFoto(WidgetTester tester, String visitaId) async {
  await _abrir(tester, RT.cerrar(visitaId));
  await tocar(tester, find.byType(AddPhoto), 'agregar la foto');
  await escribir(
    tester,
    campo(_l.visitaTerminarDescripcion),
    _trabajoHecho,
    'qué hiciste',
  );
  await tocar(tester, boton(_l.visitaTerminarBoton), 'Terminar servicio');
  await esperarA(
    tester,
    () => find.byType(TerminarServicioReal).evaluate().isEmpty,
    'terminar el servicio',
    max: const Duration(minutes: 2),
  );
}

Future<void> _visitaBloqueada(
  WidgetTester tester,
  String id,
  String descripcion,
) async {
  await _como(tester, _Cuenta.tecnico);
  await _tarjetaDeSolicitud(tester, descripcion);
  final ahora = DateTime.now();
  final pronto = ahora.add(const Duration(minutes: 30));
  await _cotizar(
    tester,
    descripcion,
    pronto.day == ahora.day
        ? pronto
        : DateTime(ahora.year, ahora.month, ahora.day, 23, 55),
  );
  await _como(tester, _Cuenta.cliente);
  await _elegir(tester, id);
  await esperarA(
    tester,
    () => maq.job(id)?.visitaId != null,
    'recibir la visita que se va a bloquear',
  );
  final visitaId = maq.job(id)!.visitaId!;
  await _abrir(tester, RM.visita(id));
  await esperar(
    tester,
    find.text('Tu código para cuando llegue'),
    'mostrar el código',
  );
  final codigo = int.parse(maq.job(id)!.code);
  final reportes = contenedor(tester).read(reportesRepositoryProvider);
  final antes = {for (final r in (await reportes.listar()).items) r.reporteId};

  await _como(tester, _Cuenta.tecnico);
  await _irATrabajo(tester);
  await _abrir(tester, RT.iniciar(visitaId));
  for (var intento = 1; intento <= 3; intento++) {
    await escribir(
      tester,
      campo(_l.llegadaCodigo),
      '${(codigo + intento) % 10000}'.padLeft(4, '0'),
      'el campo del código',
    );
    await tocar(tester, boton(_l.llegadaConfirmar), 'Ya llegué');
    await esperar(
      tester,
      find.textContaining(
        intento < 3 ? _l.llegadaIntentos(3 - intento) : _l.llegadaBloqueada,
      ),
      'rechazar el intento $intento',
    );
  }
  _anotar('23b visita', 'DATO', 'bloqueada tras tres códigos incorrectos');

  await _como(tester, _Cuenta.cliente);
  await _abrir(tester, RM.avisos);
  AvisoEnBandeja? aviso() =>
      contenedor(tester)
          .read(bandejaAvisosControllerProvider)
          .value
          ?.items
          .where((a) => a.titulo == 'Visita bloqueada')
          .where((a) => a.visitaId == visitaId)
          .firstOrNull;
  await _hastaQue(tester, 'recibir el aviso de visita bloqueada', () async {
    if (aviso() != null) return true;
    contenedor(tester).invalidate(bandejaAvisosControllerProvider);
    await pausa(tester, const Duration(seconds: 2));
    return aviso() != null;
  });
  final nuevos = [
    for (final r in (await contenedor(
      tester,
    ).read(reportesRepositoryProvider).listar()).items)
      if (!antes.contains(r.reporteId)) r,
  ];
  expect(nuevos, hasLength(1), reason: 'un reporte por la visita bloqueada');
  await tocar(tester, find.text(aviso()!.texto).first, 'el aviso');
  await esperarA(
    tester,
    () => _ruta(tester).path == Rutas.visita(visitaId),
    'abrir la visita desde el aviso',
  );
  _anotar('23b visita', 'DATO', 'aviso en la bandeja y un reporte nuevo');
}
