// Specs 029, 032, 034 a 040 y 042: «Dada una respuesta 401 de <ruta>, entonces
// cierra la sesión local y manda a la entrada, sin mostrar datos». Cada caso
// llama al repositorio real con la sesión real: la ruta responde 401, la API
// rechaza la renovación y la sesión queda cerrada. Quien lleva a la entrada es
// el router al ver `sesionIniciadaProvider` en falso. Solo datos ficticios.
import 'package:app/core/errores/failure.dart';
import 'package:app/core/sesion/almacen_sesion.dart';
import 'package:app/core/sesion/almacen_seguro.dart';
import 'package:app/core/sesion/sesion.dart';
import 'package:app/core/sesion/sesion_provider.dart';
import 'package:app/features/actividad/actividad_providers.dart';
import 'package:app/features/asistente/asistente_providers.dart';
import 'package:app/features/asistente/domain/asistente.dart';
import 'package:app/features/bandeja_avisos/bandeja_avisos_providers.dart';
import 'package:app/features/busqueda/busqueda.dart';
import 'package:app/features/cuenta/cuenta_providers.dart';
import 'package:app/features/cuenta/domain/numero.dart';
import 'package:app/features/oficios/oficios_providers.dart';
import 'package:app/features/tecnico/domain/servicios.dart';
import 'package:app/features/tecnico/tecnico_providers.dart';
import 'package:app/features/tecnicos_confianza/tecnicos_confianza_providers.dart';
import 'package:app/features/trabajo/cotizar_providers.dart';
import 'package:app/features/trabajo/domain/cotizar.dart';
import 'package:app/features/visita/visita_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../soporte/api_falsa.dart';

/// Identificador ficticio con la forma que usa la API (24 hexadecimales).
const _id = '64b7f3a2c9e77a1d2f3b4c5d';

typedef _Caso = ({
  String criterio,
  String llamada,
  Future<Object?> Function(ProviderContainer c) pedir,
});

_Caso _caso(
  String criterio,
  String llamada,
  Future<Object?> Function(ProviderContainer c) pedir,
) => (criterio: criterio, llamada: llamada, pedir: pedir);

