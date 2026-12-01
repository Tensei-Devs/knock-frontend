// Ayudas de prueba del panel: proveedores con el cliente generado real, el interceptor real y HTTP simulado.
// Los datos son ficticios.
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { HttpTestingController, provideHttpClientTesting } from '@angular/common/http/testing';
import { EnvironmentProviders, Provider } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { BASE_PATH } from '../app/api/variables';
import { SessionStore } from '../app/core/auth/almacen-sesion';
import { authInterceptor } from '../app/core/auth/auth.interceptor';
import { Permission } from '../app/core/auth/permiso';
import { PANEL_CONFIG, PanelConfig } from '../app/core/config/panel-config';
import { TEXTS } from '../app/core/i18n/texts';
import { ES } from '../locale/es';

export const API = 'https://api.knock.test';

export const TEST_CONFIG: PanelConfig = {
  apiUrl: API,
  firebase: { apiKey: 'test', authDomain: 'test.invalid', projectId: 'test', appId: 'test' },
};

export function panelTestProviders(): (Provider | EnvironmentProviders)[] {
  return [
    provideHttpClient(withInterceptors([authInterceptor])),
    provideHttpClientTesting(),
    { provide: PANEL_CONFIG, useValue: TEST_CONFIG },
    { provide: BASE_PATH, useValue: API },
    { provide: TEXTS, useValue: ES },
  ];
}

/** Respuesta de sesión ficticia (spec 023, §4). */
export function sessionResponse(permisos: Permission[], minutes = 15) {
  return {
    accessToken: 'token-de-prueba',
    expiraEn: new Date(Date.now() + minutes * 60_000).toISOString(),
    permisos: [...permisos],
    nombre: 'Persona de prueba',
  };
}

export function openTestSession(...permisos: Permission[]): void {
  TestBed.inject(SessionStore).open(sessionResponse(permisos));
}

export function http(): HttpTestingController {
  return TestBed.inject(HttpTestingController);
}

/** Cuerpo y opciones de un ProblemDetails como los del backend. */
export function problem(status: number, code?: string, retryAfter?: number) {
  const headers: Record<string, string> =
    retryAfter === undefined ? {} : { 'Retry-After': String(retryAfter) };
  return {
    body: { status, code: code ?? null, detail: 'cuerpo-que-nunca-se-muestra' },
    options: { status, statusText: 'Error', headers },
  };
}

/** Responde con error la única petición pendiente a esa URL (sin contar la consulta). */
export function fail(url: string, status: number, code?: string, retryAfter?: number): void {
  const { body, options } = problem(status, code, retryAfter);
  http()
    .expectOne((request) => request.url === url)
    .flush(body, options);
}

/** Deja correr las promesas pendientes (la aplicación de pruebas no usa zonas). */
export function settle(): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, 0));
}
