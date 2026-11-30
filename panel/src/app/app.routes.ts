import { Routes } from '@angular/router';
import { sessionGuard } from './core/auth/permisos.guard';

const acceso = () => import('./features/acceso/acceso.routes');

/** Cada función del panel se carga bajo demanda; no se importa ninguna página de forma directa. */
export const routes: Routes = [
  { path: 'acceso', loadChildren: () => acceso().then((module) => module.ACCESO_ROUTES) },
  { path: 'activar', loadChildren: () => acceso().then((module) => module.ACTIVACION_ROUTES) },
  // Alias: es la ruta que hoy imprime la herramienta de alta del backend.
  { path: 'activacion', loadChildren: () => acceso().then((module) => module.ACTIVACION_ROUTES) },
  { path: 'sin-permiso', loadChildren: () => acceso().then((module) => module.SIN_PERMISO_ROUTES) },
  { path: 'sin-acceso', loadChildren: () => acceso().then((module) => module.SIN_ACCESO_ROUTES) },
  {
    path: '',
    pathMatch: 'full',
    canActivate: [sessionGuard],
    loadChildren: () => import('./features/home/home.routes').then((module) => module.HOME_ROUTES),
  },
  { path: '**', redirectTo: '' },
];
