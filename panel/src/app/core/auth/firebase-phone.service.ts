import { DOCUMENT, inject, Injectable, InjectionToken } from '@angular/core';
import type { FirebaseApp } from '@firebase/app';
import type { Auth, RecaptchaVerifier } from '@firebase/auth';
import { PANEL_CONFIG } from '../config/panel-config';

/** SMS enviado: confirmar el código devuelve el ID token de Firebase, que el panel manda a su API. */
export interface SmsChallenge {
  confirm(code: string): Promise<string>;
}

export type FirebaseSdk = typeof import('@firebase/app') & typeof import('@firebase/auth');

/** El SDK se carga solo al pedir el SMS, fuera del paquete inicial. */
export const FIREBASE_SDK = new InjectionToken<() => Promise<FirebaseSdk>>('firebase-sdk', {
  providedIn: 'root',
  factory: () => async () => {
    const [app, auth] = await Promise.all([import('@firebase/app'), import('@firebase/auth')]);
    return { ...app, ...auth };
  },
});

/**
 * Verificación del celular con Firebase (spec 023, D-05). La sesión de Firebase vive solo en memoria
 * (`inMemoryPersistence`: por omisión la guardaría en IndexedDB) y se cierra al obtener el ID token.
 */
@Injectable({ providedIn: 'root' })
export class FirebasePhoneService {
  private readonly config = inject(PANEL_CONFIG);
  private readonly load = inject(FIREBASE_SDK);
  private readonly document = inject(DOCUMENT);

  private app: FirebaseApp | null = null;
  private auth: Auth | null = null;
  private verifier: RecaptchaVerifier | null = null;

  async sendCode(phone: string, container: HTMLElement): Promise<SmsChallenge> {
    const sdk = await this.load();
    const auth = this.connect(sdk);
    this.verifier?.clear();
    // reCAPTCHA no se puede volver a dibujar sobre el mismo nodo.
    const slot = this.document.createElement('div');
    container.replaceChildren(slot);
    this.verifier = new sdk.RecaptchaVerifier(auth, slot, { size: 'invisible' });
    const confirmation = await sdk.signInWithPhoneNumber(auth, phone, this.verifier);
    return {
      confirm: async (code: string) => {
        const credential = await confirmation.confirm(code);
        const idToken = await credential.user.getIdToken();
        await sdk.signOut(auth);
        return idToken;
      },
    };
  }

  private connect(sdk: FirebaseSdk): Auth {
    if (!this.auth) {
      if (!this.config.firebase) {
        throw new Error('firebase-not-configured');
      }
      this.app = sdk.initializeApp({ ...this.config.firebase });
      this.auth = sdk.initializeAuth(this.app, { persistence: sdk.inMemoryPersistence });
      this.auth.languageCode = 'es';
    }
    return this.auth;
  }
}
