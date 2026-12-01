import { expect, test } from '@playwright/test';
import { expectAccessible, mockPanel, session, storedKeys } from './api-simulada';

const ID = '0123456789abcdef01234567';
const RENEW = 'POST /api/v1/panel/sesion/renovar';

test('CA_043_25 @smoke entra y abre la cola y el detalle de una verificación', async ({ page }) => {
  const item = {
    id: ID,
    tipo: 'identidad',
    nivel: 'doble',
    estado: 'en_revision',
    enviadaEn: '2026-11-29T10:00:00Z',
  };
  await mockPanel(page, {
    [RENEW]: session(['verification:review']),
    'GET /api/v1/admin/verificaciones': { body: { items: [item], nextCursor: null } },
    [`GET /api/v1/admin/verificaciones/${ID}`]: {
      body: {
        ...item,
        fotos: [{ tipo: 'selfie', url: `/api/v1/admin/verificaciones/${ID}/fotos/selfie?vence=1&firma=AB`, venceEn: item.enviadaEn }],
      },
    },
  });
  await page.goto('/revision/verificaciones');

  await expect(page.getByRole('heading', { name: 'Verificaciones de identidad' })).toBeVisible();
  await expectAccessible(page);
  await page.getByRole('link', { name: `Abrir ${ID}` }).click();
  await expect(page.getByRole('button', { name: 'Enviar decisión' })).toBeVisible();
  await expectAccessible(page);
  await page.getByLabel('Rechazada').check();
  await page.getByLabel(/^Motivo/).fill('Documento ilegible');
  await page.getByRole('button', { name: 'Enviar decisión' }).click();
  await expect(page.getByRole('dialog')).toBeVisible();
  // El contraste se mide con el diálogo ya opaco, no a mitad de su animación de entrada.
  await expect
    .poll(() => page.evaluate(() => document.getAnimations().length))
    .toBe(0);
  await expect(page.locator('.mat-mdc-dialog-surface')).toHaveCSS('opacity', '1');
  await expectAccessible(page);
  expect(await storedKeys(page)).toEqual([]);
});

test('CA_043_25 @smoke la cola de reportes es accesible', async ({ page }) => {
  await mockPanel(page, {
    [RENEW]: session(['reports:resolve']),
    'GET /api/v1/admin/reportes': {
      body: {
        items: [
          {
            id: ID,
            motivo: 'Motivo de prueba',
            descripcion: 'Descripción ficticia',
            gravedad: null,
            estado: 'abierto',
            creadoEn: '2026-11-29T10:00:00Z',
            prioridad: null,
          },
        ],
        nextCursor: null,
      },
    },
  });
  await page.goto('/revision/reportes');

  await page.getByRole('button', { name: `Resolver ${ID}` }).click();
  await expect(page.getByRole('button', { name: 'Enviar decisión' })).toBeVisible();
  await expectAccessible(page);
});
