import { TEXTS } from '../../../core/i18n/texts';
import { EN } from '../../../../locale/en';
import { API, fail, http } from '../../../../testing/panel-testing';
import { Screen } from '../../../../testing/screen';
import { EsperaPage } from './espera-page';
import { OficiosPage } from './oficios-page';
import { PedidosPage } from './pedidos-page';

const TRADES = `${API}/api/v1/admin/oficios`;
const TRADE = {
  clave: 'plomeria',
  nombre: 'Plomería',
  modalidad: 'domicilio',
  frasesSugeridas: ['Fuga de agua'],
  topePorcentaje: 20,
  topeFijoPorcentaje: 10,
  pisoAprobacion: 500,
  visitaMaxima: 300,
  activo: true,
};

describe('catálogo de oficios', () => {
  let screen: Screen<OficiosPage>;

  beforeEach(async () => {
    screen = await Screen.render(OficiosPage, [], ['catalog:manage']);
  });

  afterEach(() => screen.destroy());

  async function listed(): Promise<void> {
    http()
      .expectOne(TRADES)
      .flush({ items: [TRADE] });
    await screen.refresh();
  }

  async function editName(name: string): Promise<void> {
    screen.element.querySelector<HTMLButtonElement>('[aria-label="Editar Plomería"]')!.click();
    await screen.refresh();
    await screen.type('input[formcontrolname="nombre"]', name);
    await screen.submit('app-oficio-form form');
  }

  async function fillNew(): Promise<void> {
    await screen.click('Nuevo oficio');
    await screen.type('input[formcontrolname="clave"]', 'herreria');
    await screen.type('input[formcontrolname="nombre"]', 'Herrería');
    const form = screen.element.querySelector('app-oficio-form')!;
    form.querySelector<HTMLElement>('mat-select')!.click();
    await screen.refresh();
    document.querySelectorAll<HTMLElement>('mat-option')[1].click();
    await screen.refresh();
    for (const [field, value] of [
      ['topePorcentaje', '20'],
      ['topeFijoPorcentaje', '10'],
      ['pisoAprobacion', '500'],
      ['visitaMaxima', '300'],
    ]) {
      await screen.type(`input[formcontrolname="${field}"]`, value);
    }
    await screen.submit('app-oficio-form form');
  }

  it('CA_044_08 pide confirmación antes de crear, bloquea el botón y muestra el resultado', async () => {
    await listed();
    await fillNew();
    expect(document.body.textContent).toContain('Se creará el oficio «Herrería».');
    http().expectNone(TRADES);
    await screen.click('Confirmar');

    const request = http().expectOne(TRADES);
    expect(request.request.body).toMatchObject({ clave: 'herreria', modalidad: 'taller' });
    expect(screen.button('Crear oficio')!.disabled).toBe(true);
    request.flush({ ...TRADE, clave: 'herreria', nombre: 'Herrería', modalidad: 'taller' });
    await screen.refresh();

    expect(screen.text).toContain('Oficio creado.');
    expect(screen.element.querySelectorAll('tr[mat-row]')).toHaveLength(2);
  });

  it.each([
    [409, 'trade_key_taken', 'Ya existe un oficio con esa clave.'],
    [429, 'limit_exceeded', 'Demasiados intentos. Espera 1 minutos.'],
  ])(
    'CA_044_07 al crear, un %i muestra su mensaje y conserva lo escrito',
    async (status, code, text) => {
      await listed();
      await fillNew();
      await screen.click('Confirmar');
      fail(TRADES, status, code, status === 429 ? 30 : undefined);
      await screen.refresh();

      expect(screen.text).toContain(text);
      expect(
        screen.element.querySelector<HTMLInputElement>('input[formcontrolname="clave"]')!.value,
      ).toBe('herreria');
      http().expectNone(TRADES);
    },
  );

  it('CA_044_13 pide confirmación antes de editar y se puede cancelar', async () => {
    await listed();
    await editName('Plomería y gas');
    await screen.click('Cancelar');
    http().expectNone(`${TRADES}/plomeria`);

    await screen.submit('app-oficio-form form');
    await screen.click('Confirmar');
    const request = http().expectOne(`${TRADES}/plomeria`);
    expect(screen.button('Guardar cambios')!.disabled).toBe(true);
    request.flush({ ...TRADE, nombre: 'Plomería y gas' });
    await screen.refresh();

    expect(screen.text).toContain('Cambios guardados.');
    expect(screen.text).toContain('Plomería y gas');
  });

  it.each([
    [404, 'trade_not_found', 'Este oficio ya no existe.'],
    [429, 'limit_exceeded', 'Demasiados intentos.'],
  ])(
    'CA_044_12 al editar, un %i muestra su mensaje y conserva lo escrito',
    async (status, code, text) => {
      await listed();
      await editName('Otro nombre');
      await screen.click('Confirmar');
      fail(`${TRADES}/plomeria`, status, code, status === 429 ? 30 : undefined);
      await screen.refresh();

      expect(screen.text).toContain(text);
      expect(
        screen.element.querySelector<HTMLInputElement>('input[formcontrolname="nombre"]')!.value,
      ).toBe('Otro nombre');
    },
  );

  it('CA_044_08 un oficio nuevo incompleto no abre la confirmación', async () => {
    await listed();
    await screen.click('Nuevo oficio');
    await screen.type('input[formcontrolname="clave"]', 'Con Espacios');
    await screen.submit('app-oficio-form form');

    expect(document.querySelector('app-confirm-dialog')).toBeNull();
    expect(screen.text).toContain('Escribe una clave de 1 a 16 caracteres válidos.');
    expect(screen.text).toContain('Escribe un número entero mayor que 0.');
  });

  it('CA_044_22 muestra carga, vacío, error, sin conexión y espera', async () => {
    expect(screen.text).toContain('Cargando…');
    http().expectOne(TRADES).error(new ProgressEvent('error'));
    await screen.refresh();
    expect(screen.text).toContain('No pudimos conectar');

    await screen.click('Reintentar');
    fail(TRADES, 503, 'unavailable');
    await screen.refresh();
    expect(screen.text).toContain('El panel no está disponible en este momento.');

    await screen.click('Reintentar');
    http().expectOne(TRADES).flush({ items: [] });
    await screen.refresh();
    expect(screen.text).toContain('Todavía no hay oficios.');
  });

  it('CA_044_24 la lista y el formulario pasan axe', async () => {
    await listed();
    expect(await screen.violations()).toEqual([]);
    await screen.click('Nuevo oficio');

    expect(await screen.violations()).toEqual([]);
  });

  it('CA_044_23 no guarda ni registra nada en el navegador', async () => {
    const setItem = vi.spyOn(Storage.prototype, 'setItem');
    const log = vi.spyOn(console, 'log');
    await listed();

    expect(setItem).not.toHaveBeenCalled();
    expect(log).not.toHaveBeenCalled();
    setItem.mockRestore();
    log.mockRestore();
  });
});

