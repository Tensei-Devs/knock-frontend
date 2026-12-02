import { DatePipe } from '@angular/common';
import {
  ChangeDetectionStrategy,
  Component,
  inject,
  OnDestroy,
  OnInit,
  signal,
} from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MatDialog } from '@angular/material/dialog';
import { ActivatedRoute, RouterLink } from '@angular/router';
import type { VerificationDecisionResult } from '../../../api/model/verification-decision-result';
import { format, TEXTS } from '../../../core/i18n/texts';
import { confirmAction } from '../../../shared/confirm-dialog.component';
import { ID_PATTERN } from '../../../shared/text-rules';
import { RequestState } from '../../../shared/request-state';
import { RequestStatusComponent } from '../../../shared/request-status.component';
import { DecisionFormComponent, DecisionValue } from '../components/decision-form.component';
import { DECISIONS, PhotoSummary, VerificationView } from '../models/revision';
import { VerificacionesService } from '../services/verificaciones.service';

/** Detalle y decisión de una verificación (spec 043, VER-04 y VER-05). */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [DatePipe, DecisionFormComponent, MatButtonModule, RequestStatusComponent, RouterLink],
  selector: 'app-verificacion-page',
  standalone: true,
  styleUrl: './revision.scss',
  templateUrl: './verificacion-page.html',
})
export class VerificacionPage implements OnInit, OnDestroy {
  private readonly service = inject(VerificacionesService);
  private readonly dialog = inject(MatDialog);
  private readonly id = inject(ActivatedRoute).snapshot.paramMap.get('id') ?? '';
  protected readonly t = inject(TEXTS);
  /** Un identificador de la ruta con forma inválida no se envía al servidor. */
  protected readonly validId = ID_PATTERN.test(this.id);
  protected readonly decisions = DECISIONS;
  protected readonly rejection = ['rechazada'];
  protected readonly codes = {
    verification_not_found: this.t.revision.errores.noExisteVerificacion,
    photos_destroyed: this.t.revision.errores.fotosDestruidas,
    verification_already_decided: this.t.revision.errores.yaDecidida,
    phone_already_registered: this.t.revision.errores.telefonoRegistrado,
    photo_link_expired: this.t.revision.errores.enlaceFotoVencido,
    photo_link_invalid: this.t.revision.errores.enlaceFotoInvalido,
    photo_not_found: this.t.revision.errores.fotoNoExiste,
  };

  protected readonly loading = new RequestState();
  protected readonly sending = new RequestState();
  protected readonly viewing = new RequestState();
  /** Las fotos abiertas, por tipo, como direcciones `data:`: solo en memoria y hasta que vence su enlace. */
  protected readonly images = signal<Readonly<Record<string, string>>>({});
  protected readonly linkExpired = signal(false);
  private readonly timers = new Map<string, ReturnType<typeof setTimeout>>();
  protected readonly verification = signal<VerificationView | null>(null);
  protected readonly result = signal<VerificationDecisionResult | null>(null);
  private confirming = false;

  ngOnInit(): void {
    void this.load();
  }

  ngOnDestroy(): void {
    this.loading.destroy();
    this.sending.destroy();
    this.viewing.destroy();
    this.hideAll();
  }

  protected async load(): Promise<void> {
    if (!this.validId) {
      return;
    }
    const verification = await this.loading.run(() => this.service.open(this.id));
    if (verification) {
      this.verification.set(verification);
    }
  }

  protected photoLabel(tipo: string): string {
    return format(this.t.revision.fotoDe, { tipo: this.t.revision.valores[tipo] ?? tipo });
  }

  protected async show(photo: PhotoSummary): Promise<void> {
    const image = await this.viewing.run(() => this.service.photo(this.id, photo));
    if (image) {
      this.linkExpired.set(false);
      this.images.update((current) => ({ ...current, [photo.tipo]: image }));
      clearTimeout(this.timers.get(photo.tipo));
      const wait = Math.max(0, Date.parse(photo.venceEn) - Date.now());
      this.timers.set(
        photo.tipo,
        setTimeout(() => {
          this.hide(photo.tipo);
          this.linkExpired.set(true);
        }, wait),
      );
    }
  }

  protected hide(tipo: string): void {
    clearTimeout(this.timers.get(tipo));
    this.timers.delete(tipo);
    this.images.update((current) =>
      Object.fromEntries(Object.entries(current).filter(([key]) => key !== tipo)),
    );
  }

  private hideAll(): void {
    this.timers.forEach((timer) => clearTimeout(timer));
    this.timers.clear();
    this.images.set({});
  }

  protected async decide({ choice, motivo }: DecisionValue): Promise<void> {
    if (this.confirming) {
      return;
    }
    this.confirming = true;
    const value = this.t.revision.valores[choice].toLowerCase();
    const accepted = await confirmAction(this.dialog, {
      title: this.t.revision.confirmarVerificacion,
      detail: format(this.t.revision.confirmarVerificacionDetalle, { decision: value }),
    });
    this.confirming = false;
    if (!accepted) {
      return;
    }
    const result = await this.sending.run(() => this.service.decide(this.id, choice, motivo));
    if (result) {
      this.hideAll();
      this.result.set(result);
    }
  }
}
