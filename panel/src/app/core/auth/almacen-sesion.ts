import { Injectable, signal } from '@angular/core';
import type { PanelAccesoResponse } from '../../api/model/panel-acceso-response';
import { knownPermissions, Permission } from './permiso';

export interface PanelSession {
  readonly name: string;
  readonly permissions: readonly Permission[];
  readonly expiresAt: number;
}

/**
 * Sesión del panel solo en memoria (spec 023, R-03): ni localStorage, ni sessionStorage, ni IndexedDB, ni cookies.
 * Se pierde al recargar o cerrar la pestaña.
 */
@Injectable({ providedIn: 'root' })
export class SessionStore {
  private token: string | null = null;
  private readonly state = signal<PanelSession | null>(null);

  readonly session = this.state.asReadonly();

  open(response: PanelAccesoResponse): void {
    this.token = response.accessToken;
    this.state.set({
      name: response.nombre,
      permissions: knownPermissions(response.permisos),
      expiresAt: Date.parse(response.expiraEn),
    });
  }

  clear(): void {
    this.token = null;
    this.state.set(null);
  }

  accessToken(): string | null {
    return this.token;
  }

  has(permission: Permission): boolean {
    return this.state()?.permissions.includes(permission) ?? false;
  }
}
