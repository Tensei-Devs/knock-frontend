# Tareas 040 — Visita: agenda, reprogramación, cancelación, cliente ausente, cierre y permiso de fotos (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Ciclo de la visita de las specs 021 y 022 y tareas de la 054 (hoy no implementados); Moderación e imágenes de las specs 031 y 032 (hoy no implementadas) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 050 y regenerar el cliente Dart | §4 | Backend 050 publicado en OpenAPI | T-02 | pendiente: `contracts/openapi.v1.json` no trae `/agenda`, `/visitas/{}/cancelar`, `/visitas/{}/cliente-ausente`, `/visitas/{}/no-terminado`, `/visitas/{}/permiso-fotos`, `/visitas/{}/reprogramar`, `/visitas/{}/reprogramar/respuesta`, `/visitas/{}/terminar`; el cliente no se regenera (ADR-007) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-05, CA-08, CA-11, CA-14, CA-17, CA-20, CA-23 | — | T-01 | hecha (pruebas nombradas: `acciones_tecnico_repository_api_test.dart`, `acciones_visita_repository_api_test.dart`, `agenda_repository_api_test.dart` y otras) |
| T-03 | Repositorio de `GET /api/v1/agenda` (VIS-02) y mapeo de errores | §4 · CA-01 a CA-04 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-01; sin ella: CA-02; CA-03 y CA-04 con prueba en `agenda_real_test.dart`) |
| T-04 | Repositorio de `POST /api/v1/visitas/{id}/reprogramar` (VIS-04) y mapeo de errores | §4 · CA-05 a CA-10 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-05, CA-07, CA-08, CA-10; sin ella: CA-06, CA-09) |
| T-05 | Repositorio de `POST /api/v1/visitas/{id}/reprogramar/respuesta` (VIS-05) y mapeo de errores | §4 · CA-08 a CA-10 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-08, CA-10; sin ella: CA-09) |
| T-06 | Repositorio de `POST /api/v1/visitas/{id}/cancelar` (VIS-06) y mapeo de errores | §4 · CA-11 a CA-13 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-11, CA-13; sin ella: CA-12) |
| T-07 | Repositorio de `POST /api/v1/visitas/{id}/cliente-ausente` (VIS-07) y mapeo de errores | §4 · CA-14 a CA-16 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-14, CA-16; sin ella: CA-15) |
| T-08 | Repositorio de `POST /api/v1/visitas/{id}/terminar` (VIS-09) y mapeo de errores | §4 · CA-17 a CA-19 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-17, CA-19; sin ella: CA-18) |
| T-09 | Repositorio de `POST /api/v1/visitas/{id}/no-terminado` (VIS-10) y mapeo de errores | §4 · CA-20 a CA-22 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-20, CA-22; sin ella: CA-21) |
| T-10 | Repositorio de `PUT /api/v1/visitas/{id}/permiso-fotos` (VIS-11) y mapeo de errores | §4 · CA-23 a CA-25 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-23, CA-25; sin ella: CA-24) |
| T-11 | Pantalla «Trabajo»: estados, textos es/en, 48 dp y semántica | §7 · CA-26, CA-30 a CA-31 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `agenda_real_test.dart`, `trabajo_real_test.dart`) |
| T-12 | Pantalla «Inicio (Mi agenda)»: estados, textos es/en, 48 dp y semántica | §7 · CA-27 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `agenda_real_test.dart`, `trabajo_real_test.dart`) |
| T-13 | Pantalla «Visita»: estados, textos es/en, 48 dp y semántica | §7 · CA-28 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `visita_real_test.dart`) |
| T-14 | Pantalla «Cita»: estados, textos es/en, 48 dp y semántica | §7 · CA-29 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `visita_real_test.dart`) |
| T-15 | Pantalla «Trabajo (Cancelar la visita)»: estados, textos es/en, 48 dp y semántica | §7 · CA-30 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `visita_real_test.dart`) |
| T-16 | Pantalla «Trabajo (El cliente no estaba)»: estados, textos es/en, 48 dp y semántica | §7 · CA-31 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `trabajo_real_test.dart`) |
| T-17 | Pantalla «Terminar servicio»: estados, textos es/en, 48 dp y semántica | §7 · CA-32 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `trabajo_real_test.dart`) |
| T-18 | Pantalla «Actividad (No se terminó)»: estados, textos es/en, 48 dp y semántica | §7 · CA-33 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `visita_real_test.dart`) |
| T-19 | Pantalla «Calificar»: estados, textos es/en, 48 dp y semántica | §7 · CA-34 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `opiniones_reales_test.dart`) |
| T-20 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-06, CA-09, CA-12, CA-15, CA-18, CA-21, CA-24, CA-35 a CA-37 | T-02 | — | pendiente |
| T-21 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |
| T-22 | Enmienda 2026-12-01 (KNOCK-288): pines de la agenda en el mapa desde `zona`, con el estilo de la maqueta; sin `zona` solo en la lista (AGE-A1 y AGE-A2) | §7 · AGE-A1, AGE-A2 · CA-E01, CA-E02 | T-02 | — | hecha (`agenda_real_test.dart`, `agenda_repository_api_test.dart`); la agenda del contrato solo trae visitas, así que «Nueva» sale solo si el servidor manda un elemento con estado `nueva` |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
