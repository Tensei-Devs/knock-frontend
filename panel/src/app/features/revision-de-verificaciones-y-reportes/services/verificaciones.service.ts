import { HttpErrorResponse } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AdminVerificacionesService } from '../../../api/api/admin-verificaciones.service';
import type { VerificationDecisionResult } from '../../../api/model/verification-decision-result';
import { API_VERSION } from '../../../core/auth/sesion-panel.service';
import type { Page } from '../../../shared/cursor-list';
import {
  PhotoSummary,
  QueueFilters,
  VerificationSummary,
  VerificationView,
} from '../models/revision';
import { readQueue } from './cola';

function summary(item: VerificationSummary): VerificationSummary {
  const { id, tipo, nivel, estado, enviadaEn } = item;
  return { id, tipo, nivel, estado, enviadaEn };
}

/** El pase de una foto sale de la ruta firmada que entrega el servidor; la ruta en sí no se conserva. */
function ticketOf(url: string): { vence: number; firma: string } {
  const query = new URL(url, 'https://panel.invalid').searchParams;
  return { vence: Number(query.get('vence')), firma: query.get('firma') ?? '' };
}

/** Con la respuesta como `blob`, el cuerpo de un error también llega como `Blob`: se lee para conservar su `code`. */
async function readBlobError(error: unknown): Promise<never> {
  if (error instanceof HttpErrorResponse && error.error instanceof Blob) {
    const body: unknown = await error.error
      .text()
      .then((text) => JSON.parse(text) as unknown)
      .catch(() => null);
    throw new HttpErrorResponse({
      error: body,
      headers: error.headers,
      status: error.status,
      statusText: error.statusText,
    });
  }
  throw error;
}

function readAsDataUrl(image: Blob): Promise<string> {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onload = () => resolve(String(reader.result));
    reader.onerror = () => reject(reader.error ?? new Error('photo_read_failed'));
    reader.readAsDataURL(image);
  });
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
   * Abre una verificación (queda en la auditoría). De cada foto solo se conserva su tipo, su vencimiento y el pase
   * para pedirla (`photo`); la ruta firmada no se guarda en memoria, almacenamiento ni registros.
   */
  async open(id: string): Promise<VerificationView> {
    const detail = await firstValueFrom(
      this.api.apiVversionAdminVerificacionesIdGet(id, API_VERSION),
    );
    return {
      ...summary(detail),
      fotos: detail.fotos.map(({ tipo, url, venceEn }) => ({ tipo, venceEn, ...ticketOf(url) })),
      ...(detail.tipo === 'recuperacion' && {
        actividadReciente: detail.actividadReciente,
        ejecutaDespuesDe: detail.ejecutaDespuesDe,
      }),
    };
  }

  /**
   * Pide una foto ya descifrada por el servidor (backend 053, VER-06; queda registrado quién la vio) y la entrega como
   * dirección `data:` para mostrarla. Solo vive en memoria: no se guarda ni se registra.
   */
  async photo(id: string, photo: PhotoSummary): Promise<string> {
    const request = this.api.apiVversionAdminVerificacionesIdFotosTipoGet(
      id,
      photo.tipo,
      API_VERSION,
      photo.vence,
      photo.firma,
      'body',
      false,
      { httpHeaderAccept: 'image/jpeg' },
    );
    // Con `Accept: image/jpeg` el cliente pide `blob`, aunque el contrato declara el cuerpo como texto.
    const image = (await firstValueFrom(request).catch(readBlobError)) as unknown as Blob;
    return readAsDataUrl(image);
  }

  async decide(id: string, decision: string, motivo: string): Promise<VerificationDecisionResult> {
    const body = { decision, motivo: motivo.trim() || null };
    const result = await firstValueFrom(
      this.api.apiVversionAdminVerificacionesIdDecisionPost(id, API_VERSION, body),
    );
    return { id: result.id, estado: result.estado, decididaEn: result.decididaEn };
  }
}
