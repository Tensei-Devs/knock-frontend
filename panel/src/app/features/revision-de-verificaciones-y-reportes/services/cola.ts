import { firstValueFrom, Observable } from 'rxjs';
import type { Page } from '../../../shared/cursor-list';
import { dayEnd, dayStart } from '../../../shared/day-range';
import { QueueFilters } from '../models/revision';

/** Parámetros de consulta comunes a las dos colas, en el orden del cliente generado. */
type Query = [
  clase: string | undefined,
  estado: string | undefined,
  desde: string | undefined,
  hasta: string | undefined,
  cursor: string | undefined,
];

/** Lee una página de una cola: arma la consulta y deja pasar solo lo que `pick` copia de cada elemento. */
export async function readQueue<T>(
  request: (...query: Query) => Observable<Page<T>>,
  filters: QueueFilters,
  cursor: string | undefined,
  pick: (item: T) => T,
): Promise<Page<T>> {
  const page = await firstValueFrom(
    request(
      filters.clase || undefined,
      filters.estado || undefined,
      dayStart(filters.desde),
      dayEnd(filters.hasta),
      cursor,
    ),
  );
  return { items: page.items.map(pick), nextCursor: page.nextCursor };
}
