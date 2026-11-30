import { InjectionToken } from '@angular/core';

/** `/activar` es la ruta de la spec 023; `/activacion` es la que imprime hoy la herramienta del backend (spec 033). */
export const ACTIVATION_PATHS = ['/activar', '/activacion'];

/** Token del enlace de activación, de un solo uso y solo en memoria. */
export interface ActivationLink {
  take(): string | null;
}

export const ACTIVATION_LINK = new InjectionToken<ActivationLink>('activation-link', {
  providedIn: 'root',
  factory: () => ({ take: () => null }),
});

/**
 * Lee el token del fragmento `#` y lo borra de la URL de inmediato (spec 023, R-17). Se llama antes de arrancar
 * Angular: así el router nunca ve el token y no puede volver a escribirlo en la barra de direcciones.
 */
export function takeActivationLink(win: Pick<Window, 'location' | 'history'>): ActivationLink {
  let token: string | null = null;
  if (ACTIVATION_PATHS.includes(win.location.pathname) && win.location.hash) {
    token = new URLSearchParams(win.location.hash.slice(1)).get('token');
    win.history.replaceState(null, '', win.location.pathname);
  }
  return {
    take: () => {
      const current = token;
      token = null;
      return current;
    },
  };
}
