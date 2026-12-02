import 'package:app/core/config/seguridad_movil.dart';
import 'package:app/core/preferencias/almacen_observacion.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Valor de una señal local: `si`, `no` o `sin_dato` (spec 049, CA-08).
enum Senal {
  si,
  no,
  sinDato;

  String get texto => this == sinDato ? 'sin_dato' : name;

  static Senal desdeTexto(Object? valor) => switch (valor) {
    'si' => si,
    'no' => no,
    _ => sinDato,
  };
}

/// Las cinco señales locales de teléfono o app modificados (spec 049, CA-08).
/// Son heurísticas que una persona con control del teléfono puede evadir: se
/// usan para una política proporcionada, nunca como prueba.
class SenalesDeDispositivo {
  const SenalesDeDispositivo({
    this.clavesDePrueba = Senal.sinDato,
    this.binarioSu = Senal.sinDato,
    this.appDepurable = Senal.sinDato,
    this.firmaDistinta = Senal.sinDato,
    this.instalador = 'sin_dato',
  });

  /// El sistema se firmó con llaves de prueba (ROM no oficial).
  final Senal clavesDePrueba;

  /// Hay un binario `su` en las rutas habituales (root).
  final Senal binarioSu;

  /// La app es depurable.
  final Senal appDepurable;

  /// La firma de la app no es la esperada (reempaquetada).
  final Senal firmaDistinta;

  /// `tienda`, `otro` o `sin_dato`.
  final String instalador;

  /// Un valor desconocido del canal cuenta como `sin_dato`.
  factory SenalesDeDispositivo.desdeCanal(Object? crudo) {
    if (crudo is! Map) return const SenalesDeDispositivo();
    final instalador = crudo['instalador'];
    return SenalesDeDispositivo(
      clavesDePrueba: Senal.desdeTexto(crudo['claves_de_prueba']),
      binarioSu: Senal.desdeTexto(crudo['binario_su']),
      appDepurable: Senal.desdeTexto(crudo['app_depurable']),
      firmaDistinta: Senal.desdeTexto(crudo['firma_distinta']),
      instalador: const {'tienda', 'otro'}.contains(instalador)
          ? instalador as String
          : 'sin_dato',
    );
  }

  /// Solo resultados, sin identificadores ni rutas (spec 049, CA-10).
  Map<String, String> aTexto() => {
    'claves_de_prueba': clavesDePrueba.texto,
    'binario_su': binarioSu.texto,
    'app_depurable': appDepurable.texto,
    'firma_distinta': firmaDistinta.texto,
    'instalador': instalador,
  };
}

/// Riesgo que se deduce de las señales (enmienda de la spec 049).
enum RiesgoDeDispositivo { bajo, medio, alto }

/// `alto`: root, app depurable o firma distinta. `medio`: claves de prueba o
/// instalación fuera de la tienda (comunes en ROM personalizadas y en el
/// teléfono de pruebas con microG, por eso solo se observan). `sin_dato` nunca
/// cuenta como riesgo: ante la duda no se limita a nadie.
/// [esDepuracion] ignora `app_depurable` en compilaciones de desarrollo.
RiesgoDeDispositivo evaluarRiesgo(
  SenalesDeDispositivo senales, {
  bool esDepuracion = false,
}) {
  if (senales.binarioSu == Senal.si ||
      senales.firmaDistinta == Senal.si ||
      (!esDepuracion && senales.appDepurable == Senal.si)) {
    return RiesgoDeDispositivo.alto;
  }
  if (senales.clavesDePrueba == Senal.si || senales.instalador == 'otro') {
    return RiesgoDeDispositivo.medio;
  }
  return RiesgoDeDispositivo.bajo;
}

/// Qué se hace con el riesgo (enmienda de la spec 049).
enum PoliticaDeDispositivo {
  /// Solo se observa: ninguna función cambia.
  observar,

  /// Con riesgo alto se muestra un aviso en Mi cuenta.
  aviso,

  /// Además del aviso, las acciones con datos personales delicados (enviar la
  /// verificación de identidad y descargar los datos) quedan deshabilitadas.
  limitar;

