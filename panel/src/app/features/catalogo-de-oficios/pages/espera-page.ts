import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { TEXTS } from '../../../core/i18n/texts';
import { CatalogoNavComponent } from '../components/catalogo-nav.component';
import { ConteosComponent } from '../components/conteos.component';
import { CatalogoService } from '../services/catalogo.service';

/** Cuántas personas esperan por código postal (spec 044, LIS-02): solo conteos, sin celulares. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CatalogoNavComponent, ConteosComponent],
  selector: 'app-espera-page',
  standalone: true,
  styleUrl: './catalogo.scss',
  template: `<main class="screen">
    <app-catalogo-nav />
    <h1>{{ t.catalogo.espera }}</h1>
    <app-conteos
      [heading]="t.catalogo.codigoPostal"
      [emptyText]="t.catalogo.sinEspera"
      [fetch]="fetch"
    />
  </main>`,
})
export class EsperaPage {
  private readonly service = inject(CatalogoService);
  protected readonly t = inject(TEXTS);

  protected readonly fetch = async (cursor: string | undefined) => {
    const page = await this.service.waitlist(cursor);
    const items = page.items.map((zone) => ({ key: zone.codigoPostal, total: zone.cantidad }));
    return { items, nextCursor: page.nextCursor };
  };
}
