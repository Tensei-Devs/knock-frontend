// API del panel simulada para el E2E: datos ficticios, sin red externa.
import AxeBuilder from '@axe-core/playwright';
import { expect, Page, TestInfo } from '@playwright/test';

export const API = 'https://api.knock.test';
const ORIGIN = 'http://localhost:4300';

export interface Reply {
  status?: number;
  body?: unknown;
}

export async function mockPanel(page: Page, replies: Record<string, Reply>): Promise<string[]> {
  const calls: string[] = [];
  await page.route('**/config.json', (route) =>
    route.fulfill({
      json: {
        apiUrl: API,
        firebase: { apiKey: 'demo', authDomain: 'demo.invalid', projectId: 'demo', appId: 'demo' },
      },
    }),
  );
  await page.route(`${API}/**`, (route) => {
    const request = route.request();
    const key = `${request.method()} ${new URL(request.url()).pathname}`;
    calls.push(key);
    const reply = replies[key] ?? { status: 401, body: { code: 'invalid_session' } };
    return route.fulfill({
      status: reply.status ?? 200,
      headers: {
        'Access-Control-Allow-Origin': ORIGIN,
        'Access-Control-Allow-Credentials': 'true',
      },
      contentType: 'application/json',
      body: reply.body === undefined ? '' : JSON.stringify(reply.body),
    });
  });
  return calls;
}

export function session(permisos: string[]): Reply {
  return {
    body: {
      accessToken: 'token-de-prueba',
      expiraEn: new Date(Date.now() + 15 * 60_000).toISOString(),
      permisos,
      nombre: 'Persona de prueba',
    },
  };
}

/** Sin hallazgos de axe, contraste incluido (WCAG A y AA). */
export async function expectAccessible(page: Page): Promise<void> {
  const result = await new AxeBuilder({ page }).withTags(['wcag2a', 'wcag2aa']).analyze();
  expect(
    result.violations.flatMap(({ id, nodes }) =>
      nodes.map(({ target, failureSummary }) => ({ id, target, failureSummary })),
    ),
  ).toEqual([]);
}

/** Nombres de todo lo que el navegador guardó (spec 023, CA-08). */
export async function storedKeys(page: Page): Promise<string[]> {
  return page.evaluate(async () => [
    ...Object.keys(localStorage),
    ...Object.keys(sessionStorage),
    ...(await indexedDB.databases()).map((database) => database.name ?? ''),
    ...(document.cookie ? [document.cookie] : []),
  ]);
}

/** Attach the rendered panel using the fictitious fixtures from the smoke test. */
export async function attachPanelScreenshot(
  page: Page,
  testInfo: TestInfo,
  label: string,
): Promise<void> {
  await testInfo.attach(label, {
    body: await page.screenshot({ fullPage: true, animations: 'disabled' }),
    contentType: 'image/png',
  });
}
