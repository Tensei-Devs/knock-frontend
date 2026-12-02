// Servidor falso del alta de técnico (specs 036 y 045): zona por código postal
// y `POST /api/v1/tecnicos`, compartido por las pruebas con y sin sesión.
// Solo datos ficticios.
import 'package:http/http.dart' as http;

import 'api_falsa.dart';
import 'servicios_json.dart';

/// Colonia ficticia que devuelve `GET /zonas/cp/{cp}`.
const coloniaDeAlta = 'c0c0c0c0c0c0c0c0c0c0c0c0';

/// [alRegistrar] sustituye la respuesta del alta; [porOmision] responde lo que
/// no reconoce (404 vacío si no se da).
ApiFalsa servidorDeAltaDeTecnico({
  http.Response Function()? alRegistrar,
  http.Response Function()? porOmision,
}) => ApiFalsa((p) {
  if (p.metodo == 'GET' && p.ruta.startsWith('zonas/cp/')) {
    return jsonOk({
      'enCobertura': true,
      'ciudadPiloto': 'Tula de Allende',
      'colonias': [
        {
          'id': coloniaDeAlta,
          'nombre': 'Col. Centro',
          'cp': '42800',
          'municipio': 'Tula de Allende',
        },
      ],
    });
  }
  if (p.llamadaCompleta == 'POST /api/v1/tecnicos') {
    return alRegistrar?.call() ??
        jsonOk({
          'id': 'a0a0a0a0a0a0a0a0a0a0a0a0',
          'nombre': 'Ana López',
          'oficios': ['plo'],
          'estado': 'activo',
          'verificacion': 'sin_verificar',
          'disponibleHoy': false,
        }, estado: 201);
  }
  if (p.metodo == 'GET' && p.ruta.endsWith('/servicios')) {
    return jsonOk({'items': <Object?>[]});
  }
  if (p.llamadaCompleta == 'POST /api/v1/tecnicos/me/servicios') {
    return jsonOk(
      servicioJson('s1', nombre: p.json['nombre'] as String?),
      estado: 201,
    );
  }
  return porOmision?.call() ?? http.Response('', 404);
});
