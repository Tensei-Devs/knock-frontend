import { bootstrapApplication } from '@angular/platform-browser';
import { App } from './app/app';
import { appConfig } from './app/app.config';
import { takeActivationLink } from './app/core/auth/activation-token';
import { loadPanelConfig } from './app/core/config/panel-config';

// El token de activación se saca de la URL antes de que arranque cualquier otra cosa.
const activation = takeActivationLink(window);

loadPanelConfig((input, init) => window.fetch(input, init))
  .then((config) => bootstrapApplication(App, appConfig(config, activation)))
  .catch((err) => console.error(err));
