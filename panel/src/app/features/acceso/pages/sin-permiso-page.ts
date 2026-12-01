import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { RouterLink } from '@angular/router';
import { TEXTS } from '../../../core/i18n/texts';

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, MatCardModule, RouterLink],
  selector: 'app-sin-permiso-page',
  standalone: true,
  template: `<main class="public-page">
    <mat-card appearance="outlined">
      <mat-card-content>
        <h1>{{ t.sinPermiso.titulo }}</h1>
        <p>{{ t.sinPermiso.detalle }}</p>
        <a mat-flat-button routerLink="/">{{ t.sinPermiso.volver }}</a>
      </mat-card-content>
    </mat-card>
  </main>`,
})
export class SinPermisoPage {
  protected readonly t = inject(TEXTS);
}
