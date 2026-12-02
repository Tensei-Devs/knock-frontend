import { TestBed } from '@angular/core/testing';
import { provideRouter, Router } from '@angular/router';
import {
  API,
  fail,
  http,
  openTestSession,
  panelTestProviders,
} from '../../../../testing/panel-testing';
import { SessionStore } from '../../../core/auth/almacen-sesion';
import { SesionPanelService } from '../../../core/auth/sesion-panel.service';
import { NO_FILTERS } from '../models/revision';
import { ReportesService } from './reportes.service';
import { VerificacionesService } from './verificaciones.service';

const VERIFICATIONS = `${API}/api/v1/admin/verificaciones`;
const REPORTS = `${API}/api/v1/admin/reportes`;
const ID = '0123456789abcdef01234567';
const SUMMARY = {
  id: ID,
  tipo: 'identidad',
  nivel: 'doble',
  estado: 'en_revision',
  enviadaEn: '2026-11-29T10:00:00Z',
};
const PHOTO_URL = `/api/v1/admin/verificaciones/${ID}/fotos/selfie?vence=1764497100&firma=AB12CD`;
const PHOTO = { tipo: 'selfie', venceEn: '2026-11-30T10:05:00Z', vence: 1764497100, firma: 'AB12CD' };
const REPORT = {
  id: ID,
  motivo: 'Motivo de prueba',
  descripcion: 'Descripción de prueba',
  gravedad: null,
  estado: 'abierto',
  creadoEn: '2026-11-29T10:00:00Z',
  prioridad: null,
  // PAN-01 (backend 053, enmienda del 2026-12-01): referencia y apelación, `null` si no hay.
  referencia: { tipo: 'opinion', id: ID },
  apelacion: null,
};

