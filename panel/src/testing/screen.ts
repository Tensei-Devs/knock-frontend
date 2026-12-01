// Ayudas de prueba para las pantallas de negocio: dibujar, escribir, pulsar y revisar la accesibilidad.
import { Provider, Type } from '@angular/core';
import { ComponentFixture, TestBed } from '@angular/core/testing';
import { MATERIAL_ANIMATIONS } from '@angular/material/core';
import { MatDialog } from '@angular/material/dialog';
import { provideRouter, Router } from '@angular/router';
import axe from 'axe-core';
import { expect, vi } from 'vitest';
import { Permission } from '../app/core/auth/permiso';
import { openTestSession, panelTestProviders, settle } from './panel-testing';

/** Comprueba que una tarea no deja nada en el almacenamiento del navegador ni en la consola. */
export async function expectNoTraces(task: () => Promise<void>): Promise<void> {
  const setItem = vi.spyOn(Storage.prototype, 'setItem');
  const log = vi.spyOn(console, 'log');
  await task();

  expect(setItem).not.toHaveBeenCalled();
  expect(log).not.toHaveBeenCalled();
  setItem.mockRestore();
  log.mockRestore();
}

export class Screen<T> {
  readonly navigate: string[] = [];

  private constructor(readonly fixture: ComponentFixture<T>) {
    TestBed.inject(Router).navigateByUrl = (url) => {
      this.navigate.push(String(url));
      return Promise.resolve(true);
    };
  }

  static async render<T>(
    component: Type<T>,
    providers: Provider[] = [],
    permissions: Permission[] = [],
  ): Promise<Screen<T>> {
    TestBed.configureTestingModule({
      providers: [
        provideRouter([]),
        ...panelTestProviders(),
        { provide: MATERIAL_ANIMATIONS, useValue: { animationsDisabled: true } },
        ...providers,
      ],
    });
    if (permissions.length > 0) {
      openTestSession(...permissions);
    }
    const screen = new Screen(TestBed.createComponent(component));
    document.body.appendChild(screen.element);
    await screen.refresh();
    return screen;
  }

  get element(): HTMLElement {
    return this.fixture.nativeElement as HTMLElement;
  }

  get text(): string {
    return this.element.textContent ?? '';
  }

  async refresh(): Promise<void> {
    for (let turn = 0; turn < 3; turn++) {
      await settle();
      this.fixture.detectChanges();
    }
  }

  /** Botones por su texto visible, también los del diálogo de confirmación. */
  button(label: string): HTMLButtonElement | undefined {
    const buttons = Array.from(document.querySelectorAll('button'));
    return buttons.find((button) => button.textContent?.trim() === label);
  }

  async click(label: string): Promise<void> {
    this.button(label)!.click();
    await this.refresh();
  }

  async type(selector: string, value: string): Promise<void> {
    const field = this.element.querySelector<HTMLInputElement>(selector)!;
    field.value = value;
    field.dispatchEvent(new Event('input'));
    await this.refresh();
  }

  async choose(value: string): Promise<void> {
    this.element.querySelector<HTMLInputElement>(`input[type="radio"][value="${value}"]`)!.click();
    await this.refresh();
  }

  async submit(selector = 'form'): Promise<void> {
    this.element.querySelector(selector)!.dispatchEvent(new Event('submit'));
    await this.refresh();
  }

  /** Contraste excluido: jsdom no lo calcula (lo comprueba el E2E). */
  async violations(): Promise<string[]> {
    const result = await axe.run(this.element, {
      rules: { 'color-contrast': { enabled: false }, region: { enabled: false } },
    });
    return result.violations.map((violation) => `${violation.id}: ${violation.help}`);
  }

  destroy(): void {
    TestBed.inject(MatDialog).closeAll();
    this.element.remove();
    this.fixture.destroy();
  }
}
