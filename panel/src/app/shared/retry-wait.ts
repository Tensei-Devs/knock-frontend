import { computed, signal } from '@angular/core';

const DEFAULT_SECONDS = 60;

/** Cuenta atrás de un `Retry-After`: mientras corre, el botón queda deshabilitado y nada se reintenta solo. */
export class RetryWait {
  private readonly remaining = signal(0);
  private timer: ReturnType<typeof setInterval> | undefined;

  readonly seconds = this.remaining.asReadonly();
  readonly active = computed(() => this.remaining() > 0);
  readonly minutes = computed(() => Math.max(1, Math.ceil(this.remaining() / 60)));

  start(seconds: number | null): void {
    this.stop();
    this.remaining.set(seconds ?? DEFAULT_SECONDS);
    this.timer = setInterval(() => {
      this.remaining.update((value) => value - 1);
      if (this.remaining() <= 0) {
        this.stop();
      }
    }, 1000);
  }

  stop(): void {
    clearInterval(this.timer);
    this.remaining.set(0);
  }
}