  static PoliticaDeDispositivo desdeTexto(String texto) =>
      switch (texto.trim()) {
        'aviso' => aviso,
        'limitar' => limitar,
        _ => observar,
      };
}

abstract interface class IntegridadDeDispositivo {
  Future<SenalesDeDispositivo> leer({String? firmaEsperada});
}

/// Canal propio `knock/integridad` (spec 049, §9). Todas las señales salen de
/// `PackageManager`, `ApplicationInfo` y `Build`, sin permisos nuevos. Un fallo
/// del canal da `sin_dato` en todo.
class IntegridadDeDispositivoAndroid implements IntegridadDeDispositivo {
  const IntegridadDeDispositivoAndroid();

  static const _canal = MethodChannel('knock/integridad');

  @override
  Future<SenalesDeDispositivo> leer({String? firmaEsperada}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return const SenalesDeDispositivo();
    }
    try {
      final crudo = await _canal.invokeMethod<Object>('senales', {
        'firmaEsperada': ?firmaEsperada,
      });
      return SenalesDeDispositivo.desdeCanal(crudo);
    } on Object {
      return const SenalesDeDispositivo();
    }
  }
}

final integridadDeDispositivoProvider = Provider<IntegridadDeDispositivo>(
  (ref) => const IntegridadDeDispositivoAndroid(),
);

final observarDispositivoActivoProvider = Provider<bool>(
  (ref) => observarDispositivoDeCompilacion,
);

final politicaDeDispositivoProvider = Provider<PoliticaDeDispositivo>(
  (ref) => PoliticaDeDispositivo.desdeTexto(politicaDeDispositivoDeCompilacion),
);

final firmaEsperadaProvider = Provider<String?>(
  (ref) =>
      firmaEsperadaDeCompilacion.isEmpty ? null : firmaEsperadaDeCompilacion,
);

/// Las señales de esta ejecución. Sin el interruptor y con la política
/// `observar` no se lee nada (CA-07). Con el interruptor, además se anotan
/// solo los resultados en el almacén local (CA-10). Nunca falla.
final senalesDeDispositivoProvider = FutureProvider<SenalesDeDispositivo?>((
  ref,
) async {
  final observar = ref.watch(observarDispositivoActivoProvider);
  final politica = ref.watch(politicaDeDispositivoProvider);
  if (!observar && politica == PoliticaDeDispositivo.observar) return null;
  final senales = await ref
      .watch(integridadDeDispositivoProvider)
      .leer(firmaEsperada: ref.watch(firmaEsperadaProvider));
  if (observar) {
    try {
      await ref
          .read(almacenObservacionProvider)
          .anotar(
            senales.aTexto().map((k, v) => MapEntry('dispositivo_$k', v)),
            DateTime.now(),
          );
    } on Object {
      // Anotar es opcional.
    }
  }
  return senales;
});

/// Riesgo actual; `bajo` mientras se calcula o si no hay datos.
final riesgoDeDispositivoProvider = Provider<RiesgoDeDispositivo>((ref) {
  final senales = ref.watch(senalesDeDispositivoProvider).value;
  return senales == null
      ? RiesgoDeDispositivo.bajo
      : evaluarRiesgo(senales, esDepuracion: kDebugMode);
});

/// Si se muestra el aviso de teléfono modificado en Mi cuenta.
final avisoDeDispositivoVisibleProvider = Provider<bool>(
  (ref) =>
      ref.watch(politicaDeDispositivoProvider) !=
          PoliticaDeDispositivo.observar &&
      ref.watch(riesgoDeDispositivoProvider) == RiesgoDeDispositivo.alto,
);

/// Si las acciones sensibles están limitadas (política `limitar` y riesgo
/// alto). Las pruebas lo sustituyen.
final accionesSensiblesLimitadasProvider = Provider<bool>(
  (ref) =>
      ref.watch(politicaDeDispositivoProvider) ==
          PoliticaDeDispositivo.limitar &&
      ref.watch(riesgoDeDispositivoProvider) == RiesgoDeDispositivo.alto,
);
