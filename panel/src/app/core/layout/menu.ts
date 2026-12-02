import type { Catalog } from '../../../locale/es';
import { Permission } from '../auth/permiso';

export interface MenuItem {
  readonly permission: Permission;
  readonly label: keyof Catalog['panel']['menu'];
  /** `null` para una sección con acceso contextual o sin pantalla. */
  readonly path: string | null;
}

export const MENU: readonly MenuItem[] = [
  { permission: 'verification:review', label: 'verificaciones', path: '/revision/verificaciones' },
  { permission: 'reports:resolve', label: 'reportes', path: '/revision/reportes' },
  { permission: 'reports:resolve', label: 'apelaciones', path: '/revision/apelaciones' },
  { permission: 'reviews:moderate', label: 'opiniones', path: null },
  { permission: 'catalog:manage', label: 'catalogo', path: '/catalogo' },
  { permission: 'metrics:read', label: 'metricas', path: null },
];

/** El menú solo muestra lo que la persona puede usar (spec 023, R-05). */
export function menuFor(permissions: readonly Permission[]): MenuItem[] {
  return MENU.filter((item) => permissions.includes(item.permission));
}
