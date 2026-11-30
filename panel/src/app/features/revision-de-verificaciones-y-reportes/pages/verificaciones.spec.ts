import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { API, fail, http } from '../../../../testing/panel-testing';
import { Screen } from '../../../../testing/screen';
import { VerificacionPage } from './verificacion-page';
import { VerificacionesPage } from './verificaciones-page';

const LIST = `${API}/api/v1/admin/verificaciones`;
const ID = '0123456789abcdef01234567';
const DETAIL = `${LIST}/${ID}`;
const DECISION = `${DETAIL}/decision`;
const ROUTE = {
  provide: ActivatedRoute,
  useValue: { snapshot: { paramMap: convertToParamMap({ id: ID }) } },
};

function item(id: string) {
  return {
    id,
    tipo: 'identidad',
    nivel: 'doble',
    estado: 'en_revision',
    enviadaEn: '2026-11-29T10:00:00Z',
  };
}

const PHOTOS = [
  { tipo: 'selfie', url: 'https://blob.invalid/firma-secreta', venceEn: '2026-11-30T10:05:00Z' },
];

function expectList() {
  return http().expectOne((request) => request.url === LIST);
}

describe('cola de verificaciones', () => {
  let screen: Screen<VerificacionesPage>;

  beforeEach(async () => {
    screen = await Screen.render(VerificacionesPage);
  });

  afterEach(() => screen.destroy());

  it('CA_043_04 pide la página siguiente con el cursor y no repite elementos', async () => {
    expectList().flush({ items: [item('a1'), item('a2')], nextCursor: 'c2' });
    await screen.refresh();
    await screen.click('Cargar más');
    const next = expectList();
    expect(next.request.params.get('cursor')).toBe('c2');
    next.flush({ items: [item('a2'), item('a3')], nextCursor: null });
    await screen.refresh();

    expect(screen.element.querySelectorAll('tr[mat-row]')).toHaveLength(3);
    expect(screen.button('Cargar más')).toBeUndefined();
  });

  it('CA_043_23 muestra carga, vacío, error, sin conexión y espera', async () => {
    expect(screen.text).toContain('Cargando…');
    expectList().flush({ items: [], nextCursor: null });
    await screen.refresh();
    expect(screen.text).toContain('No hay verificaciones con estos filtros.');

    await screen.submit();
    expectList().error(new ProgressEvent('error'));
    await screen.refresh();
    expect(screen.text).toContain('No pudimos conectar');

    await screen.click('Reintentar');
    fail(LIST, 500);
    await screen.refresh();
    expect(screen.text).toContain('El panel no está disponible en este momento.');
    expect(screen.text).not.toContain('cuerpo-que-nunca-se-muestra');

    await screen.click('Reintentar');
    fail(LIST, 429, 'limit_exceeded', 90);
    await screen.refresh();
    expect(screen.text).toContain('Demasiados intentos. Espera 2 minutos.');
    expect(screen.button('Reintentar')!.disabled).toBe(true);
    http().expectNone((request) => request.url === LIST);
  });

  it('CA_043_25 la cola pasa axe, con filtros etiquetados y acciones con nombre', async () => {
    expectList().flush({ items: [item('a1')], nextCursor: null });
    await screen.refresh();

    expect(await screen.violations()).toEqual([]);
    expect(screen.element.querySelector('a[aria-label="Abrir a1"]')).not.toBeNull();
  });
});

describe('detalle y decisión de una verificación', () => {
  let screen: Screen<VerificacionPage>;

  beforeEach(async () => {
    screen = await Screen.render(VerificacionPage, [ROUTE], ['verification:review']);
  });

  afterEach(() => screen.destroy());

  async function opened(): Promise<void> {
    http().expectOne(DETAIL).flush({ ...item(ID), fotos: PHOTOS });
    await screen.refresh();
  }

  async function reject(reason: string): Promise<void> {
    await screen.choose('rechazada');
    await screen.type('textarea', reason);
    await screen.submit();
  }

  it('CA_043_24 no muestra, guarda ni registra los enlaces firmados de las fotos', async () => {
    const setItem = vi.spyOn(Storage.prototype, 'setItem');
    const log = vi.spyOn(console, 'log');
    await opened();

    expect(screen.element.innerHTML).not.toContain('blob.invalid');
    expect(screen.element.querySelector('img')).toBeNull();
    expect(screen.text).toContain('el enlace del servidor entrega el archivo cifrado');
    expect(setItem).not.toHaveBeenCalled();
    expect(log).not.toHaveBeenCalled();
    setItem.mockRestore();
    log.mockRestore();
  });

  it.each([
    [404, 'verification_not_found', 'Esta verificación ya no existe.'],
    [410, 'photos_destroyed', 'Las fotos de esta verificación ya se destruyeron.'],
  ])('CA_043_08 al abrir, un %i %s muestra su mensaje', async (status, code, text) => {
    fail(DETAIL, status, code);
    await screen.refresh();

    expect(screen.text).toContain(text);
  });

  it('CA_043_08 al abrir, un 429 respeta Retry-After y no reintenta solo', async () => {
    fail(DETAIL, 429, 'limit_exceeded', 60);
    await screen.refresh();

    expect(screen.button('Reintentar')!.disabled).toBe(true);
    http().expectNone(DETAIL);
  });

  it('CA_043_13 pide confirmación, no envía si se cancela y bloquea el botón al enviar', async () => {
    await opened();
    await reject('Documento ilegible');
    expect(document.body.textContent).toContain('La verificación quedará rechazada.');
    http().expectNone(DECISION);
    await screen.click('Cancelar');
    http().expectNone(DECISION);

    await screen.submit();
    await screen.click('Confirmar');
    const request = http().expectOne(DECISION);
    expect(request.request.body).toEqual({ decision: 'rechazada', motivo: 'Documento ilegible' });
    expect(screen.button('Enviar decisión')!.disabled).toBe(true);

    request.flush({ id: ID, estado: 'no_verificada', decididaEn: '2026-11-30T10:00:00Z' });
    await screen.refresh();
    expect(screen.text).toContain('Decisión registrada.');
    expect(screen.text).toContain('No verificada');
    expect(screen.button('Enviar decisión')).toBeUndefined();
  });

  it('CA_043_13 rechazar sin motivo suficiente no abre la confirmación', async () => {
    await opened();
    await reject('corto');

    expect(screen.text).toContain('Escribe un motivo de 8 a 300 caracteres.');
    expect(document.querySelector('app-confirm-dialog')).toBeNull();
  });

  it.each([
    [404, 'verification_not_found', 'Esta verificación ya no existe.'],
    [409, 'verification_already_decided', 'ya tiene una decisión o no está en revisión'],
    [429, 'limit_exceeded', 'Demasiados intentos. Espera 1 minutos.'],
  ])('CA_043_12 al decidir, un %i muestra su mensaje y conserva lo escrito', async (status, code, text) => {
    await opened();
    await reject('Documento ilegible');
    await screen.click('Confirmar');
    fail(DECISION, status, code, status === 429 ? 30 : undefined);
    await screen.refresh();

    expect(screen.text).toContain(text);
    expect(screen.element.querySelector('textarea')!.value).toBe('Documento ilegible');
    http().expectNone(DECISION);
  });

  it('CA_043_25 el detalle pasa axe y la decisión se opera con controles nativos', async () => {
    await opened();

    expect(await screen.violations()).toEqual([]);
    expect(screen.element.querySelector('textarea')).not.toBeNull();
    expect(screen.element.querySelectorAll('input[type="radio"]')).toHaveLength(2);
  });
});
