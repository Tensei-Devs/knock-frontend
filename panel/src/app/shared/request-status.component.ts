import { ChangeDetectionStrategy, Component, computed, inject, input, output } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatProgressBarModule } from '@angular/material/progress-bar';
import { OFFLINE_STATUS } from '../core/errors/api-error';
import { format, TEXTS } from '../core/i18n/texts';
import { RequestState } from './request-state';

/** Estados de carga, vacío, error, sin conexión y espera, con el texto del catálogo y nunca el cuerpo del error. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, MatProgressBarModule],
  selector: 'app-request-status',
  standalone: true,
  template: `
    @if (state().busy()) {
      <mat-progress-bar mode="indeterminate" [attr.aria-label]="t.comun.cargando" />
    }
    <div aria-live="polite">
      @if (state().busy()) {
        <p class="request-message">{{ t.comun.cargando }}</p>
      }
      @if (message()) {
        <p class="request-message error">{{ message() }}</p>
      }
      @if (empty() && !state().busy() && !message()) {
        <p class="request-message">{{ emptyText() }}</p>
      }
    </div>
    @if (message() && retryable()) {
      <button
        mat-stroked-button
        type="button"
        [disabled]="state().wait.active()"
        (click)="retry.emit()"
      >
        {{ t.comun.reintentar }}
      </button>
    }
  `,
})
export class RequestStatusComponent {
  protected readonly t = inject(TEXTS);

  readonly state = input.required<RequestState>();
  readonly empty = input(false);
  readonly emptyText = input('');
  /** Textos propios de la pantalla por `code` del servidor. */
  readonly codes = input<Record<string, string>>({});
  readonly retryable = input(true);
  readonly retry = output<void>();

  protected readonly message = computed(() => {
    const failure = this.state().failure();
    if (!failure) {
      return '';
    }
    if (failure.status === OFFLINE_STATUS) {
      return this.t.comun.sinConexion;
    }
    if (failure.status === 429) {
      return format(this.t.comun.espera, { minutos: this.state().wait.minutes() });
    }
    const own = failure.code ? this.codes()[failure.code] : undefined;
    return own ?? this.byStatus(failure.status);
  });

  private byStatus(status: number): string {
    if (status >= 500) {
      return this.t.comun.noDisponible;
    }
    return status === 400 || status === 422 ? this.t.comun.datosInvalidos : this.t.comun.error;
  }
}
