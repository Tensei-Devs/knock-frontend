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
];