final _casos = <_Caso>[
  _caso(
    'CA_029_02',
    'POST me/cambio-numero',
    (c) => c.read(numeroRepositoryProvider).comprobar('5500000001'),
  ),
  _caso(
    'CA_029_05',
    'POST me/cambio-numero/confirmar',
    (c) => c.read(numeroRepositoryProvider).confirmar('id-ficticio'),
  ),
  _caso(
    'CA_029_11',
    'POST me/exportaciones',
    (c) => c.read(privacidadRepositoryProvider).pedirExportacion(),
  ),
  _caso(
    'CA_029_16',
    'PUT me/consentimientos',
    (c) => c
        .read(privacidadRepositoryProvider)
        .cambiarConsentimiento('marketing', vigente: false),
  ),
  _caso(
    'CA_029_18',
    'GET me/pendientes',
    (c) => c.read(eliminacionRepositoryProvider).pendientes(),
  ),
  _caso(
    'CA_029_20',
    'POST me/eliminacion',
    (c) => c.read(eliminacionRepositoryProvider).programar(),
  ),
  _caso(
    'CA_029_23',
    'POST me/eliminacion/cancelar',
    (c) => c.read(eliminacionRepositoryProvider).cancelar(),
  ),
  _caso(
    'CA_032_08',
    'DELETE me/tecnicos-confianza/$_id',
    (c) => c.read(tecnicosConfianzaRepositoryProvider).quitar(_id),
  ),
  _caso(
    'CA_034_02',
    'GET avisos',
    (c) => c.read(bandejaAvisosRepositoryProvider).listar(),
  ),
  _caso(
    'CA_034_05',
    'GET avisos/no-leidos/contador',
    (c) => c.read(bandejaAvisosRepositoryProvider).sinLeer(),
  ),
  _caso(
    'CA_034_07',
    'POST avisos/$_id/leido',
    (c) => c.read(bandejaAvisosRepositoryProvider).marcarLeido(_id),
  ),
  _caso(
    'CA_034_10',
    'POST avisos/leidos',
    (c) => c.read(bandejaAvisosRepositoryProvider).marcarTodos(),
  ),
  _caso(
    'CA_034_12',
    'GET me/preferencias-avisos',
    (c) => c.read(bandejaAvisosRepositoryProvider).preferencias(),
  ),
  _caso(
    'CA_035_02',
    'GET oficios/plomeria',
    (c) => c.read(detalleOficioRepositoryProvider).detalle('plomeria'),
  ),
  _caso(
    'CA_035_06',
    'POST oficios-pedidos',
    (c) => c.read(detalleOficioRepositoryProvider).pedirOficio('Herrería'),
  ),
  _caso(
    'CA_036_05',
    'GET tecnicos',
    (c) => c.read(buscarTecnicosRepositoryProvider).listar(),
  ),
  _caso(
    'CA_036_14',
    'GET mapa/tecnicos',
    (c) => c.read(buscarTecnicosRepositoryProvider).mapa(),
  ),
  _caso(
    'CA_036_18',
    'GET tecnicos/$_id',
    (c) => c.read(perfilPublicoRepositoryProvider).perfil(_id),
  ),
  _caso(
    'CA_036_22',
    'GET tecnicos/$_id/llega-a-mi-colonia',
    (c) => c.read(perfilPublicoRepositoryProvider).llegaAColonia(_id, _id),
  ),
  _caso(
    'CA_036_26',
    'GET tecnicos/$_id/fotos-trabajos',
    (c) => c.read(perfilPublicoRepositoryProvider).fotos(_id),
  ),
  _caso(
    'CA_036_39',
    'PUT tecnicos/me/horarios',
    (c) => c.read(horariosRepositoryProvider).guardar(const []),
  ),
  _caso(
    'CA_036_41',
    'GET tecnicos/me/reputacion',
    (c) => c.read(reputacionRepositoryProvider).obtener(),
  ),
  _caso(
    'CA_037_09',
    'PUT tecnicos/me/servicios/$_id',
    (c) => c.read(serviciosRepositoryProvider).editar(_id, _servicio),
  ),
  _caso(
    'CA_037_12',
    'DELETE tecnicos/me/servicios/$_id',
    (c) => c.read(serviciosRepositoryProvider).quitar(_id),
  ),
  _caso(
    'CA_038_02',
    'POST solicitudes/$_id/ampliar',
    (c) => c.read(ampliarSolicitudApiProvider).ampliar(_id),
  ),
  _caso(
    'CA_038_05',
    'GET cotizaciones/referencia-mercado',
    (c) => c
        .read(cotizarRepositoryProvider)
        .referenciaDeMercado(oficio: 'plomeria', tipo: TipoPrecio.fijo),
  ),
  _caso(
    'CA_038_09',
    'GET tecnicos/me/cotizaciones',
    (c) => c.read(cotizarRepositoryProvider).enviadas(),
  ),
  _caso(
    'CA_039_02',
    'POST visitas/$_id/cotizacion-final',
    (c) => c
        .read(precioTecnicoRepositoryProvider)
        .enviarFinal(_id, precio: 500, descripcion: 'Cambio de llave'),
  ),
  _caso(
    'CA_039_05',
    'POST visitas/$_id/cotizacion-final/decision',
    (c) => c
        .read(precioDeVisitaRepositoryProvider)
        .decidirCotizacionFinal(_id, aprueba: true),
  ),
  _caso(
    'CA_039_08',
    'POST cotizaciones/$_id/ajuste-precio',
    (c) => c
        .read(precioTecnicoRepositoryProvider)
        .proponerAjuste(_id, montoNuevo: 600, motivo: 'Pieza adicional'),
  ),
  _caso(
    'CA_039_11',
    'POST ajustes/$_id/decision',
    (c) => c
        .read(precioDeVisitaRepositoryProvider)
        .decidirAjuste(_id, aprueba: false),
  ),
  _caso(
    'CA_040_02',
    'GET agenda',
    (c) => c.read(agendaRepositoryProvider).listar(),
  ),
  _caso(
    'CA_040_06',
    'POST visitas/$_id/reprogramar',
    (c) => c
        .read(accionesVisitaRepositoryProvider)
        .reprogramar(_id, DateTime.utc(2026, 12, 1, 16)),
  ),
  _caso(
    'CA_040_09',
    'POST visitas/$_id/reprogramar/respuesta',
    (c) => c
        .read(accionesVisitaRepositoryProvider)
        .responderReprogramacion(_id, acepta: true),
  ),
  _caso(
    'CA_040_12',
    'POST visitas/$_id/cancelar',
    (c) => c.read(accionesVisitaRepositoryProvider).cancelar(_id, 'other'),
  ),
  _caso(
    'CA_040_15',
    'POST visitas/$_id/cliente-ausente',
    (c) => c.read(accionesVisitaRepositoryProvider).clienteAusente(_id),
  ),
  _caso(
    'CA_040_18',
    'POST visitas/$_id/terminar',
    (c) => c
        .read(accionesVisitaRepositoryProvider)
        .terminar(_id, descripcion: 'Trabajo listo', fotos: const []),
  ),
  _caso(
    'CA_040_21',
    'POST visitas/$_id/no-terminado',
    (c) => c
        .read(accionesVisitaRepositoryProvider)
        .reportarNoTerminado(_id, 'Falta una pieza'),
  ),
  _caso(
    'CA_040_24',
    'PUT visitas/$_id/permiso-fotos',
    (c) => c.read(permisoFotosRepositoryProvider).guardar(_id, permiso: true),
  ),
  _caso(
    'CA_042_02',
    'POST asistente/conversaciones',
    (c) => c.read(asistenteRepositoryProvider).turno('Hola'),
  ),
  _caso(
    'CA_042_05',
    'POST asistente/resumen-chat',
    (c) => c.read(asistenteRepositoryProvider).resumir(_id),
  ),
  _caso(
    'CA_042_08',
    'POST asistente/borrador-cotizacion',
    (c) => c.read(asistenteRepositoryProvider).borrador(_id),
  ),
  _caso(
    'CA_042_11',
    'GET asistente/rango-precio',
    (c) => c.read(asistenteRepositoryProvider).rango('plomeria', 'fuga'),
  ),
  _caso(
    'CA_042_15',
    'PUT asistente/bitacora/$_id',
    (c) => c
        .read(asistenteRepositoryProvider)
        .guardarBitacora(
          _id,
          const Bitacora(sabe: [], porConfirmar: [], queLlevar: []),
        ),
  ),
  _caso(
    'CA_042_18',
    'GET asistente/bitacora/$_id',
    (c) => c.read(asistenteRepositoryProvider).bitacora(_id),
  ),
];

