// Las pantallas piden sus datos al iniciarse (ngOnInit), no al construirse (SonarCloud S7059).
import { OnDestroy, OnInit, Type } from '@angular/core';
import { TestBed } from '@angular/core/testing';
import { MatDialog } from '@angular/material/dialog';
import { ActivatedRoute, convertToParamMap, provideRouter } from '@angular/router';
import { of } from 'rxjs';
import { http, openTestSession, panelTestProviders, settle } from '../../testing/panel-testing';
import { ACTIVATION_LINK } from '../core/auth/activation-token';
import { ActivacionPage } from './acceso/pages/activacion-page';
import { OficiosPage } from './catalogo-de-oficios/pages/oficios-page';
import { ApelacionesPage } from './revision-de-verificaciones-y-reportes/pages/apelaciones-page';
import { OpinionPage } from './revision-de-verificaciones-y-reportes/pages/opinion-page';
import { ReportesPage } from './revision-de-verificaciones-y-reportes/pages/reportes-page';
import { VerificacionPage } from './revision-de-verificaciones-y-reportes/pages/verificacion-page';
import { VerificacionesPage } from './revision-de-verificaciones-y-reportes/pages/verificaciones-page';

const ID = '0123456789abcdef01234567';
const paramMap = convertToParamMap({ id: ID });
const ROUTE = { paramMap: of(paramMap), snapshot: { paramMap, data: {} } };

const PAGES: [string, Type<unknown>][] = [
  ['activación', ActivacionPage],
  ['oficios', OficiosPage],
  ['apelaciones', ApelacionesPage],
  ['opinión', OpinionPage],
  ['reportes', ReportesPage],
  ['verificación', VerificacionPage],
  ['verificaciones', VerificacionesPage],
];

describe('carga inicial de las pantallas', () => {
  it.each(PAGES)('%s no pide nada al construirse y sí al iniciarse', async (_name, page) => {
    TestBed.configureTestingModule({
      providers: [
        provideRouter([]),
        ...panelTestProviders(),
        { provide: ActivatedRoute, useValue: ROUTE },
        { provide: ACTIVATION_LINK, useValue: { take: () => 'token-de-un-solo-uso' } },
        { provide: MatDialog, useValue: {} },
      ],
    });
    openTestSession(
      'verification:review',
      'reports:resolve',
      'reviews:moderate',
      'catalog:manage',
      'metrics:read',
    );

    // Solo el constructor: sin ciclo de vida ni detección de cambios.
    const instance = TestBed.runInInjectionContext(() => new page()) as OnInit & OnDestroy;
    await settle();
    expect(http().match(() => true)).toHaveLength(0);

    instance.ngOnInit();
    await settle();
    expect(http().match(() => true).length).toBeGreaterThan(0);
    instance.ngOnDestroy();
  });
});
