import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { API, fail, http, panelTestProviders, settle } from '../../../../testing/panel-testing';
import { ACTIVATION_LINK, takeActivationLink } from '../../../core/auth/activation-token';
import { ActivacionPage } from './activacion-page';

const ACTIVATE = `${API}/api/v1/panel/activacion`;
const SECRET = 'JBSWY3DPEHPK3PXP';
const RESPONSE = {
  otpauthUri: `otpauth://totp/Knock:prueba?secret=${SECRET}&issuer=Knock`,
  qrSvg: '<svg xmlns="http://www.w3.org/2000/svg"></svg>',
};

function fakeWindow(pathname: string, hash: string) {
  const replaceState = vi.fn();
  const win = { location: { pathname, hash }, history: { replaceState } };
  return { win: win as unknown as Window, replaceState };
}

describe('activación del segundo factor', () => {
  async function render(hash = '#token=token-de-un-solo-uso') {
    const link = takeActivationLink(fakeWindow('/activar', hash).win);
    TestBed.configureTestingModule({
      providers: [
        provideRouter([]),
        ...panelTestProviders(),
        { provide: ACTIVATION_LINK, useValue: link },
      ],
    });
    const fixture = TestBed.createComponent(ActivacionPage);
    const refresh = async () => {
      await settle();
      fixture.detectChanges();
      return fixture.nativeElement as HTMLElement;
    };
    await refresh();
    return { fixture, refresh };
  }

  it('CA_023_21 borra el token de la URL antes de arrancar y lo entrega una sola vez', () => {
    const { win, replaceState } = fakeWindow('/activar', '#token=abc');

    const link = takeActivationLink(win);

    expect(replaceState).toHaveBeenCalledWith(null, '', '/activar');
    expect(link.take()).toBe('abc');
    expect(link.take()).toBeNull();
  });

  it('CA_023_21 acepta también el enlace que imprime hoy el backend (/activacion)', () => {
    const { win, replaceState } = fakeWindow('/activacion', '#token=abc');

    expect(takeActivationLink(win).take()).toBe('abc');
    expect(replaceState).toHaveBeenCalledWith(null, '', '/activacion');
  });

  it('CA_023_21 no toma fragmentos de otras rutas', () => {
    const { win, replaceState } = fakeWindow('/acceso', '#token=abc');

    expect(takeActivationLink(win).take()).toBeNull();
    expect(replaceState).not.toHaveBeenCalled();
  });

  it('CA_023_21 llama una vez, muestra QR y clave y no los guarda ni los registra', async () => {
    const setItem = vi.spyOn(Storage.prototype, 'setItem');
    const log = vi.spyOn(console, 'log');
    const { refresh } = await render();

    const request = http().expectOne(ACTIVATE);
    expect(request.request.body).toEqual({ token: 'token-de-un-solo-uso' });
    expect(request.request.headers.has('Authorization')).toBe(false);
    request.flush(RESPONSE);
    const element = await refresh();

    expect(element.querySelector('img')?.getAttribute('src')).toBe(
      `data:image/svg+xml;charset=utf-8,${encodeURIComponent(RESPONSE.qrSvg)}`,
    );
    expect(element.querySelector('code')?.textContent).toBe(SECRET);
    expect(setItem).not.toHaveBeenCalled();
    expect(log).not.toHaveBeenCalled();
    http().verify();
    setItem.mockRestore();
    log.mockRestore();
  });

  it('CA_023_21 un 410 muestra que el enlace ya no sirve', async () => {
    const { refresh } = await render();
    fail(ACTIVATE, 410, 'activation_invalid');

    expect((await refresh()).textContent).toContain('Este enlace ya no sirve. Pide uno nuevo.');
  });

  it('CA_023_21 sin token en el enlace no llama al servidor', async () => {
    const { refresh } = await render('');

    http().expectNone(ACTIVATE);
    expect((await refresh()).textContent).toContain('Este enlace ya no sirve.');
  });

  it('CA_023_13 sin conexión permite reintentar a mano con el mismo enlace', async () => {
    const { refresh } = await render();
    http().expectOne(ACTIVATE).error(new ProgressEvent('error'));
    const element = await refresh();
    expect(element.textContent).toContain('No pudimos conectar');

    element.querySelector('button')!.click();
    http().expectOne(ACTIVATE).flush(RESPONSE);
    expect((await refresh()).querySelector('code')).not.toBeNull();
  });

  it('CA_023_19 ante 503 muestra que no está disponible y respeta Retry-After', async () => {
    const { fixture, refresh } = await render();
    fail(ACTIVATE, 503, 'unavailable', 60);
    const element = await refresh();

    expect(element.textContent).toContain('El panel no está disponible');
    expect(element.querySelector('button')!.disabled).toBe(true);
    fixture.destroy();
  });
});
