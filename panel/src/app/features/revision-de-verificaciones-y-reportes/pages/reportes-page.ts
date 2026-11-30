import { DatePipe } from '@angular/common';
import { ChangeDetectionStrategy, Component, inject, OnDestroy, signal } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { MatDialog } from '@angular/material/dialog';
import type { ReportDecisionResult } from '../../../api/model/report-decision-result';
import { format, TEXTS } from '../../../core/i18n/texts';
import { confirmAction } from '../../../shared/confirm-dialog.component';
import { CursorList } from '../../../shared/cursor-list';
import { RequestState } from '../../../shared/request-state';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { DecisionFormComponent, DecisionValue } from '../components/decision-form.component';
import { FiltrosColaComponent } from '../components/filtros-cola.component';
import {
  NO_FILTERS,
  QueueFilters,
  Report,
  REPORT_STATES,
  SEVERITIES,
} from '../models/revision';
import { ReportesService } from '../services/reportes.service';

/** Cola de moderación y decisión en el mismo lugar (spec 043, REP-04 y REP-05): el contrato no tiene detalle aparte. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    DatePipe,
    DecisionFormComponent,
    FiltrosColaComponent,
    MatButtonModule,
    MatCardModule,
    RequestStatusComponent,
  ],
  selector: 'app-reportes-page',
  standalone: true,
  styleUrl: './revision.scss',
  templateUrl: './reportes-page.html',
})
export class ReportesPage implements OnDestroy {
  private readonly service = inject(ReportesService);
  private readonly dialog = inject(MatDialog);
  protected readonly t = inject(TEXTS);
  protected readonly severities = SEVERITIES;
  protected readonly states = REPORT_STATES;
  protected readonly codes = {
    report_not_found: this.t.revision.errores.noExisteReporte,
    report_already_decided: this.t.revision.errores.reporteDecidido,
  };

  private filters = NO_FILTERS;
  protected readonly list = new CursorList<Report>(
    (cursor) => this.service.list(this.filters, cursor),
    (item) => item.id,
  );
  protected readonly sending = new RequestState();
  protected readonly selected = signal<string | null>(null);
  protected readonly result = signal<ReportDecisionResult | null>(null);
  private confirming = false;

  constructor() {
    void this.list.reload();
  }

  ngOnDestroy(): void {
    this.list.destroy();
    this.sending.destroy();
  }

  protected apply(filters: QueueFilters): void {
    this.filters = filters;
    this.select(null);
    void this.list.reload();
  }

  protected select(id: string | null): void {
    this.selected.set(id);
    this.result.set(null);
    this.sending.discard();
  }

  protected async decide(id: string, { choice, motivo }: DecisionValue): Promise<void> {
    if (this.confirming) {
      return;
    }
    this.confirming = true;
    const accepted = await confirmAction(this.dialog, {
      title: this.t.revision.confirmarReporte,
      detail: format(this.t.revision.confirmarReporteDetalle, {
        gravedad: this.t.revision.valores[choice],
      }),
    });
    this.confirming = false;
    if (!accepted) {
      return;
    }
    const result = await this.sending.run(() => this.service.decide(id, choice, motivo));
    if (result) {
      this.result.set(result);
      const { estado, gravedad, prioridad } = result;
      this.list.update(id, { estado, gravedad, prioridad });
    }
  }
}
