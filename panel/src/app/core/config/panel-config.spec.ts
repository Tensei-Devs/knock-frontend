import { loadPanelConfig, parsePanelConfig } from './panel-config';

const FIREBASE = { apiKey: 'a', authDomain: 'b', projectId: 'c', appId: 'd' };

describe('configuración del despliegue', () => {
  it('CA_023_11 solo acepta una API con https, salvo la máquina local', () => {
    expect(parsePanelConfig({ apiUrl: 'https://api.knock.test/ruta' }).apiUrl).toBe(
      'https://api.knock.test',
    );
    expect(parsePanelConfig({ apiUrl: 'http://localhost:5000' }).apiUrl).toBe(
      'http://localhost:5000',
    );
    expect(parsePanelConfig({ apiUrl: 'http://api.knock.test' }).apiUrl).toBe('');
    expect(parsePanelConfig({ apiUrl: 'no es una url' }).apiUrl).toBe('');
    expect(parsePanelConfig(null)).toEqual({ apiUrl: '', firebase: null });
  });

  it('exige los cuatro datos públicos de Firebase', () => {
    expect(parsePanelConfig({ firebase: FIREBASE }).firebase).toEqual(FIREBASE);
    expect(parsePanelConfig({ firebase: { ...FIREBASE, appId: '' } }).firebase).toBeNull();
  });

  it('sin archivo de configuración arranca sin configurar', async () => {
    const ok = (async () => ({ json: async () => ({ apiUrl: 'https://a.test' }) })) as unknown;
    const broken = (async () => {
      throw new Error('sin red');
    }) as unknown;

    expect((await loadPanelConfig(ok as typeof fetch)).apiUrl).toBe('https://a.test');
    expect((await loadPanelConfig(broken as typeof fetch)).apiUrl).toBe('');
  });
});
