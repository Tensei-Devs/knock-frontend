# Tareas 038 — Solicitudes y cotizaciones: ampliar, archivos, referencia de mercado y cotizaciones del técnico (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Oleadas y tarea `RepartirOleada` de la spec 028 (hoy no implementadas); Bandeja de salida de la spec 054 para el evento `CotizacionElegida` (hoy no implementada) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 048 y regenerar el cliente Dart | §4 | Backend 048 publicado en OpenAPI | T-02 | pendiente: `contracts/openapi.v1.json` no trae `/cotizaciones/referencia-mercado`, `/solicitudes/{}/ampliar`; el cliente no se regenera (ADR-007) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-08 | — | T-01 | parcial (con prueba nombrada: CA-01, CA-04; sin ella: CA-08) |
| T-03 | Repositorio de `POST /api/v1/solicitudes/{id}/ampliar` (SOL-05) y mapeo de errores | §4 · CA-01 a CA-03 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-01, CA-03; sin ella: CA-02) |
| T-04 | Repositorio de `GET /api/v1/cotizaciones/referencia-mercado` (COT-03) y mapeo de errores | §4 · CA-04 a CA-07 | T-01, T-02 | otras rutas | parcial (KNOCK-109, C4): `CotizarRepositoryApi.referenciaDeMercado` con `oficio` (clave de la solicitud) y `tipoTrabajo` (tipo elegido); 401, 403 y 422 como `Failure`; tarjeta en el formulario de `cotizar_real.dart` con los tres orígenes, «Usar este rango» y textos `cotizarReferencia*` en es/en (CA-04 a CA-06, CA-F01, CA-F02). Pruebas: `test/features/trabajo/referencia_mercado_test.dart` y `test/features/maqueta/referencia_mercado_real_test.dart`. Falta CA-07 (copia sin conexión con fecha) |
| T-05 | Repositorio de `GET /api/v1/tecnicos/me/cotizaciones` (COT-05) y mapeo de errores | §4 · CA-08 a CA-11 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-11; sin ella: CA-08, CA-09, CA-10) |
| T-06 | Pantalla «Mensajes (técnico no responde)»: estados, textos es/en, 48 dp y semántica | §7 · CA-12 | T-02 y su repositorio | otras pantallas | pendiente |
| T-07 | Pantalla «Cotizar (Referencia del mercado)»: estados, textos es/en, 48 dp y semántica | §7 · CA-13 | T-02 y su repositorio | otras pantallas | parcial (2026-11-29: «Reintentar» con falla y sin conexión, `CA_038_13`; la carga aún no muestra texto) |
| T-08 | Pantalla «Trabajo (Cotizaciones enviadas)»: estados, textos es/en, 48 dp y semántica | §7 · CA-14 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `cotizar_real_test.dart`) |
| T-09 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-07, CA-09, CA-15 a CA-17 | T-02 | — | parcial (con prueba nombrada: CA-05; sin ella: CA-02, CA-07, CA-09, CA-15, CA-16, CA-17) |
| T-10 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
