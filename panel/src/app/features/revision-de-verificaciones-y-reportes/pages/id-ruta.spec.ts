import { ActivatedRoute, convertToParamMap } from '@angular/router';
import { http } from '../../../../testing/panel-testing';
import { Screen } from '../../../../testing/screen';
import { VerificacionPage } from './verificacion-page';

const IDS = ['../../etc/passwd', "' OR 1=1", '{"$ne":null}', '<script>alert(1)</script>', 'a'.repeat(65)];

describe('identificador de la ruta de una verificación', () => {
  for (const id of IDS) {
    it(`no se envía al servidor: ${id.slice(0, 20)}`, async () => {
      const route = {
        provide: ActivatedRoute,
        useValue: { snapshot: { paramMap: convertToParamMap({ id }) } },
      };
      const screen = await Screen.render(VerificacionPage, [route], ['verification:review']);

      http().expectNone((request) => request.url.includes('/admin/verificaciones'));
      expect(screen.text).toContain('Esta verificación ya no existe.');
      expect(screen.element.querySelector('script')).toBeNull();
      screen.destroy();
    });
  }
});
