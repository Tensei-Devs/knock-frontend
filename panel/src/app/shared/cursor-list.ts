import { computed, signal } from '@angular/core';
import { RequestState } from './request-state';

export interface Page<T> {
  readonly items: readonly T[];
  readonly nextCursor: string | null;
}

/** Listado por cursor: pide la página siguiente y no repite elementos. Los datos viven solo en esta instancia. */
export class CursorList<T> {
  readonly state = new RequestState();
  readonly items = signal<readonly T[]>([]);
  private readonly cursor = signal<string | null>(null);
  private readonly loaded = signal(false);

  readonly hasMore = computed(() => this.cursor() !== null);
  readonly empty = computed(() => this.loaded() && this.items().length === 0);

  constructor(
    private readonly fetch: (cursor: string | undefined) => Promise<Page<T>>,
    private readonly keyOf: (item: T) => string,
  ) {}

  /** Primera página (también al cambiar de filtros): descarta lo anterior. */
  reload(): Promise<void> {
    this.state.discard();
    this.items.set([]);
    this.cursor.set(null);
    this.loaded.set(false);
    return this.next();
  }

  /** Página siguiente; sirve también para reintentar a mano la que falló. */
  async next(): Promise<void> {
    const page = await this.state.run(() => this.fetch(this.cursor() ?? undefined));
    if (!page) {
      return;
    }
    const known = new Set(this.items().map(this.keyOf));
    const fresh = page.items.filter((item) => !known.has(this.keyOf(item)));
    this.items.set([...this.items(), ...fresh]);
    this.cursor.set(page.nextCursor ?? null);
    this.loaded.set(true);
  }

  update(key: string, change: Partial<T>): void {
    this.items.update((items) =>
      items.map((item) => (this.keyOf(item) === key ? { ...item, ...change } : item)),
    );
  }

  destroy(): void {
    this.state.destroy();
    this.items.set([]);
  }
}
