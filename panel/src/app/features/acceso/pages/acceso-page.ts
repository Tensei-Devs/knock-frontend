import {
  ChangeDetectionStrategy,
  Component,
  computed,
  effect,
  ElementRef,
  inject,
  OnDestroy,
  signal,
  viewChild,
} from '@angular/core';
import { FormControl, ReactiveFormsModule, Validators } from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { Router } from '@angular/router';
import { FirebasePhoneService, SmsChallenge } from '../../../core/auth/firebase-phone.service';
import { EndReason, SesionPanelService } from '../../../core/auth/sesion-panel.service';
import { PANEL_CONFIG } from '../../../core/config/panel-config';
import { ApiFailure, OFFLINE_STATUS, toApiFailure } from '../../../core/errors/api-error';
import { format, TEXTS } from '../../../core/i18n/texts';
import { RetryWait } from '../../../shared/retry-wait';
import { digitsOnly } from '../../../shared/text-rules';

/** `PasoDeAcceso` de la spec 023 (§5); la espera por 429 es un estado aparte que deshabilita los botones. */
export type Step = 'celular' | 'codigoSms' | 'totp';

type Feedback =
  | 'errorGenerico'
  | 'codigoIncorrecto'
  | 'desafioVencido'
  | 'espera'
  | 'bloqueada'
  | 'noDisponible'
  | 'sinConexion';

/** Intentos de TOTP por cuenta (spec 023, §4). El contador es solo visual: decide el servidor. */
const TOTP_ATTEMPTS = 5;
const SIX_DIGITS = [Validators.required, Validators.pattern(/^\d{6}$/)];

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    MatButtonModule,
    MatCardModule,
    MatFormFieldModule,
    MatInputModule,
    ReactiveFormsModule,
  ],
  selector: 'app-acceso-page',
  standalone: true,
  styleUrl: './acceso-page.scss',
  templateUrl: './acceso-page.html',
})
export class AccesoPage implements OnDestroy {
  private readonly session = inject(SesionPanelService);
  private readonly firebase = inject(FirebasePhoneService);
  private readonly router = inject(Router);
  protected readonly t = inject(TEXTS);
  protected readonly configured = isConfigured(inject(PANEL_CONFIG));

  protected readonly phone = new FormControl('', {
    nonNullable: true,
    validators: [Validators.required, Validators.pattern(/^\d{10}$/)],
  });
  protected readonly sms = new FormControl('', { nonNullable: true, validators: SIX_DIGITS });
  protected readonly totp = new FormControl('', { nonNullable: true, validators: SIX_DIGITS });

  readonly step = signal<Step>('celular');
  protected readonly busy = signal(false);
  protected readonly feedback = signal<Feedback | null>(null);
  protected readonly attemptsLeft = signal<number | null>(null);
  protected readonly canRetry = signal(false);
  protected readonly wait = new RetryWait();

  private readonly field = viewChild<ElementRef<HTMLInputElement>>('field');
  private readonly captcha = viewChild<ElementRef<HTMLElement>>('captcha');

  private challenge: SmsChallenge | null = null;
  private idToken = '';
  private challengeId = '';
  private failedCodes = 0;
  private lastAction: (() => Promise<void>) | null = null;

  protected readonly stepLabel = computed(() => {
    const number = { celular: 1, codigoSms: 2, totp: 3 }[this.step()];
    return format(this.t.acceso.paso, { n: number });
  });

  protected readonly message = computed(() => {
    const key = this.feedback();
    return key ? format(this.t.acceso[key], { minutos: this.wait.minutes() }) : '';
  });

  protected readonly notice = computed(() => this.noticeText(this.session.notice()));

  constructor() {
    // Cada paso lleva el foco a su primer campo (spec 023, §7).
    effect(() => this.field()?.nativeElement.focus());
  }

  ngOnDestroy(): void {
    this.wait.stop();
  }

  protected onlyDigits(control: FormControl<string>, max: number): void {
    const clean = digitsOnly(control.value, max);
    if (clean !== control.value) {
      control.setValue(clean);
    }
  }

  protected sendSms(event: Event): Promise<void> {
    return this.submit(event, this.phone, async () => {
      const container = this.captcha()!.nativeElement;
      this.challenge = await this.firebase.sendCode(`+52${this.phone.value}`, container);
      this.goTo('codigoSms');
    });
  }

