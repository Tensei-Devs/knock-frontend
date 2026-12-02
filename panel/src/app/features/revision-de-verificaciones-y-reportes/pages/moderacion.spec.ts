import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { of } from 'rxjs';
import { API, fail, http } from '../../../../testing/panel-testing';
import { expectNoTraces, Screen } from '../../../../testing/screen';
import { ApelacionesPage } from './apelaciones-page';
import { OpinionPage } from './opinion-page';
import { ReportesPage } from './reportes-page';
import { VerificacionPage } from './verificacion-page';

const ID = '0123456789abcdef01234567';
const DATE = '2026-12-01T12:00:00Z';
const REPORT = `${API}/api/v1/admin/reportes/${ID}`;
const APPEALS = `${API}/api/v1/admin/apelaciones`;
const REVIEW = `${API}/api/v1/admin/opiniones/${ID}`;

function route(appeal = false) {
  const paramMap = convertToParamMap({ id: ID });
  return {
    provide: ActivatedRoute,
    useValue: { paramMap: of(paramMap), snapshot: { paramMap, data: { appeal } } },
  };
}

function report(reference: object = { tipo: 'opinion', id: ID }) {
  return {
    id: ID,
    motivo: 'Motivo de prueba',
    descripcion: 'Texto del reporte',
    estado: 'en_apelacion',
    creadoEn: DATE,
    gravedad: 'alta',
    prioridad: 'normal',
    referencia: reference,
    apelacion: {
      origen: 'suspension',
      estado: 'pendiente',
      presentadaEn: DATE,
      texto: 'Texto de apelación',
    },
    evidencia: [{ url: 'https://evidence.example/photo', venceEn: DATE }],
  };
}

function opinion(oculta: boolean) {
  return {
    id: ID,
    tecnicoId: ID,
    calificacion: 4,
    texto: 'Texto de opinión',
    fotos: [{ url: 'https://evidence.example/review' }, { url: 'javascript:void(0)' }],
    creadaEn: DATE,
    oculta,
    ocultaEn: null,
    ocultaMotivo: null,
    respuesta: null,
  };
}

