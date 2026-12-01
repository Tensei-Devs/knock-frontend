import { AbstractControl, ValidationErrors, ValidatorFn } from '@angular/forms';

/** Caracteres de control (C0, DEL, C1) y separadores de línea Unicode; en texto de varias líneas se admite el salto `
`. */
function isControl(code: number, allowNewline: boolean): boolean {
  if (allowNewline && code === 0x0a) {
    return false;
  }
  return code <= 0x1f || (code >= 0x7f && code <= 0x9f) || code === 0x2028 || code === 0x2029;
}

export function hasControlChars(text: string, allowNewline = false): boolean {
  return Array.from(text).some((char) => isControl(char.codePointAt(0)!, allowNewline));
}

/** Rechaza caracteres de control (spec 023 y 043: texto libre sin caracteres invisibles). */
export function noControlChars(allowNewline = false): ValidatorFn {
  return (control: AbstractControl): ValidationErrors | null =>
    typeof control.value === 'string' && hasControlChars(control.value, allowNewline)
      ? { control: true }
      : null;
}

/** Deja solo dígitos ASCII y recorta al máximo: así un pegado largo, con letras o emojis no llega al servidor. */
export function digitsOnly(value: string, max: number): string {
  return value.replace(/\D/g, '').slice(0, max);
}

/** Un día `aaaa-mm-dd` que existe en el calendario. */
export function isRealDay(day: string): boolean {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(day)) {
    return false;
  }
  const date = new Date(`${day}T00:00:00Z`);
  return !Number.isNaN(date.getTime()) && date.toISOString().startsWith(day);
}

/** Un identificador de ruta: letras, números, guion y guion bajo, hasta 64. */
export const ID_PATTERN = /^[A-Za-z0-9_-]{1,64}$/;
