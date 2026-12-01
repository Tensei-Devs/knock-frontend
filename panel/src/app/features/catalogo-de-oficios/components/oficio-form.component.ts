import { ChangeDetectionStrategy, Component, inject, input, OnInit, output } from '@angular/core';
import {
  AbstractControl,
  FormControl,
  FormGroup,
  ReactiveFormsModule,
  ValidationErrors,
  ValidatorFn,
  Validators,
} from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { TEXTS } from '../../../core/i18n/texts';
import { BadNumberDirective } from '../../../shared/bad-number.directive';
import { hasControlChars } from '../../../shared/text-rules';
import {
  arePhrasesValid,
  KEY_PATTERN,
  MAX_INT,
  MAX_NAME,
  MAX_PHRASES_TEXT,
  MODALITIES,
  Trade,
  TradeDraft,
} from '../models/catalogo';

const name: ValidatorFn = (control: AbstractControl<string>): ValidationErrors | null => {
  const length = control.value.trim().length;
  return length >= 1 && length <= MAX_NAME && !hasControlChars(control.value) ? null : { name: true };
};

const phrases: ValidatorFn = (control: AbstractControl<string>) =>
  arePhrasesValid(control.value) &&
  !hasControlChars(control.value.replace(/\r\n?/g, '\n'), true)
    ? null : { phrases: true };

const wholeNumber: ValidatorFn = (control: AbstractControl<number | null>) =>
  control.value === null ||
  (Number.isInteger(control.value) && control.value > 0 && control.value <= MAX_INT)
    ? null
    : { whole: true };

function text(value: string, ...validators: ValidatorFn[]) {
  return new FormControl(value, { nonNullable: true, validators });
}

/** Alta y edición de un oficio. Lo escrito se conserva ante cualquier error del servidor. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    BadNumberDirective,
    MatButtonModule,
    MatCheckboxModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    ReactiveFormsModule,
  ],
  selector: 'app-oficio-form',
  standalone: true,
  styleUrl: './oficio-form.component.scss',
  templateUrl: './oficio-form.component.html',
})
export class OficioFormComponent implements OnInit {
  protected readonly t = inject(TEXTS);
  protected readonly modalities = MODALITIES;
  protected readonly maxPhrasesText = MAX_PHRASES_TEXT;

  /** `null` para un oficio nuevo. */
  readonly trade = input<Trade | null>(null);
  readonly disabled = input(false);
  readonly save = output<TradeDraft>();
  readonly dismiss = output<void>();

  protected readonly form = new FormGroup({
    clave: text('', Validators.required, Validators.pattern(KEY_PATTERN)),
    nombre: text('', name),
    modalidad: text('', Validators.required),
    frases: text('', phrases),
    topePorcentaje: new FormControl<number | null>(null, [Validators.min(0), Validators.max(100)]),
    topeFijoPorcentaje: new FormControl<number | null>(null, [
      Validators.min(0),
      Validators.max(100),
    ]),
    pisoAprobacion: new FormControl<number | null>(null, wholeNumber),
    visitaMaxima: new FormControl<number | null>(null, wholeNumber),
    activo: new FormControl(true, { nonNullable: true }),
  });

  ngOnInit(): void {
    const trade = this.trade();
    if (trade) {
      const { frasesSugeridas, ...values } = trade;
      this.form.patchValue({ ...values, frases: frasesSugeridas.join('\n') });
      this.form.controls.clave.disable();
    }
    this.requireParameters(trade);
  }

  protected submit(): void {
    this.form.markAllAsTouched();
    if (this.form.valid) {
      this.save.emit(this.form.getRawValue());
    }
  }

  /**
   * Al crear, los cuatro parámetros son obligatorios. Al editar, solo los que el oficio ya tenía: dejarlos vacíos
   * significaría «no cambiar» y no borrarlos.
   */
  private requireParameters(trade: Trade | null): void {
    const keys = [
      'topePorcentaje',
      'topeFijoPorcentaje',
      'pisoAprobacion',
      'visitaMaxima',
    ] as const;
    for (const key of keys) {
      if (!trade || trade[key] !== null) {
        this.form.controls[key].addValidators(Validators.required);
        this.form.controls[key].updateValueAndValidity();
      }
    }
  }
}
