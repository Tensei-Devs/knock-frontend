import { InjectionToken } from '@angular/core';
import { EN } from '../../../locale/en';
import { Catalog, ES } from '../../../locale/es';

export function pickCatalog(language: string | undefined): Catalog {
  return language?.toLowerCase().startsWith('en') ? EN : ES;
}

/** Textos del panel según el idioma del navegador; español por omisión. */
export const TEXTS = new InjectionToken<Catalog>('panel-texts', {
  providedIn: 'root',
  factory: () => pickCatalog(globalThis.navigator?.language),
});

/** Sustituye `{clave}` por su valor. */
export function format(text: string, values: Record<string, string | number>): string {
  return Object.entries(values).reduce(
    (result, [key, value]) => result.replace(`{${key}}`, String(value)),
    text,
  );
}
