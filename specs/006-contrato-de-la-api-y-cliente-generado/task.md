# Tareas 006 — Contrato de la API y cliente generado

> **Estado:** en curso (estado al 2026-11-29): hechas T-01 y T-02, parcial T-04 y pendiente T-03. Ver la excepción ADR-007 (vence 2026-12-15) sobre la regla de no escribir llamadas HTTP a mano.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Vendorizar el primer contrato en `contracts/` | R-01 | hecha (KNOCK-220: contrato de Identity) |
| T-02 | Crear el script de generación del cliente Dart | R-02, R-03 · CA-01 | hecha (KNOCK-220: `app/tool/generar_cliente_api.py`, porque `scripts/` es protegido) |
| T-03 | Crear el script de generación del cliente TypeScript | R-02, R-03 · CA-01 | pendiente |
| T-04 | Agregar la verificación de coherencia al CI | R-04 · CA-02 | parcial (KNOCK-220: prueba en `flutter test`; falta que el líder agregue `--check` al workflow) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
