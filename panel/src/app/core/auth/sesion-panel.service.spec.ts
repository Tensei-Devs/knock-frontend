import { HttpClient } from '@angular/common/http';
import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import {
  API,
  fail,
  http,
  openTestSession,
  panelTestProviders,
  sessionResponse,
  settle,
} from '../../../testing/panel-testing';
import { toApiFailure } from '../errors/api-error';
import { SessionStore } from './almacen-sesion';
import { RENEW_LOCK, SesionPanelService } from './sesion-panel.service';

const RENEW = `${API}/api/v1/panel/sesion/renovar`;
const CLOSE = `${API}/api/v1/panel/sesion/cerrar`;
const PHONE = `${API}/api/v1/panel/sesion/celular`;

describe('servicio de sesión del panel', () => {
  let service: SesionPanelService;
  let store: SessionStore;
  let navigate: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
    service = TestBed.inject(SesionPanelService);
    store = TestBed.inject(SessionStore);
    navigate = vi.fn().mockResolvedValue(true);
    TestBed.inject(Router).navigateByUrl = navigate as unknown as Router['navigateByUrl'];
  });

  afterEach(() => {
    service.reset();
    http().verify();
  });

  function phoneFailure(status: number, code: string) {
    const result = service.verifyPhone('id-token').catch((error: unknown) => toApiFailure(error));
    fail(PHONE, status, code);
    return result;
  }

  it('CA_023_03 una cuenta sin rol recibe 403 no_panel_access y no queda sesión', async () => {
    const failure = await phoneFailure(403, 'no_panel_access');

    expect(failure).toMatchObject({ status: 403, code: 'no_panel_access' });
    expect(store.session()).toBeNull();
    expect(store.accessToken()).toBeNull();
  });

  it('CA_023_14 una cuenta de la app móvil no obtiene permisos por sí sola', async () => {
    const result = service.verifyPhone('id-token-de-cliente').catch(() => 'rechazada');
    const request = http().expectOne(PHONE);
    expect(request.request.body).toEqual({ idToken: 'id-token-de-cliente' });
    request.flush({ code: 'no_panel_access' }, { status: 403, statusText: 'Forbidden' });

    expect(await result).toBe('rechazada');
    expect(store.session()).toBeNull();
  });

  it('CA_023_17 renovar va con withCredentials, X-Knock-Panel y sin cuerpo', async () => {
    const renewing = service.renew();
    await settle();
    const request = http().expectOne(RENEW);
    expect(request.request.withCredentials).toBe(true);
    expect(request.request.headers.get('X-Knock-Panel')).toBe('1');
    expect(request.request.headers.has('Authorization')).toBe(false);
    expect(request.request.body).toBeNull();
    request.flush(sessionResponse(['metrics:read']));

    expect(await renewing).toBe(true);
    expect(store.session()?.name).toBe('Persona de prueba');
  });

  it('CA_023_17 cerrar va con withCredentials, token, X-Knock-Panel y sin cuerpo', async () => {
    openTestSession('metrics:read');
    const closing = service.logout();
    const request = http().expectOne(CLOSE);
    expect(request.request.withCredentials).toBe(true);
    expect(request.request.headers.get('X-Knock-Panel')).toBe('1');
    expect(request.request.headers.get('Authorization')).toBe('Bearer token-de-prueba');
    expect(request.request.body).toBeNull();
    request.flush(null, { status: 204, statusText: 'No Content' });
    await closing;
  });

  it('CA_023_17 un 403 origin_not_allowed limpia la memoria y vuelve al acceso', async () => {
    openTestSession('metrics:read');
    const renewing = service.renew();
    await settle();
    fail(RENEW, 403, 'origin_not_allowed');

    expect(await renewing).toBe(false);
    expect(store.session()).toBeNull();
    expect(service.notice()).toBe('invalid_session');
    expect(navigate).toHaveBeenCalledWith('/acceso', { replaceUrl: true });
  });

  it('CA_023_05 un 401 permissions_changed al renovar revoca la sesión y lo avisa', async () => {
    openTestSession('metrics:read');
    const renewing = service.renew();
    await settle();
    fail(RENEW, 401, 'permissions_changed');

    expect(await renewing).toBe(false);
    expect(store.session()).toBeNull();
    expect(service.notice()).toBe('permissions_changed');
  });

  it('CA_023_05 un 401 invalid_session en una ruta del panel limpia la memoria', () => {
    openTestSession('catalog:manage');
    TestBed.inject(HttpClient)
      .get(`${API}/api/v1/admin/oficios`)
      .subscribe({ error: () => undefined });
    fail(`${API}/api/v1/admin/oficios`, 401, 'invalid_session');

    expect(store.session()).toBeNull();
    expect(service.notice()).toBe('invalid_session');
    expect(navigate).toHaveBeenCalledWith('/acceso', { replaceUrl: true });
  });

  it('CA_023_09 Salir llama al servidor, vacía la memoria y no permite volver', async () => {
    openTestSession('metrics:read');
    const closing = service.logout();
    http().expectOne(CLOSE).flush(null, { status: 204, statusText: 'No Content' });
    await closing;

    expect(store.accessToken()).toBeNull();
    expect(navigate).toHaveBeenCalledWith('/acceso', { replaceUrl: true });
    // Volver atrás no restaura la sesión: ni siquiera se pide renovar.
    expect(await service.restore()).toBe(false);
    http().expectNone(RENEW);
  });

  it('CA_023_09 si el servidor no responde al cerrar, la memoria se vacía igual', async () => {
    openTestSession('metrics:read');
    const closing = service.logout();
    http().expectOne(CLOSE).error(new ProgressEvent('error'));
    await closing;

    expect(store.session()).toBeNull();
    expect(await service.restore()).toBe(false);
  });

  it('CA_023_16 ni al entrar ni al fallar se escribe en la consola', async () => {
    const spies = (['log', 'info', 'warn', 'error', 'debug'] as const).map((method) =>
      vi.spyOn(console, method),
    );
    await phoneFailure(401, 'invalid_credentials');
    const entering = service.verifyTotp('desafio', '123456');
    http()
      .expectOne((r) => r.url.endsWith('/sesion/totp'))
      .flush(sessionResponse(['metrics:read']));
    await entering;

    for (const spy of spies) {
      expect(spy).not.toHaveBeenCalled();
      spy.mockRestore();
    }
  });

  it('CA_023_20 renueva dentro del cerrojo entre pestañas y reintenta una vez invalid_session', async () => {
    const request = vi.fn((_name: string, task: () => Promise<unknown>) => task());
    Object.defineProperty(navigator, 'locks', { configurable: true, value: { request } });
    const renewing = service.renew();
    const again = service.renew();
    await settle();
    fail(RENEW, 401, 'invalid_session');
    await settle();
    http().expectOne(RENEW).flush(sessionResponse(['metrics:read']));

    expect(await renewing).toBe(true);
    expect(await again).toBe(true);
    expect(request).toHaveBeenCalledTimes(1);
    expect(request.mock.calls[0][0]).toBe(RENEW_LOCK);
    Reflect.deleteProperty(navigator, 'locks');
  });

  it('CA_023_20 un segundo invalid_session cierra la sesión local', async () => {
    openTestSession('metrics:read');
    const renewing = service.renew();
    for (let attempt = 0; attempt < 2; attempt++) {
      await settle();
      fail(RENEW, 401, 'invalid_session');
    }

    expect(await renewing).toBe(false);
    expect(store.session()).toBeNull();
  });

  it('CA_023_20 un 503 al renovar conserva la sesión mientras el token no venza', async () => {
    openTestSession('metrics:read');
    const renewing = service.renew();
    await settle();
    fail(RENEW, 503, 'unavailable', 30);

    expect(await renewing).toBe(false);
    expect(store.session()).not.toBeNull();
  });

  it('CA_023_20 el token se renueva solo antes de vencer', async () => {
    vi.useFakeTimers();
    const entering = service.verifyTotp('desafio', '123456');
    http()
      .expectOne((r) => r.url.endsWith('/sesion/totp'))
      .flush(sessionResponse(['metrics:read'], 15));
    await vi.advanceTimersByTimeAsync(0);
    await entering;

    await vi.advanceTimersByTimeAsync(14 * 60_000 + 1000);
    http().expectOne(RENEW).flush(sessionResponse(['metrics:read'], 15));
    await vi.advanceTimersByTimeAsync(0);
    service.reset();
    vi.useRealTimers();
  });
});
