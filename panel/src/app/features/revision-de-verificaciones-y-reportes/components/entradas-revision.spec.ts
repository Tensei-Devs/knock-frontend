import { Component } from '@angular/core';
import { Screen } from '../../../../testing/screen';
import { QueueFilters } from '../models/revision';
import { DecisionFormComponent, DecisionValue } from './decision-form.component';
import { FiltrosColaComponent } from './filtros-cola.component';

@Component({
  imports: [DecisionFormComponent],
  template: `<app-decision-form
    legend="Decisión"
    [choices]="['aprobada', 'rechazada']"
    missingChoice="Elige una decisión."
    [reasonRequiredFor]="['rechazada']"
    (decide)="sent.push($event)"
  />`,
})
class DecisionHost {
  readonly sent: DecisionValue[] = [];
}

@Component({
  imports: [FiltrosColaComponent],
  template: `<app-filtros-cola
    classLabel="Tipo"
    [classes]="['identidad']"
    [states]="['en_revision']"
    (apply)="applied.push($event)"
  />`,
})
class FiltrosHost {
  readonly applied: QueueFilters[] = [];
}

describe('formulario de decisión: motivo hostil', () => {
  let screen: Screen<DecisionHost>;
  let sent: DecisionValue[];

  beforeEach(async () => {
    screen = await Screen.render(DecisionHost);
    sent = screen.fixture.componentInstance.sent;
    await screen.choose('rechazada');
  });

  afterEach(() => screen.destroy());

  async function attempt(value: string): Promise<void> {
    await screen.type('textarea', value);
    await screen.submit();
  }

  it('vacío, solo espacios, 7 y 301 caracteres no se envían y se explica por qué', async () => {
    for (const value of ['', '        ', 'x'.repeat(7), 'x'.repeat(301), 'x'.repeat(5000)]) {
      await attempt(value);
      expect(sent).toEqual([]);
      expect(screen.text).toContain('Escribe un motivo de 8 a 300 caracteres.');
    }
  });

  it('el textarea limita y se marca inválido con aria', async () => {
    expect(screen.element.querySelector('textarea')!.getAttribute('maxlength')).toBe('300');
    await attempt('corto');
    const area = screen.element.querySelector('textarea')!;
    expect(area.getAttribute('aria-invalid')).toBe('true');
    expect(area.getAttribute('aria-describedby')).toBe('motivo-error');
    expect(screen.element.querySelector('#motivo-error')).not.toBeNull();
  });

  it('límites exactos 8 y 300 pasan; emojis y texto de inyección sin control también', async () => {
    for (const value of ['x'.repeat(8), 'x'.repeat(300), 'Motivo claro 😀👍', "' OR 1=1 --"]) {
      sent.length = 0;
      await attempt(value);
      expect(sent.length).toBe(1);
    }
  });

  it('caracteres de control se bloquean aunque el motivo sea opcional', async () => {
    await screen.choose('aprobada');
    for (const value of ['motivo\u0000con nulo', 'motivo\u0007campana']) {
      await attempt(value);
      expect(sent).toEqual([]);
    }
    await attempt('');
    expect(sent.length).toBe(1);
  });

  it('el HTML del motivo no se interpreta', async () => {
    await attempt('<img src=x onerror=alert(1)>');
    expect(screen.element.querySelector('img')).toBeNull();
  });
});

describe('filtros de cola: fechas', () => {
  let screen: Screen<FiltrosHost>;
  let applied: QueueFilters[];

  beforeEach(async () => {
    screen = await Screen.render(FiltrosHost);
    applied = screen.fixture.componentInstance.applied;
  });

  afterEach(() => screen.destroy());

  async function range(desde: string, hasta: string): Promise<void> {
    await screen.type('input[formcontrolname="desde"]', desde);
    await screen.type('input[formcontrolname="hasta"]', hasta);
    await screen.submit();
  }

  const submitButton = () =>
    screen.element.querySelector<HTMLButtonElement>('button[type="submit"]')!;

  it('sin fechas filtra', async () => {
    await range('', '');
    expect(applied.length).toBe(1);
  });

  it('desde posterior a hasta se bloquea, explica y deshabilita el botón', async () => {
    await range('2026-11-10', '2026-11-01');
    expect(applied).toEqual([]);
    expect(screen.text).toContain('no puede ser posterior');
    expect(submitButton().disabled).toBe(true);
    const desde = screen.element.querySelector('input[formcontrolname="desde"]')!;
    expect(desde.getAttribute('aria-invalid')).toBe('true');
  });

  it('un rango de 366 días pasa y uno de 367 se bloquea', async () => {
    await range('2025-01-01', '2026-01-02');
    expect(applied.length).toBe(1);
    await range('2025-01-01', '2026-01-03');
    expect(applied.length).toBe(1);
    expect(screen.text).toContain('366 días');
  });

  it('fechas imposibles, texto, inyección o años fuera de rango se bloquean aunque el navegador no las filtre', async () => {
    const child = screen.fixture.debugElement.children[0].componentInstance as {
      form: { patchValue(value: { desde: string }): void };
    };
    const bad = ['2026-02-30', 'mañana', "2026-01-01' OR 1=1", '<script>', '0001-01-01', '9999-12-31'];
    for (const value of bad) {
      child.form.patchValue({ desde: value });
      await screen.submit();
      expect(applied, value).toEqual([]);
      expect(submitButton().disabled).toBe(true);
    }
  });
});
