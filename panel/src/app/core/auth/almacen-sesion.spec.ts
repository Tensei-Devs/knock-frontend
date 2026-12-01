import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import { http, panelTestProviders, sessionResponse, settle } from '../../../testing/panel-testing';
import { SessionStore } from './almacen-sesion';
import { SesionPanelService } from './sesion-panel.service';

describe('almacén de sesión en memoria', () => {
  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
  });

  afterEach(() => TestBed.inject(SesionPanelService).reset());

  it('CA_023_08 no deja tokens, permisos ni nombres en el almacenamiento ni en cookies', async () => {
    const setItem = vi.spyOn(Storage.prototype, 'setItem');
    const service = TestBed.inject(SesionPanelService);

    const entering = service.verifyTotp('desafio', '123456');
    http()
      .expectOne((r) => r.url.endsWith('/sesion/totp'))
      .flush(sessionResponse(['metrics:read']));
    await entering;
    await settle();

    expect(setItem).not.toHaveBeenCalled();
    expect(document.cookie).toBe('');
    expect(TestBed.inject(SessionStore).accessToken()).toBe('token-de-prueba');
    setItem.mockRestore();
  });

  it('CA_023_08 limpiar borra el token y la sesión; un permiso desconocido se ignora', () => {
    const store = TestBed.inject(SessionStore);
    store.open({ ...sessionResponse([]), permisos: ['metrics:read', 'otro:permiso'] });
    expect(store.session()?.permissions).toEqual(['metrics:read']);

    store.clear();

    expect(store.accessToken()).toBeNull();
    expect(store.session()).toBeNull();
    expect(store.has('metrics:read')).toBe(false);
  });
});
