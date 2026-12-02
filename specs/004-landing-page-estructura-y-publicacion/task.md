# Tareas 004 — Landing page: estructura y publicación

> **Estado:** en ejecución (KNOCK-218, 2026-11-04). La estructura base ya existía de TT-WEB-01; esta pasada la completó y dejó la publicación en Railway como paso manual del líder.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Crear `landing/` con la estructura base | R-01 | hecha: `landing/` ya existía (TT-WEB-01); se agregó `eliminar-cuenta/` y se documentó en `landing/README.md` |
| T-02 | Configurar las cabeceras de seguridad y la política de contenido | R-03 · CA-02 | hecha en `landing/nginx.conf` y probada en local por archivo; CA-02 (HTTP a HTTPS) se comprueba con `curl` al publicar en Railway: pendiente |
| T-03 | Configurar la publicación automática en Railway con HTTPS | R-02 · CA-01, CA-02 | pendiente: `landing/railway.json`, `Dockerfile` y los pasos de José están en el repositorio, pero nadie ha publicado en Railway; CA-01 y CA-02 se verifican después de que José lo haga |
| T-04 | Agregar la revisión de enlaces rotos y de secretos al CI | R-04 · CA-03 | hecha: job `landing` de `ci-pr.yml` (pruebas, `landing/tests/check_links.py` y Gitleaks); aún no entra en `needs` de `gate` |
| T-05 | Definir la versión de la landing | R-05 | hecha: valor inicial `landing-v1.0.0` en el pie de `index.html`; la regla de puntos es de la spec 011 |
| T-06 | Diseño final de la página principal: una pantalla sin scroll, ilustración SVG y animaciones CSS | R-06, R-07 · CA-04, CA-05 | hecha (KNOCK-258: `landing/index.html` y `landing/css/landing.css`) |
| T-07 | Prueba de movimiento reducido y de las ilustraciones decorativas; medición de CA-04 con las seis pantallas | R-06, R-07 · CA-04, CA-05 | parcial (KNOCK-258: `landing/tests/test_landing.py` y la medición manual de CA-04; la medición manual de CA-04 no se verificó en esta revisión) |
| T-08 | Moodboard de fotos de personas reales con leyenda, íconos de Instagram, TikTok, X y Facebook, tope de peso de 300 KB y sus pruebas | R-09 · CA-06 | hecha (KNOCK-258: `landing/img/*.webp`, `landing/index.html`, `landing/css/landing.css`, `landing/Dockerfile` y `landing/tests/`) |
| T-09 | Página `/terminos/` con el texto de José (versión 1.0), enlazada desde el pie de todas las páginas; pruebas de CA-E01 y CA-E02 | TER-01..03 · CA-E01, CA-E02 | hecha en estado `pendiente-de-aprobacion` (KNOCK-288: `landing/terminos/`, `landing/tests/test_terminos_y_ga4.py`); pasa a `vigente` cuando José apruebe el texto (ver `landing/README.md`) |
| T-10 | Google Analytics 4 con consentimiento previo (`js/analitica.js`, ID por `GA_MEASUREMENT_ID` en el `Dockerfile`), CSP ampliada, aviso del sitio web en `/privacidad/sitio/` y pruebas | GA-01..06 · CA-E01..E04 | hecha en el repositorio (KNOCK-288); sin ID no mide nada. Falta: aprobar los textos, definir la variable en Railway, retención de 2 meses en la consola de GA4 y las pruebas con navegador real y el DAST con la URL publicada |
| T-11 | Selector de tema con tres botones (Sistema, Claro y Oscuro) y `js/tema.js` antes de la hoja de estilos, en todas las páginas; se retiran los enlaces `:target` | PRO-01 · CA-E01..E03 | hecha (KNOCK-288: `landing/js/tema.js`, `landing/css/landing.css`, todas las páginas; pruebas `test_CA_004_E01..E03` y `arnes_tema.js`) |
| T-12 | Posicionamiento: canonical, Open Graph, Twitter Card, `robots.txt`, `sitemap.xml`, iconos, imagen de vista previa y JSON-LD; tope de peso medido sobre la página de inicio | PRO-02, PRO-05 · CA-E04..E06 | hecha (KNOCK-288: `landing/`, `nginx.conf` con `types` y sin `add_header` en los `location`, `Dockerfile`; pruebas `test_CA_004_E04..E06`). CA-E05 se comprueba con el sitio publicado: `curl -sI` a `/robots.txt`, `/sitemap.xml`, `/favicon.ico` y `/img/og-knock.png` |
| T-13 | GA4 directo sin Tag Manager: prueba de ausencia y de eventos sin duplicar; procedimiento de GA4 y Search Console en el README | PRO-03, PRO-07 · CA-E07 | hecha (KNOCK-288: `test_CA_004_E07_...` y `landing/README.md`); falta que José apague la medición mejorada, ponga retención de 2 meses, defina `GA_MEASUREMENT_ID` y verifique la propiedad en Search Console |
| T-14 | Frase de la preferencia de tema en `/privacidad/sitio/` (versión 1.0 sin cambio) | PRO-06 | hecha (KNOCK-288) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
