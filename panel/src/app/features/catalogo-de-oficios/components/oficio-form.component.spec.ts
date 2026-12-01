import { Screen } from '../../../../testing/screen';
import { TradeDraft } from '../models/catalogo';
import { OficioFormComponent } from './oficio-form.component';

const HOSTILE = [
  '<script>alert(1)</script>',
  "' OR 1=1 --",
  '{"$ne":null}',
  '../../etc/passwd',
  'a\u0000b',
  'a\tb',
];
const NAME = 'input[formcontrolname="nombre"]';
const KEY = 'input[formcontrolname="clave"]';

describe('formulario de oficio: entradas hostiles', () => {
  let screen: Screen<OficioFormComponent>;
  let saved: TradeDraft[];

  beforeEach(async () => {
    screen = await Screen.render(OficioFormComponent);
    saved = [];
    screen.fixture.componentInstance.save.subscribe((draft) => saved.push(draft));
    await screen.type(KEY, 'herreria');
    await screen.type(NAME, 'Herrería');
    await screen.type('textarea', 'Reja rota');
    for (const [field, value] of [
      ['topePorcentaje', '20'],
      ['topeFijoPorcentaje', '10'],
      ['pisoAprobacion', '500'],
      ['visitaMaxima', '300'],
    ]) {
      await screen.type(`input[formcontrolname="${field}"]`, value);
    }
    const page = screen.fixture.componentInstance as unknown as {
      form: { controls: { modalidad: { setValue(value: string): void } } };
    };
    page.form.controls.modalidad.setValue('domicilio');
    await screen.refresh();
  });

  afterEach(() => screen.destroy());

  async function blocked(selector: string, value: string): Promise<void> {
    await screen.type(selector, value);
    await screen.submit();
    expect(saved, `no debía enviarse: ${JSON.stringify(value).slice(0, 40)}`).toEqual([]);
  }

  it('con datos válidos emite el borrador (línea base)', async () => {
    await screen.submit();
    expect(saved.length).toBe(1);
  });

  it('los inputs declaran su límite en el HTML', () => {
    const attr = (selector: string, name: string) =>
      screen.element.querySelector(selector)!.getAttribute(name);
    expect(attr(KEY, 'maxlength')).toBe('16');
    expect(attr(NAME, 'maxlength')).toBe('40');
    expect(Number(attr('textarea', 'maxlength'))).toBeGreaterThan(600);
  });

  it('nombre: vacío, solo espacios y límite+1 se bloquean; el límite exacto pasa', async () => {
    for (const value of ['', '     ', '  ', 'x'.repeat(41)]) {
      await blocked(NAME, value);
    }
    await screen.type(NAME, 'x'.repeat(40));
    await screen.submit();
    expect(saved.length).toBe(1);
  });

  it('nombre: acepta emojis; bloquea caracteres de control y pegados enormes', async () => {
    await screen.type(NAME, 'Plomería 🔧');
    await screen.submit();
    expect(saved.length).toBe(1);
    saved.length = 0;
    for (const value of ['a\u0000b', 'a\tb', 'a 28b', 'x'.repeat(5000)]) {
      await blocked(NAME, value);
    }
  });

  it('clave: mayúsculas, espacios, símbolos y cargas se bloquean', async () => {
    for (const value of ['', 'HERRERIA', 'con espacio', 'a'.repeat(17), ...HOSTILE]) {
      await blocked(KEY, value);
    }
    await screen.type(KEY, 'a'.repeat(16));
    await screen.submit();
    expect(saved.length).toBe(1);
  });

  it('frases: 10 de 60 pasan; 11, una de 61 o con control se bloquean', async () => {
    const phrase = 'f'.repeat(60);
    await screen.type('textarea', Array(10).fill(phrase).join('\r\n'));
    await screen.submit();
    expect(saved.length).toBe(1);
    saved.length = 0;
    const bad = [Array(11).fill('f').join('\n'), 'f'.repeat(61), 'uno\u0000dos', 'x'.repeat(9000)];
    for (const value of bad) {
      await blocked('textarea', value);
    }
  });

  it('números: letras, negativos, decimales en enteros, cero y topes se bloquean', async () => {
    for (const value of ['abc', '-1', '101']) {
      await blocked('input[formcontrolname="topePorcentaje"]', value);
    }
    await screen.type('input[formcontrolname="topePorcentaje"]', '100');
    for (const value of ['abc', '0', '-5', '1.5', '2147483648']) {
      await blocked('input[formcontrolname="pisoAprobacion"]', value);
    }
    await screen.type('input[formcontrolname="pisoAprobacion"]', '2147483647');
    await screen.submit();
    expect(saved.length).toBe(1);
  });

  it('un campo numérico vacío no se envía al crear', async () => {
    await blocked('input[formcontrolname="visitaMaxima"]', '');
  });
});
