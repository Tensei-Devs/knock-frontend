import 'dart:async';

import 'package:app/core/config/temas_prefijo.dart';
import 'package:app/core/notificaciones/servicio_notificaciones.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Consentimientos opcionales que se envían como campañas de FCM; el tipo del
/// consentimiento es el nombre del tema (spec 012, TEM-01).
const List<String> temasDeConsentimiento = [
  'promociones',
  'encuestas',
  'recomendaciones',
];

/// Dónde se recuerdan los temas a los que este teléfono quedó suscrito, para
/// reintentar una desuscripción que no llegó (spec 012, TEM-03).
const claveTemasSuscritos = 'knock.temas.suscritos';

/// Prefijo de los temas de esta compilación. Las pruebas lo sustituyen.
final temasPrefijoProvider = Provider<String>(
  (ref) => temasPrefijoDeCompilacion,
);

/// Suscripciones del teléfono a los temas de FCM (spec 012, TEM-01 a TEM-03).
///
/// El estado es el conjunto de temas (sin prefijo) a los que el teléfono se
/// considera suscrito. Un tema cuya desuscripción falló sigue en el conjunto
/// hasta que se confirma, así que la siguiente reconciliación la reintenta.
/// Las operaciones corren una tras otra.
class TemasNotificacionController extends Notifier<Set<String>> {
  Future<void> _cola = Future<void>.value();
  bool _cargado = false;

  @override
  Set<String> build() => const {};

  /// Deja suscrito el teléfono solo a [deseados] (vacío si no hay sesión o
  /// permiso).
  Future<void> reconciliar(Set<String> deseados) =>
      _encolar(() => _reconciliar(deseados));

  /// Cierra todas las suscripciones, también las que no se recordaban.
  Future<void> desuscribirTodos() => _encolar(() async {
    await _reconciliar(const {}, incluir: temasDeConsentimiento);
  });

  Future<void> _encolar(Future<void> Function() tarea) {
    final nueva = _cola.then((_) => tarea());
    _cola = nueva.then<void>((_) {}, onError: (Object _) {});
    return nueva;
  }

  Future<void> _reconciliar(
    Set<String> deseados, {
    Iterable<String> incluir = const [],
  }) async {
    await _cargar();
    if (!ref.mounted) return;
    final servicio = ref.read(servicioNotificacionesProvider);
    final prefijo = ref.read(temasPrefijoProvider);
    final actuales = {...state};
    final quitar = {...actuales, ...incluir}.difference(deseados);
    for (final tema in quitar) {
      try {
        await servicio.desuscribirTema('$prefijo$tema');
        actuales.remove(tema);
      } on Object {
        // Se reintenta en la siguiente apertura (TEM-03). Sin registro.
      }
    }
    for (final tema in deseados.difference(actuales)) {
      try {
        await servicio.suscribirTema('$prefijo$tema');
        actuales.add(tema);
      } on Object {
        // No queda recordado: se vuelve a intentar al reconciliar.
      }
    }
    if (!ref.mounted) return;
    state = actuales;
    await _guardar(actuales);
  }

  Future<void> _cargar() async {
    if (_cargado) return;
    _cargado = true;
    try {
      final texto = await ref
          .read(almacenSeguroProvider)
          .leer(claveTemasSuscritos);
      if (texto == null || texto.isEmpty || !ref.mounted) return;
      state = {
        ...state,
        ...texto.split(',').where(temasDeConsentimiento.contains),
      };
    } on Object {
      // Sin lo guardado se parte de nada suscrito.
    }
  }

  Future<void> _guardar(Set<String> temas) async {
    try {
      final almacen = ref.read(almacenSeguroProvider);
      if (temas.isEmpty) {
        await almacen.borrar(claveTemasSuscritos);
      } else {
        await almacen.escribir(claveTemasSuscritos, temas.join(','));
      }
    } on Object {
      // Sin registro: no se guarda nada sensible.
    }
  }
}

final temasNotificacionControllerProvider =
    NotifierProvider<TemasNotificacionController, Set<String>>(
      TemasNotificacionController.new,
    );
