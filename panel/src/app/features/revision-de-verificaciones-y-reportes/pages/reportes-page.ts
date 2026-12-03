import { DatePipe } from '@angular/common';
import {
  ChangeDetectionStrategy,
  Component,
  computed,
  DestroyRef,
  inject,
  OnDestroy,
  OnInit,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { MatDialog } from '@angular/material/dialog';
import { ActivatedRoute, RouterLink } from '@angular/router';
import type { AppealResolutionResult } from '../../../api/model/appeal-resolution-result';
import type { ReportDecisionResult } from '../../../api/model/report-decision-result';
import type { ReportDetail } from '../../../api/model/report-detail';
import { SessionStore } from '../../../core/auth/almacen-sesion';
import { format, TEXTS } from '../../../core/i18n/texts';
import { confirmAction } from '../../../shared/confirm-dialog.component';
import { CursorList } from '../../../shared/cursor-list';
import { RequestState } from '../../../shared/request-state';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { ID_PATTERN } from '../../../shared/text-rules';
import { DecisionFormComponent, DecisionValue } from '../components/decision-form.component';
import { FiltrosColaComponent } from '../components/filtros-cola.component';
import {
  isSecureEvidence,
  NO_FILTERS,
  QueueFilters,
  Report,
  REPORT_STATES,
  SEVERITIES,
} from '../models/revision';
import { ModeracionService } from '../services/moderacion.service';
import { ReportesService } from '../services/reportes.service';

/** Cola y detalle de reportes. Las apelaciones de suspensión usan el mismo detalle. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    DatePipe,
    DecisionFormComponent,
    FiltrosColaComponent,
    MatButtonModule,
    MatCardModule,
    RequestStatusComponent,
    RouterLink,
  ],
  selector: 'app-reportes-page',
  standalone: true,
  styleUrl: './revision.scss',
  templateUrl: './reportes-page.html',
})
export class ReportesPage implements OnInit, OnDestroy {
  private readonly service = inject(ReportesService);
  private readonly moderation = inject(ModeracionService);
  private readonly dialog = inject(MatDialog);
  private readonly route = inject(ActivatedRoute);
  private readonly session = inject(SessionStore);
  private readonly destroyRef = inject(DestroyRef);
  protected readonly t = inject(TEXTS);
  protected readonly inAppeals = this.route.snapshot.data['appeal'] === true;
  protected readonly detailId = signal<string | null>(null);
  protected readonly validId = computed(() => ID_PATTERN.test(this.detailId() ?? ''));
  protected readonly details = new RequestState();
  protected readonly detail = signal<ReportDetail | null>(null);
  protected readonly canOpenReview = computed(() => this.session.has('reviews:moderate'));
  protected readonly secureEvidence = isSecureEvidence;
  protected readonly severities = SEVERITIES;
  protected readonly states = REPORT_STATES;
  protected readonly codes = {
    report_not_found: this.t.revision.errores.noExisteReporte,
    report_already_decided: this.t.revision.errores.reporteDecidido,
    appeal_not_found: this.t.revision.errores.noExisteApelacion,
    appeal_already_resolved: this.t.revision.errores.apelacionResuelta,
    self_review_not_allowed: this.t.revision.errores.apelacionPropia,
  };

  private filters = NO_FILTERS;
  protected readonly list = new CursorList<Report>(
    (cursor) => this.service.list(this.filters, cursor),
    (item) => item.id,
  );
  protected readonly sending = new RequestState();
  protected readonly selected = signal<string | null>(null);
  protected readonly result = signal<ReportDecisionResult | null>(null);
  protected readonly appealResult = signal<AppealResolutionResult | null>(null);
  protected readonly confirming = signal(false);
  protected readonly visibleReports = computed(() => {
    const detail = this.detail();
    return this.detailId() === null ? this.list.items() : detail ? [detail] : [];
  });

  ngOnInit(): void {
    this.route.paramMap.pipe(takeUntilDestroyed(this.destroyRef)).subscribe((params) => {
      const id = params.get('id');
      this.details.discard();
      this.detail.set(null);
      this.detailId.set(id);
      this.appealResult.set(null);
      this.select(id);
      if (id === null) {
        void this.list.reload();
      } else {
        void this.openDetail();
      }
    });
  }

  ngOnDestroy(): void {
    this.list.destroy();
    this.details.destroy();
    this.sending.destroy();
    this.detailId.set(null);
    this.selected.set(null);
  }

  protected async openDetail(): Promise<void> {
    const id = this.detailId();
    if (!id || !this.validId()) {
      return;
    }
    const detail = await this.details.run(() => this.service.detail(id));
    if (detail) {
      this.detail.set(detail);
    }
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
    if (this.confirming() || this.sending.busy() || this.sending.wait.active()) {
      return;
    }
    this.confirming.set(true);
    const accepted = await confirmAction(this.dialog, {
      title: this.t.revision.confirmarReporte,
      detail: format(this.t.revision.confirmarReporteDetalle, {
        gravedad: this.t.revision.valores[choice],
      }),
    });
    this.confirming.set(false);
    if (!accepted || this.selected() !== id) {
      return;
    }
    const result = await this.sending.run(() => this.service.decide(id, choice, motivo));
    if (result) {
      this.result.set(result);
      const { estado, gravedad, prioridad } = result;
      this.list.update(id, { estado, gravedad, prioridad });
      this.detail.update((item) => item && { ...item, estado, gravedad, prioridad });
    }
  }

  protected async resolveAppeal(id: string, decision: 'aceptar' | 'rechazar'): Promise<void> {
    if (this.confirming() || this.sending.busy() || this.sending.wait.active()) {
      return;
    }
    this.confirming.set(true);
    const accepted = await confirmAction(this.dialog, {
      title: this.t.revision.confirmarDecision,
      detail: format(this.t.revision.confirmarApelacion, {
        decision: this.t.revision.valores[decision],
      }),
    });
    this.confirming.set(false);
    if (!accepted || this.detailId() !== id) {
      return;
    }
    const result = await this.sending.run(() => this.moderation.resolveAppeal(id, decision));
    if (result) {
      this.appealResult.set(result);
      this.detail.update((item) => {
        if (!item?.apelacion) {
          return item;
        }
        const estado = result.decision === 'aceptar' ? 'aceptada' : 'rechazada';
        return { ...item, estado: result.estado, apelacion: { ...item.apelacion, estado } };
      });
    }
  }
}
