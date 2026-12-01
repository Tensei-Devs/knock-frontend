import { TestBed } from '@angular/core/testing';
import { PANEL_CONFIG } from '../config/panel-config';
import { TEST_CONFIG } from '../../../testing/panel-testing';
import { FIREBASE_SDK, FirebasePhoneService } from './firebase-phone.service';

function fakeSdk() {
  const getIdToken = vi.fn().mockResolvedValue('id-token');
  const confirm = vi.fn().mockResolvedValue({ user: { getIdToken } });
  const clear = vi.fn();
  return {
    clear,
    confirm,
    initializeApp: vi.fn(() => ({})),
    initializeAuth: vi.fn(() => ({})),
    inMemoryPersistence: { type: 'NONE' },
    signInWithPhoneNumber: vi.fn().mockResolvedValue({ confirm }),
    signOut: vi.fn().mockResolvedValue(undefined),
    RecaptchaVerifier: vi.fn(function () {
      return { clear };
    }),
  };
}

describe('verificación del celular con Firebase', () => {
  function setup(config = TEST_CONFIG) {
    const sdk = fakeSdk();
    TestBed.configureTestingModule({
      providers: [
        { provide: PANEL_CONFIG, useValue: config },
        { provide: FIREBASE_SDK, useValue: async () => sdk },
      ],
    });
    return { sdk, service: TestBed.inject(FirebasePhoneService) };
  }

  it('CA_023_08 mantiene la sesión de Firebase en memoria y la cierra al obtener el token', async () => {
    const { sdk, service } = setup();
    const container = document.createElement('div');

    const challenge = await service.sendCode('+525512345678', container);
    const token = await challenge.confirm('123456');

    expect(token).toBe('id-token');
    expect(sdk.initializeAuth).toHaveBeenCalledWith(expect.anything(), {
      persistence: sdk.inMemoryPersistence,
    });
    expect(sdk.signOut).toHaveBeenCalled();
  });

  it('un segundo SMS reutiliza la conexión y recrea el reCAPTCHA', async () => {
    const { sdk, service } = setup();
    const container = document.createElement('div');

    await service.sendCode('+525512345678', container);
    await service.sendCode('+525512345678', container);

    expect(sdk.initializeApp).toHaveBeenCalledTimes(1);
    expect(sdk.clear).toHaveBeenCalledTimes(1);
    expect(container.children).toHaveLength(1);
  });

  it('sin configuración de Firebase no envía nada', async () => {
    const { sdk, service } = setup({ ...TEST_CONFIG, firebase: null });

    await expect(service.sendCode('+525512345678', document.createElement('div'))).rejects.toThrow(
      'firebase-not-configured',
    );
    expect(sdk.signInWithPhoneNumber).not.toHaveBeenCalled();
  });
});
