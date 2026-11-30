import { ChangeDetectionStrategy, Component, computed, effect, inject } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatListModule } from '@angular/material/list';
import { MatToolbarModule } from '@angular/material/toolbar';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';
import { SessionStore } from '../auth/almacen-sesion';
import { InactividadService } from '../auth/inactividad.service';
import { SesionPanelService } from '../auth/sesion-panel.service';
import { TEXTS } from '../i18n/texts';
import { menuFor } from './menu';

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    MatButtonModule,
    MatListModule,
    MatToolbarModule,
    RouterLink,
    RouterLinkActive,
    RouterOutlet,
  ],
  selector: 'app-shell',
  standalone: true,
  styleUrl: './app-shell.component.scss',
  templateUrl: './app-shell.component.html',
})
export class AppShellComponent {
  private readonly sessions = inject(SesionPanelService);
  private readonly idle = inject(InactividadService);
  protected readonly t = inject(TEXTS);

  protected readonly session = inject(SessionStore).session;
  protected readonly items = computed(() => menuFor(this.session()?.permissions ?? []));
  private readonly open = computed(() => this.session() !== null);

  constructor() {
    effect(() => (this.open() ? this.idle.start() : this.idle.stop()));
  }

  protected logout(): void {
    void this.sessions.logout();
  }
}
