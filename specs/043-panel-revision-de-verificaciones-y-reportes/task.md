# Tareas 043 — Panel web: revisión de verificaciones de identidad y reportes (pantallas)

> **Estado:** T-01 a T-10 hechas en el PR de KNOCK-266 (2026-11-30). Las enmiendas de fotos y moderación están firmadas. Falta el humo manual en el panel desplegado.
> **Responsable sugerido por omisión:** por asignar.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Panel con doble factor, permisos y auditoría de la spec 033 (hoy no implementados); Cuenta de almacenamiento privada y cifrado de fotos de la spec 025 (hoy no existen en Terraform); Moderación de la spec 031 (hoy no implementada) | §10 | — | T-01 | hecha |
| T-01 | Vendorizar el contrato de backend y generar el cliente de 053 y TypeScript | §4 | Backend 053 publicado en OpenAPI | T-02 | hecha |
| T-02 | Servicios y modelos sobre el cliente TypeScript generado | §4 · CA-01, CA-05, CA-09, CA-14, CA-18 | — | T-01 | hecha |
| T-03 | Repositorio de `GET /api/v1/admin/verificaciones` (VER-03) y mapeo de errores | §4 · CA-01 a CA-13 | T-01, T-02 | otras rutas | hecha |
| T-04 | Repositorio de `GET /api/v1/admin/verificaciones/{id}` (VER-04) y mapeo de errores | §4 · CA-05 a CA-13 | T-01, T-02 | otras rutas | hecha |
| T-05 | Repositorio de `POST /api/v1/admin/verificaciones/{id}/decision` (VER-05) y mapeo de errores | §4 · CA-09 a CA-13 | T-01, T-02 | otras rutas | hecha |
| T-06 | Repositorio de `GET /api/v1/admin/reportes` (REP-04) y mapeo de errores | §4 · CA-14 a CA-22 | T-01, T-02 | otras rutas | hecha |
| T-07 | Repositorio de `POST /api/v1/admin/reportes/{id}/decision` (REP-05) y mapeo de errores | §4 · CA-18 a CA-22 | T-01, T-02 | otras rutas | hecha |
| T-08 | Pantalla «Panel de administración»: estados, textos es/en, 48 dp y semántica | §7 · CA-23 | T-02 y su repositorio | otras pantallas | hecha |
| T-09 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-03, CA-07, CA-11, CA-16, CA-20, CA-24 a CA-26 | T-02 | — | hecha |
| T-10 | Gates: lint, tipos, pruebas del panel, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | hecha |
| T-11 | **Ver las fotos (enmienda firmada 2026-11-30; KNOCK-86).** Vendorizar solo la ruta VER-06 y regenerar el cliente; `VerificacionesService.photo`, botones «Ver foto» y «Ocultar foto», ocultar al vencer, al decidir y al salir; textos es/en; pruebas `CA_043_27` a `CA_043_29` | CA-05, CA-24, CA-27 a CA-29 | backend 053 T-12 fusionado | — | hecha en código; humo desplegado pendiente |
| T-12 | Abrir el detalle del reporte desde la cola y conservar su decisión, con evidencia, apelación y referencia al asistente u opinión | PAN-F01, PAN-F05, CA-E01 a CA-E07 | Contrato de #513 vendorizado | T-14 | Frontend probado localmente; lectura real de evidencia pendiente en backend |
| T-13 | Consultar y moderar una opinión, con guarda por permiso y confirmación de ocultar o mostrar | PAN-F02, PAN-F04, CA-E01 a CA-E07 | Contrato de #513 vendorizado | T-14 | Frontend probado localmente; humo desplegado pendiente |
| T-14 | Consultar, filtrar y resolver apelaciones de suspensión, y mostrar la actividad reciente y el plazo de recuperación | PAN-F03, PAN-F04, PAN-F06, CA-E01 a CA-E07 | Contrato de #513 vendorizado | T-13 | Frontend probado localmente; humo desplegado pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
