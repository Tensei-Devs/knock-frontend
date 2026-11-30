import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { TEXTS } from '../../../core/i18n/texts';
import { CatalogoNavComponent } from '../components/catalogo-nav.component';
import { ConteosComponent } from '../components/conteos.component';
import { CatalogoService } from '../services/catalogo.service';

/** Oficios más pedidos, agrupados y contados por el servidor (spec 044, OFP-02). */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CatalogoNavComponent, ConteosComponent],
  selector: 'app-pedidos-page',
  standalone: true,
  styleUrl: './catalogo.scss',
  template: `<main class="screen">
    <app-catalogo-nav />
    <h1>{{ t.catalogo.pedidos }}</h1>
    <app-conteos [heading]="t.catalogo.texto" [emptyText]="t.catalogo.sinPedidos" [fetch]="fetch" />
  </main>`,
})
export class PedidosPage {
  private readonly service = inject(CatalogoService);
  protected readonly t = inject(TEXTS);

  protected readonly fetch = async (cursor: string | undefined) => {
    const page = await this.service.requested(cursor);
    const items = page.items.map(({ texto, cantidad }) => ({ key: texto, total: cantidad }));
    return { items, nextCursor: page.nextCursor };
  };
}
