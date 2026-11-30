/** Lista cerrada de permisos del panel (spec 023, R-02); la decide el servidor, el panel no los infiere. */
export const PERMISSIONS = [
  'verification:review',
  'reports:resolve',
  'reviews:moderate',
  'catalog:manage',
  'metrics:read',
] as const;

export type Permission = (typeof PERMISSIONS)[number];

/** Un valor desconocido se ignora (spec 023, §5). */
export function knownPermissions(values: readonly string[]): Permission[] {
  return PERMISSIONS.filter((permission) => values.includes(permission));
}
