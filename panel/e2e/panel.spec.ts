import { expect, test } from '@playwright/test';
import {
  attachPanelScreenshot,
  expectAccessible,
  mockPanel,
  session,
  storedKeys,
} from './api-simulada';

const RENEW = 'POST /api/v1/panel/sesion/renovar';
const CLOSE = 'POST /api/v1/panel/sesion/cerrar';
const ACTIVATE = 'POST /api/v1/panel/activacion';

test('CA_023_12 @smoke sin sesión pide el acceso, accesible y operable con teclado', async ({
  page,
}) => {
  await mockPanel(page, {});
  await page.goto('/');

  await expect(page).toHaveURL(/\/acceso$/);
  await expect(page.getByRole('heading', { name: 'Entrar al panel' })).toBeVisible();
  await expect(page.getByLabel('Celular (10 dígitos)')).toBeFocused();
  await expectAccessible(page);
  await page.keyboard.press('Tab');
  await expect(page.getByRole('button', { name: 'Enviar código' })).toBeFocused();
});

test('CA_023_09 @smoke con la cookie vigente muestra el menú por permisos y sale', async ({
  page,
}) => {
  const calls = await mockPanel(page, {
    [RENEW]: session(['reviews:moderate']),
    [CLOSE]: { status: 204 },
  });
  await page.goto('/');

  const menu = page.getByRole('navigation', { name: 'Secciones del panel' });
  await expect(menu).toContainText('Opiniones');
  await expect(menu).not.toContainText('Verificaciones');
  await expect(page.getByText('Persona de prueba')).toBeVisible();
  await expectAccessible(page);
  expect(await storedKeys(page)).toEqual([]);

  await page.getByRole('button', { name: 'Salir' }).click();
  await expect(page).toHaveURL(/\/acceso$/);
  await page.goBack();
  await expect(page.getByRole('button', { name: 'Salir' })).toHaveCount(0);
  expect(calls).toContain(CLOSE);
});

test('CA_023_21 @smoke la activación borra el token de la URL y no guarda el secreto', async ({
  page,
}) => {
  await mockPanel(page, {
    [ACTIVATE]: {
      body: {
        otpauthUri: 'otpauth://totp/Knock:prueba?secret=JBSWY3DPEHPK3PXP',
        qrSvg: '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"></svg>',
      },
    },
  });
  await page.goto('/activar#token=enlace-de-prueba');

  await expect(page.getByText('JBSWY3DPEHPK3PXP')).toBeVisible();
  await expect(page.getByRole('img', { name: /Código QR/ })).toBeVisible();
  expect(page.url()).not.toContain('enlace-de-prueba');
  expect(await storedKeys(page)).toEqual([]);
  await expectAccessible(page);
});

test('CA_023_04 @smoke «Sin permiso» y «Sin acceso» son accesibles', async ({ page }, testInfo) => {
  await mockPanel(page, {});
  for (const path of ['/sin-permiso', '/sin-acceso']) {
    await page.goto(path);
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await expectAccessible(page);
    await attachPanelScreenshot(page, testInfo, path.slice(1));
  }
});

for (const scenario of [
  { name: 'claro-portatil', colorScheme: 'light', width: 1366, height: 900 },
  { name: 'oscuro-angosto', colorScheme: 'dark', width: 390, height: 844 },
] as const) {
  test(`CA_023_12 @smoke identidad y controles del panel en ${scenario.name}`, async ({
    page,
  }, testInfo) => {
    await page.setViewportSize({ width: scenario.width, height: scenario.height });
    await page.emulateMedia({ colorScheme: scenario.colorScheme, reducedMotion: 'reduce' });
    await mockPanel(page, {});

    await page.goto('/acceso');
    await expect(page.getByRole('heading', { name: 'Entrar al panel' })).toBeVisible();
    const sendCode = page.getByRole('button', { name: 'Enviar código' });
    const buttonBounds = await sendCode.boundingBox();
    expect(buttonBounds?.height).toBeGreaterThanOrEqual(44);
    expect(buttonBounds?.width).toBeGreaterThanOrEqual(44);
    await attachPanelScreenshot(page, testInfo, `acceso-${scenario.name}`);
    await expectAccessible(page);

    await page.goto('/activar');
    await expect(page.getByRole('heading', { level: 1 })).toBeVisible();
    await attachPanelScreenshot(page, testInfo, `activacion-${scenario.name}`);
    await expectAccessible(page);

    await mockPanel(page, {
      [RENEW]: session([
        'verification:review',
        'reports:resolve',
        'reviews:moderate',
        'catalog:manage',
        'metrics:read',
      ]),
    });
    await page.goto('/');
    const menu = page.getByRole('navigation', { name: 'Secciones del panel' });
    await expect(menu.getByRole('link', { name: 'Verificaciones' })).toBeVisible();
    const horizontalOverflow = await page.evaluate(
      () => document.documentElement.scrollWidth > window.innerWidth,
    );
    expect(horizontalOverflow).toBe(false);
    await attachPanelScreenshot(page, testInfo, `inicio-${scenario.name}`);
    await expectAccessible(page);
  });
}
