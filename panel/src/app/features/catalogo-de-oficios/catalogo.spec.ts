import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { RouterTestingHarness } from '@angular/router/testing';
import {
  API,
  fail,
  http,
  openTestSession,
  panelTestProviders,
} from '../../../testing/panel-testing';
import { routes } from '../../app.routes';
import { Permission } from '../../core/auth/permiso';
import { SessionStore } from '../../core/auth/almacen-sesion';
import { SesionPanelService } from '../../core/auth/sesion-panel.service';
import { menuFor } from '../../core/layout/menu';
import { TradeDraft } from './models/catalogo';
import { CatalogoService } from './services/catalogo.service';

const TRADES = `${API}/api/v1/admin/oficios`;
const REQUESTED = `${API}/api/v1/admin/oficios-pedidos`;
const WAITLIST = `${API}/api/v1/admin/lista-espera`;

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
const DRAFT: TradeDraft = {
  clave: TRADE.clave,
  nombre: TRADE.nombre,
  modalidad: TRADE.modalidad,
  frases: ' Fuga de agua \n\n',
  topePorcentaje: TRADE.topePorcentaje,
  topeFijoPorcentaje: TRADE.topeFijoPorcentaje,
  pisoAprobacion: TRADE.pisoAprobacion,
  visitaMaxima: TRADE.visitaMaxima,
  activo: TRADE.activo,
};

describe('servicio del catálogo sobre el cliente generado', () => {
  let service: CatalogoService;

  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
    TestBed.inject(Router).navigateByUrl = vi.fn().mockResolvedValue(true);
    openTestSession('catalog:manage');
    service = TestBed.inject(CatalogoService);
  });

  afterEach(() => {
    TestBed.inject(SesionPanelService).reset();
    http().verify();
  });

  it('CA_044_01 la lista devuelve solo los campos del contrato', async () => {
    const listing = service.list();
    http()
      .expectOne(TRADES)
      .flush({ items: [{ ...TRADE, interno: 'no' }] });

    expect(await listing).toEqual([TRADE]);
  });

  it('CA_044_04 crear manda el cuerpo del contrato y devuelve el oficio', async () => {
    const creating = service.create(DRAFT);
    const request = http().expectOne(TRADES);
    expect(request.request.method).toBe('POST');
    expect(request.request.body).toEqual(TRADE);
    request.flush({ ...TRADE, interno: 'no' });

    expect(await creating).toEqual(TRADE);
  });

  it('CA_044_09 editar va con la clave en la ruta y sin cambiarla', async () => {
    const updating = service.update('plomeria', { ...DRAFT, visitaMaxima: null });
    const request = http().expectOne(`${TRADES}/plomeria`);
    expect(request.request.method).toBe('PUT');
    expect(request.request.body).toEqual({ ...TRADE, clave: null, visitaMaxima: null });
    request.flush(TRADE);

    expect(await updating).toEqual(TRADE);
  });

  it('CA_044_14 los oficios pedidos son texto y cantidad', async () => {
    const listing = service.requested('c1');
    const request = http().expectOne((r) => r.url === REQUESTED);
    expect(request.request.params.get('cursor')).toBe('c1');
    request.flush({ items: [{ texto: 'herrero', cantidad: '3', sub: 'no' }], nextCursor: null });

    expect(await listing).toEqual({
      items: [{ texto: 'herrero', cantidad: 3 }],
      nextCursor: null,
    });
  });

  it('CA_044_18 la lista de espera es código postal y cantidad, sin celulares', async () => {
    const listing = service.waitlist();
    http()
      .expectOne((r) => r.url === WAITLIST)
      .flush({
        items: [{ codigoPostal: '42000', cantidad: 2, celular: '5500000000' }],
        nextCursor: 'c2',
      });

    expect(await listing).toEqual({
      items: [{ codigoPostal: '42000', cantidad: 2 }],
      nextCursor: 'c2',
    });
  });

  const CALLS = [
    ['CA_044_03', TRADES, (s: CatalogoService) => s.list()],
    ['CA_044_06', TRADES, (s: CatalogoService) => s.create(DRAFT)],
    ['CA_044_11', `${TRADES}/plomeria`, (s: CatalogoService) => s.update('plomeria', DRAFT)],
    ['CA_044_16', REQUESTED, (s: CatalogoService) => s.requested()],
    ['CA_044_20', WAITLIST, (s: CatalogoService) => s.waitlist()],
  ] as const;

  it.each(CALLS)('%s un 401 revoca la sesión local y vuelve al acceso', async (_c, url, call) => {
    const outcome = call(service).catch(() => 'rechazada');
    fail(url, 401);

    expect(await outcome).toBe('rechazada');
    expect(TestBed.inject(SessionStore).session()).toBeNull();
  });

  it.each(CALLS)('%s un 403 insufficient_permission no revoca la sesión', async (_c, url, call) => {
    const outcome = call(service).catch(() => 'rechazada');
    fail(url, 403, 'insufficient_permission');

    expect(await outcome).toBe('rechazada');
    expect(TestBed.inject(SessionStore).session()).not.toBeNull();
    expect(TestBed.inject(Router).navigateByUrl).toHaveBeenCalledWith('/sin-permiso');
  });
});

describe('rutas del catálogo', () => {
  async function visit(path: string, permission: Permission): Promise<string> {
    TestBed.resetTestingModule();
    TestBed.configureTestingModule({ providers: [provideRouter(routes), ...panelTestProviders()] });
    openTestSession(permission);
    const harness = await RouterTestingHarness.create();
    await harness.navigateByUrl(path);
    const url = TestBed.inject(Router).url;
    TestBed.inject(SesionPanelService).reset();
    return url;
  }

  it.each([
    ['CA_044_02', '/catalogo'],
    ['CA_044_05', '/catalogo'],
    ['CA_044_10', '/catalogo'],
    ['CA_044_15', '/catalogo/pedidos'],
    ['CA_044_19', '/catalogo/espera'],
  ])('%s %s exige catalog:manage y el menú lo respeta', async (_case, path) => {
    expect(await visit(path, 'metrics:read')).toBe('/sin-permiso');
    expect(await visit(path, 'catalog:manage')).toBe(path);
    expect(menuFor(['metrics:read']).some((item) => item.path === '/catalogo')).toBe(false);
    expect(menuFor(['catalog:manage']).map((item) => item.path)).toEqual(['/catalogo']);
  });
});
