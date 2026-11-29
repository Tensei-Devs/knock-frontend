// Spec 045, CA-01: el recorrido simulado del cliente de la maqueta (chatear,
// elegir una cotización, mover, cancelar, calificar, filtrar y programar la
// eliminación de la cuenta) cambia lo que sus pantallas muestran.
import 'package:app/features/maqueta/datos.dart';
import 'package:app/features/maqueta/estado.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../soporte/preparar_maqueta.dart';

Future<void> _pasan(WidgetTester tester, int ms) =>
    tester.pump(Duration(milliseconds: ms));

void main() {
  prepararPruebasDeMaqueta();

  testWidgets('CA_045_01 un mensaje se marca leído y recibe respuesta', (
    tester,
  ) async {
    final pid = maq.job('j1')!.quotes.first.pid;
    maq.sendMsg(pid, 'Hola');
    final hilo = maq.threads[pid]!;
    final enviado = hilo.last;
    expect(enviado.s, 'me');

    await _pasan(tester, 700);
    expect(enviado.read, isTrue);
    expect(maq.typing[pid], isTrue);

    await _pasan(tester, 1500);
    expect(hilo.last.s, 'p');
    expect(maq.typing[pid], isFalse);
    expect(maq.unread[pid], greaterThan(0));
    maq.openChat(pid);
    expect(maq.unread[pid], isNull);
    maq.resetAll();
  });

  testWidgets('CA_045_01 bloquear quita la conversación y se puede deshacer', (
    tester,
  ) async {
    final pid = maq.job('j1')!.quotes.first.pid;
    maq.sendMsg(pid, 'Hola');
    await _pasan(tester, 2200);
    expect(maq.convIds(), contains(pid));
    maq.block(pid);
    expect(maq.convIds(), isNot(contains(pid)));
    maq.unblock(pid);
    expect(maq.convIds(), contains(pid));
    maq.resetAll();
  });

  testWidgets('CA_045_01 elegir, aprobar el nuevo precio y terminar', (
    tester,
  ) async {
    final j = maq.job('j1')!;
    final q = j.quotes.firstWhere((x) => x.kind == 'rango');
    maq.accept('j1', q.pid);
    expect(j.status, provs[q.pid]!.taller ? 'cita' : 'visita');
    expect(j.price, q.price);
    expect(maq.accepted(q.pid), isTrue);
    // Quien no se eligió ve su conversación cerrada.
    expect(
      j.quotes.where((x) => x.pid != q.pid).map((x) => j.closed[x.pid]),
      everyElement(isTrue),
    );

    if (j.status == 'visita') {
      await _pasan(tester, 20000);
      expect(j.adjust!.status, 'pending');
      maq.adjOk('j1');
      expect(j.adjust!.status, 'ok');
      await _pasan(tester, 20000);
    } else {
      await _pasan(tester, 40000);
    }
    expect(j.status, 'terminado');
    expect(j.rated, 0);
  });

  testWidgets('CA_045_01 rechazar el nuevo precio cancela sin terminar', (
    tester,
  ) async {
    final j = maq.job('j1')!;
    final q = j.quotes.firstWhere(
      (x) => x.kind == 'rango' && !provs[x.pid]!.taller,
    );
    maq.accept('j1', q.pid);
    await _pasan(tester, 20000);
    maq.adjNo('j1');
    expect(j.status, 'cancelado');
    expect(j.cancelNote, 'Cancelado sin costo.');
    await _pasan(tester, 20000);
    expect(j.status, 'cancelado');
  });

  testWidgets('CA_045_01 la cita se mueve cuando el experto confirma', (
    tester,
  ) async {
    final j = maq.job('j2')!;
    final antes = j.time;
    maq.reprog('j2', 2, '16:00');
    expect(j.time, antes);
    expect(j.resched, isNotNull);

    await _pasan(tester, 5000);
    expect(j.time, '16:00');
    expect(j.resched, isNull);
    maq.resetAll();
  });

  testWidgets('CA_045_01 cancelar avisa si fue con menos de 24 h', (
    tester,
  ) async {
    final j = maq.job('j2')!;
    j.when = 'Hoy, 1 de enero';
    maq.cancelJob('j2');
    expect(j.status, 'cancelado');
    expect(j.cancelNote, contains('menos de 24 h'));

    final otro = maq.job('j3')!;
    otro.when = 'Viernes 5';
    maq.cancelJob('j3');
    expect(otro.cancelNote, 'Cancelado por ti sin costo.');
    maq.resetAll();
  });

  test('CA_045_01 calificar puede guardar al experto', () {
    final j = maq.job('j4')!;
    maq.saved[j.pid!] = false;
    maq.rate('j4', 4, true);
    expect(j.rated, 4);
    expect(maq.saved[j.pid!], isTrue);
    maq.toggleSave(j.pid!);
    expect(maq.saved[j.pid!], isFalse);
    maq.report('j4', 'El trabajo no se terminó');
    expect(j.dispute, isTrue);
  });

  test('CA_045_01 los filtros solo dejan a quien los cumple', () {
    maq.sCat = provs.values.first.cat;
    final todos = maq.results();
    expect(todos, isNotEmpty);
    expect(maq.nFilters, 0);
    maq.sF['cal'] = true;
    maq.sF['dist'] = true;
    expect(maq.nFilters, 2);
    expect(maq.results().every((p) => p.rate >= 4.5 && p.km <= 5), isTrue);
    expect(maq.results().length, lessThanOrEqualTo(todos.length));
  });

  test('CA_045_01 programar la eliminación cancela lo pendiente', () {
    expect(maq.pendingItems(), isNotEmpty);
    maq.scheduleDelete();
    expect(maq.delAt, isNotNull);
    expect(
      maq.jobs.where((j) => !j.real).map((j) => j.status),
      everyElement(anyOf('terminado', 'cancelado')),
    );
    maq.cancelDelete();
    expect(maq.delAt, isNull);
  });
}
