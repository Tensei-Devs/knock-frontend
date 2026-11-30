import {
  ChangeDetectionStrategy,
  Component,
  inject,
  input,
  OnDestroy,
  OnInit,
} from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatTableModule } from '@angular/material/table';
import { TEXTS } from '../../../core/i18n/texts';
import { CursorList, Page } from '../../../shared/cursor-list';
import { RequestStatusComponent } from '../../../shared/request-status.component';

export interface Count {
  readonly key: string;
  readonly total: number;
}

/** Tabla de conteos por cursor: la usan los oficios pedidos y la lista de espera. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, MatTableModule, RequestStatusComponent],
  selector: 'app-conteos',
  standalone: true,
  styleUrl: '../pages/catalogo.scss',
  templateUrl: './conteos.component.html',
})
export class ConteosComponent implements OnInit, OnDestroy {
  protected readonly t = inject(TEXTS);
  protected readonly columns = ['key', 'total'];

  readonly heading = input.required<string>();
  readonly emptyText = input.required<string>();
  readonly fetch = input.required<(cursor: string | undefined) => Promise<Page<Count>>>();

  protected readonly list = new CursorList<Count>(
    (cursor) => this.fetch()(cursor),
    (item) => item.key,
  );

  ngOnInit(): void {
    void this.list.reload();
  }

  ngOnDestroy(): void {
    this.list.destroy();
  }
}
