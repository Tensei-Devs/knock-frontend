import { DatePipe } from '@angular/common';
import { ChangeDetectionStrategy, Component, inject, OnDestroy, OnInit } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatTableModule } from '@angular/material/table';
import { RouterLink } from '@angular/router';
import { TEXTS } from '../../../core/i18n/texts';
import { CursorList } from '../../../shared/cursor-list';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { FiltrosColaComponent } from '../components/filtros-cola.component';
import {
  NO_FILTERS,
  QueueFilters,
  VERIFICATION_KINDS,
  VERIFICATION_STATES,
  VerificationSummary,
} from '../models/revision';
import { VerificacionesService } from '../services/verificaciones.service';

/** Cola de verificaciones y recuperaciones (spec 043, VER-03): sin fotos ni datos personales. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    DatePipe,
    FiltrosColaComponent,
    MatButtonModule,
    MatTableModule,
    RequestStatusComponent,
    RouterLink,
  ],
  selector: 'app-verificaciones-page',
  standalone: true,
  styleUrl: './revision.scss',
  templateUrl: './verificaciones-page.html',
})
export class VerificacionesPage implements OnInit, OnDestroy {
  private readonly service = inject(VerificacionesService);
  protected readonly t = inject(TEXTS);
  protected readonly kinds = VERIFICATION_KINDS;
  protected readonly states = VERIFICATION_STATES;
  protected readonly columns = ['enviadaEn', 'tipo', 'nivel', 'estado', 'id', 'abrir'];

  private filters = NO_FILTERS;
  protected readonly list = new CursorList<VerificationSummary>(
    (cursor) => this.service.list(this.filters, cursor),
    (item) => item.id,
  );

  ngOnInit(): void {
    void this.list.reload();
  }

  ngOnDestroy(): void {
    this.list.destroy();
  }

  protected apply(filters: QueueFilters): void {
    this.filters = filters;
    void this.list.reload();
  }
}
