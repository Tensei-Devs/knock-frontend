// Ayudas de prueba de la pantalla de acceso: Firebase falso y manejo del formulario como lo haría una persona.
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import { FirebasePhoneService } from '../app/core/auth/firebase-phone.service';
import { AccesoPage } from '../app/features/acceso/pages/acceso-page';
import { API, http, panelTestProviders, settle } from './panel-testing';

export const PHONE_URL = `${API}/api/v1/panel/sesion/celular`;
export const TOTP_URL = `${API}/api/v1/panel/sesion/totp`;
export const CHALLENGE = {
  desafioId: 'desafio-1',
  requiereTotp: true,
  venceEn: '2030-01-01T00:00:00Z',
};

export interface FakeFirebase {
  sendError: { code: string } | null;
  confirmError: { code: string } | null;
  readonly sent: string[];
}

export class AccessDriver {
  readonly navigate: string[] = [];

  private constructor(
    readonly fixture: ComponentFixture<AccesoPage>,
    readonly firebase: FakeFirebase,
  ) {
    const router = TestBed.inject(Router);
    router.navigateByUrl = (url) => {
      this.navigate.push(String(url));
      return Promise.resolve(true);
    };
  }

  static async create(): Promise<AccessDriver> {
    const firebase: FakeFirebase = { sendError: null, confirmError: null, sent: [] };
    const service = {
      sendCode: async (phone: string) => {
        if (firebase.sendError) {
          throw firebase.sendError;
        }
        firebase.sent.push(phone);
        return {
          confirm: async () => {
            if (firebase.confirmError) {
              throw firebase.confirmError;
            }
            return 'id-token';
          },
        };
      },
    };
    TestBed.configureTestingModule({
      providers: [
        provideRouter([]),
        ...panelTestProviders(),
        { provide: FirebasePhoneService, useValue: service },
      ],
    });
    const driver = new AccessDriver(TestBed.createComponent(AccesoPage), firebase);
    document.body.appendChild(driver.element);
    await driver.render();
    return driver;
  }

  get element(): HTMLElement {
    return this.fixture.nativeElement as HTMLElement;
  }

  get text(): string {
    return this.element.textContent ?? '';
  }

  get input(): HTMLInputElement {
    return this.element.querySelector('input')!;
  }

  get submitButton(): HTMLButtonElement {
    return this.element.querySelector('button[type="submit"]')!;
  }

  button(label: string): HTMLButtonElement | undefined {
    const buttons = Array.from(this.element.querySelectorAll('button'));
    return buttons.find((button) => button.textContent?.trim() === label);
  }

  async render(): Promise<void> {
    await settle();
    this.fixture.detectChanges();
    await settle();
  }

  /** Escribe en el campo del paso actual y envía el formulario. */
  async send(value: string): Promise<void> {
    this.input.value = value;
    this.input.dispatchEvent(new Event('input'));
    this.element.querySelector('form')!.dispatchEvent(new Event('submit'));
    await this.render();
  }

  /** Pasos 1 y 2: celular y SMS, hasta que el panel pide su desafío. */
  async toPhoneRequest(): Promise<void> {
    await this.send('5512345678');
    await this.send('123456');
  }

  /** Hasta el paso del TOTP. */
  async toTotp(): Promise<void> {
    await this.toPhoneRequest();
    http().expectOne(PHONE_URL).flush(CHALLENGE);
    await this.render();
  }

  destroy(): void {
    this.element.remove();
    this.fixture.destroy();
  }
}
