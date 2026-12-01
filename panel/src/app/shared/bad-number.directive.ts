import { Directive, ElementRef, inject } from '@angular/core';
import { NG_VALIDATORS, ValidationErrors, Validator } from '@angular/forms';

/**
 * En un campo `type="number"` el navegador entrega `null` cuando se escribe algo que no es número («abc», «1e»):
 * sin esto el valor pasaría por vacío. Marca el error `whole` / `badInput` para que el formulario no se envíe.
 */
@Directive({
  selector: 'input[type=number][appBadNumber]',
  standalone: true,
  providers: [{ provide: NG_VALIDATORS, useExisting: BadNumberDirective, multi: true }],
})
export class BadNumberDirective implements Validator {
  private readonly input = inject<ElementRef<HTMLInputElement>>(ElementRef).nativeElement;

  validate(): ValidationErrors | null {
    return this.input.validity?.badInput ? { badInput: true } : null;
  }
}
