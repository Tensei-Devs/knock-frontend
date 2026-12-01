import { inject, Injectable } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { AdminCatalogService } from '../../../api/api/admin-catalog.service';
import { AdminTradesService } from '../../../api/api/admin-trades.service';
import { API_VERSION } from '../../../core/auth/sesion-panel.service';
import type { Page } from '../../../shared/cursor-list';
import { phrasesOf, RequestedTrade, Trade, TradeDraft, WaitlistZone } from '../models/catalogo';

/** Solo los campos que declara el contrato (spec 044, CA-01, CA-04 y CA-09). */
function trade(item: Trade): Trade {
  const { clave, nombre, modalidad, frasesSugeridas, activo } = item;
  const { topePorcentaje, topeFijoPorcentaje, pisoAprobacion, visitaMaxima } = item;
  return {
    clave,
    nombre,
    modalidad,
    frasesSugeridas,
    topePorcentaje,
    topeFijoPorcentaje,
    pisoAprobacion,
    visitaMaxima,
    activo,
  };
}

/** Un parámetro vacío viaja como `null`: en la edición significa «no cambiar». */
function fields(draft: TradeDraft) {
  const { nombre, modalidad, frases, activo } = draft;
  const { topePorcentaje, topeFijoPorcentaje, pisoAprobacion, visitaMaxima } = draft;
  return {
    nombre: nombre.trim(),
    modalidad,
    frasesSugeridas: phrasesOf(frases),
    topePorcentaje,
    topeFijoPorcentaje,
    pisoAprobacion,
    visitaMaxima,
    activo,
  };
}

@Injectable({ providedIn: 'root' })
export class CatalogoService {
  private readonly trades = inject(AdminTradesService);
  private readonly demand = inject(AdminCatalogService);

  async list(): Promise<Trade[]> {
    const response = await firstValueFrom(this.trades.apiVversionAdminOficiosGet(API_VERSION));
    return response.items.map(trade);
  }

  async create(draft: TradeDraft): Promise<Trade> {
    const body = { clave: draft.clave, ...fields(draft) };
    return trade(await firstValueFrom(this.trades.apiVversionAdminOficiosPost(API_VERSION, body)));
  }

  /** La clave no cambia (D-04): va solo en la ruta. */
  async update(clave: string, draft: TradeDraft): Promise<Trade> {
    const body = { clave: null, ...fields(draft) };
    return trade(
      await firstValueFrom(this.trades.apiVversionAdminOficiosClavePut(clave, API_VERSION, body)),
    );
  }

  async requested(cursor?: string): Promise<Page<RequestedTrade>> {
    const page = await firstValueFrom(
      this.demand.apiVversionAdminOficiosPedidosGet(API_VERSION, cursor),
    );
    const items = page.items.map(({ texto, cantidad }) => ({ texto, cantidad: Number(cantidad) }));
    return { items, nextCursor: page.nextCursor };
  }

  async waitlist(cursor?: string): Promise<Page<WaitlistZone>> {
    const page = await firstValueFrom(
      this.demand.apiVversionAdminListaEsperaGet(API_VERSION, cursor),
    );
    const items = page.items.map(({ codigoPostal, cantidad }) => ({
      codigoPostal,
      cantidad: Number(cantidad),
    }));
    return { items, nextCursor: page.nextCursor };
  }
}
