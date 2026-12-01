import { ChangeDetectionStrategy, Component, inject, input, output } from '@angular/core';
import {
  AbstractControl,
  FormControl,
  FormGroup,
  ReactiveFormsModule,
  ValidationErrors,
} from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { TEXTS } from '../../../core/i18n/texts';
import { isRealDay } from '../../../shared/text-rules';
import { MAX_RANGE_DAYS, QueueFilters } from '../models/revision';

const DAY_MS = 86_400_000;

/** Un día real entre 2020 y 2100: lo mismo que acotan `min` y `max` del campo. */
function isSupportedDay(day: string): boolean {
  const year = Number(day.slice(0, 4));
  return isRealDay(day) && year >= 2020 && year <= 2100;
}

/** Cada fecha, si se escribe, existe; `desde` no pasa de `hasta` y el rango tiene tope. */
function dateRange(group: AbstractControl): ValidationErrors | null {
  const { desde, hasta } = group.value as { desde: string; hasta: string };
  if ([desde, hasta].some((day) => day && !isSupportedDay(day))) {
    return { fecha: true };
  }
  if (desde && hasta) {
    const days = (Date.parse(hasta) - Date.parse(desde)) / DAY_MS;
    if (days < 0) {
      return { invertido: true };
    }
    return days > MAX_RANGE_DAYS ? { largo: true } : null;
  }
  return null;
}

/** Filtros de una cola: una clase (tipo o gravedad), el estado y el rango de fechas. */
@Component({
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    MatButtonModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    ReactiveFormsModule,
  ],
  selector: 'app-filtros-cola',
  standalone: true,
  styleUrl: './filtros-cola.component.scss',
  templateUrl: './filtros-cola.component.html',
})
export class FiltrosColaComponent {
  protected readonly t = inject(TEXTS);

  readonly classLabel = input.required<string>();
  readonly classes = input.required<readonly string[]>();
  readonly states = input.required<readonly string[]>();
  readonly apply = output<QueueFilters>();

  protected readonly form = new FormGroup(
    {
      clase: new FormControl('', { nonNullable: true }),
      estado: new FormControl('', { nonNullable: true }),
      desde: new FormControl('', { nonNullable: true }),
      hasta: new FormControl('', { nonNullable: true }),
    },
    { validators: dateRange },
  );

  /** Qué corregir en las fechas, o `''` si están bien. */
  protected error(): string {
    const { comun } = this.t;
    if (this.form.hasError('fecha')) {
      return comun.fechaInvalida;
    }
    if (this.form.hasError('invertido')) {
      return comun.rangoInvertido;
    }
    return this.form.hasError('largo') ? comun.rangoLargo : '';
  }

  protected submit(): void {
    if (this.form.valid) {
      this.apply.emit(this.form.getRawValue());
    }
  }
}