describe('servicios de la revisión sobre el cliente generado', () => {
  let verifications: VerificacionesService;
  let reports: ReportesService;

  beforeEach(() => {
    TestBed.configureTestingModule({ providers: [provideRouter([]), ...panelTestProviders()] });
    TestBed.inject(Router).navigateByUrl = vi.fn().mockResolvedValue(true);
    openTestSession('verification:review', 'reports:resolve');
    verifications = TestBed.inject(VerificacionesService);
    reports = TestBed.inject(ReportesService);
  });

  afterEach(() => {
    TestBed.inject(SesionPanelService).reset();
    http().verify();
  });

  it('CA_043_01 la cola manda los filtros y devuelve solo los campos del contrato', async () => {
    const listing = verifications.list(
      { clase: 'identidad', estado: 'en_revision', desde: '2026-11-01', hasta: '2026-11-30' },
      'cursor-1',
    );
    const request = http().expectOne((r) => r.url === VERIFICATIONS);
    const { params } = request.request;
    const sent = params.keys().map((key) => [key, decodeURIComponent(params.get(key)!)]);
    expect(Object.fromEntries(sent)).toEqual({
      tipo: 'identidad',
      estado: 'en_revision',
      desde: '2026-11-01T00:00:00Z',
      hasta: '2026-11-30T23:59:59Z',
      cursor: 'cursor-1',
    });
    expect(request.request.headers.get('Authorization')).toBe('Bearer token-de-prueba');
    request.flush({ items: [{ ...SUMMARY, celular: '5500000000' }], nextCursor: null });

    expect(await listing).toEqual({ items: [SUMMARY], nextCursor: null });
  });

  it('CA_043_05 al abrir una verificación solo conserva el tipo, el vencimiento y el pase de cada foto', async () => {
    const opening = verifications.open(ID);
    http()
      .expectOne(`${VERIFICATIONS}/${ID}`)
      .flush({
        ...SUMMARY,
        nombre: 'Persona',
        fotos: [{ tipo: 'selfie', url: PHOTO_URL, venceEn: '2026-11-30T10:05:00Z' }],
      });

    const view = await opening;
    expect(view).toEqual({ ...SUMMARY, fotos: [PHOTO] });
    expect(JSON.stringify(view)).not.toContain('/api/v1');
  });

  it('CA_043_27 pide la foto con su pase y la entrega como imagen en memoria, sin otro dato', async () => {
    const reading = verifications.photo(ID, PHOTO);
    const request = http().expectOne((r) => r.url === `${VERIFICATIONS}/${ID}/fotos/selfie`);
    expect(request.request.params.get('vence')).toBe('1764497100');
    expect(request.request.params.get('firma')).toBe('AB12CD');
    expect(request.request.headers.get('Authorization')).toBe('Bearer token-de-prueba');
    expect(request.request.responseType).toBe('blob');
    request.flush(new Blob([new Uint8Array([0xff, 0xd8, 0xff, 1])], { type: 'image/jpeg' }));

    const photo = await reading;
    expect(photo.startsWith('data:image/jpeg;base64,')).toBe(true);
  });

  it('CA_043_27 si la foto no se puede leer, falla con un Error', async () => {
    const read = vi
      .spyOn(FileReader.prototype, 'readAsDataURL')
      .mockImplementation(function (this: FileReader) {
        this.onerror?.(new ProgressEvent('error') as ProgressEvent<FileReader>);
      });
    const reading = verifications.photo(ID, PHOTO);
    http()
      .expectOne((r) => r.url === `${VERIFICATIONS}/${ID}/fotos/selfie`)
      .flush(new Blob([new Uint8Array([0xff])], { type: 'image/jpeg' }));

    await expect(reading).rejects.toThrow('photo_read_failed');
    read.mockRestore();
  });

  it('CA_043_09 la decisión manda decisión y motivo y devuelve el resultado del contrato', async () => {
    const deciding = verifications.decide(ID, 'aprobada', '  ');
    const request = http().expectOne(`${VERIFICATIONS}/${ID}/decision`);
    expect(request.request.body).toEqual({ decision: 'aprobada', motivo: null });
    const result = { id: ID, estado: 'verificada', decididaEn: '2026-11-30T10:00:00Z' };
    request.flush({ ...result, extra: 'no' });

    expect(await deciding).toEqual(result);
  });

  it('CA_043_14 la cola de reportes devuelve solo los campos del contrato', async () => {
    const listing = reports.list(NO_FILTERS);
    const request = http().expectOne((r) => r.url === REPORTS);
    expect(request.request.params.keys()).toEqual([]);
    request.flush({ items: [{ ...REPORT, telefono: '5500000000' }], nextCursor: 'c2' });

    expect(await listing).toEqual({ items: [REPORT], nextCursor: 'c2' });
  });

  it('CA_043_18 decidir un reporte manda gravedad y motivo y devuelve el resultado', async () => {
    const deciding = reports.decide(ID, 'media', ' Motivo suficiente ');
    const request = http().expectOne(`${REPORTS}/${ID}/decision`);
    expect(request.request.body).toEqual({ gravedad: 'media', motivo: 'Motivo suficiente' });
    const result = {
      id: ID,
      estado: 'decidido',
      gravedad: 'media',
      respuesta: 'advertencia',
      prioridad: 'normal',
    };
    request.flush({ ...result, reportado: 'no' });

    expect(await deciding).toEqual(result);
  });

  it.each([
    ['CA_043_03', `${VERIFICATIONS}`, () => verifications.list(NO_FILTERS)],
    ['CA_043_07', `${VERIFICATIONS}/${ID}`, () => verifications.open(ID)],
    ['CA_043_11', `${VERIFICATIONS}/${ID}/decision`, () => verifications.decide(ID, 'aprobada', '')],
    ['CA_043_16', `${REPORTS}`, () => reports.list(NO_FILTERS)],
    ['CA_043_20', `${REPORTS}/${ID}/decision`, () => reports.decide(ID, 'baja', 'Motivo válido')],
  ])('%s un 401 revoca la sesión local y vuelve al acceso', async (_case, url, call) => {
    const outcome = call().catch(() => 'rechazada');
    fail(url, 401);

    expect(await outcome).toBe('rechazada');
    expect(TestBed.inject(SessionStore).session()).toBeNull();
    expect(TestBed.inject(Router).navigateByUrl).toHaveBeenCalledWith('/acceso', {
      replaceUrl: true,
    });
  });

  it.each([
    ['CA_043_02', `${VERIFICATIONS}`, () => verifications.list(NO_FILTERS)],
    ['CA_043_06', `${VERIFICATIONS}/${ID}`, () => verifications.open(ID)],
    ['CA_043_10', `${VERIFICATIONS}/${ID}/decision`, () => verifications.decide(ID, 'aprobada', '')],
    ['CA_043_15', `${REPORTS}`, () => reports.list(NO_FILTERS)],
    ['CA_043_19', `${REPORTS}/${ID}/decision`, () => reports.decide(ID, 'baja', 'Motivo válido')],
  ])('%s un 403 insufficient_permission avisa sin revocar la sesión', async (_case, url, call) => {
    const outcome = call().catch(() => 'rechazada');
    fail(url, 403, 'insufficient_permission');

    expect(await outcome).toBe('rechazada');
    expect(TestBed.inject(SessionStore).session()).not.toBeNull();
    expect(TestBed.inject(Router).navigateByUrl).toHaveBeenCalledWith('/sin-permiso');
  });
});
