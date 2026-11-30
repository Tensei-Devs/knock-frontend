import { DOCUMENT, inject, Injectable } from '@angular/core';
import { SesionPanelService } from './sesion-panel.service';

export const IDLE_LIMIT_MS = 15 * 60_000;
const ACTIVITY = ['pointerdown', 'pointermove', 'keydown', 'wheel', 'touchstart'];

/** Cierra la sesión tras 15 minutos sin actividad en la pestaña (spec 023, R-07). */
@Injectable({ providedIn: 'root' })
export class InactividadService {
  private readonly document = inject(DOCUMENT);
  private readonly session = inject(SesionPanelService);

  private timer: ReturnType<typeof setTimeout> | undefined;
  private lastActivity = 0;
  private running = false;
  private readonly onActivity = () => this.touch();

  start(): void {
    if (this.running) {
      return;
    }
    this.running = true;
    for (const event of ACTIVITY) {
      this.document.addEventListener(event, this.onActivity, { capture: true, passive: true });
    }
    this.restart();
  }

  stop(): void {
    this.running = false;
    clearTimeout(this.timer);
    for (const event of ACTIVITY) {
      this.document.removeEventListener(event, this.onActivity, { capture: true });
    }
  }

  private touch(): void {
    // Si el equipo estuvo suspendido, el temporizador no corrió: se mide el tiempo real antes de reiniciar.
    if (Date.now() - this.lastActivity >= IDLE_LIMIT_MS) {
      this.expire();
    } else {
      this.restart();
    }
  }

  private restart(): void {
    this.lastActivity = Date.now();
    clearTimeout(this.timer);
    this.timer = setTimeout(() => this.expire(), IDLE_LIMIT_MS);
  }

  private expire(): void {
    this.stop();
    void this.session.logout('inactivity');
  }
}
