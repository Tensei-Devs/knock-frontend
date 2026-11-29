# Tareas 037 — Servicios y precios de cada técnico (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Perfil del técnico y catálogo de oficios activos (spec 046, hoy no implementada) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 047 y regenerar el cliente Dart | §4 | Backend 047 publicado en OpenAPI | T-02 | pendiente: `contracts/openapi.v1.json` no trae `/tecnicos/me/servicios`, `/tecnicos/me/servicios/{}`, `/tecnicos/{}/servicios`; el cliente no se regenera (ADR-007) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-05, CA-08, CA-11 | — | T-01 | hecha (pruebas nombradas: `servicios_reales_test.dart`, `servicios_test.dart`) |
| T-03 | Repositorio de `GET /api/v1/tecnicos/{id}/servicios` (SRV-01) y mapeo de errores | §4 · CA-01 a CA-04 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `servicios_reales_test.dart`, `servicios_test.dart`) |
| T-04 | Repositorio de `POST /api/v1/tecnicos/me/servicios` (SRV-02) y mapeo de errores | §4 · CA-05 a CA-13 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-05, CA-06, CA-07, CA-08, CA-10, CA-11, CA-13; sin ella: CA-09, CA-12) |
| T-05 | Repositorio de `PUT /api/v1/tecnicos/me/servicios/{id}` (SRV-03) y mapeo de errores | §4 · CA-08 a CA-13 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-08, CA-10, CA-11, CA-13; sin ella: CA-09, CA-12) |
| T-06 | Repositorio de `DELETE /api/v1/tecnicos/me/servicios/{id}` (SRV-04) y mapeo de errores | §4 · CA-08 a CA-13 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-08, CA-10, CA-11, CA-13; sin ella: CA-09, CA-12) |
| T-07 | Pantalla «Perfil del técnico»: estados, textos es/en, 48 dp y semántica | §7 · CA-14 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `servicios_reales_test.dart`) |
| T-08 | Pantalla «Mi perfil público»: estados, textos es/en, 48 dp y semántica | §7 · CA-15 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `servicios_reales_test.dart`) |
| T-09 | Pantalla «Registro de técnico»: estados, textos es/en, 48 dp y semántica | §7 · CA-16 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `alta_tecnico_real_test.dart`) |
| T-10 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-04, CA-06, CA-09, CA-12, CA-17 a CA-19 | T-02 | — | parcial (con prueba nombrada: CA-02, CA-04, CA-06, CA-17, CA-18; sin ella: CA-09, CA-12, CA-19) |
| T-11 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
