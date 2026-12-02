import 'dart:async';

import 'package:app/core/permisos/gestor_permisos.dart';
import 'package:app/features/notificaciones/data/servicio_notificaciones_fcm.dart';

/// FCM de prueba: identificador, permiso y toques a mano. Sin Firebase.
class FuenteFcmFalsa implements FuenteFcm {
  FuenteFcmFalsa({
    this.identificador = 'fcm-prueba-1',
    this.estadoPermiso = EstadoPermiso.sinPedir,
    this.alPedir = EstadoPermiso.concedido,
  });

  String? identificador;
  EstadoPermiso estadoPermiso;
  EstadoPermiso alPedir;
  Exception? falloAlPedirToken;
  Map<String, Object?>? cargaInicial;
  int borrados = 0;
  int ajustesAbiertos = 0;
  int permisosPedidos = 0;
  final _abiertas = StreamController<Map<String, Object?>>.broadcast();

  final _recibidas = StreamController<Map<String, Object?>>.broadcast();

  void tocar(Map<String, Object?> datos) => _abiertas.add(datos);

  /// Llega un mensaje de datos con la app en primer plano.
  void recibir(Map<String, Object?> datos) => _recibidas.add(datos);

  @override
  Stream<Map<String, Object?>> get recibidas => _recibidas.stream;

  @override
  Future<String?> token() async {
    final fallo = falloAlPedirToken;
    if (fallo != null) throw fallo;
    return identificador;
  }

  @override
  Future<void> borrarToken() async {
    borrados++;
    identificador = null;
  }

  @override
  Stream<Map<String, Object?>> get abiertas => _abiertas.stream;

  @override
  Future<Map<String, Object?>?> inicial() async => cargaInicial;

  @override
  Future<EstadoPermiso> permiso() async => estadoPermiso;

  @override
  Future<EstadoPermiso> pedirPermiso() async {
    permisosPedidos++;
    return estadoPermiso = alPedir;
  }

  @override
  Future<void> abrirAjustes() async => ajustesAbiertos++;

  /// Temas a los que el teléfono quedó suscrito.
  final temas = <String>{};

  /// Si es verdadero, suscribir y desuscribir fallan (sin red).
  bool temasFallan = false;

  @override
  Future<void> suscribirTema(String tema) async {
    if (temasFallan) throw Exception('sin red');
    temas.add(tema);
  }

  @override
  Future<void> desuscribirTema(String tema) async {
    if (temasFallan) throw Exception('sin red');
    temas.remove(tema);
  }
}
