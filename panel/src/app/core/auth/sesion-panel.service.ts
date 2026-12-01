import { inject, Injectable, signal } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { Router } from '@angular/router';
import { firstValueFrom } from 'rxjs';
import { PanelActivacionService } from '../../api/api/panel-activacion.service';
import { PanelCicloService } from '../../api/api/panel-ciclo.service';
import { PanelSesionService } from '../../api/api/panel-sesion.service';
import type { PanelAccesoResponse } from '../../api/model/panel-acceso-response';
import type { PanelActivacionResponse } from '../../api/model/panel-activacion-response';
import type { PanelCelularResponse } from '../../api/model/panel-celular-response';
import { toApiFailure } from '../errors/api-error';
import { SessionStore } from './almacen-sesion';

export const API_VERSION = '1';
/** Cerrojo de Web Locks que serializa la renovación entre pestañas (spec 023, R-16). */
export const RENEW_LOCK = 'knock-panel-renovar';
const RENEW_MARGIN_MS = 60_000;
const MIN_DELAY_MS = 30_000;

export type EndReason = 'logout' | 'inactivity' | 'permissions_changed' | 'invalid_session';

type RenewOutcome =
  | { readonly kind: 'renewed'; readonly response: PanelAccesoResponse }
  | { readonly kind: 'ended'; readonly reason: EndReason }
  | { readonly kind: 'unavailable' };

/** Entrada, renovación y salida del panel (spec 023). No escribe nada en consola ni en el navegador. */
@Injectable({ providedIn: 'root' })
export class SesionPanelService {
  private readonly store = inject(SessionStore);
  private readonly access = inject(PanelSesionService);
  private readonly cycle = inject(PanelCicloService);
  private readonly activation = inject(PanelActivacionService);
  private readonly router = inject(Router);
  private readonly dialog = inject(MatDialog);

  /** Motivo del último cierre, para avisarlo en la pantalla de acceso. */
  readonly notice = signal<EndReason | null>(null);

  private renewing: Promise<boolean> | null = null;
  private renewTimer: ReturnType<typeof setTimeout> | undefined;
  private generation = 0;
  private ended = false;

  verifyPhone(idToken: string): Promise<PanelCelularResponse> {
    return firstValueFrom(this.access.apiVversionPanelSesionCelularPost(API_VERSION, { idToken }));
  }

  async verifyTotp(desafioId: string, codigo: string): Promise<void> {
    const body = { desafioId, codigo };
    this.open(
      await firstValueFrom(this.access.apiVversionPanelSesionTotpPost(API_VERSION, body)),
    );
  }

  activate(token: string): Promise<PanelActivacionResponse> {
    return firstValueFrom(this.activation.apiVversionPanelActivacionPost(API_VERSION, { token }));
  }

  /** Tras recargar la página: intenta renovar con la cookie, sin avisos. Después de un cierre no se intenta. */
  async restore(): Promise<boolean> {
    return this.ended ? false : this.renew();
  }

  /** Una sola renovación a la vez en la pestaña y, con Web Locks, una sola entre pestañas. */
  renew(): Promise<boolean> {
    this.renewing ??= this.renewLocked().finally(() => (this.renewing = null));
    return this.renewing;
  }

  async logout(reason: EndReason = 'logout'): Promise<void> {
    // La petición se prepara antes de vaciar la memoria: el interceptor le pone el token al suscribirse.
    const closing = firstValueFrom(
      this.cycle.apiVversionPanelSesionCerrarPost('1', API_VERSION),
    ).catch(() => undefined);
    this.end(reason);
    await closing;
  }

  /** Cierra la sesión local y vuelve al acceso. Sin sesión abierta no hace nada. */
  end(reason: EndReason): void {
    const had = this.store.session() !== null;
    this.generation++;
    this.ended = true;
    clearTimeout(this.renewTimer);
    this.store.clear();
    if (!had) {
      return;
    }
    this.notice.set(reason === 'logout' ? null : reason);
    this.dialog.closeAll();
    void this.router.navigateByUrl('/acceso', { replaceUrl: true });
  }

  /** Olvida temporizadores y estado (para las pruebas). */
  reset(): void {
    clearTimeout(this.renewTimer);
    this.store.clear();
    this.notice.set(null);
    this.ended = false;
  }

  private open(response: PanelAccesoResponse): void {
    this.ended = false;
    this.notice.set(null);
    this.store.open(response);
    this.schedule(Date.parse(response.expiraEn) - Date.now() - RENEW_MARGIN_MS, () => {
      void this.renew();
    });
  }

  private schedule(delay: number, task: () => void): void {
    clearTimeout(this.renewTimer);
    this.renewTimer = setTimeout(task, Math.max(delay, MIN_DELAY_MS));
  }

  private renewLocked(): Promise<boolean> {
    const run = () => this.applyRenewal();
    const locks = (globalThis.navigator as { locks?: LockManager } | undefined)?.locks;
    return locks ? (locks.request(RENEW_LOCK, run) as Promise<boolean>) : run();
  }

  private async applyRenewal(): Promise<boolean> {
    const generation = this.generation;
    const outcome = await this.requestRenewal(true);
    if (generation !== this.generation) {
      return false;
    }
    if (outcome.kind === 'renewed') {
      this.open(outcome.response);
      return true;
    }
    if (outcome.kind === 'ended') {
      this.end(outcome.reason);
    } else {
      this.keepUntilExpiry();
    }
    return false;
  }

  /** Sin respuesta útil (429, 503 o sin red) no se reintenta solo: la sesión dura lo que dure su token. */
  private keepUntilExpiry(): void {
    const session = this.store.session();
    if (session) {
      this.schedule(session.expiresAt - Date.now(), () => this.end('invalid_session'));
    }
  }

  private async requestRenewal(canRetry: boolean): Promise<RenewOutcome> {
    try {
      const request = this.cycle.apiVversionPanelSesionRenovarPost('1', API_VERSION);
      return { kind: 'renewed', response: await firstValueFrom(request) };
    } catch (error) {
      const { status, code } = toApiFailure(error);
      if (status === 401 && code === 'permissions_changed') {
        return { kind: 'ended', reason: 'permissions_changed' };
      }
      if (status === 401 && canRetry) {
        // Otra pestaña pudo rotar la cookie hace un instante (backend 033, gracia de 10 segundos).
        return this.requestRenewal(false);
      }
      const rejected = status === 401 || code === 'origin_not_allowed';
      return rejected ? { kind: 'ended', reason: 'invalid_session' } : { kind: 'unavailable' };
    }
  }
}
