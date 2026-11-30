import { TEXTS } from '../../../core/i18n/texts';
import { EN } from '../../../../locale/en';
import { API, fail, http } from '../../../../testing/panel-testing';
import { Screen } from '../../../../testing/screen';
import { ReportesPage } from './reportes-page';

const LIST = `${API}/api/v1/admin/reportes`;
const DECISION = `${LIST}/r1/decision`;

function report(id: string) {
  return {
    id,
    motivo: 'Motivo de prueba',
    descripcion: 'Descripción ficticia',
    gravedad: null,
    estado: 'abierto',
    creadoEn: '2026-11-29T10:00:00Z',
    prioridad: null,
  };
}

function expectList() {
  return http().expectOne((request) => request.url === LIST);
}

describe('cola y decisión de reportes', () => {
  let screen: Screen<ReportesPage>;

  beforeEach(async () => {
    screen = await Screen.render(ReportesPage, [], ['reports:resolve']);
  });

  afterEach(() => screen.destroy());

  async function listed(next: string | null = null): Promise<void> {
    expectList().flush({ items: [report('r1')], nextCursor: next });
    await screen.refresh();
  }

  async function decide(severity: string, reason: string): Promise<void> {
    await screen.click('Resolver');
    await screen.choose(severity);
    await screen.type('textarea', reason);
    await screen.submit('app-decision-form form');
  }

  it('CA_043_17 pide la página siguiente con el cursor y no repite reportes', async () => {
    await listed('c2');
    await screen.click('Cargar más');
    const next = expectList();
    expect(next.request.params.get('cursor')).toBe('c2');
    next.flush({ items: [report('r1'), report('r2')], nextCursor: null });
    await screen.refresh();

    expect(screen.element.querySelectorAll('mat-card')).toHaveLength(2);
  });

  it('CA_043_22 confirma antes de decidir, bloquea el botón y muestra el resultado', async () => {
    await listed();
    await decide('media', 'Motivo suficiente');
    expect(document.body.textContent).toContain('se decidirá como «Media»');
    http().expectNone(DECISION);

    await screen.click('Confirmar');
    const request = http().expectOne(DECISION);
    expect(screen.button('Enviar decisión')!.disabled).toBe(true);
    request.flush({
      id: 'r1',
      estado: 'decidido',
      gravedad: 'media',
      respuesta: 'advertencia',
      prioridad: 'normal',
    });
    await screen.refresh();

    expect(screen.text).toContain('Decisión registrada.');
    expect(screen.text).toContain('Advertencia');
    expect(screen.text).toContain('Decidido');
  });

  it.each([
    [404, 'report_not_found', 'Este reporte ya no existe.'],
    [409, 'report_already_decided', 'Este reporte ya estaba decidido.'],
    [429, 'limit_exceeded', 'Demasiados intentos. Espera 1 minutos.'],
  ])('CA_043_21 un %i muestra su mensaje, conserva lo escrito y no reintenta', async (status, code, text) => {
    await listed();
    await decide('alta', 'Motivo suficiente');
    await screen.click('Confirmar');
    fail(DECISION, status, code, status === 429 ? 30 : undefined);
    await screen.refresh();

    expect(screen.text).toContain(text);
    expect(screen.element.querySelector('textarea')!.value).toBe('Motivo suficiente');
    http().expectNone(DECISION);
  });

  it('CA_043_23 sin reportes muestra el estado vacío', async () => {
    expectList().flush({ items: [], nextCursor: null });
    await screen.refresh();

    expect(screen.text).toContain('No hay reportes con estos filtros.');
  });

  it('CA_043_25 la cola con su decisión pasa axe', async () => {
    await listed();
    await screen.click('Resolver');

    expect(await screen.violations()).toEqual([]);
  });

  it('CA_043_24 no guarda ni registra el texto de los reportes', async () => {
    const setItem = vi.spyOn(Storage.prototype, 'setItem');
    const log = vi.spyOn(console, 'log');
    await listed();

    expect(setItem).not.toHaveBeenCalled();
    expect(log).not.toHaveBeenCalled();
    setItem.mockRestore();
    log.mockRestore();
  });
});

describe('textos de la revisión', () => {
  it('CA_043_26 salen del catálogo: con otro idioma no queda texto fijo en español', async () => {
    const screen = await Screen.render(ReportesPage, [{ provide: TEXTS, useValue: EN }]);
    expectList().flush({ items: [report('r1')], nextCursor: 'c2' });
    await screen.refresh();
    await screen.click('Resolve');

    expect(screen.text).toContain('Send decision');
    expect(screen.text).not.toMatch(/Reportes|Gravedad|Resolver|Cargar|Enviar|Crítica/);
    screen.destroy();
  });
});
