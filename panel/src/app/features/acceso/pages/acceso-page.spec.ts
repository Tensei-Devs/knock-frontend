import { TestBed } from '@angular/core/testing';
import { AccessDriver, CHALLENGE, PHONE_URL, TOTP_URL } from '../../../../testing/access-page';
import { fail, http, sessionResponse } from '../../../../testing/panel-testing';
import { SessionStore } from '../../../core/auth/almacen-sesion';
import { SesionPanelService } from '../../../core/auth/sesion-panel.service';

describe('pantalla de acceso', () => {
  let page: AccessDriver;

  beforeEach(async () => {
    page = await AccessDriver.create();
  });

  afterEach(() => {
    page.destroy();
    TestBed.inject(SesionPanelService).reset();
    http().verify();
  });

  it('CA_023_01 con celular, SMS y TOTP entra al panel', async () => {
    expect(page.text).toContain('Paso 1 de 3');
    await page.send('5512345678');
    expect(page.firebase.sent).toEqual(['+525512345678']);
    expect(page.text).toContain('Paso 2 de 3');
    expect(document.activeElement).toBe(page.input);

    await page.send('123456');
    const phone = http().expectOne(PHONE_URL);
    expect(phone.request.body).toEqual({ idToken: 'id-token' });
    expect(phone.request.withCredentials).toBe(true);
    phone.flush(CHALLENGE);
    await page.render();
    expect(page.text).toContain('Paso 3 de 3');
    expect(page.input.getAttribute('autocomplete')).toBe('one-time-code');

    await page.send('654321');
    const totp = http().expectOne(TOTP_URL);
    expect(totp.request.body).toEqual({ desafioId: 'desafio-1', codigo: '654321' });
    expect(totp.request.withCredentials).toBe(true);
    totp.flush(sessionResponse(['metrics:read']));
    await page.render();

    expect(TestBed.inject(SessionStore).session()?.permissions).toEqual(['metrics:read']);
    expect(page.navigate).toContain('/');
  });

  it('CA_023_01 el celular admite autocompletar el número nacional con teclado numérico', () => {
    expect(page.input.getAttribute('type')).toBe('text');
    expect(page.input.getAttribute('inputmode')).toBe('numeric');
    expect(page.input.getAttribute('autocomplete')).toBe('tel-national');
  });

  it('CA_023_02 sin código TOTP no se envía nada ni se accede', async () => {
    await page.toTotp();
    await page.send('');

    http().expectNone(TOTP_URL);
    expect(page.text).toContain('Escribe los 6 dígitos del código.');
    expect(TestBed.inject(SessionStore).session()).toBeNull();
  });

  it('CA_023_02 el campo del TOTP solo conserva dígitos', async () => {
    await page.toTotp();
    await page.send('11-11 11abc');

    expect(http().expectOne(TOTP_URL).request.body.codigo).toBe('111111');
  });

  it('CA_023_02 un código incorrecto no da acceso y muestra el contador visual', async () => {
    await page.toTotp();
    await page.send('111111');
    fail(TOTP_URL, 401, 'invalid_code');
    await page.render();

    expect(page.text).toContain('Código incorrecto. Revisa tu app de autenticación.');
    expect(page.text).toContain('Te quedan 4 intentos');
    expect(page.text).toContain('Paso 3 de 3');
    expect(page.input.value).toBe('');
    expect(page.text).not.toContain('cuerpo-que-nunca-se-muestra');
  });

  it.each([
    [429, 'locked', 'Cuenta bloqueada temporalmente. Espera 3 minutos.'],
    [429, 'limit_exceeded', 'Demasiados intentos. Espera 3 minutos.'],
  ])('CA_023_07 ante %i %s muestra la espera y deshabilita el botón', async (status, code, text) => {
    await page.toTotp();
    await page.send('111111');
    fail(TOTP_URL, status, code, 150);
    await page.render();

    expect(page.text).toContain(text);
    expect(page.submitButton.disabled).toBe(true);
    await page.send('222222');
    http().expectNone(TOTP_URL);
  });

  it('CA_023_07 al cumplirse la espera el botón vuelve, sin reintento solo', async () => {
    await page.toTotp();
    await page.send('111111');
    vi.useFakeTimers();
    fail(TOTP_URL, 429, 'limit_exceeded', 2);
    await vi.advanceTimersByTimeAsync(2500);
    vi.useRealTimers();
    await page.render();

    http().expectNone(TOTP_URL);
    expect(page.submitButton.disabled).toBe(false);
  });

  it('CA_023_13 sin conexión ofrece Reintentar, sin código ni cuerpo', async () => {
    await page.toPhoneRequest();
    http().expectOne(PHONE_URL).error(new ProgressEvent('error'));
    await page.render();

    expect(page.text).toContain('No pudimos conectar');
    expect(page.text).not.toMatch(/\b(0|500)\b/);
    page.button('Reintentar')!.click();
    await page.render();
    // El SMS ya se confirmó: el reintento repite solo la llamada al panel, con el mismo token.
    const again = http().expectOne(PHONE_URL);
    expect(again.request.body).toEqual({ idToken: 'id-token' });
    again.flush(CHALLENGE);
    await page.render();
    expect(page.text).toContain('Paso 3 de 3');
  });

  it('CA_023_13 sin red al pedir el SMS también ofrece Reintentar', async () => {
    page.firebase.sendError = { code: 'auth/network-request-failed' };
    await page.send('5512345678');

    expect(page.text).toContain('No pudimos conectar');
    page.firebase.sendError = null;
    page.button('Reintentar')!.click();
    await page.render();
    expect(page.text).toContain('Paso 2 de 3');
  });

  it('CA_023_18 un desafío vencido vuelve al paso del celular', async () => {
    await page.toTotp();
    await page.send('111111');
    fail(TOTP_URL, 401, 'challenge_expired');
    await page.render();

    expect(page.text).toContain('Tu código venció. Vuelve a empezar.');
    expect(page.text).toContain('Paso 1 de 3');
  });

  it('CA_023_19 ante 503 no concede nada y Reintentar respeta Retry-After', async () => {
    await page.toTotp();
    await page.send('111111');
    fail(TOTP_URL, 503, 'audit_unavailable', 30);
    await page.render();

    expect(page.text).toContain('El panel no está disponible en este momento.');
    expect(page.button('Reintentar')!.disabled).toBe(true);
    expect(TestBed.inject(SessionStore).session()).toBeNull();
  });

  it('CA_023_19 sin Retry-After se puede reintentar a mano', async () => {
    await page.toPhoneRequest();
    fail(PHONE_URL, 503, 'unavailable');
    await page.render();

    expect(page.button('Reintentar')!.disabled).toBe(false);
  });

  it.each(['auth/invalid-verification-code', 'auth/code-expired'])(
    'CA_023_02 un fallo de SMS (%s) da el mensaje único, sin decir qué falló',
    async (code) => {
      page.firebase.confirmError = { code };
      await page.toPhoneRequest();

      expect(page.text).toContain('No pudimos verificar tus datos. Vuelve a empezar.');
      expect(page.text).toContain('Paso 1 de 3');
      http().expectNone(PHONE_URL);
    },
  );

  it.each([
    [401, 'invalid_credentials'],
    [422, undefined],
  ])('CA_023_02 un %i al verificar el celular da el mensaje único', async (status, code) => {
    await page.toPhoneRequest();
    fail(PHONE_URL, status, code);
    await page.render();

    expect(page.text).toContain('No pudimos verificar tus datos. Vuelve a empezar.');
  });

  it('CA_023_03 una cuenta sin acceso va a «Sin acceso al panel» y no queda sesión', async () => {
    await page.toPhoneRequest();
    fail(PHONE_URL, 403, 'no_panel_access');
    await page.render();

    expect(page.navigate).toContain('/sin-acceso');
    expect(TestBed.inject(SessionStore).session()).toBeNull();
  });

  it.each([
    ['inactivity', 'Cerramos tu sesión por inactividad'],
    ['permissions_changed', 'Tus permisos cambiaron. Entra de nuevo.'],
    ['invalid_session', 'Tu sesión terminó. Entra de nuevo.'],
  ] as const)('CA_023_05 avisa por qué se cerró la sesión (%s)', async (reason, text) => {
    TestBed.inject(SesionPanelService).notice.set(reason);
    await page.render();

    expect(page.text).toContain(text);
  });

  it('CA_023_12 un celular incompleto no se envía y se explica', async () => {
    await page.send('55');

    expect(page.firebase.sent).toEqual([]);
    expect(page.text).toContain('Escribe los 10 dígitos de tu celular.');
  });
});
