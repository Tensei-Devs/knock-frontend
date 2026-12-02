import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { RouterTestingHarness } from '@angular/router/testing';
import { openTestSession, panelTestProviders } from '../../../testing/panel-testing';
import { routes } from '../../app.routes';
import { Permission } from '../../core/auth/permiso';
import { SesionPanelService } from '../../core/auth/sesion-panel.service';
import { menuFor } from '../../core/layout/menu';

const ID = '0123456789abcdef01234567';

describe('rutas de la revisión', () => {
  beforeEach(() => {
    TestBed.configureTestingModule({
      providers: [provideRouter(routes), ...panelTestProviders()],
    });
  });

  afterEach(() => TestBed.inject(SesionPanelService).reset());

  async function visit(path: string, permission: Permission): Promise<string> {
    openTestSession(permission);
    const harness = await RouterTestingHarness.create();
    await harness.navigateByUrl(path);
    return TestBed.inject(Router).url;
  }

  it.each([
    ['CA_043_02', '/revision/verificaciones', 'verification:review'],
    ['CA_043_06', `/revision/verificaciones/${ID}`, 'verification:review'],
    ['CA_043_10', `/revision/verificaciones/${ID}`, 'verification:review'],
    ['CA_043_15', '/revision/reportes', 'reports:resolve'],
    ['CA_043_19', '/revision/reportes', 'reports:resolve'],
    ['CA_043_E02', `/revision/reportes/${ID}`, 'reports:resolve'],
    ['CA_043_E02', '/revision/apelaciones', 'reports:resolve'],
    ['CA_043_E02', `/revision/apelaciones/${ID}`, 'reports:resolve'],
    ['CA_043_E02', `/revision/opiniones/${ID}`, 'reviews:moderate'],
  ] as const)('%s %s exige %s y sin él la guarda bloquea', async (_case, path, permission) => {
    expect(await visit(path, 'metrics:read')).toBe('/sin-permiso');
    TestBed.resetTestingModule();
    TestBed.configureTestingModule({
      providers: [provideRouter(routes), ...panelTestProviders()],
    });

    expect(await visit(path, permission)).toBe(path);
  });

  it('CA_043_02 el menú solo enlaza las pantallas de los permisos que se tienen', () => {
    expect(menuFor(['verification:review']).map((item) => item.path)).toEqual([
      '/revision/verificaciones',
    ]);
    expect(menuFor(['reports:resolve']).map((item) => item.path)).toEqual([
      '/revision/reportes',
      '/revision/apelaciones',
    ]);
    expect(menuFor(['metrics:read']).map((item) => item.path)).toEqual([null]);
  });
});
