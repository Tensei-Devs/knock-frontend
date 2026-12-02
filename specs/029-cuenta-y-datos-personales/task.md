# Tareas 029 — Cuenta y datos personales: cambio de número, recuperación de acceso, exportación, consentimientos y eliminación (pantallas)

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Rutas internas con el token de la spec 037: sus claves `avisos-key-*` y el secreto nuevo `interno-key-identity` (Identidad firma, Mercado verifica) en Key Vault y Terraform (hoy no implementados ni creados); Contenedor privado `exportaciones` en la cuenta de almacenamiento privada de la spec 025 (hoy no existe en Terraform); Ejecutor de tareas y bandeja de salida de la spec 054 (hoy no implementados); Cola del panel de la spec 053 y panel de la spec 033 (hoy no implementados) | §10 | — | T-01 | pendiente |
| T-01 | Vendorizar las rutas de backend 039 y regenerar el cliente Dart | §4 | Backend 039 publicado en OpenAPI | T-02 | parcial: las rutas ya están en `contracts/openapi.v1.json`; el cliente Dart no se regenera (ADR-007, vence 2026-12-15) |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-07, CA-10, CA-13, CA-15, CA-17, CA-19, CA-22 | — | T-01 | parcial (con prueba nombrada: CA-01, CA-07, CA-10, CA-13, CA-15, CA-17, CA-19; CA-04 y CA-22 también con prueba nombrada) |
| T-03 | Repositorio de `POST /api/v1/me/cambio-numero` (USR-03) y mapeo de errores | §4 · CA-01 a CA-06 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-01, CA-03; sin ella: CA-02, CA-05; CA-04 y CA-06 en `numero_real_test.dart`) |
| T-04 | Repositorio de `POST /api/v1/me/cambio-numero/confirmar` (USR-04) y mapeo de errores | §4 · CA-04 a CA-06 | T-01, T-02 | otras rutas | hecha (pruebas nombradas: CA-04 y CA-06 en `numero_real_test.dart`) |
| T-05 | Repositorio de `POST /api/v1/recuperacion-acceso` (USR-05) y mapeo de errores | §4 · CA-07 a CA-09 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-07; CA-08 en `sesion_vencida_por_ruta_test.dart` y CA-09 en `numero_real_test.dart` también) |
| T-06 | Repositorio de `POST /api/v1/me/exportaciones` (USR-06) y mapeo de errores | §4 · CA-10 a CA-12 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-10, CA-12; sin ella: CA-11) |
| T-07 | Repositorio de `GET /api/v1/me/consentimientos` (USR-07) y mapeo de errores | §4 · CA-13 a CA-16 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-13, CA-14, CA-15; sin ella: CA-16) |
| T-08 | Repositorio de `PUT /api/v1/me/consentimientos` (USR-08) y mapeo de errores | §4 · CA-13 a CA-16 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-13, CA-14, CA-15; sin ella: CA-16) |
| T-09 | Repositorio de `GET /api/v1/me/pendientes` (USR-09) y mapeo de errores | §4 · CA-17 a CA-18 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-17; sin ella: CA-18) |
| T-10 | Repositorio de `POST /api/v1/me/eliminacion` (USR-10) y mapeo de errores | §4 · CA-19 a CA-24 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-19, CA-21, CA-24; sin ella: CA-20, CA-22, CA-23) |
| T-11 | Repositorio de `POST /api/v1/me/eliminacion/cancelar` (USR-11) y mapeo de errores | §4 · CA-22 a CA-24 | T-01, T-02 | otras rutas | parcial (con prueba nombrada: CA-24; CA-22 en `eliminacion_test.dart`; sin ella: CA-23) |
| T-12 | Pantalla «Mis datos»: estados, textos es/en, 48 dp y semántica | §7 · CA-25 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `direcciones_reales_test.dart`) |
| T-13 | Pantalla «Inicio de sesión (¿Ya no tienes ese número?)»: estados, textos es/en, 48 dp y semántica | §7 · CA-26 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `numero_real_test.dart`) |
| T-14 | Pantalla «Privacidad y datos»: estados, textos es/en, 48 dp y semántica | §7 · CA-27 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `privacidad_real_test.dart`) |
| T-15 | Pantalla «Eliminar cuenta (paso 1)»: estados, textos es/en, 48 dp y semántica | §7 · CA-28 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `eliminar_real_test.dart`) |
| T-16 | Pantalla «Eliminar cuenta (paso 2)»: estados, textos es/en, 48 dp y semántica | §7 · CA-29 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `eliminar_real_test.dart`) |
| T-17 | Pantalla «Eliminada»: estados, textos es/en, 48 dp y semántica | §7 · CA-30 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `eliminar_real_test.dart`) |
| T-18 | Pantalla «Mi cuenta»: estados, textos es/en, 48 dp y semántica | §7 · CA-31 | T-02 y su repositorio | otras pantallas | hecha (pruebas nombradas: `eliminar_real_test.dart`) |
| T-19 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-08, CA-11, CA-14, CA-16, CA-18, CA-20, CA-23, CA-32 a CA-34 | T-02 | — | parcial (con prueba nombrada: CA-14, CA-32, CA-33; sin ella: CA-02, CA-05, CA-08, CA-11, CA-16, CA-18, CA-20, CA-23, CA-34) |
| T-20 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |
| T-21 | Enmienda 2026-12-01 (KNOCK-288): quitar el paso «Comparar con mi selfie validada» del cambio de número y de la recuperación en todas las compilaciones, sin texto que diga que se comparó una selfie (SEL-A1) | §7 · SEL-A1 | T-13 | — | hecha (`cambio_de_numero_sin_selfie_test.dart`, `CA_029_E01`); SEL-A2 y SEL-A3 no se tocaron en esta rama |
| T-22 | Enmienda 2026-12-01 (KNOCK-288): aviso `recuperacion_solicitada` en la bandeja y en la carga del push, con «No fui yo» que llama `POST /me/recuperaciones/{id}/rechazo`, confirma y muestra el mensaje del catálogo en 404 o 409 (SEL-A3) | §7 · SEL-A3 · CA-E02 | T-13 | — | hecha en la bandeja (`avisos_reales_test.dart`, `CA_029_E02`) y en el evento de la carga (`catalogo_avisos_test.dart`); el botón «No fui yo» dentro de la notificación del sistema queda pendiente |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
