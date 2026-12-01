import { digitsOnly, hasControlChars, ID_PATTERN, isRealDay } from './text-rules';

describe('reglas de texto compartidas', () => {
  it('detecta caracteres de control y deja pasar emojis y acentos', () => {
    expect(hasControlChars('Plomería 🔧')).toBe(false);
    expect(hasControlChars('a\u0000b')).toBe(true);
    expect(hasControlChars('a\tb')).toBe(true);
    expect(hasControlChars('a b')).toBe(true);
    expect(hasControlChars('a\u0085b')).toBe(true);
  });

  it('el salto de línea solo se admite cuando se pide', () => {
    expect(hasControlChars('uno\ndos')).toBe(true);
    expect(hasControlChars('uno\ndos', true)).toBe(false);
    expect(hasControlChars('uno\u0000dos', true)).toBe(true);
  });

  it('digitsOnly quita lo que no es dígito y recorta al máximo', () => {
    expect(digitsOnly('12ab-34 😀56789', 6)).toBe('123456');
    expect(digitsOnly("' OR 1=1", 6)).toBe('11');
    expect(digitsOnly('<script>', 6)).toBe('');
    expect(digitsOnly('١٢٣٤٥٦', 6)).toBe('');
  });

  it('isRealDay exige un día que existe', () => {
    expect(isRealDay('2026-02-28')).toBe(true);
    expect(isRealDay('2026-02-30')).toBe(false);
    expect(isRealDay('2026-13-01')).toBe(false);
    expect(isRealDay("2026-01-01' OR 1=1")).toBe(false);
    expect(isRealDay('')).toBe(false);
  });

  it('ID_PATTERN rechaza rutas, comillas, objetos y textos largos', () => {
    expect(ID_PATTERN.test('0123456789abcdef01234567')).toBe(true);
    const hostile = ['../x', "' OR 1=1", '{"$ne":null}', '<script>', 'a'.repeat(65), '', 'a b', 'a\n'];
    for (const bad of hostile) {
      expect(ID_PATTERN.test(bad)).toBe(false);
    }
  });
});
