import { Type } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { provideRouter } from '@angular/router';
import axe from 'axe-core';
import { AccessDriver } from '../../../../testing/access-page';
import { panelTestProviders } from '../../../../testing/panel-testing';
import { SinAccesoPage } from './sin-acceso-page';
import { SinPermisoPage } from './sin-permiso-page';

/** El contraste no se puede calcular sin un navegador real: lo comprueba el E2E con axe (`e2e/panel.spec.ts`). */
async function violations(element: HTMLElement): Promise<string[]> {
  const result = await axe.run(element, {
    rules: { 'color-contrast': { enabled: false }, region: { enabled: false } },
  });
  return result.violations.map((violation) => `${violation.id}: ${violation.help}`);
}

function expectKeyboardOrder(element: HTMLElement): void {
  expect(element.querySelector('[tabindex]:not([tabindex="0"]):not([tabindex="-1"])')).toBeNull();
}

describe('accesibilidad del acceso', () => {
  it('CA_023_12 cada paso del acceso pasa axe, con etiqueta, foco y errores anunciados', async () => {
    const page = await AccessDriver.create();
    expect(await violations(page.element)).toEqual([]);
    expect(document.activeElement).toBe(page.input);
    expect(page.element.querySelector('label')?.textContent).toContain('Celular');

    await page.send('55');
    expect(page.element.querySelector('[aria-live="polite"]')).not.toBeNull();
    await page.send('5512345678');
    expect(await violations(page.element)).toEqual([]);
    expect(document.activeElement).toBe(page.input);
    expectKeyboardOrder(page.element);
    page.destroy();
  });

  it.each<[string, Type<unknown>]>([
    ['Sin permiso', SinPermisoPage],
    ['Sin acceso', SinAccesoPage],
  ])('CA_023_12 «%s» pasa axe y se opera con teclado', async (_name, component) => {
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
    const fixture = TestBed.createComponent(component);
    fixture.detectChanges();
    const element = fixture.nativeElement as HTMLElement;
    document.body.appendChild(element);

    expect(await violations(element)).toEqual([]);
    expect(element.querySelector('h1')).not.toBeNull();
    expect(element.querySelector('a[href]')).not.toBeNull();
    expectKeyboardOrder(element);
    element.remove();
  });
});
