import { ChangeDetectionStrategy, Component, inject } from '@angular/core';
import { MatButtonModule } from '@angular/material/button';
import { MAT_DIALOG_DATA, MatDialog, MatDialogModule } from '@angular/material/dialog';
import { firstValueFrom } from 'rxjs';
import { TEXTS } from '../core/i18n/texts';

export interface Confirmation {
  readonly title: string;
  readonly detail: string;
}

@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [MatButtonModule, MatDialogModule],
  selector: 'app-confirm-dialog',
  standalone: true,
  template: `
    <h2 mat-dialog-title>{{ data.title }}</h2>
    <mat-dialog-content>
      <p>{{ data.detail }}</p>
    </mat-dialog-content>
    <mat-dialog-actions align="end">
      <button mat-button type="button" [mat-dialog-close]="false">{{ t.comun.cancelar }}</button>
      <button mat-flat-button type="button" [mat-dialog-close]="true">{{ t.comun.confirmar }}</button>
    </mat-dialog-actions>
  `,
})
export class ConfirmDialogComponent {
  protected readonly data = inject<Confirmation>(MAT_DIALOG_DATA);
  protected readonly t = inject(TEXTS);
}

/** Pide confirmación antes de una acción que cambia el estado. Cerrar el diálogo cuenta como cancelar. */
export async function confirmAction(dialog: MatDialog, data: Confirmation): Promise<boolean> {
  const reference = dialog.open(ConfirmDialogComponent, { data });
  return (await firstValueFrom(reference.afterClosed())) === true;
}
