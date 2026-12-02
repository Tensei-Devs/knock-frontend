import { Routes } from '@angular/router';

export const VERIFICACIONES_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/verificaciones-page').then((module) => module.VerificacionesPage),
  },
  {
    path: ':id',
    loadComponent: () =>
      import('./pages/verificacion-page').then((module) => module.VerificacionPage),
  },
];

export const REPORTES_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () => import('./pages/reportes-page').then((module) => module.ReportesPage),
  },
  {
    path: ':id',
    loadComponent: () => import('./pages/reportes-page').then((module) => module.ReportesPage),
  },
];

export const APELACIONES_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () =>
      import('./pages/apelaciones-page').then((module) => module.ApelacionesPage),
  },
  {
    path: ':id',
    data: { appeal: true },
    loadComponent: () => import('./pages/reportes-page').then((module) => module.ReportesPage),
  },
];

export const OPINIONES_ROUTES: Routes = [
  {
    path: ':id',
    loadComponent: () => import('./pages/opinion-page').then((module) => module.OpinionPage),
  },
];
