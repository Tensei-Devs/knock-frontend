import { Routes } from '@angular/router';
import { permisosGuard, sessionGuard } from './core/auth/permisos.guard';

const acceso = () => import('./features/acceso/acceso.routes');
const revision = () => import('./features/revision-de-verificaciones-y-reportes/revision.routes');

/** Cada función del panel se carga bajo demanda; no se importa ninguna página de forma directa. */
const catalogo = () => import('./features/catalogo-de-oficios/catalogo.routes');

export const routes: Routes = [
  { path: 'acceso', loadChildren: () => acceso().then((module) => module.ACCESO_ROUTES) },
  { path: 'activar', loadChildren: () => acceso().then((module) => module.ACTIVACION_ROUTES) },
  // Alias: es la ruta que hoy imprime la herramienta de alta del backend.
  { path: 'activacion', loadChildren: () => acceso().then((module) => module.ACTIVACION_ROUTES) },
  { path: 'sin-permiso', loadChildren: () => acceso().then((module) => module.SIN_PERMISO_ROUTES) },
  { path: 'sin-acceso', loadChildren: () => acceso().then((module) => module.SIN_ACCESO_ROUTES) },
  {
    path: 'revision/verificaciones',
    canActivate: [permisosGuard],
    data: { permiso: 'verification:review' },
    loadChildren: () => revision().then((module) => module.VERIFICACIONES_ROUTES),
  },
  {
    path: 'revision/reportes',
    canActivate: [permisosGuard],
    data: { permiso: 'reports:resolve' },
    loadChildren: () => revision().then((module) => module.REPORTES_ROUTES),
  },
  {
    path: 'revision/apelaciones',
    canActivate: [permisosGuard],
    data: { permiso: 'reports:resolve' },
    loadChildren: () => revision().then((module) => module.APELACIONES_ROUTES),
  },
  {
    path: 'revision/opiniones',
    canActivate: [permisosGuard],
    data: { permiso: 'reviews:moderate' },
    loadChildren: () => revision().then((module) => module.OPINIONES_ROUTES),
  },
  {
    path: 'catalogo',
    canActivate: [permisosGuard],
    data: { permiso: 'catalog:manage' },
    loadChildren: () => catalogo().then((module) => module.CATALOGO_ROUTES),
  },
  {
    path: '',
    pathMatch: 'full',
    canActivate: [sessionGuard],
    loadChildren: () => import('./features/home/home.routes').then((module) => module.HOME_ROUTES),
  },
  { path: '**', redirectTo: '' },
];
