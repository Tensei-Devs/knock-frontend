import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { ApplicationConfig, provideBrowserGlobalErrorListeners } from '@angular/core';
import { provideRouter } from '@angular/router';
import { BASE_PATH } from './api/variables';
import { routes } from './app.routes';
import { ACTIVATION_LINK, ActivationLink } from './core/auth/activation-token';
import { authInterceptor } from './core/auth/auth.interceptor';
import { PANEL_CONFIG, PanelConfig } from './core/config/panel-config';

export function appConfig(config: PanelConfig, activation: ActivationLink): ApplicationConfig {
  return {
    providers: [
      provideBrowserGlobalErrorListeners(),
      provideRouter(routes),
      provideHttpClient(withInterceptors([authInterceptor])),
      { provide: PANEL_CONFIG, useValue: config },
      { provide: BASE_PATH, useValue: config.apiUrl },
      { provide: ACTIVATION_LINK, useValue: activation },
    ],
  };
}
