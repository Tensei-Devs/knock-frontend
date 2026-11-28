# Plan 052 — Bloquear desde el chat

> Parte de `spec.md` (estado Borrador; no habilita código). Redactado el 2026-11-28.

## Enfoque
1. Esperar a que backend 066 esté aprobado y a que sus decisiones D-01 a D-03 estén resueltas; firmar las enmiendas de las specs 047 y 033.
2. Repositorio y mapeo de errores de las dos rutas, con pruebas primero (ADR-007 mientras el contrato no se vendorice).
3. Menú, confirmación, aviso con «Deshacer» y fila de la lista, con textos es/en y accesibilidad.
4. Privacidad, interruptor, gates, `Memoria.md` y recorrido con dos cuentas.

## Archivos que se crearían o cambiarían
`app/lib/features/reportes/`, `app/lib/features/maqueta/conversacion_real.dart`, `app/lib/core/config/`, `app/lib/l10n/`, `app/test/` y `Memoria.md`.

## Estimación sin medir
4 a 6 horas.
