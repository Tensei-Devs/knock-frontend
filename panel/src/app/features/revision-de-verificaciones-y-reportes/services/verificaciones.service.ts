import { inject, Injectable } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AdminVerificacionesService } from '../../../api/api/admin-verificaciones.service';
import type { VerificationDecisionResult } from '../../../api/model/verification-decision-result';
import { API_VERSION } from '../../../core/auth/sesion-panel.service';
import type { Page } from '../../../shared/cursor-list';
import { QueueFilters, VerificationSummary, VerificationView } from '../models/revision';
import { readQueue } from './cola';

function summary(item: VerificationSummary): VerificationSummary {
  const { id, tipo, nivel, estado, enviadaEn } = item;
  return { id, tipo, nivel, estado, enviadaEn };
}

/** Solo pasan los campos que declara el contrato (spec 043, CA-01, CA-05 y CA-09). */
@Injectable({ providedIn: 'root' })
export class VerificacionesService {
  private readonly api = inject(AdminVerificacionesService);

  list(filters: QueueFilters, cursor?: string): Promise<Page<VerificationSummary>> {
    return readQueue(
      (...query) => this.api.apiVversionAdminVerificacionesGet(API_VERSION, ...query),
      filters,
      cursor,
      summary,
    );
  }

  /**
   * Abre una verificación (queda en la auditoría). Los enlaces firmados de las fotos se descartan aquí: hoy entregan
   * el archivo cifrado (backend 053) y no deben quedar en memoria, almacenamiento ni registros.
   */
  async open(id: string): Promise<VerificationView> {
    const detail = await firstValueFrom(
      this.api.apiVversionAdminVerificacionesIdGet(id, API_VERSION),
    );
    return {
      ...summary(detail),
      fotos: detail.fotos.map(({ tipo, venceEn }) => ({ tipo, venceEn })),
    };
  }

  async decide(id: string, decision: string, motivo: string): Promise<VerificationDecisionResult> {
    const body = { decision, motivo: motivo.trim() || null };
    const result = await firstValueFrom(
      this.api.apiVversionAdminVerificacionesIdDecisionPost(id, API_VERSION, body),
    );
    return { id: result.id, estado: result.estado, decididaEn: result.decididaEn };
  }
}
