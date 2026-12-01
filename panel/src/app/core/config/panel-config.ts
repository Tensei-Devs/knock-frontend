import { InjectionToken } from '@angular/core';

export interface FirebaseWebConfig {
  readonly apiKey: string;
  readonly authDomain: string;
  readonly projectId: string;
  readonly appId: string;
}

/** Configuración del despliegue, leída de `/config.json` al arrancar. No lleva secretos: nada de esto es una clave privada. */
export interface PanelConfig {
  readonly apiUrl: string;
  readonly firebase: FirebaseWebConfig | null;
}

export const PANEL_CONFIG = new InjectionToken<PanelConfig>('panel-config');

const FIREBASE_KEYS = ['apiKey', 'authDomain', 'projectId', 'appId'] as const;

/** Solo `https`; `http` únicamente contra la máquina local. Se devuelve el origen, sin ruta ni barra final. */
function apiOrigin(value: unknown): string {
  if (typeof value !== 'string') {
    return '';
  }
  try {
    const url = new URL(value);
    const local = url.hostname === 'localhost' || url.hostname === '127.0.0.1';
    return url.protocol === 'https:' || (local && url.protocol === 'http:') ? url.origin : '';
  } catch {
    return '';
  }
}

function firebaseConfig(value: unknown): FirebaseWebConfig | null {
  const source = (value ?? {}) as Record<string, unknown>;
  const complete = FIREBASE_KEYS.every((key) => typeof source[key] === 'string' && source[key]);
  return complete ? (source as unknown as FirebaseWebConfig) : null;
}

export function parsePanelConfig(raw: unknown): PanelConfig {
  const source = (raw ?? {}) as { apiUrl?: unknown; firebase?: unknown };
  return { apiUrl: apiOrigin(source.apiUrl), firebase: firebaseConfig(source.firebase) };
}

/** Sin `/config.json` válido el panel arranca «sin configurar»: no llama a ninguna API. */
export async function loadPanelConfig(fetcher: typeof fetch): Promise<PanelConfig> {
  try {
    const response = await fetcher('/config.json', { cache: 'no-store' });
    return parsePanelConfig(await response.json());
  } catch {
    return parsePanelConfig(null);
  }
}
