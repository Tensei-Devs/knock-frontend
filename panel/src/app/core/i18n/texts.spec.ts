import { EN } from '../../../locale/en';
import { ES } from '../../../locale/es';
import { format, pickCatalog } from './texts';

function paths(node: object, prefix = ''): string[] {
  return Object.entries(node).flatMap(([key, value]) =>
    typeof value === 'string' ? [`${prefix}${key}`] : paths(value, `${prefix}${key}.`),
  );
}

describe('catálogo de textos', () => {
  it('CA_023_12 español e inglés tienen las mismas claves y ninguna vacía', () => {
    expect(paths(EN)).toEqual(paths(ES));
    expect(JSON.stringify([ES, EN])).not.toContain('""');
  });

  it('elige inglés solo si el navegador está en inglés', () => {
    expect(pickCatalog('en-US')).toBe(EN);
    expect(pickCatalog('es-MX')).toBe(ES);
    expect(pickCatalog(undefined)).toBe(ES);
  });

  it('sustituye las variables del texto', () => {
    expect(format('Paso {n} de 3', { n: 2 })).toBe('Paso 2 de 3');
  });
});
