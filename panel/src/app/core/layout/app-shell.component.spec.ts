import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import {
  API,
  http,
  openTestSession,
  panelTestProviders,
} from '../../../testing/panel-testing';
import { SesionPanelService } from '../auth/sesion-panel.service';
import { AppShellComponent } from './app-shell.component';

describe('shell del panel', () => {
  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
  });

  afterEach(() => TestBed.inject(SesionPanelService).reset());

  async function render() {
    const fixture = TestBed.createComponent(AppShellComponent);
    fixture.detectChanges();
    await fixture.whenStable();
    return fixture.nativeElement as HTMLElement;
  }

  it('TC-TT-PRU-03-04 quien administra ve las secciones, con su nombre y Salir', async () => {
    openTestSession(
      'verification:review',
      'reports:resolve',
      'reviews:moderate',
      'catalog:manage',
      'metrics:read',
    );
    const element = await render();

    for (const label of ['Verificaciones', 'Reportes', 'Opiniones', 'Métricas', 'Persona de prueba']) {
      expect(element.textContent).toContain(label);
    }
    expect(element.querySelector('button')?.textContent?.trim()).toBe('Salir');
  });

  it('CA_023_01 el menú muestra solo los permisos que tiene la persona', async () => {
    openTestSession('reviews:moderate');
    const element = await render();

    const menu = element.querySelector('nav')?.textContent ?? '';
    expect(menu).toContain('Opiniones');
    expect(menu).not.toContain('Verificaciones');
    expect(menu).not.toContain('Catálogo de oficios');
  });

  it('CA_023_09 tocar Salir llama al servidor y quita el menú', async () => {
    TestBed.inject(Router).navigateByUrl = vi.fn().mockResolvedValue(true);
    openTestSession('metrics:read');
    const element = await render();

    element.querySelector('button')?.click();
    http()
      .expectOne(`${API}/api/v1/panel/sesion/cerrar`)
      .flush(null, { status: 204, statusText: 'No Content' });

    const after = await render();
    expect(after.querySelector('nav')).toBeNull();
  });

  it('CA_023_01 sin sesión no hay barra ni menú', async () => {
    const element = await render();

    expect(element.querySelector('nav, mat-toolbar')).toBeNull();
  });
});
