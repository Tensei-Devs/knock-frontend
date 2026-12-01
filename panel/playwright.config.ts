import { defineConfig, devices } from '@playwright/test';

const PORT = 4300;

/** E2E de humo del panel (spec 023, §8): navegador real contra una API simulada; no llama a ningún servicio externo. */
export default defineConfig({
  testDir: './e2e',
  forbidOnly: true,
  reporter: [['list'], ['html', { open: 'never' }]],
  use: { baseURL: `http://localhost:${PORT}`, locale: 'es-MX' },
  projects: [{ name: 'chromium', use: { ...devices['Desktop Chrome'], locale: 'es-MX' } }],
  webServer: {
    command: `npm run start -- --port ${PORT}`,
    url: `http://localhost:${PORT}`,
    reuseExistingServer: false,
    timeout: 180_000,
  },
});