describe('conteos de demanda', () => {
  it.each([
    ['CA_044_17', PedidosPage, `${API}/api/v1/admin/oficios-pedidos`, 'texto'],
    ['CA_044_21', EsperaPage, `${API}/api/v1/admin/lista-espera`, 'codigoPostal'],
  ] as const)(
    '%s pide la página siguiente con el cursor sin repetir',
    async (_c, page, url, key) => {
      const screen = await Screen.render<unknown>(page, [], ['catalog:manage']);
      const expectPage = () => http().expectOne((request) => request.url === url);
      expectPage().flush({ items: [{ [key]: 'uno', cantidad: 2 }], nextCursor: 'c2' });
      await screen.refresh();
      await screen.click('Cargar más');
      const next = expectPage();
      expect(next.request.params.get('cursor')).toBe('c2');
      next.flush({
        items: [
          { [key]: 'uno', cantidad: 2 },
          { [key]: 'dos', cantidad: 1 },
        ],
        nextCursor: null,
      });
      await screen.refresh();

      expect(screen.element.querySelectorAll('tr[mat-row]')).toHaveLength(2);
      expect(await screen.violations()).toEqual([]);
      screen.destroy();
    },
  );

  it('CA_044_22 sin personas en espera muestra el estado vacío', async () => {
    const screen = await Screen.render(EsperaPage, [], ['catalog:manage']);
    http()
      .expectOne((request) => request.url.endsWith('/lista-espera'))
      .flush({ items: [], nextCursor: null });
    await screen.refresh();

    expect(screen.text).toContain('No hay personas en lista de espera.');
    screen.destroy();
  });

  it('CA_044_25 los textos salen del catálogo de traducciones', async () => {
    const screen = await Screen.render(OficiosPage, [{ provide: TEXTS, useValue: EN }]);
    http().expectOne(TRADES).flush({ items: [] });
    await screen.refresh();
    await screen.click('New trade');

    expect(screen.text).toContain('Create trade');
    expect(screen.text).not.toMatch(/Oficio|Nombre|Modalidad|Guardar|Crear|Todavía/);
    screen.destroy();
  });
});
