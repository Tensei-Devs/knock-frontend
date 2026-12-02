import {
  ChangeDetectionStrategy,
  Component,
  inject,
  OnDestroy,
  OnInit,
  signal,
} from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatDialog } from '@angular/material/dialog';
import { MatTableModule } from '@angular/material/table';
import { format, TEXTS } from '../../../core/i18n/texts';
import { confirmAction } from '../../../shared/confirm-dialog.component';
import { RequestState } from '../../../shared/request-state';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { CatalogoNavComponent } from '../components/catalogo-nav.component';
import { OficioFormComponent } from '../components/oficio-form.component';
import { Trade, TradeDraft } from '../models/catalogo';
import { CatalogoService } from '../services/catalogo.service';

/** Qué se está capturando: un oficio nuevo (`trade: null`) o la edición de uno. */
interface Editing {
  readonly id: string;
  readonly trade: Trade | null;
}

/** Lista, alta y edición de oficios (spec 044, OFI-03 a OFI-05). */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CatalogoNavComponent,
    MatButtonModule,
    MatTableModule,
    OficioFormComponent,
    RequestStatusComponent,
  ],
  selector: 'app-oficios-page',
  standalone: true,
  styleUrl: './catalogo.scss',
  templateUrl: './oficios-page.html',
})
export class OficiosPage implements OnInit, OnDestroy {
  private readonly service = inject(CatalogoService);
  private readonly dialog = inject(MatDialog);
  protected readonly t = inject(TEXTS);
  protected readonly columns = [
    'clave',
    'nombre',
    'modalidad',
    'frases',
    'topePorcentaje',
    'topeFijoPorcentaje',
    'pisoAprobacion',
    'visitaMaxima',
    'activo',
    'editar',
  ];
  protected readonly codes = {
    trade_key_taken: this.t.catalogo.errores.claveRepetida,
    trade_not_found: this.t.catalogo.errores.noExiste,
  };

  protected readonly loading = new RequestState();
  protected readonly saving = new RequestState();
  protected readonly trades = signal<readonly Trade[] | null>(null);
  /** Lista de cero o un elemento: al cambiar de oficio el formulario se vuelve a crear. */
  protected readonly editing = signal<readonly Editing[]>([]);
  protected readonly saved = signal('');
  private confirming = false;

  ngOnInit(): void {
    void this.load();
  }

  ngOnDestroy(): void {
    this.loading.destroy();
    this.saving.destroy();
  }

  protected async load(): Promise<void> {
    const trades = await this.loading.run(() => this.service.list());
    if (trades) {
      this.trades.set(trades);
    }
  }

  protected edit(trade: Trade | null): void {
    this.editing.set([{ id: trade?.clave ?? '', trade }]);
    this.saved.set('');
    this.saving.discard();
  }

  protected close(): void {
    this.editing.set([]);
    this.saving.discard();
  }

  protected async save(current: Trade | null, draft: TradeDraft): Promise<void> {
    if (this.confirming || !(await this.confirm(current, draft))) {
      return;
    }
    const result = await this.saving.run(() =>
      current ? this.service.update(current.clave, draft) : this.service.create(draft),
    );
    if (result) {
      this.replace(result);
      this.editing.set([]);
      this.saved.set(current ? this.t.catalogo.guardado : this.t.catalogo.creado);
    }
  }

  private async confirm(current: Trade | null, draft: TradeDraft): Promise<boolean> {
    this.confirming = true;
    const texts = this.t.catalogo;
    const detail = current ? texts.confirmarCambioDetalle : texts.confirmarAltaDetalle;
    const accepted = await confirmAction(this.dialog, {
      title: current ? texts.confirmarCambio : texts.confirmarAlta,
      detail: format(detail, { nombre: draft.nombre.trim() }),
    });
    this.confirming = false;
    return accepted;
  }

  private replace(result: Trade): void {
    const trades = this.trades() ?? [];
    const exists = trades.some((trade) => trade.clave === result.clave);
    this.trades.set(
      exists
        ? trades.map((trade) => (trade.clave === result.clave ? result : trade))
        : [...trades, result],
    );
  }
}
