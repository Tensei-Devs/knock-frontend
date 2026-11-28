# Plan 051 — Sugerencia de oficio a partir de la foto

> Parte de `spec.md` (estado Borrador; no habilita código). Redactado el 2026-11-28.

## Enfoque
1. Esperar a que la spec 067 del backend esté aprobada, con el servicio de Azure autorizado y el contrato publicado.
2. Puerto y repositorio de la ruta, con pruebas primero (ADR-007 mientras el contrato no se vendorice).
3. Controlador del paso «Qué pasa»: aviso, subida reutilizada, una sola llamada y manejo de las tres fuentes.
4. Botón, aviso, sugerencias y rótulos, textos es/en y accesibilidad.
5. Privacidad, interruptor, gates, `Memoria.md` y recorrido en teléfono con una foto real.

## Archivos que se crearían o cambiarían
`app/lib/features/actividad/`, `app/lib/features/maqueta/solicitudes_reales.dart`, `app/lib/core/config/`, `app/lib/l10n/`, `app/test/` y `Memoria.md`.

## Estimación sin medir
4 a 6 horas.
