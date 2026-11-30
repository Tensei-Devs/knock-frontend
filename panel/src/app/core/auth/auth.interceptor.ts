import { HttpErrorResponse, HttpInterceptorFn } from '@angular/common/http';
import { inject, Injector } from '@angular/core';
import { Router } from '@angular/router';
import { catchError, throwError } from 'rxjs';
import { PANEL_CONFIG } from '../config/panel-config';
import { toApiFailure } from '../errors/api-error';
import { SessionStore } from './almacen-sesion';
import { SesionPanelService } from './sesion-panel.service';

const SESSION_PREFIX = '/api/v1/panel/sesion/';
/** Rutas sin token: las de entrada, la renovación (solo cookie) y la activación. */
const WITHOUT_TOKEN = /^\/api\/v1\/panel\/(sesion\/(celular|totp|renovar)|activacion)$/;

/**
 * Pone el token solo en las peticiones a la API configurada, manda la cookie solo en las rutas de sesión y traduce
 * 401 y 403 (spec 023, R-06). La renovación y el cierre los resuelve el servicio de sesión.
 */
export const authInterceptor: HttpInterceptorFn = (request, next) => {
  const { apiUrl } = inject(PANEL_CONFIG);
  if (!apiUrl || !request.url.startsWith(`${apiUrl}/`)) {
    return next(request);
  }
  const path = request.url.slice(apiUrl.length);
  const withCredentials = path.startsWith(SESSION_PREFIX);
  if (WITHOUT_TOKEN.test(path)) {
    return next(request.clone({ withCredentials }));
  }

  const injector = inject(Injector);
  const router = inject(Router);
  const token = inject(SessionStore).accessToken();
  const headers: Record<string, string> = token ? { Authorization: `Bearer ${token}` } : {};
  const sent = next(request.clone({ withCredentials, setHeaders: headers }));
  if (withCredentials) {
    return sent;
  }

  return sent.pipe(
    catchError((error: HttpErrorResponse) => {
      const { status, code } = toApiFailure(error);
      if (status === 401) {
        const reason = code === 'permissions_changed' ? code : 'invalid_session';
        injector.get(SesionPanelService).end(reason);
      } else if (code === 'origin_not_allowed') {
        injector.get(SesionPanelService).end('invalid_session');
      } else if (status === 403 && code === 'insufficient_permission') {
        void router.navigateByUrl('/sin-permiso');
      }
      return throwError(() => error);
    }),
  );
};
