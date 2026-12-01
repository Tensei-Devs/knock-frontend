import { ChangeDetectionStrategy, Component, effect, inject, input, output } from '@angular/core';
import {
  AbstractControl,
  FormControl,
  FormGroup,
  ReactiveFormsModule,
  ValidationErrors,
  Validators,
} from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatRadioModule } from '@angular/material/radio';
import { TEXTS } from '../../../core/i18n/texts';
import { hasControlChars } from '../../../shared/text-rules';
import { isValidReason } from '../models/revision';

export interface DecisionValue {
  readonly choice: string;
  readonly motivo: string;
}

/** Elección y motivo de una decisión. El formulario conserva lo escrito mientras la pantalla siga abierta. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    MatButtonModule,
    MatFormFieldModule,
    MatInputModule,
    MatRadioModule,
    ReactiveFormsModule,
  ],
  selector: 'app-decision-form',
  standalone: true,
  styleUrl: './decision-form.component.scss',
  templateUrl: './decision-form.component.html',
})
export class DecisionFormComponent {
  protected readonly t = inject(TEXTS);

  readonly legend = input.required<string>();
  readonly choices = input.required<readonly string[]>();
  readonly missingChoice = input.required<string>();
  /** Elecciones que exigen motivo; las demás lo admiten vacío. */
  readonly reasonRequiredFor = input<readonly string[]>([]);
  readonly disabled = input(false);
  readonly decide = output<DecisionValue>();

  protected readonly form = new FormGroup(
    {
      choice: new FormControl('', { nonNullable: true, validators: Validators.required }),
      motivo: new FormControl('', { nonNullable: true }),
    },
    { validators: (group) => this.checkReason(group) },
  );

  constructor() {
    effect(() => {
      this.reasonRequiredFor();
      this.form.updateValueAndValidity();
    });
  }

  protected reasonError(): boolean {
    const { motivo } = this.form.controls;
    return this.form.hasError('motivo') && (motivo.touched || motivo.dirty);
  }

  protected submit(): void {
    this.form.markAllAsTouched();
    if (this.form.valid) {
      this.decide.emit(this.form.getRawValue());
    }
  }

  private checkReason(group: AbstractControl): ValidationErrors | null {
    const { choice, motivo } = group.value as { choice?: string; motivo?: string };
    const text = motivo?.trim() ?? '';
    const required = this.reasonRequiredFor?.().includes(choice ?? '');
    const invalid = hasControlChars(motivo ?? '', true) || !isValidReason(text);
    return (required || text || hasControlChars(motivo ?? '', true)) && invalid
      ? { motivo: true }
      : null;
  }
}