  protected confirmSms(event: Event): Promise<void> {
    return this.submit(event, this.sms, async () => {
      this.idToken = await this.challenge!.confirm(this.sms.value);
      await this.run(() => this.exchangePhone(), true);
    });
  }

  protected enter(event: Event): Promise<void> {
    return this.submit(event, this.totp, async () => {
      await this.session.verifyTotp(this.challengeId, this.totp.value);
      await this.router.navigateByUrl('/', { replaceUrl: true });
    });
  }

  protected async retry(): Promise<void> {
    if (this.lastAction) {
      await this.run(this.lastAction);
    }
  }

  private async exchangePhone(): Promise<void> {
    const challenge = await this.session.verifyPhone(this.idToken);
    this.challengeId = challenge.desafioId;
    this.idToken = '';
    this.goTo('totp');
  }

  private submit(
    event: Event,
    control: FormControl<string>,
    action: () => Promise<void>,
  ): Promise<void> {
    event.preventDefault();
    control.markAsTouched();
    return control.valid ? this.run(action) : Promise.resolve();
  }

  /** `nested`: segunda petición dentro de la misma acción, que ya tiene el formulario ocupado. */
  private async run(action: () => Promise<void>, nested = false): Promise<void> {
    if (!nested && (this.busy() || this.wait.active())) {
      return;
    }
    this.busy.set(true);
    this.feedback.set(null);
    this.canRetry.set(false);
    this.lastAction = action;
    try {
      await action();
    } catch (error) {
      this.handle(error);
    } finally {
      this.busy.set(false);
    }
  }

  private handle(error: unknown): void {
    const code = (error as { code?: unknown } | null)?.code;
    if (typeof code === 'string' && code.startsWith('auth/')) {
      this.handleFirebase(code);
    } else {
      this.handleApi(toApiFailure(error));
    }
  }

  /** Un solo mensaje para celular y SMS: no se revela cuál falló (spec 023, R-08). */
  private handleFirebase(code: string): void {
    if (code === 'auth/network-request-failed') {
      this.offerRetry('sinConexion');
    } else {
      this.restart('errorGenerico');
    }
  }

  private handleApi({ status, code, retryAfterSeconds }: ApiFailure): void {
    if (status === OFFLINE_STATUS) {
      this.offerRetry('sinConexion');
    } else if (status === 429) {
      this.wait.start(retryAfterSeconds);
      this.feedback.set(code === 'locked' ? 'bloqueada' : 'espera');
    } else if (status >= 500) {
      if (retryAfterSeconds) {
        this.wait.start(retryAfterSeconds);
      }
      this.offerRetry('noDisponible');
    } else {
      this.handleRejection(status, code);
    }
  }

  private handleRejection(status: number, code: string | null): void {
    if (status === 403) {
      this.restart(null);
      void this.router.navigateByUrl('/sin-acceso');
    } else if (code === 'invalid_code') {
      this.wrongCode();
    } else {
      this.restart(code === 'challenge_expired' ? 'desafioVencido' : 'errorGenerico');
    }
  }

  private wrongCode(): void {
    this.failedCodes++;
    this.attemptsLeft.set(Math.max(TOTP_ATTEMPTS - this.failedCodes, 0));
    this.totp.reset();
    this.feedback.set('codigoIncorrecto');
    this.field()?.nativeElement.focus();
  }

  private offerRetry(feedback: Feedback): void {
    this.feedback.set(feedback);
    this.canRetry.set(true);
  }

  private restart(feedback: Feedback | null): void {
    this.challenge = null;
    this.idToken = '';
    this.challengeId = '';
    this.sms.reset();
    this.totp.reset();
    this.attemptsLeft.set(null);
    this.goTo('celular');
    this.feedback.set(feedback);
  }

  private goTo(step: Step): void {
    this.step.set(step);
  }

  private noticeText(reason: EndReason | null): string {
    const texts: Partial<Record<EndReason, string>> = {
      inactivity: this.t.panel.inactividad,
      permissions_changed: this.t.sesion.permisosCambiaron,
      invalid_session: this.t.sesion.terminada,
    };
    return (reason && texts[reason]) || '';
  }
}

function isConfigured(config: { apiUrl: string; firebase: unknown }): boolean {
  return config.apiUrl !== '' && config.firebase !== null;
}
