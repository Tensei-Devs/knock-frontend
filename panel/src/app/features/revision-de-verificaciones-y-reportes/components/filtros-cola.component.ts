import { ChangeDetectionStrategy, Component, inject, input, output } from '@angular/core';
import { FormControl, FormGroup, ReactiveFormsModule } from '@angular/forms';
import { MatButtonModule } from '@angular/material/button';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { TEXTS } from '../../../core/i18n/texts';
import { QueueFilters } from '../models/revision';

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

  protected readonly form = new FormGroup({
    clase: new FormControl('', { nonNullable: true }),
    estado: new FormControl('', { nonNullable: true }),
    desde: new FormControl('', { nonNullable: true }),
    hasta: new FormControl('', { nonNullable: true }),
  });

  protected submit(): void {
    this.apply.emit(this.form.getRawValue());
  }
}
