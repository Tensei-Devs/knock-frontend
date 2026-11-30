// Spec 020, CA-01 y CA-03: el orden lo da el servidor; la app solo separa lo
// que sigue en curso de lo terminado y elige la acción según el estado.
import 'package:app/features/actividad/domain/orden_actividad.dart';
import 'package:app/features/actividad/domain/servicio_de_actividad.dart';
import 'package:app/features/actividad/domain/solicitud.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CA_020_01 primero lo que sigue en curso y al final lo terminado, '
      'cada grupo en el orden que llegó', () {
    const recibidas = [
      ('reciente-cerrada', EstadoSolicitud.cancelada),
      ('nueva', EstadoSolicitud.enviada),
      ('terminada', EstadoSolicitud.terminada),
      ('con-cita', EstadoSolicitud.citaConfirmada),
      ('calificada', EstadoSolicitud.calificada),
      ('rara', EstadoSolicitud.desconocido),
      ('vencida', EstadoSolicitud.vencida),
      ('cotizando', EstadoSolicitud.cotizando),
    ];
    final grupos = agruparActividad(
      recibidas,
      (s) => esActividadTerminada(s.$2),
    );
    expect(grupos.enCurso.map((s) => s.$1), [
      'nueva',
      'con-cita',
      'rara',
      'cotizando',
    ]);
    expect(grupos.terminados.map((s) => s.$1), [
      'reciente-cerrada',
      'terminada',
      'calificada',
      'vencida',
    ]);
  });

  test('CA_020_03 la acción principal depende solo del estado', () {
    AccionPrincipal accion(
      EstadoSolicitud estado, {
      int cotizaciones = 0,
      bool conVisita = true,
    }) => accionPrincipalDe(
      estado,
      totalCotizaciones: cotizaciones,
      tieneVisita: conVisita,
    );
    expect(accion(EstadoSolicitud.enviada), AccionPrincipal.verDetalle);
    expect(
      accion(EstadoSolicitud.cotizando, cotizaciones: 2),
      AccionPrincipal.verYElegir,
    );
    expect(accion(EstadoSolicitud.cotizando), AccionPrincipal.verDetalle);
    expect(accion(EstadoSolicitud.citaConfirmada), AccionPrincipal.verVisita);
    expect(
      accion(EstadoSolicitud.citaConfirmada, conVisita: false),
      AccionPrincipal.verDetalle,
    );
    expect(accion(EstadoSolicitud.terminada), AccionPrincipal.verDetalle);
    expect(accion(EstadoSolicitud.calificada), AccionPrincipal.verDetalle);
    expect(accion(EstadoSolicitud.cancelada), AccionPrincipal.pedirDeNuevo);
    expect(accion(EstadoSolicitud.vencida), AccionPrincipal.pedirDeNuevo);
    expect(
      accion(EstadoSolicitud.desconocido, cotizaciones: 4),
      AccionPrincipal.verDetalle,
    );
  });
}
