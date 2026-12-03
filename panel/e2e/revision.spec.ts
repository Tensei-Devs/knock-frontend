import { expect, test } from '@playwright/test';
import {
  attachPanelScreenshot,
  expectAccessible,
  mockPanel,
  session,
  storedKeys,
} from './api-simulada';

const ID = '0123456789abcdef01234567';
const RENEW = 'POST /api/v1/panel/sesion/renovar';

test('CA_043_25 @smoke entra y abre la cola y el detalle de una verificación', async ({
  page,
}, testInfo) => {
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
        fotos: [
          {
            tipo: 'selfie',
            url: `/api/v1/admin/verificaciones/${ID}/fotos/selfie?vence=1&firma=AB`,
            venceEn: item.enviadaEn,
          },
        ],
      },
    },
  });
  await page.goto('/revision/verificaciones');

  await expect(page.getByRole('heading', { name: 'Verificaciones de identidad' })).toBeVisible();
  await expectAccessible(page);
  await attachPanelScreenshot(page, testInfo, 'verificaciones');
  await page.getByRole('link', { name: `Abrir ${ID}` }).click();
  await expect(page.getByRole('button', { name: 'Enviar decisión' })).toBeVisible();
  await expectAccessible(page);
  await attachPanelScreenshot(page, testInfo, 'verificacion-detalle');
  await page.getByLabel('Rechazada').check();
  await page.getByLabel(/^Motivo/).fill('Documento ilegible');
  await page.getByRole('button', { name: 'Enviar decisión' }).click();
  await expect(page.getByRole('dialog')).toBeVisible();
  // El contraste se mide con el diálogo ya opaco, no a mitad de su animación de entrada.
  await expect.poll(() => page.evaluate(() => document.getAnimations().length)).toBe(0);
  await expect(page.locator('.mat-mdc-dialog-surface')).toHaveCSS('opacity', '1');
  await expectAccessible(page);
  expect(await storedKeys(page)).toEqual([]);
});

test('CA_043_25 @smoke la cola de reportes es accesible', async ({ page }, testInfo) => {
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

  await expect(page.getByRole('button', { name: `Resolver ${ID}` })).toBeVisible();
  await attachPanelScreenshot(page, testInfo, 'reportes');
  await page.getByRole('button', { name: `Resolver ${ID}` }).click();
  await expect(page.getByRole('button', { name: 'Enviar decisión' })).toBeVisible();
  await expectAccessible(page);
});

test('CA_043_E07 @smoke abre y consulta una apelación con el teclado y contraste AA', async ({
  page,
}, testInfo) => {
  const date = '2026-12-01T10:00:00Z';
  await mockPanel(page, {
    [RENEW]: session(['reports:resolve', 'reviews:moderate']),
    'GET /api/v1/admin/apelaciones': {
      body: {
        items: [{ id: ID, estado: 'pendiente', presentadaEn: date, mismaPersona: false }],
        nextCursor: null,
      },
    },
    [`GET /api/v1/admin/reportes/${ID}`]: {
      body: {
        id: ID,
        motivo: 'Reporte de prueba',
        descripcion: 'Descripción de prueba',
        estado: 'en_apelacion',
        creadoEn: date,
        gravedad: 'alta',
        prioridad: 'normal',
        referencia: { tipo: 'opinion', id: ID },
        apelacion: {
          origen: 'suspension',
          estado: 'pendiente',
          presentadaEn: date,
          texto: 'Texto ficticio',
        },
        evidencia: [],
      },
    },
    [`GET /api/v1/admin/opiniones/${ID}`]: {
      body: {
        id: ID,
        tecnicoId: ID,
        calificacion: 4,
        texto: 'Opinión ficticia',
        fotos: [],
        creadaEn: date,
        oculta: false,
        ocultaEn: null,
        ocultaMotivo: null,
        respuesta: null,
      },
    },
  });
  await page.goto('/revision/apelaciones');
  const open = page.getByRole('link', { name: `Abrir ${ID}` });
  await expect(open).toBeVisible();
  await expectAccessible(page);
  await attachPanelScreenshot(page, testInfo, 'apelaciones');
  await open.focus();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('heading', { name: 'Detalle de apelación', level: 1 })).toBeVisible();
  await expectAccessible(page);
  await attachPanelScreenshot(page, testInfo, 'apelacion-detalle');
  await page.getByRole('link', { name: 'Ver opinión' }).focus();
  await page.keyboard.press('Enter');
  await expect(page.getByRole('heading', { name: 'Detalle de opinión' })).toBeVisible();
  await expectAccessible(page);
  await attachPanelScreenshot(page, testInfo, 'opinion-detalle');
  expect(await storedKeys(page)).toEqual([]);
});
