import 'package:shared_preferences/shared_preferences.dart';

/// Tipos de aviso que la persona puede encender o apagar (spec 012, R-05).
///
/// [sistema] (seguridad de la cuenta, cambios importantes) no se apaga.
enum TipoAviso {
  cotizaciones,
  mensajes,
  visitas,
  sistema,

  /// Avisos de seguridad (recuperación de acceso): no se apagan.
  seguridad;

  /// Si la persona puede apagarlo en Configuración.
  bool get seElige => this != sistema && this != seguridad;
}

/// Dónde se conserva qué avisos recibe la persona (spec 012, R-05).
///
/// Solo guarda un booleano por tipo: nunca identificadores ni datos
/// personales, porque `shared_preferences` no está cifrado.
abstract interface class AlmacenAvisos {
  /// `null` significa «sin valor guardado»: quien lee usa el valor por defecto.
  bool? leerAviso(TipoAviso tipo);

  Future<void> guardarAviso(TipoAviso tipo, {required bool recibir});

  /// Borra lo elegido (la cuenta se eliminó, spec 029, ELI-A2).
  Future<void> borrarAvisos();
}

/// Clave en `shared_preferences` de cada aviso (nombre propio de Knock).
String claveDeAviso(TipoAviso tipo) => 'knock.preferencias.avisos.${tipo.name}';

mixin AvisosSobreShared implements AlmacenAvisos {
  SharedPreferences get preferenciasAvisos;

  @override
  bool? leerAviso(TipoAviso tipo) {
    final valor = preferenciasAvisos.get(claveDeAviso(tipo));
    return valor is bool ? valor : null;
  }

  @override
  Future<void> guardarAviso(TipoAviso tipo, {required bool recibir}) =>
      preferenciasAvisos.setBool(claveDeAviso(tipo), recibir);

  @override
  Future<void> borrarAvisos() async {
    for (final tipo in TipoAviso.values) {
      await preferenciasAvisos.remove(claveDeAviso(tipo));
    }
  }
}

mixin AvisosEnMemoria implements AlmacenAvisos {
  final Map<TipoAviso, bool> _avisos = {};

  @override
  bool? leerAviso(TipoAviso tipo) => _avisos[tipo];

  @override
  Future<void> guardarAviso(TipoAviso tipo, {required bool recibir}) async =>
      _avisos[tipo] = recibir;

  @override
  Future<void> borrarAvisos() async => _avisos.clear();
}

/// Lee de disco, sin la copia en memoria, qué tipos de aviso recibe la persona.
///
/// Para el aislado de segundo plano de Firebase (spec 024, T-10), que no
/// comparte memoria con la app y debe ver lo último que se guardó. Sin valor
/// guardado se recibe (spec 012, R-05); [TipoAviso.sistema] siempre.
Future<bool Function(TipoAviso tipo)> leerRecepcionDeAvisosActual() async {
  final preferencias = await SharedPreferences.getInstance();
  await preferencias.reload();
  return (TipoAviso tipo) =>
      !tipo.seElige || preferencias.get(claveDeAviso(tipo)) != false;
}
