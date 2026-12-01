import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { TEXTS } from '../../../core/i18n/texts';

/** Enlaces entre las tres vistas del catálogo. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, RouterLink, RouterLinkActive],
  selector: 'app-catalogo-nav',
  standalone: true,
  template: `<nav [attr.aria-label]="t.catalogo.secciones">
    <a
      mat-button
      routerLink="/catalogo"
      routerLinkActive="active"
      ariaCurrentWhenActive="page"
      [routerLinkActiveOptions]="{ exact: true }"
      >{{ t.catalogo.oficios }}</a
    >
    <a
      mat-button
      routerLink="/catalogo/pedidos"
      ariaCurrentWhenActive="page"
      routerLinkActive="active"
      >{{ t.catalogo.pedidos }}</a
    >
    <a
      mat-button
      routerLink="/catalogo/espera"
      ariaCurrentWhenActive="page"
      routerLinkActive="active"
      >{{ t.catalogo.espera }}</a
    >
  </nav>`,
  styles: '.active { background: var(--mat-sys-secondary-container); }',
})
export class CatalogoNavComponent {
  protected readonly t = inject(TEXTS);
}