const _servicio = DatosDeServicio(
  nombre: 'Revisión',
  precioReferencia: 200,
  oficio: 'plomeria',
);

void main() {
  test('CA_029_08 un 401 de POST recuperacion-acceso sale sin token y no '
      'cierra la sesión', () async {
    final api = ApiFalsa((_) => http.Response('', 401));
    final almacen = AlmacenSeguroEnMemoria();
    final c = contenedorConApi(api, almacen: almacen);
    addTearDown(c.dispose);
    await c
        .read(almacenSesionProvider)
        .guardar(acceso: tokensA.accessToken, refresco: tokensA.refreshToken);

    await expectLater(
      c
          .read(numeroRepositoryProvider)
          .recuperar(
            firebaseIdToken: 'token-ficticio',
            celularAnterior: '+527710000001',
            tipo: TipoDeCuenta.cliente,
          ),
      throwsA(isA<NoAutorizadoFailure>()),
    );

    expect(api.llamadas, ['POST recuperacion-acceso']);
    expect(api.peticiones.single.autorizacion, isNull);
    expect(c.read(sesionIniciadaProvider), isTrue);
    expect(almacen.contenido.values, contains(tokensA.accessToken));
  });

  test('CA_036_10 un 401 de GET tecnicos/autocompletar sale sin token y no '
      'renueva ni cierra la sesión', () async {
    final api = ApiFalsa((_) => http.Response('', 401));
    final almacen = AlmacenSeguroEnMemoria();
    final c = contenedorConApi(api, almacen: almacen);
    addTearDown(c.dispose);
    await c
        .read(almacenSesionProvider)
        .guardar(acceso: tokensA.accessToken, refresco: tokensA.refreshToken);

    await expectLater(
      c.read(busquedaRepositoryProvider).sugerencias('boiler'),
      throwsA(isA<NoAutorizadoFailure>()),
    );

    expect(api.llamadas, ['GET tecnicos/autocompletar']);
    expect(api.peticiones.single.autorizacion, isNull);
    expect(c.read(sesionIniciadaProvider), isTrue);
    expect(almacen.contenido.values, contains(tokensA.accessToken));
  });

  for (final caso in _casos) {
    test(
      '${caso.criterio} un 401 de ${caso.llamada} cierra la sesión',
      () async {
        // La API rechaza todo, también la renovación.
        final api = ApiFalsa((_) => http.Response('', 401));
        final almacen = AlmacenSeguroEnMemoria();
        final c = contenedorConApi(api, almacen: almacen);
        addTearDown(c.dispose);
        final guardado = c.read(almacenSesionProvider);
        await guardado.guardar(
          acceso: tokensA.accessToken,
          refresco: tokensA.refreshToken,
        );
        expect(almacen.contenido, isNotEmpty);
        expect(c.read(sesionIniciadaProvider), isTrue);

        await expectLater(caso.pedir(c), throwsA(isA<NoAutorizadoFailure>()));

        final [metodo, ruta] = caso.llamada.split(' ');
        expect(api.llamadas.first, '$metodo $ruta');
        expect(c.read(sesionProvider), isNull);
        expect(c.read(sesionIniciadaProvider), isFalse);
        expect(almacen.contenido.values, isNot(contains(tokensA.accessToken)));
        expect(almacen.contenido.values, isNot(contains(tokensA.refreshToken)));
      },
    );
  }
}
