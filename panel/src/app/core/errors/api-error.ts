/** Lo único que el panel lee de un error: estado, `code` y `Retry-After`. El cuerpo nunca se muestra (spec 023, §4). */
export interface ApiFailure {
  readonly status: number;
  readonly code: string | null;
  readonly retryAfterSeconds: number | null;
}

interface HttpErrorLike {
  status: number;
  error?: unknown;
  headers?: { get(name: string): string | null };
}

/** Estado 0: no hubo respuesta (sin conexión o servidor caído). */
export const OFFLINE_STATUS = 0;

function isHttpError(error: unknown): error is HttpErrorLike {
  return (
    typeof error === 'object' &&
    error !== null &&
    typeof (error as HttpErrorLike).status === 'number'
  );
}

function codeOf(body: unknown): string | null {
  const code = (body as { code?: unknown } | null | undefined)?.code;
  return typeof code === 'string' ? code : null;
}

function secondsOf(header: string | null | undefined): number | null {
  const seconds = Number(header);
  return header && Number.isFinite(seconds) && seconds > 0 ? Math.ceil(seconds) : null;
}

export function toApiFailure(error: unknown): ApiFailure {
  if (!isHttpError(error)) {
    return { status: OFFLINE_STATUS, code: null, retryAfterSeconds: null };
  }
  return {
    status: error.status,
    code: codeOf(error.error),
    retryAfterSeconds: secondsOf(error.headers?.get('Retry-After')),
  };
}
