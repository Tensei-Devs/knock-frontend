# Plan 048 — Capturas y bloqueo local

> Parte de `spec.md` (estado Borrador; no habilita código). Redactado el 2026-11-28.

## Enfoque
1. Resolver D-01 a D-04 y firmar las enmiendas de las specs 016, 018 y, si hay parte B, 028.
2. Parte A: puerto, contador, método `ventanaSegura` del canal `knock/pantalla` y pantallas de §7, con pruebas primero.
3. Parte B: revisar la dependencia, puerto de autenticación, controlador del bloqueo, pantalla y ajuste.
4. Textos, accesibilidad, recorrido en teléfono (compilación publicada y de demostración), gates y `Memoria.md`.

## Archivos que se crearían o cambiarían
`app/lib/core/plataforma/`, `app/lib/core/config/` (interruptor `BLOQUEO_CAPTURAS`), `app/lib/core/router/`, `app/lib/core/sesion/`, la pantalla de ajustes y las pantallas de §7, `app/lib/l10n/`, `app/android/` (`MainActivity.kt`, tema de arranque y manifiesto en la parte B), `app/pubspec.yaml` y su bloqueo, `app/test/` (incluida la prueba de permisos de la spec 028, que pasa de dos a tres).

## Archivos protegidos
Si el CI pide excepción de licencia para `local_auth`, `security/exceptions.yaml` (EXC-002) y el flujo de CI son archivos protegidos: necesitan autorización expresa y no se editan desde esta spec.

## Estimación sin medir
Parte A: 2 a 3 horas. Parte B: 4 a 6 horas.
