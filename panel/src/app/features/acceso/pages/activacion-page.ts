import {
  ChangeDetectionStrategy,
  Component,
  computed,
  inject,
  OnDestroy,
  OnInit,
  signal,
} from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { RouterLink } from '@angular/router';
import { ACTIVATION_LINK } from '../../../core/auth/activation-token';
import { SesionPanelService } from '../../../core/auth/sesion-panel.service';
import { OFFLINE_STATUS, toApiFailure } from '../../../core/errors/api-error';
import { TEXTS } from '../../../core/i18n/texts';
import { RetryWait } from '../../../shared/retry-wait';

type View =
  | { readonly kind: 'loading' }
  | { readonly kind: 'ready'; readonly qr: string; readonly secret: string }
  | { readonly kind: 'invalid' }
  | { readonly kind: 'failed'; readonly offline: boolean };

/** Activación del segundo factor con el enlace de un solo uso (spec 023, R-17). Nada se guarda ni se registra. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, MatCardModule, RouterLink],
  selector: 'app-activacion-page',
  standalone: true,
  styleUrl: './activacion-page.scss',
  templateUrl: './activacion-page.html',
})
export class ActivacionPage implements OnInit, OnDestroy {
  private readonly session = inject(SesionPanelService);
  protected readonly t = inject(TEXTS);

  protected readonly view = signal<View>({ kind: 'loading' });
  protected readonly wait = new RetryWait();
  private token = inject(ACTIVATION_LINK).take();

  protected readonly ready = computed(() => {
    const view = this.view();
    return view.kind === 'ready' ? view : null;
  });

  protected readonly offline = computed(() => {
    const view = this.view();
    return view.kind === 'failed' && view.offline;
  });

  ngOnInit(): void {
    void this.activate();
  }

  ngOnDestroy(): void {
    this.wait.stop();
    this.token = null;
  }

  protected async activate(): Promise<void> {
    if (!this.token) {
      this.view.set({ kind: 'invalid' });
      return;
    }
    this.view.set({ kind: 'loading' });
    try {
      const response = await this.session.activate(this.token);
      this.token = null;
      this.view.set({
        kind: 'ready',
        qr: `data:image/svg+xml;charset=utf-8,${encodeURIComponent(response.qrSvg)}`,
        secret: secretOf(response.otpauthUri),
      });
    } catch (error) {
      this.fail(error);
    }
  }

  /** El enlace solo se consume con éxito: ante falta de red, 429 o 503 la persona puede reintentar a mano. */
  private fail(error: unknown): void {
    const { status, retryAfterSeconds } = toApiFailure(error);
    if (status !== OFFLINE_STATUS && status !== 429 && status < 500) {
      this.token = null;
      this.view.set({ kind: 'invalid' });
      return;
    }
    if (status === 429 || retryAfterSeconds) {
      this.wait.start(retryAfterSeconds);
    }
    this.view.set({ kind: 'failed', offline: status === OFFLINE_STATUS });
  }
}

function secretOf(otpauthUri: string): string {
  return new URLSearchParams(otpauthUri.split('?')[1] ?? '').get('secret') ?? '';
}
