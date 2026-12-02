# Tareas 034 — Avisos dentro de la app y preferencias de avisos (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Despachador de avisos de la spec 037, único que crea avisos (hoy no implementado) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 044 y regenerar el cliente Dart | §4 | Backend 044 publicado en OpenAPI | T-02 | pendiente: `contracts/openapi.v1.json` no trae `/avisos`, `/avisos/leidos`, `/avisos/no-leidos/contador`, `/avisos/{}/leido`, `/me/preferencias-avisos`; el cliente no se regenera (ADR-007) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-06, CA-09, CA-11 | — | T-01 | parcial (con prueba nombrada: CA-04; con prueba nombrada también CA-01, CA-06, CA-09 y CA-11 en `bandeja_avisos_repository_api_test.dart`) |
| T-03 | Repositorio de `GET /api/v1/avisos` (AVI-01) y mapeo de errores | §4 · CA-01 a CA-10 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-03, CA-04, CA-08; sin ella: CA-01, CA-02, CA-05, CA-06, CA-07, CA-09, CA-10) |
| T-04 | Repositorio de `GET /api/v1/avisos/no-leidos/contador` (AVI-02) y mapeo de errores | §4 · CA-04 a CA-05 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-04; sin ella: CA-05) |
| T-05 | Repositorio de `POST /api/v1/avisos/{id}/leido` (AVI-03) y mapeo de errores | §4 · CA-06 a CA-08 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-08; sin ella: CA-06, CA-07) |
| T-06 | Repositorio de `POST /api/v1/avisos/leidos` (AVI-04) y mapeo de errores | §4 · CA-09 a CA-10 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-09 en `bandeja_avisos_repository_api_test.dart`; sin ella: CA-10) |
| T-07 | Repositorio de `GET /api/v1/me/preferencias-avisos` (PRE-01) y mapeo de errores | §4 · CA-11 a CA-12 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-11 en `bandeja_avisos_repository_api_test.dart`; sin ella: CA-12) |
| T-08 | Pantalla «Avisos»: estados, textos es/en, 48 dp y semántica | §7 · CA-13 | T-02 y su repositorio | otras pantallas | hecha (CA-18 y CA-19 también; pruebas nombradas: `avisos_reales_test.dart`) |
| T-09 | Pantalla «Mi cuenta»: estados, textos es/en, 48 dp y semántica | §7 · CA-14 | T-02 y su repositorio | otras pantallas | pendiente |
| T-10 | Pantalla «Inicio»: estados, textos es/en, 48 dp y semántica | §7 · CA-15 | T-02 y su repositorio | otras pantallas | pendiente |
| T-11 | Pantalla «Configuración»: estados, textos es/en, 48 dp y semántica | §7 · CA-16 | T-02 y su repositorio | otras pantallas | pendiente |
| T-12 | Pantalla «Qué avisos recibir»: estados, textos es/en, 48 dp y semántica | §7 · CA-17 | T-02 y su repositorio | otras pantallas | hecha (CA-18 y CA-19 también; pruebas nombradas: `avisos_reales_test.dart`) |
| T-13 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-07, CA-10, CA-12, CA-18 a CA-20 | T-02 | — | pendiente |
| T-14 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |
| T-15 | Enmienda 2026-12-01 (KNOCK-288): el aviso `opinion_nueva` en la bandeja con el icono de opiniones y su texto; al tocarlo queda leído y abre la reputación del técnico, igual que la notificación push; un tipo desconocido se muestra sin destino; la preferencia `visitas` lo rige (AVI-A1, AVI-A2) | §7 · AVI-A1, AVI-A2 · CA-E01, CA-E02 | T-08 | — | hecha (`bandeja_opinion_nueva_test.dart`, `CA_034_E01` y `CA_034_E02`; `avisos_en_maqueta_test.dart` para la notificación) |
| T-16 | Enmienda 2026-12-01 (KNOCK-288): `visita_recordatorio` (abre la visita), `cuenta_no_disponible` y `tecnico_no_disponible` (solo texto e icono, sin acciones) en la bandeja; las preferencias por categoría siguen siendo `GET/PUT /me/preferencias-avisos` (AVI-A3 y AVI-A4) | §7 · AVI-A3, AVI-A4 · CA-E03, CA-E04 | T-15 | — | hecha en la bandeja (`bandeja_avisos_nuevos_test.dart`, `CA_034_E03` y `CA_034_E04`); el push de `visita_recordatorio` no tiene evento en la carga |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
