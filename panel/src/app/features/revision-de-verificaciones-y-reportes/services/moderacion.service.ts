import { inject, Injectable } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AdminApelacionesService } from '../../../api/api/admin-apelaciones.service';
import { AdminReviewsService } from '../../../api/api/admin-reviews.service';
import type { AdminReviewDetail } from '../../../api/model/admin-review-detail';
import type { AppealQueueItem } from '../../../api/model/appeal-queue-item';
import type { AppealResolutionResult } from '../../../api/model/appeal-resolution-result';
import { API_VERSION } from '../../../core/auth/sesion-panel.service';
import type { Page } from '../../../shared/cursor-list';

@Injectable({ providedIn: 'root' })
export class ModeracionService {
  private readonly appeals = inject(AdminApelacionesService);
  private readonly reviews = inject(AdminReviewsService);

  async listAppeals(state: string, cursor?: string): Promise<Page<AppealQueueItem>> {
    const page = await firstValueFrom(
      this.appeals.apiVversionAdminApelacionesGet(API_VERSION, state, cursor),
    );
    return {
      items: page.items.map(({ id, estado, presentadaEn, resueltaEn, gravedad, mismaPersona }) => ({
        id,
        estado,
        presentadaEn,
        resueltaEn,
        gravedad,
        mismaPersona,
      })),
      nextCursor: page.nextCursor,
    };
  }

  async resolveAppeal(id: string, decision: string): Promise<AppealResolutionResult> {
    const result = await firstValueFrom(
      this.appeals.apiVversionAdminApelacionesIdResolucionPost(id, API_VERSION, { decision }),
    );
    return { id: result.id, estado: result.estado, decision: result.decision };
  }

  async review(id: string): Promise<AdminReviewDetail> {
    const item = await firstValueFrom(this.reviews.apiVversionAdminOpinionesIdGet(id, API_VERSION));
    const { tecnicoId, calificacion, texto, creadaEn, oculta, ocultaEn, ocultaMotivo } = item;
    return {
      id: item.id,
      tecnicoId,
      calificacion,
      texto,
      creadaEn,
      oculta,
      ocultaEn,
      ocultaMotivo,
      fotos: item.fotos.map(({ url }) => ({ url })),
      respuesta: item.respuesta && {
        texto: item.respuesta.texto,
        fecha: item.respuesta.fecha,
      },
    };
  }

  async hideReview(id: string, reason: string): Promise<void> {
    await firstValueFrom(
      this.reviews.apiVversionAdminOpinionesIdOcultarPost(id, API_VERSION, {
        motivo: reason.trim(),
      }),
    );
  }

  async showReview(id: string): Promise<void> {
    await firstValueFrom(this.reviews.apiVversionAdminOpinionesIdMostrarPost(id, API_VERSION));
  }
}
