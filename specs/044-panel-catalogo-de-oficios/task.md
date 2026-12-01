# Tareas 044 — Panel web: catálogo de oficios, oficios pedidos y lista de espera (pantallas)

> **Estado:** T-01 a T-10 hechas en el PR de KNOCK-266 (2026-11-30). Falta el humo manual en el panel desplegado.
> **Responsable sugerido por omisión:** por asignar.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Panel con doble factor, permisos y auditoría de la spec 033 (hoy no implementados) | §10 | — | T-01 | hecha |
| T-01 | Vendorizar el contrato de backend y generar el cliente de 045 y TypeScript | §4 | Backend 045 publicado en OpenAPI | T-02 | hecha |
| T-02 | Servicios y modelos sobre el cliente TypeScript generado | §4 · CA-01, CA-04, CA-09, CA-14, CA-18 | — | T-01 | hecha |
| T-03 | Repositorio de `GET /api/v1/admin/oficios` (OFI-03) y mapeo de errores | §4 · CA-01 a CA-17 | T-01, T-02 | otras rutas | hecha |
| T-04 | Repositorio de `POST /api/v1/admin/oficios` (OFI-04) y mapeo de errores | §4 · CA-01 a CA-17 | T-01, T-02 | otras rutas | hecha |
| T-05 | Repositorio de `PUT /api/v1/admin/oficios/{clave}` (OFI-05) y mapeo de errores | §4 · CA-09 a CA-13 | T-01, T-02 | otras rutas | hecha |
| T-06 | Repositorio de `GET /api/v1/admin/oficios-pedidos` (OFP-02) y mapeo de errores | §4 · CA-14 a CA-17 | T-01, T-02 | otras rutas | hecha |
| T-07 | Repositorio de `GET /api/v1/admin/lista-espera` (LIS-02) y mapeo de errores | §4 · CA-18 a CA-21 | T-01, T-02 | otras rutas | hecha |
| T-08 | Pantalla «Panel de administración»: estados, textos es/en, 48 dp y semántica | §7 · CA-22 | T-02 y su repositorio | otras pantallas | hecha |
| T-09 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-03, CA-06, CA-11, CA-16, CA-20, CA-23 a CA-25 | T-02 | — | hecha |
| T-10 | Gates: lint, tipos, pruebas del panel, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | hecha |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
