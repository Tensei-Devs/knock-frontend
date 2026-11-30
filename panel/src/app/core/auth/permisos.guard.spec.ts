import { HttpClient } from '@angular/common/http';
import { Component } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { RouterTestingHarness } from '@angular/router/testing';
import {
  API,
  fail,
  http,
  openTestSession,
  panelTestProviders,
  settle,
} from '../../../testing/panel-testing';
import { menuFor } from '../layout/menu';
import { SessionStore } from './almacen-sesion';
import { permisosGuard } from './permisos.guard';
import { SesionPanelService } from './sesion-panel.service';

@Component({ template: 'pantalla' })
class Screen {}

describe('guarda por permiso', () => {
  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [
        provideRouter([
          {
            path: 'catalogo',
            component: Screen,
            canActivate: [permisosGuard],
            data: { permiso: 'catalog:manage' },
          },
          { path: 'sin-datos', component: Screen, canActivate: [permisosGuard] },
          { path: 'sin-permiso', component: Screen },
          { path: 'acceso', component: Screen },
        ]),
        ...panelTestProviders(),
      ],
    });
  });

  afterEach(() => TestBed.inject(SesionPanelService).reset());

  async function visit(path: string): Promise<string> {
    const harness = await RouterTestingHarness.create();
    await harness.navigateByUrl(path);
    return TestBed.inject(Router).url;
  }

  it('CA_023_04 deja pasar a quien tiene el permiso', async () => {
    openTestSession('catalog:manage');
    expect(await visit('/catalogo')).toBe('/catalogo');
  });

  it('CA_023_04 sin el permiso redirige a Sin permiso', async () => {
    openTestSession('metrics:read');
    expect(await visit('/catalogo')).toBe('/sin-permiso');
  });

  it('CA_023_04 una ruta sin permiso declarado se deniega', async () => {
    openTestSession('catalog:manage');
    expect(await visit('/sin-datos')).toBe('/sin-permiso');
  });

  it('CA_023_04 sin sesión ni cookie válida vuelve al acceso', async () => {
    const harness = await RouterTestingHarness.create();
    const navigation = harness.navigateByUrl('/catalogo');
    for (let attempt = 0; attempt < 2; attempt++) {
      await settle();
      await settle();
      fail(`${API}/api/v1/panel/sesion/renovar`, 401, 'invalid_session');
    }
    await navigation;

    expect(TestBed.inject(Router).url).toBe('/acceso');
    expect(TestBed.inject(SesionPanelService).notice()).toBeNull();
  });

  it('CA_023_04 un 403 insufficient_permission muestra Sin permiso sin cerrar la sesión', () => {
    openTestSession('catalog:manage');
    const navigate = vi.fn().mockResolvedValue(true);
    TestBed.inject(Router).navigateByUrl = navigate as unknown as Router['navigateByUrl'];
    TestBed.inject(HttpClient)
      .get(`${API}/api/v1/admin/oficios`)
      .subscribe({ error: () => undefined });
    fail(`${API}/api/v1/admin/oficios`, 403, 'insufficient_permission');

    expect(navigate).toHaveBeenCalledWith('/sin-permiso');
    expect(TestBed.inject(SessionStore).session()).not.toBeNull();
  });

  it('CA_023_04 el elemento de menú sin permiso ni siquiera aparece', () => {
    expect(menuFor(['reviews:moderate']).map((item) => item.permission)).toEqual([
      'reviews:moderate',
    ]);
    expect(menuFor([])).toEqual([]);
  });

  it('CA_023_08 el token nunca viaja a un origen distinto de la API', () => {
    openTestSession('catalog:manage');
    TestBed.inject(HttpClient)
      .get('https://otro.example/datos')
      .subscribe({ error: () => undefined });

    const request = http().expectOne('https://otro.example/datos');
    expect(request.request.headers.has('Authorization')).toBe(false);
    expect(request.request.withCredentials).toBe(false);
  });
});
