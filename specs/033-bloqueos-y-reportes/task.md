# Tareas 033 — Bloqueos entre personas y reportes con apelación (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Mensajería y conversaciones de las specs 026 y 030 y el reparto de solicitudes de la 028 (hoy no implementados); Cola del panel de la spec 053 (hoy no implementada); Eventos `BloqueoCreado` y `BloqueoEliminado` por la bandeja de salida de la spec 054 y la proyección `bloqueos` en Mercado y Mensajería (hoy no existen) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 043 y regenerar el cliente Dart | §4 | Backend 043 publicado en OpenAPI | T-02 | parcial: las rutas ya están en `contracts/openapi.v1.json`; el cliente Dart no se regenera (ADR-007, vence 2026-12-15) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-07, CA-10, CA-13, CA-16 | — | T-01 | hecha (pruebas nombradas: `reportes_reales_test.dart`, `reportes_test.dart`) |
| T-03 | Repositorio de `POST /api/v1/usuarios/{id}/bloqueo` (BLO-01) y mapeo de errores | §4 · CA-01 a CA-06 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `reportes_test.dart`) |
| T-04 | Repositorio de `DELETE /api/v1/usuarios/{id}/bloqueo` (BLO-02) y mapeo de errores | §4 · CA-01 a CA-06 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `reportes_test.dart`) |
| T-05 | Repositorio de `GET /api/v1/me/bloqueos` (BLO-03) y mapeo de errores | §4 · CA-07 a CA-09 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `bloqueos_reales_test.dart`, `reportes_test.dart`) |
| T-06 | Repositorio de `POST /api/v1/reportes` (REP-01) y mapeo de errores | §4 · CA-10 a CA-18 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `reportes_reales_test.dart`, `reportes_test.dart`) |
| T-07 | Repositorio de `GET /api/v1/reportes/me` (REP-02) y mapeo de errores | §4 · CA-13 a CA-15 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `reportes_test.dart`) |
| T-08 | Repositorio de `POST /api/v1/reportes/{id}/apelacion` (REP-03) y mapeo de errores | §4 · CA-16 a CA-18 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `reportes_reales_test.dart`, `reportes_test.dart`) |
| T-09 | Pantalla «Chat (menú Bloquear)»: estados, textos es/en, 48 dp y semántica | §7 · CA-19 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `bloqueos_reales_test.dart`) |
| T-10 | Pantalla «Chat (Desbloquear)»: estados, textos es/en, 48 dp y semántica | §7 · CA-20 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `bloqueos_reales_test.dart`) |
| T-11 | Pantalla «Chat»: estados, textos es/en, 48 dp y semántica | §7 · CA-19 a CA-21 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `bloqueos_reales_test.dart`) |
| T-12 | Pantalla «Reportar un problema»: estados, textos es/en, 48 dp y semántica | §7 · CA-22 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `reportes_reales_test.dart`) |
| T-13 | Pantalla «Reportar»: estados, textos es/en, 48 dp y semántica | §7 · CA-22 a CA-23 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `reportes_reales_test.dart`) |
| T-14 | Pantalla «Centro de ayuda»: estados, textos es/en, 48 dp y semántica | §7 · CA-24 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `bloqueos_reales_test.dart`, `reportes_reales_test.dart`) |
| T-15 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-08, CA-11, CA-14, CA-17, CA-25 a CA-27 | T-02 | — | hecha (pruebas nombradas: `bloqueos_reales_test.dart`, `reportes_test.dart`) |
| T-16 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
