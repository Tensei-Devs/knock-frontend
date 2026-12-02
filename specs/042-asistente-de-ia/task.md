# Tareas 042 — Asistente de IA: resumen de chat, borrador de cotización, rango de precio y bitácora (pantallas)

> **Estado:** en curso; estados verificados el 2026-11-30 contra las pruebas con identificador de criterio. «hecha» = los criterios de la tarea tienen prueba nombrada y en verde; «parcial» = falta algo, que se indica. La tarea «Prerrequisitos» no se verificó aquí. El asistente sigue apagado (`ASISTENTE_IA`).
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Recurso de Azure OpenAI y cliente de la spec 024 (el recurso no está en Terraform; autorizado con límites); Filtro de datos personales y `uso_ia` de la spec 024 (hoy no implementados); Cálculo de la referencia de mercado de la spec 048 (hoy no implementado) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 052 y regenerar el cliente Dart | §4 | Backend 052 publicado en OpenAPI | T-02 | hecha: las cinco rutas están en `contracts/openapi.v1.json` y el repositorio usa `AsistenteApi` del cliente generado |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-07, CA-10, CA-14, CA-17 | — | T-01 | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`) |
| T-03 | Repositorio de `POST /api/v1/asistente/conversaciones` (ASI-01) y mapeo de errores | §4 · CA-01 a CA-03 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-04 | Repositorio de `POST /api/v1/asistente/resumen-chat` (ASI-02) y mapeo de errores | §4 · CA-04 a CA-06 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-05 | Repositorio de `POST /api/v1/asistente/borrador-cotizacion` (ASI-03) y mapeo de errores | §4 · CA-07 a CA-09 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-06 | Repositorio de `GET /api/v1/asistente/rango-precio` (ASI-04) y mapeo de errores | §4 · CA-10 a CA-13 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-07 | Repositorio de `PUT /api/v1/asistente/bitacora/{solicitudId}` (ASI-05) y mapeo de errores | §4 · CA-14 a CA-19 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-08 | Repositorio de `GET /api/v1/asistente/bitacora/{solicitudId}` (ASI-06) y mapeo de errores | §4 · CA-14 a CA-19 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-09 | Pantalla «Asistente Knock (No sé cuál)»: estados, textos es/en, 48 dp y semántica | §7 · CA-20 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`) |
| T-10 | Pantalla «Mensajes del técnico (Resumir la conversación)»: estados, textos es/en, 48 dp y semántica | §7 · CA-21 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`) |
| T-11 | Pantalla «Chat del técnico (Armar cotización con IA)»: estados, textos es/en, 48 dp y semántica | §7 · CA-22 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`) |
| T-12 | Pantalla «Cotizar»: estados, textos es/en, 48 dp y semántica | §7 · CA-23 | T-02 y su repositorio | otras pantallas | hecha: «Cotizar» abre «Rango de precio» (`RangoReal`) con el oficio y el tipo de precio elegido; pruebas `CA_042_23` en `asistente_navegacion_test.dart` |
| T-13 | Pantalla «Chat del técnico (Guardar en bitácora)»: estados, textos es/en, 48 dp y semántica | §7 · CA-24 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`) |
| T-14 | Pantalla «Iniciar trabajo»: estados, textos es/en, 48 dp y semántica | §7 · CA-25 | T-02 y su repositorio | otras pantallas | hecha: «Iniciar trabajo» abre la bitácora (`BitacoraReal`) con el `solicitudId` del resumen de Trabajo; pruebas `CA_042_25` en `asistente_navegacion_test.dart` |
| T-15 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-08, CA-11, CA-13, CA-15, CA-18, CA-26 a CA-28 | T-02 | — | hecha (pruebas nombradas: `asistente_test.dart`, `asistente_criterios_test.dart`, `sesion_vencida_por_ruta_test.dart`) |
| T-16 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | hecha en local (2026-11-30): `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 042`, `codemap.py --check` y `Memoria.md`; falta el CI |
| T-17 | Enmienda 2026-12-01 (KNOCK-288): «Reportar respuesta» en la respuesta del asistente, el resumen, el borrador, el rango, la bitácora y la sugerencia de oficio, con `referencia` `respuesta_asistente` y sin `reportadoId` (IA-R1 e IA-R2) | §7 · IA-R1, IA-R2 · CA-E01, CA-E02 | T-02 | — | hecha (`reportar_respuesta_real_test.dart`, `asistente_test.dart`, `sugerir_oficio_real_test.dart`) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
