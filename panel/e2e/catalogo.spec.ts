import { expect, test } from '@playwright/test';
import { expectAccessible, mockPanel, session, storedKeys } from './api-simulada';

const RENEW = 'POST /api/v1/panel/sesion/renovar';

test('CA_044_24 @smoke entra y abre el catálogo, su formulario y los conteos', async ({ page }) => {
  await mockPanel(page, {
    [RENEW]: session(['catalog:manage']),
    'GET /api/v1/admin/oficios': {
      body: {
        items: [
          {
            clave: 'plomeria',
            nombre: 'Plomería',
            modalidad: 'domicilio',
            frasesSugeridas: [],
            topePorcentaje: 20,
            topeFijoPorcentaje: 10,
            pisoAprobacion: 500,
            visitaMaxima: 300,
            activo: true,
          },
        ],
      },
    },
    'GET /api/v1/admin/lista-espera': {
      body: { items: [{ codigoPostal: '42000', cantidad: 2 }], nextCursor: null },
    },
  });
  await page.goto('/catalogo');

  await expect(page.getByRole('heading', { name: 'Catálogo de oficios' })).toBeVisible();
  await expect(page.getByRole('cell', { name: 'Plomería', exact: true })).toBeVisible();
  await expectAccessible(page);
  await page.getByRole('button', { name: 'Nuevo oficio' }).click();
  await expect(page.getByLabel('Clave')).toBeVisible();
  await expectAccessible(page);

  await page.getByRole('link', { name: 'Lista de espera' }).first().click();
  await expect(page.getByRole('cell', { name: '42000' })).toBeVisible();
  await expectAccessible(page);
  expect(await storedKeys(page)).toEqual([]);
});
