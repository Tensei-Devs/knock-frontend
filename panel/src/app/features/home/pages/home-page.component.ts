import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { TEXTS } from '../../../core/i18n/texts';

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  selector: 'app-home-page',
  standalone: true,
  styleUrl: './home-page.component.scss',
  templateUrl: './home-page.component.html',
})
export class HomePageComponent {
  protected readonly t = inject(TEXTS);
}