describe('panel de moderación', () => {
  it('CA_043_E01 CA_043_E06 muestra la descripción, evidencia y apelación sin conservar sus textos', async () => {
    const screen = await Screen.render(
      ReportesPage,
      [route()],
      ['reports:resolve', 'reviews:moderate'],
    );
    await expectNoTraces(async () => {
      http().expectOne(REPORT).flush(report());
      await screen.refresh();
    });
    expect(screen.text).toContain('Texto del reporte');
    expect(screen.text).toContain('Texto de apelación');
    expect(screen.element.querySelector('a[href*="evidence.example"]')?.getAttribute('rel')).toBe(
      'noopener noreferrer',
    );
    expect(screen.element.querySelector(`a[href="/revision/opiniones/${ID}"]`)).not.toBeNull();
    screen.destroy();
  });

  it('PAN-F05 muestra la función y respuesta reportada como texto sin marcar cuentas', async () => {
    const screen = await Screen.render(ReportesPage, [route()], ['reports:resolve']);
    http()
      .expectOne(REPORT)
      .flush(
        report({
          tipo: 'respuesta_asistente',
          funcion: 'asistente',
          texto: '<b>Respuesta de prueba</b>',
        }),
      );
    await screen.refresh();
    expect(screen.text).toContain('<b>Respuesta de prueba</b>');
    expect(screen.text).toContain('Esta decisión no afecta ninguna cuenta.');
    expect(screen.element.querySelector('b')).toBeNull();
    screen.destroy();
  });

  it('CA_043_E05 confirma la apelación y solo envía la decisión, una vez', async () => {
    const screen = await Screen.render(ReportesPage, [route(true)], ['reports:resolve']);
    http().expectOne(REPORT).flush(report());
    await screen.refresh();
    const url = `${APPEALS}/${ID}/resolucion`;
    await screen.click('Aceptar');
    http().expectNone(url);
    await screen.click('Confirmar');
    const request = http().expectOne(url);
    expect(request.request.body).toEqual({ decision: 'aceptar' });
    expect(screen.button('Aceptar')?.disabled).toBe(true);
    request.flush({ id: ID, estado: 'decidido', decision: 'aceptar' });
    await screen.refresh();
    expect(screen.text).toContain('Decisión registrada.');
    expect(screen.button('Aceptar')).toBeUndefined();
    screen.destroy();
  });

  it('CA_043_E03 conserva el filtro de apelaciones al paginar y elimina duplicados', async () => {
    const screen = await Screen.render(ApelacionesPage, [], ['reports:resolve']);
    const queue = () => http().expectOne((request) => request.url === APPEALS);
    const pending = queue();
    expect(pending.request.params.get('estado')).toBe('pendiente');
    pending.flush({ items: [], nextCursor: null });
    await screen.click('Aceptada');
    const first = queue();
    expect(first.request.params.get('estado')).toBe('aceptada');
    const item = {
      id: ID,
      estado: 'aceptada',
      presentadaEn: DATE,
      resueltaEn: DATE,
      gravedad: 'alta',
      mismaPersona: true,
    };
    first.flush({ items: [item], nextCursor: 'cursor' });
    await screen.refresh();
    await screen.click('Cargar más');
    const next = queue();
    expect(next.request.params.get('estado')).toBe('aceptada');
    expect(next.request.params.get('cursor')).toBe('cursor');
    next.flush({ items: [item], nextCursor: null });
    await screen.refresh();
    expect(screen.element.querySelectorAll('mat-card')).toHaveLength(1);
    expect(screen.text).toContain('Misma persona');
    screen.destroy();
  });

  it('CA_043_E05 impide ocultar sin motivo válido y confirma ocultar y mostrar', async () => {
    const screen = await Screen.render(OpinionPage, [route()], ['reviews:moderate']);
    http().expectOne(REVIEW).flush(opinion(false));
    await screen.refresh();
    expect(screen.element.querySelectorAll('a[href*="evidence.example"]')).toHaveLength(1);
    expect(screen.element.querySelector('a[href^="javascript:"]')).toBeNull();
    await screen.submit();
    expect(screen.text).toContain('Escribe un motivo de 8 a 300 caracteres.');
    expect(screen.button('Confirmar')).toBeUndefined();
    await screen.type('textarea', 'Motivo suficiente');
    await screen.submit();
    http().expectNone(`${REVIEW}/ocultar`);
    await screen.click('Confirmar');
    const hide = http().expectOne(`${REVIEW}/ocultar`);
    expect(hide.request.body).toEqual({ motivo: 'Motivo suficiente' });
    expect(screen.button('Ocultar')?.disabled).toBe(true);
    hide.flush(null, { status: 204, statusText: 'No Content' });
    await screen.refresh();
    expect(screen.text).toContain('Oculta');
    await screen.click('Mostrar');
    http().expectNone(`${REVIEW}/mostrar`);
    await screen.click('Confirmar');
    http().expectOne(`${REVIEW}/mostrar`).flush(null, { status: 204, statusText: 'No Content' });
    await screen.refresh();
    expect(screen.text).toContain('Visible');
    screen.destroy();
  });

  it('CA_043_E04 respeta Retry-After al consultar una opinión', async () => {
    const screen = await Screen.render(OpinionPage, [route()], ['reviews:moderate']);
    fail(REVIEW, 429, 'limit_exceeded', 90);
    await screen.refresh();
    expect(screen.button('Reintentar')?.disabled).toBe(true);
    expect(screen.text).toContain('Demasiados intentos.');
    http().expectNone(REVIEW);
    screen.destroy();
  });

  it.each([
    [404, 'review_not_found', 'Esta opinión ya no existe.'],
    [422, 'validation_failed', 'Revisa los datos capturados.'],
  ] as const)(
    'CA_043_E04 un %i muestra el texto del catálogo sin mostrar el cuerpo del error',
    async (status, code, message) => {
      const screen = await Screen.render(OpinionPage, [route()], ['reviews:moderate']);
      fail(REVIEW, status, code);
      await screen.refresh();
      expect(screen.text).toContain(message);
      expect(screen.text).not.toContain('cuerpo-que-nunca-se-muestra');
      screen.destroy();
    },
  );

  it.each([
    [401, undefined, '/acceso'],
    [403, 'insufficient_permission', '/sin-permiso'],
  ] as const)(
    'CA_043_E02 trata el estado %i con el interceptor del panel',
    async (status, code, url) => {
      const screen = await Screen.render(OpinionPage, [route()], ['reviews:moderate']);
      fail(REVIEW, status, code);
      await screen.refresh();
      expect(screen.navigate).toEqual([url]);
      screen.destroy();
    },
  );

  it('CA_043_E07 la opinión tiene nombres accesibles y pasa el análisis axe de componentes', async () => {
    const screen = await Screen.render(OpinionPage, [route()], ['reviews:moderate']);
    http().expectOne(REVIEW).flush(opinion(false));
    await screen.refresh();
    expect(await screen.violations()).toEqual([]);
    screen.destroy();
  });

  it.each([
    ['aprobada_en_espera', 'La recuperación queda en espera', true],
    ['rechazado_por_titular', 'Rechazado por la persona titular', false],
  ])(
    'PAN-F06 informa la actividad reciente, el plazo y el estado %s',
    async (estado, label, espera) => {
      const screen = await Screen.render(VerificacionPage, [route()], ['verification:review']);
      http()
        .expectOne(`${API}/api/v1/admin/verificaciones/${ID}`)
        .flush({
          id: ID,
          estado,
          tipo: 'recuperacion',
          nivel: 'cliente',
          enviadaEn: DATE,
          fotos: [],
          actividadReciente: espera,
          ejecutaDespuesDe: espera ? DATE : null,
        });
      await screen.refresh();
      expect(screen.text).toContain(label);
      expect(screen.text).toContain(espera ? 'Sí' : 'No');
      expect(screen.element.querySelector('app-decision-form')).toBeNull();
      screen.destroy();
    },
  );
});
