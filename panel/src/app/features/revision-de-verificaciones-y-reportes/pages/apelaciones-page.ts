import { DatePipe } from '@angular/common';
import { ChangeDetectionStrategy, Component, inject, OnDestroy, OnInit } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatCardModule } from '@angular/material/card';
import { RouterLink } from '@angular/router';
import type { AppealQueueItem } from '../../../api/model/appeal-queue-item';
import { TEXTS } from '../../../core/i18n/texts';
import { CursorList } from '../../../shared/cursor-list';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { APPEAL_STATES } from '../models/revision';
import { ModeracionService } from '../services/moderacion.service';

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [DatePipe, MatButtonModule, MatCardModule, RequestStatusComponent, RouterLink],
  selector: 'app-apelaciones-page',
  styleUrl: './revision.scss',
  templateUrl: './apelaciones-page.html',
})
export class ApelacionesPage implements OnInit, OnDestroy {
  private readonly service = inject(ModeracionService);
  protected readonly t = inject(TEXTS);
  protected readonly states = APPEAL_STATES;
  protected selectedState: (typeof APPEAL_STATES)[number] = this.states[0];
  protected readonly list = new CursorList<AppealQueueItem>(
    (cursor) => this.service.listAppeals(this.selectedState, cursor),
    (item) => item.id,
  );

  ngOnInit(): void {
    void this.list.reload();
  }

  ngOnDestroy(): void {
    this.list.destroy();
  }

  protected filter(state: (typeof APPEAL_STATES)[number]): void {
    if (state !== this.selectedState) {
      this.selectedState = state;
      void this.list.reload();
    }
  }
}
