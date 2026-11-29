# Tareas 032 — Técnicos de confianza (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Almacén de técnicos y su visibilidad de las specs 027 y 028 (hoy no implementados) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 042 y regenerar el cliente Dart | §4 | Backend 042 publicado en OpenAPI | T-02 | parcial: las rutas ya están en `contracts/openapi.v1.json`; el cliente Dart no se regenera (ADR-007, vence 2026-12-15) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-07 | — | T-01 | hecha (pruebas nombradas: `confianza_real_test.dart`, `tecnicos_confianza_repository_api_test.dart`) |
| T-03 | Repositorio de `GET /api/v1/me/tecnicos-confianza` (TCO-01) y mapeo de errores | §4 · CA-01 a CA-09 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-01, CA-02, CA-03, CA-04, CA-05, CA-06, CA-07, CA-09; sin ella: CA-08) |
| T-04 | Repositorio de `PUT /api/v1/me/tecnicos-confianza/{tecnicoId}` (TCO-02) y mapeo de errores | §4 · CA-04 a CA-09 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-04, CA-05, CA-06, CA-07, CA-09; sin ella: CA-08) |
| T-05 | Repositorio de `DELETE /api/v1/me/tecnicos-confianza/{tecnicoId}` (TCO-03) y mapeo de errores | §4 · CA-04 a CA-09 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-04, CA-05, CA-06, CA-07, CA-09; sin ella: CA-08) |
| T-06 | Pantalla «Mis técnicos de confianza»: estados, textos es/en, 48 dp y semántica | §7 · CA-10 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `confianza_real_test.dart`) |
| T-07 | Pantalla «Perfil del técnico»: estados, textos es/en, 48 dp y semántica | §7 · CA-11 | T-02 y su repositorio | otras pantallas | pendiente |
| T-08 | Pantalla «Calificar»: estados, textos es/en, 48 dp y semántica | §7 · CA-12 | T-02 y su repositorio | otras pantallas | pendiente |
| T-09 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-08, CA-13 a CA-15 | T-02 | — | parcial (con prueba nombrada: CA-02, CA-05; sin ella: CA-08, CA-13, CA-14, CA-15) |
| T-10 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
