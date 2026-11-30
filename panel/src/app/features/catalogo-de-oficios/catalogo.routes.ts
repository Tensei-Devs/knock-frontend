import { Routes } from '@angular/router';

export const CATALOGO_ROUTES: Routes = [
  {
    path: '',
    loadComponent: () => import('./pages/oficios-page').then((module) => module.OficiosPage),
  },
  {
    path: 'pedidos',
    loadComponent: () => import('./pages/pedidos-page').then((module) => module.PedidosPage),
  },
  {
    path: 'espera',
    loadComponent: () => import('./pages/espera-page').then((module) => module.EsperaPage),
  },
];
