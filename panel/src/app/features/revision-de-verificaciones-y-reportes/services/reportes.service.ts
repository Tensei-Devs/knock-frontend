import { inject, Injectable } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AdminReportesService } from '../../../api/api/admin-reportes.service';
import type { ReportDecisionResult } from '../../../api/model/report-decision-result';
import type { ReportDetail } from '../../../api/model/report-detail';
import { API_VERSION } from '../../../core/auth/sesion-panel.service';
import type { Page } from '../../../shared/cursor-list';
import { QueueFilters, Report } from '../models/revision';
import { readQueue } from './cola';

function report(item: Report): Report {
  const { id, motivo, descripcion, gravedad, estado, creadoEn, prioridad, referencia, apelacion } =
    item;
  return {
    id,
    motivo,
    descripcion,
    gravedad,
    estado,
    creadoEn,
    prioridad: prioridad ?? null,
    referencia: referencia ? { tipo: referencia.tipo, id: referencia.id } : null,
    apelacion: apelacion
      ? { origen: apelacion.origen, estado: apelacion.estado, presentadaEn: apelacion.presentadaEn }
      : null,
  };
}

/** Cola y decisión de reportes (spec 043); solo pasan los campos del contrato (CA-14 y CA-18). */
@Injectable({ providedIn: 'root' })
export class ReportesService {
  private readonly api = inject(AdminReportesService);

  list(filters: QueueFilters, cursor?: string): Promise<Page<Report>> {
    return readQueue(
      (...query) => this.api.apiVversionAdminReportesGet(API_VERSION, ...query),
      filters,
      cursor,
      report,
    );
  }

  async detail(id: string): Promise<ReportDetail> {
    const detail = await firstValueFrom(this.api.apiVversionAdminReportesIdGet(id, API_VERSION));
    const { id: reportId, motivo, descripcion, gravedad, estado, creadoEn, prioridad } = detail;
    const referencia = detail.referencia;
    const apelacion = detail.apelacion;
    return {
      id: reportId,
      motivo,
      descripcion,
      gravedad,
      estado,
      creadoEn,
      prioridad,
      referencia: referencia && {
        tipo: referencia.tipo,
        id: referencia.id,
        texto: referencia.texto,
        funcion: referencia.funcion,
      },
      apelacion: apelacion && {
        origen: apelacion.origen,
        estado: apelacion.estado,
        presentadaEn: apelacion.presentadaEn,
        texto: apelacion.texto,
      },
      evidencia: detail.evidencia.map(({ url, venceEn }) => ({ url, venceEn })),
    };
  }

  async decide(id: string, gravedad: string, motivo: string): Promise<ReportDecisionResult> {
    const body = { gravedad, motivo: motivo.trim() };
    const result = await firstValueFrom(
      this.api.apiVversionAdminReportesIdDecisionPost(id, API_VERSION, body),
    );
    const { estado, respuesta, prioridad } = result;
    return { id: result.id, estado, gravedad: result.gravedad, respuesta, prioridad };
  }
}
