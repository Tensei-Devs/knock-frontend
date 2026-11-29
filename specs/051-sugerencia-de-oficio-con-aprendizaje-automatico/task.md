# Tareas 051 — Sugerencia de oficio a partir de la foto

> **Estado:** pendientes; se activan cuando la spec esté Aprobada, la 067 del backend también y una persona lo indique.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Puerto y repositorio de la ruta con sus errores | §4 · CA-09, CA-10 | Aprobación y backend 067 | hecha contra el contrato (2026-11-28): `SugerenciaOficioRepository` (dominio) y `SugerenciaOficioApi` (`POST /asistente/sugerencia-oficio`; 404 → `NoEncontradoFailure`, 413 y 422 → `DatosRechazadosFailure`, hasta 3 oficios, sin leer `puntaje`). Pruebas: `test/features/actividad/sugerencia_oficio_test.dart`. Sin backend 067 desplegado |
| T-02 | Interruptor, botón y aviso de envío | CA-01 a CA-03 | T-01 | hecha: interruptor `SUGERENCIA_OFICIO` en `core/config/sugerencia_oficio.dart` y botón en el paso «Qué pasa» de `pantallas_solicitud.dart` (con sesión, API, subida de fotos y al menos una foto); aviso con «Enviar la foto» y «No enviar» que no se recuerda (`sugerir_oficio_real.dart`) |
| T-03 | Controlador: subida reutilizada, una sola llamada y fuentes | CA-04 a CA-08 | T-01 | hecha: la foto principal se sube con la misma subida que usa la solicitud (`_subirUnaVez`, sin subirla dos veces), una sola llamada, rótulo por fuente y elegir el oficio con un toque. Solo se ofrecen los oficios que el formulario conoce |
| T-04 | Privacidad, textos es/en y accesibilidad | CA-11 a CA-13 | T-02, T-03 | hecha: nada en disco, registros ni borrador; un `POST` no entra en la caché; sin dependencias de análisis de imágenes; textos `sugerenciaOficio*` en es/en; 48 dp y 200 % en 320 × 640 (el aviso se desplaza) |
| T-05 | Gates, `Memoria.md` y recorrido en teléfono con foto real | §11 | T-04 | parcial: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 051` y `codemap.py --check` en verde; `Memoria.md` al día. Falta el recorrido en teléfono con foto real contra backend 067 desplegado |
