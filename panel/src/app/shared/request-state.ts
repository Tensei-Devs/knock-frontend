import { signal } from '@angular/core';
import { ApiFailure, toApiFailure } from '../core/errors/api-error';
import { RetryWait } from './retry-wait';

/**
 * Estado de una petición: en curso, fallo y espera por `Retry-After`. Nada se reintenta solo y, mientras corre una
 * petición o una espera, no sale otra.
 */
export class RequestState {
  readonly wait = new RetryWait();
  readonly busy = signal(false);
  readonly failure = signal<ApiFailure | null>(null);
  private generation = 0;

  /** Devuelve el resultado, o `undefined` si falló, si no se envió o si quedó reemplazada por otra más nueva. */
  async run<T>(task: () => Promise<T>): Promise<T | undefined> {
    if (this.busy() || this.wait.active()) {
      return undefined;
    }
    const generation = ++this.generation;
    this.busy.set(true);
    this.failure.set(null);
    try {
      const value = await task();
      return generation === this.generation ? value : undefined;
    } catch (error) {
      if (generation === this.generation) {
        this.fail(toApiFailure(error));
      }
      return undefined;
    } finally {
      if (generation === this.generation) {
        this.busy.set(false);
      }
    }
  }

  /** Olvida la petición en curso y su fallo (la espera del servidor se respeta). */
  discard(): void {
    this.generation++;
    this.busy.set(false);
    this.failure.set(null);
  }

  destroy(): void {
    this.discard();
    this.wait.stop();
  }

  private fail(failure: ApiFailure): void {
    this.failure.set(failure);
    if (failure.status === 429 || failure.retryAfterSeconds) {
      this.wait.start(failure.retryAfterSeconds);
    }
  }
}
