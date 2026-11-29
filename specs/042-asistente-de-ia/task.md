# Tareas 042 — Asistente de IA: resumen de chat, borrador de cotización, rango de precio y bitácora (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Recurso de Azure OpenAI y cliente de la spec 024 (el recurso no está en Terraform; autorizado con límites); Filtro de datos personales y `uso_ia` de la spec 024 (hoy no implementados); Cálculo de la referencia de mercado de la spec 048 (hoy no implementado) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 052 y regenerar el cliente Dart | §4 | Backend 052 publicado en OpenAPI | T-02 | pendiente: `contracts/openapi.v1.json` no trae `/asistente/bitacora/{}`, `/asistente/borrador-cotizacion`, `/asistente/conversaciones`, `/asistente/rango-precio`, `/asistente/resumen-chat`; el cliente no se regenera (ADR-007) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-07, CA-10, CA-14, CA-17 | — | T-01 | parcial (con prueba nombrada: CA-01, CA-04, CA-17; sin ella: CA-07, CA-10, CA-14) |
| T-03 | Repositorio de `POST /api/v1/asistente/conversaciones` (ASI-01) y mapeo de errores | §4 · CA-01 a CA-03 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-01, CA-03; sin ella: CA-02) |
| T-04 | Repositorio de `POST /api/v1/asistente/resumen-chat` (ASI-02) y mapeo de errores | §4 · CA-04 a CA-06 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-04; sin ella: CA-05, CA-06) |
| T-05 | Repositorio de `POST /api/v1/asistente/borrador-cotizacion` (ASI-03) y mapeo de errores | §4 · CA-07 a CA-09 | T-01, T-02 | otras rutas | pendiente |
| T-06 | Repositorio de `GET /api/v1/asistente/rango-precio` (ASI-04) y mapeo de errores | §4 · CA-10 a CA-13 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-13; sin ella: CA-10, CA-11, CA-12) |
| T-07 | Repositorio de `PUT /api/v1/asistente/bitacora/{solicitudId}` (ASI-05) y mapeo de errores | §4 · CA-14 a CA-19 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-17; sin ella: CA-14, CA-15, CA-16, CA-18, CA-19) |
| T-08 | Repositorio de `GET /api/v1/asistente/bitacora/{solicitudId}` (ASI-06) y mapeo de errores | §4 · CA-14 a CA-19 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-17; sin ella: CA-14, CA-15, CA-16, CA-18, CA-19) |
| T-09 | Pantalla «Asistente Knock (No sé cuál)»: estados, textos es/en, 48 dp y semántica | §7 · CA-20 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`) |
| T-10 | Pantalla «Mensajes del técnico (Resumir la conversación)»: estados, textos es/en, 48 dp y semántica | §7 · CA-21 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`) |
| T-11 | Pantalla «Chat del técnico (Armar cotización con IA)»: estados, textos es/en, 48 dp y semántica | §7 · CA-22 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`) |
| T-12 | Pantalla «Cotizar»: estados, textos es/en, 48 dp y semántica | §7 · CA-23 | T-02 y su repositorio | otras pantallas | pendiente |
| T-13 | Pantalla «Chat del técnico (Guardar en bitácora)»: estados, textos es/en, 48 dp y semántica | §7 · CA-24 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`) |
| T-14 | Pantalla «Iniciar trabajo»: estados, textos es/en, 48 dp y semántica | §7 · CA-25 | T-02 y su repositorio | otras pantallas | pendiente |
| T-15 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-08, CA-11, CA-13, CA-15, CA-18, CA-26 a CA-28 | T-02 | — | parcial (con prueba nombrada: CA-13; sin ella: CA-02, CA-05, CA-08, CA-11, CA-15, CA-18, CA-26, CA-27, CA-28) |
| T-16 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
