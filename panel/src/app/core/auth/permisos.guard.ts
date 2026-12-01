import { inject } from '@angular/core';
import { ActivatedRouteSnapshot, CanActivateFn, Router, UrlTree } from '@angular/router';
import { SessionStore } from './almacen-sesion';
import { Permission } from './permiso';
import { SesionPanelService } from './sesion-panel.service';

async function requireSession(): Promise<true | UrlTree> {
  const store = inject(SessionStore);
  const session = inject(SesionPanelService);
  const router = inject(Router);
  if (store.session() || (await session.restore())) {
    return true;
  }
  return router.parseUrl('/acceso');
}

/** Exige una sesión abierta (o renovable con la cookie). */
export const sessionGuard: CanActivateFn = () => requireSession();

/**
 * Exige el permiso declarado en `data.permiso` de la ruta (spec 023, R-04). Una ruta que no lo declara se deniega.
 * El servidor vuelve a comprobarlo en cada acción.
 */
export const permisosGuard: CanActivateFn = async (route: ActivatedRouteSnapshot) => {
  const store = inject(SessionStore);
  const router = inject(Router);
  const outcome = await requireSession();
  if (outcome !== true) {
    return outcome;
  }
  const required = route.data['permiso'] as Permission | undefined;
  return required && store.has(required) ? true : router.parseUrl('/sin-permiso');
};
