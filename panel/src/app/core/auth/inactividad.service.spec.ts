import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { API, http, openTestSession, panelTestProviders } from '../../../testing/panel-testing';
import { SessionStore } from './almacen-sesion';
import { IDLE_LIMIT_MS, InactividadService } from './inactividad.service';
import { SesionPanelService } from './sesion-panel.service';

describe('cierre por inactividad', () => {
  const CLOSE = `${API}/api/v1/panel/sesion/cerrar`;
  const NO_CONTENT = { status: 204, statusText: 'No Content' };
  let idle: InactividadService;

  beforeEach(() => {
    vi.useFakeTimers();
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
    TestBed.inject(Router).navigateByUrl = vi.fn().mockResolvedValue(true);
    openTestSession('metrics:read');
    idle = TestBed.inject(InactividadService);
    idle.start();
  });

  afterEach(() => {
    idle.stop();
    TestBed.inject(SesionPanelService).reset();
    vi.useRealTimers();
  });

  it('CA_023_06 a los 15 minutos sin actividad cierra la sesión y avisa', async () => {
    expect(IDLE_LIMIT_MS).toBe(15 * 60_000);

    await vi.advanceTimersByTimeAsync(IDLE_LIMIT_MS - 1);
    http().expectNone(CLOSE);
    await vi.advanceTimersByTimeAsync(1);
    http().expectOne(CLOSE).flush(null, NO_CONTENT);
    await vi.advanceTimersByTimeAsync(0);

    expect(TestBed.inject(SessionStore).session()).toBeNull();
    expect(TestBed.inject(SesionPanelService).notice()).toBe('inactivity');
  });

  it('CA_023_06 la actividad reinicia la cuenta', async () => {
    await vi.advanceTimersByTimeAsync(IDLE_LIMIT_MS - 60_000);
    document.dispatchEvent(new Event('keydown'));
    await vi.advanceTimersByTimeAsync(IDLE_LIMIT_MS - 60_000);

    http().expectNone(CLOSE);
    expect(TestBed.inject(SessionStore).session()).not.toBeNull();
  });

  it('CA_023_06 al volver de una suspensión del equipo cierra en lugar de reiniciar', () => {
    vi.setSystemTime(Date.now() + IDLE_LIMIT_MS + 1000);
    document.dispatchEvent(new Event('pointerdown'));

    http().expectOne(CLOSE).flush(null, NO_CONTENT);
  });
});
