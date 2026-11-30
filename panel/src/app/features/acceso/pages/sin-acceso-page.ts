import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { RouterLink } from '@angular/router';
import { TEXTS } from '../../../core/i18n/texts';

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, MatCardModule, RouterLink],
  selector: 'app-sin-acceso-page',
  standalone: true,
  template: `<main class="public-page">
    <mat-card appearance="outlined">
      <mat-card-content>
        <h1>{{ t.sinAcceso.titulo }}</h1>
        <p>{{ t.sinAcceso.detalle }}</p>
        <a mat-button routerLink="/acceso">{{ t.sinAcceso.volver }}</a>
      </mat-card-content>
    </mat-card>
  </main>`,
})
export class SinAccesoPage {
  protected readonly t = inject(TEXTS);
}
