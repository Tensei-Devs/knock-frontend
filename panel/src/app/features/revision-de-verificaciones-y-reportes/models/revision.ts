import type { ReportQueueItem } from '../../../api/model/report-queue-item';

export const VERIFICATION_KINDS = ['identidad', 'recuperacion'] as const;
export const VERIFICATION_STATES = [
  'en_revision',
  'verificada',
  'no_verificada',
  'sin_verificar',
  'en_captura',
] as const;
export const DECISIONS = ['aprobada', 'rechazada'] as const;
export const SEVERITIES = ['critica', 'alta', 'media', 'baja'] as const;
export const REPORT_STATES = ['abierto', 'decidido', 'en_apelacion'] as const;

export type Report = ReportQueueItem;

/** Filtros de las colas; las fechas son días `aaaa-mm-dd` y sin ellas el servidor usa los últimos 30 días. */
export interface QueueFilters {
  readonly clase: string;
  readonly estado: string;
  readonly desde: string;
  readonly hasta: string;
}

/** Tope del rango de fechas de una consulta, en días. */
export const MAX_RANGE_DAYS = 366;

export const NO_FILTERS: QueueFilters = { clase: '', estado: '', desde: '', hasta: '' };

/** Foto de una verificación: tipo, vencimiento y el pase (vencimiento y firma) para pedirla; la ruta firmada no se conserva. */
export interface PhotoSummary {
  readonly tipo: string;
  readonly venceEn: string;
  readonly vence: number;
  readonly firma: string;
}

export interface VerificationSummary {
  readonly id: string;
  readonly tipo: string;
  readonly nivel: string;
  readonly estado: string;
  readonly enviadaEn: string;
}

export interface VerificationView extends VerificationSummary {
  readonly fotos: readonly PhotoSummary[];
}

const REASON_MIN = 8;
const REASON_MAX = 300;

/** Un motivo escrito mide de 8 a 300 caracteres (backend 053, R-18 y R-20). */
export function isValidReason(text: string): boolean {
  const length = text.trim().length;
  return length >= REASON_MIN && length <= REASON_MAX;
}
