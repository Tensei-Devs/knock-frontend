// Spec 045, CA-01: el recorrido simulado del técnico de la maqueta (cotizar,
// que el cliente acepte, mover, cancelar y cerrar una visita y la verificación
// opcional) cambia lo que sus pantallas muestran.
import 'package:app/features/maqueta/estado.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/preparar_maqueta.dart';

/// Deja correr los temporizadores de la simulación.
Future<void> _pasan(WidgetTester tester, int ms) =>
    tester.pump(Duration(milliseconds: ms));

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_01 al aceptar la cotización aparece la visita', (
    tester,
  ) async {
    final pv = maq.pv;
    final r = pv.req('r7')!;
    final visitas = pv.visits.length;
    pv.sendQuote(r);
    expect(r.k, 'proceso');
    expect(r.nota, contains('esperando respuesta'));
    expect(pv.visita('vr7'), isNull);

    await _pasan(tester, 9000);
    expect(r.k, 'aceptada');
    expect(pv.visits, hasLength(visitas + 1));
    expect(pv.visita('vr7')!.titulo, 'Llave de la regadera');
    maq.resetAll();
  });

  testWidgets('CA_045_01 la visita se mueve solo cuando el cliente confirma', (
    tester,
  ) async {
    final pv = maq.pv;
    final v = pv.visita('vr1')!;
    pv.reprogVisit('vr1', 2, '12:00');
    expect(v.time, '10:00');
    expect(v.resched, isNotNull);

    await _pasan(tester, 4000);
    expect(v.d, 2);
    expect(v.time, '12:00');
    expect(v.resched, isNull);
    expect(pv.notifs.first.title, 'Visita reprogramada');
    maq.resetAll();
  });

  testWidgets('CA_045_01 cancelar distingue al cliente ausente', (
    tester,
  ) async {
    final pv = maq.pv;
    pv.cancelVisit('vr1', absent: true);
    expect(pv.visita('vr1')!.done, isTrue);
    expect(pv.visita('vr1')!.closed, 'ausente');
    pv.cancelVisit('vr1', absent: false);
    expect(pv.visita('vr1')!.closed, 'cancelada');
    maq.resetAll();
  });

  testWidgets('CA_045_01 un ajuste sobre el tope espera la aprobación', (
    tester,
  ) async {
    final pv = maq.pv;
    final v = pv.visita('vr1')!;
    final precio = v.price;
    pv.adjust('vr1', 5000, 'Cambio de pieza');
    expect(v.fin, contains('esperando aprobación'));
    expect(v.price, precio);

    await _pasan(tester, 5000);
    expect(v.price, r'$5000');
    expect(v.fin, contains('Aprobado'));
    maq.resetAll();
  });

  testWidgets('CA_045_01 un ajuste dentro del tope se registra al momento', (
    tester,
  ) async {
    final pv = maq.pv;
    pv.adjust('vr1', 500, 'Pieza pequeña');
    expect(pv.visita('vr1')!.price, r'$500');
    expect(pv.visita('vr1')!.fin, contains('dentro del tope'));
    maq.resetAll();
  });

  testWidgets('CA_045_01 cerrar el servicio lo termina y llega la opinión', (
    tester,
  ) async {
    final pv = maq.pv;
    final opiniones = pv.reviews.length;
    pv.closeJob('vr1', ['foto-1']);
    expect(pv.visita('vr1')!.done, isTrue);
    expect(pv.req('r1')!.k, 'fin');
    expect(pv.works.first.img, 'foto-1');

    await _pasan(tester, 4000);
    expect(pv.reviews, hasLength(opiniones + 1));
    expect(pv.reviews.first.s, 5);
    maq.resetAll();
  });

  test('CA_045_01 la verificación se ofrece una vez y se puede saltar', () {
    final pv = maq.pv;
    var ofrecida = 0;
    var continuada = 0;
    var idas = 0;
    bool pedir({bool soft = true}) => pv.needVerif(
      'cotizar',
      () => continuada++,
      openSheet: () => ofrecida++,
      goVerif: () => idas++,
      soft: soft,
    );

    expect(pedir(), isTrue);
    expect(ofrecida, 1);
    pv.verifSkip();
    expect(continuada, 1);
    expect(pedir(), isFalse);
    expect(ofrecida, 1);
    expect(pedir(soft: false), isTrue);
    expect(idas, 1);

    pv.status = 'verificado';
    expect(pedir(soft: false), isFalse);
  });

  test('CA_045_01 cada estado de verificación tiene su texto', () {
    final pv = maq.pv;
    String con(String estado, [String nivel = '']) {
      pv.status = estado;
      pv.level = nivel;
      return pv.verifLabel();
    }

    expect(con('verificado', 'completo'), 'Verificada · validada con el INE');
    expect(con('verificado'), 'Verificada · básica');
    expect(con('pendiente'), 'En revisión');
    expect(con('revision'), 'Revisión manual · hasta 24 h');
    expect(con('rechazado'), startsWith('No se pudo verificar'));
    expect(con('ninguno'), startsWith('Sin verificar'));
    expect(pv.dayLabel(0), 'Hoy');
    expect(pv.dayLabel(1), 'Mañana');
  });
}
