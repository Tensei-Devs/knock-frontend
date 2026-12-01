import type { AdminTradeResponse } from '../../../api/model/admin-trade-response';

export type Trade = AdminTradeResponse;

export interface RequestedTrade {
  readonly texto: string;
  readonly cantidad: number;
}

export interface WaitlistZone {
  readonly codigoPostal: string;
  readonly cantidad: number;
}

/** Valores capturados en el formulario; `frases` es el texto con una frase por línea. */
export interface TradeDraft {
  readonly clave: string;
  readonly nombre: string;
  readonly modalidad: string;
  readonly frases: string;
  readonly topePorcentaje: number | null;
  readonly topeFijoPorcentaje: number | null;
  readonly pisoAprobacion: number | null;
  readonly visitaMaxima: number | null;
  readonly activo: boolean;
}

/** Reglas del backend 045 (R-18); el servidor vuelve a validar. */
export const MODALITIES = ['domicilio', 'taller', 'ambos'] as const;
export const KEY_PATTERN = /^[a-z0-9_-]{1,16}$/;
export const MAX_NAME = 40;
/** Los enteros del contrato son `int32`. */
export const MAX_INT = 2_147_483_647;
export const MAX_PHRASES = 10;
export const MAX_PHRASE = 60;
/** Diez frases de 60 y sus nueve saltos de línea (con CRLF, hasta 18). */
export const MAX_PHRASES_TEXT = MAX_PHRASES * MAX_PHRASE + 2 * (MAX_PHRASES - 1);

export function phrasesOf(text: string): string[] {
  return text
    .split(/\r\n|\r|\n/)
    .map((line) => line.trim())
    .filter((line) => line !== '');
}

export function arePhrasesValid(text: string): boolean {
  const phrases = phrasesOf(text);
  return phrases.length <= MAX_PHRASES && phrases.every((phrase) => phrase.length <= MAX_PHRASE);
}
