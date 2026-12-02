import { DatePipe } from '@angular/common';
import {
  ChangeDetectionStrategy,
  Component,
  computed,
  DestroyRef,
  inject,
  OnDestroy,
  OnInit,
  signal,
} from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';
import { FormControl, FormGroup, ReactiveFormsModule } from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatDialog } from '@angular/material/dialog';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { ActivatedRoute } from '@angular/router';
import type { AdminReviewDetail } from '../../../api/model/admin-review-detail';
import { TEXTS } from '../../../core/i18n/texts';
import { confirmAction } from '../../../shared/confirm-dialog.component';
import { RequestState } from '../../../shared/request-state';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { hasControlChars, ID_PATTERN } from '../../../shared/text-rules';
import { isSecureEvidence, isValidReason } from '../models/revision';
import { ModeracionService } from '../services/moderacion.service';

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    DatePipe,
    MatButtonModule,
    MatFormFieldModule,
    MatInputModule,
    ReactiveFormsModule,
    RequestStatusComponent,
  ],
  selector: 'app-opinion-page',
  styleUrl: './revision.scss',
  templateUrl: './opinion-page.html',
})
export class OpinionPage implements OnInit, OnDestroy {
  private readonly service = inject(ModeracionService);
  private readonly dialog = inject(MatDialog);
  private readonly route = inject(ActivatedRoute);
  private readonly destroyRef = inject(DestroyRef);
  private readonly id = signal('');
  protected readonly t = inject(TEXTS);
  protected readonly validId = computed(() => ID_PATTERN.test(this.id()));
  protected readonly review = signal<AdminReviewDetail | null>(null);
  protected readonly loading = new RequestState();
  protected readonly sending = new RequestState();
  protected readonly confirming = signal(false);
  protected readonly updated = signal(false);
  protected readonly secureEvidence = isSecureEvidence;
  protected readonly codes = { review_not_found: this.t.revision.errores.noExisteOpinion };
  protected readonly reason = new FormControl('', {
    nonNullable: true,
    validators: (control) =>
      isValidReason(control.value) && !hasControlChars(control.value, true)
        ? null
        : { motivo: true },
  });
  protected readonly hideForm = new FormGroup({ reason: this.reason });

  ngOnInit(): void {
    this.route.paramMap.pipe(takeUntilDestroyed(this.destroyRef)).subscribe((params) => {
      this.loading.discard();
      this.sending.discard();
      this.review.set(null);
      this.updated.set(false);
      this.reason.reset();
      this.id.set(params.get('id') ?? '');
      void this.load();
    });
  }

  ngOnDestroy(): void {
    this.id.set('');
    this.loading.destroy();
    this.sending.destroy();
  }

  protected async load(): Promise<void> {
    if (!this.validId()) {
      return;
    }
    const item = await this.loading.run(() => this.service.review(this.id()));
    if (item) {
      this.review.set(item);
    }
  }

  protected async change(hide: boolean): Promise<void> {
    const review = this.review();
    if (
      !review ||
      hide === review.oculta ||
      this.confirming() ||
      this.sending.busy() ||
      this.sending.wait.active()
    ) {
      return;
    }
    if (hide && this.reason.invalid) {
      this.reason.markAsTouched();
      return;
    }
    const reason = this.reason.value.trim();
    const id = this.id();
    this.confirming.set(true);
    const accepted = await confirmAction(this.dialog, {
      title: this.t.revision.confirmarDecision,
      detail: hide ? this.t.revision.confirmarOcultar : this.t.revision.confirmarMostrar,
    });
    this.confirming.set(false);
    if (!accepted || id !== this.id()) {
      return;
    }
    this.updated.set(false);
    const applied = await this.sending.run(async () => {
      await (hide ? this.service.hideReview(id, reason) : this.service.showReview(id));
      return true;
    });
    if (applied) {
      this.review.set({ ...review, oculta: hide, ocultaMotivo: hide ? reason : null });
      this.reason.reset();
      this.updated.set(true);
    }
  }
}
