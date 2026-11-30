import { inject } from '@angular/core';
import { Router, Routes } from '@angular/router';
import { SessionStore } from '../../core/auth/almacen-sesion';

/** Con la sesión abierta, la pantalla de acceso lleva al inicio. */
const onlyWithoutSession = () => !inject(SessionStore).session() || inject(Router).parseUrl('/');

export const ACCESO_ROUTES: Routes = [
  {
    path: '',
    canActivate: [onlyWithoutSession],
    loadComponent: () => import('./pages/acceso-page').then((module) => module.AccesoPage),
  },
];

export const ACTIVACION_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () => import('./pages/activacion-page').then((module) => module.ActivacionPage),
  },
];

export const SIN_PERMISO_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () => import('./pages/sin-permiso-page').then((module) => module.SinPermisoPage),
  },
];

export const SIN_ACCESO_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () => import('./pages/sin-acceso-page').then((module) => module.SinAccesoPage),
  },
];
