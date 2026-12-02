import 'package:app/core/errores/failure.dart';
import 'package:app/features/cuenta/domain/perfil.dart';
import 'package:app/features/cuenta/domain/perfil_repository.dart';
import 'package:app/features/inicio/domain/colonia.dart';
import 'package:app/features/inicio/domain/colonias_repository.dart';
import 'package:app/features/inicio/domain/zona.dart';
import 'package:app/features/inicio/domain/zonas_repository.dart';

const coloniaCentro = Colonia(
  id: 'col-1',
  nombre: 'Centro',
  cp: '42800',
  municipio: 'Tula de Allende',
);

const coloniaSanMarcos = Colonia(
  id: 'col-2',
  nombre: 'San Marcos',
  cp: '42800',
  municipio: 'Tula de Allende',
);

/// `GET /zonas/cp/{cp}` falso.
class ZonasFalsas implements ZonasRepository {
  ResultadoZona respuesta = const ResultadoZona(
    enCobertura: true,
    ciudadPiloto: 'Tula de Allende',
    colonias: [coloniaCentro, coloniaSanMarcos],
  );
  Failure? error;
  final pedidos = <String>[];

  void fueraDeCobertura() => respuesta = const ResultadoZona(
    enCobertura: false,
    ciudadPiloto: 'Tula de Allende',
  );

  @override
  Future<ResultadoZona> porCodigoPostal(String cp) async {
    pedidos.add(cp);
    final e = error;
    if (e != null) throw e;
    return respuesta;
  }
}

/// Lista de espera falsa: anota lo que se le manda.
class ListaEsperaFalsa implements ListaEsperaRepository {
  bool yaRegistrado = false;
  Failure? error;
  final registros = <({String cp, String? municipio})>[];

  @override
  Future<RegistroListaEspera> registrar({
    required String cp,
    String? municipio,
  }) async {
    registros.add((cp: cp, municipio: municipio));
    final e = error;
    if (e != null) throw e;
    return RegistroListaEspera(cp: cp, yaRegistrado: yaRegistrado);
  }
}

class ColoniasFalsas implements ColoniasRepository {
  ResultadoColonia respuesta = const ResultadoColonia(
    enCobertura: true,
    colonia: coloniaCentro,
  );

  @override
  Future<ResultadoColonia> enPunto({
    required double latitud,
    required double longitud,
  }) async => respuesta;
}

/// Perfil falso que anota cada `PUT /me`.
class PerfilConZonaFalso implements PerfilRepository {
  PerfilConZonaFalso([this.actual = Perfil.nuevo]);

  Perfil actual;

  /// Solo falla el guardado que lleva colonia (422 o 503).
  Failure? errorAlGuardarZona;
  final guardados = <({String nombre, ZonaDelPerfil? zona})>[];

  @override
  Future<Perfil> obtener() async => actual;

  @override
  Future<Perfil> guardarNombre(
    String nombre, {
    ZonaDelPerfil? zona,
    String? fotoUrl,
    bool quitarFoto = false,
  }) async {
    final e = zona == null ? null : errorAlGuardarZona;
    if (e != null) throw e;
    guardados.add((nombre: nombre, zona: zona));
    return actual = Perfil(
      nombre: nombre,
      colonia: zona?.colonia ?? actual.colonia,
      codigoPostal: zona?.codigoPostal ?? actual.codigoPostal,
    );
  }

  @override
  Future<void> cerrarSesion() async {}
}
