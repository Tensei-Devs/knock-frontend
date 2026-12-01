import { TestBed } from '@angular/core/testing';
import { AccessDriver, TOTP_URL } from '../../../../testing/access-page';
import { http } from '../../../../testing/panel-testing';
import { SesionPanelService } from '../../../core/auth/sesion-panel.service';

const HOSTILE = [
  '',
  '   ',
  'abcdef',
  '<script>alert(1)</script>',
  "' OR 1=1",
  '{"$ne":null}',
  '../../',
  '😀😀😀😀😀😀',
  '12345',
];

describe('pantalla de acceso: entradas hostiles', () => {
  let page: AccessDriver;

  beforeEach(async () => {
    page = await AccessDriver.create();
  });

  afterEach(() => {
    page.destroy();
    TestBed.inject(SesionPanelService).reset();
    http().verify();
  });

  it('los campos declaran su límite y no sugieren autocompletar teclado ajeno', () => {
    expect(page.input.getAttribute('maxlength')).toBe('10');
    expect(page.input.getAttribute('inputmode')).toBe('numeric');
  });

  it('celular: vacío, letras, emojis, cargas y 9 dígitos no envían el SMS', async () => {
    for (const value of [...HOSTILE, '551234567']) {
      await page.send(value);
      expect(page.firebase.sent).toEqual([]);
      expect(page.text).toContain('Paso 1 de 3');
    }
  });

  it('celular: un pegado largo se recorta a 10 dígitos', async () => {
    await page.send('55-1234 5678 99999 abc');
    expect(page.firebase.sent).toEqual(['+525512345678']);
  });

  it('código TOTP: ninguna entrada inválida llega al servidor', async () => {
    await page.toTotp();
    for (const value of HOSTILE) {
      await page.send(value);
      http().expectNone(TOTP_URL);
      expect(page.text).toContain('Escribe los 6 dígitos del código.');
    }
  });

  it('código TOTP: un pegado de 40 dígitos se recorta a 6', async () => {
    await page.toTotp();
    await page.send('9'.repeat(40));
    expect(http().expectOne(TOTP_URL).request.body.codigo).toBe('999999');
  });
});
