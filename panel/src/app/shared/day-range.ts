/** Un día `aaaa-mm-dd` como inicio y fin en UTC, para los filtros `desde` y `hasta` del contrato. */
export function dayStart(day: string): string | undefined {
  return day ? `${day}T00:00:00Z` : undefined;
}

export function dayEnd(day: string): string | undefined {
  return day ? `${day}T23:59:59Z` : undefined;
}
