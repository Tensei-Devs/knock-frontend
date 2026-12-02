# Tareas 036 — Técnico: perfil, horarios, disponibilidad, mapa y explorar (pantallas)

> **Estado:** en curso desde el 2026-11-25. Parte 1, Explorar (KNOCK-90): en revisión. Parte 2, perfil público y horarios (KNOCK-57): horarios y edición del perfil propio conectados (C3, 27 nov); faltan oficios y textos en el ARB; la foto entra con KNOCK-302 (2026-11-30). El backend 046 ya está en `sprint-05`.
> **Responsable sugerido por omisión:** Erick Trejo Reséndiz.

| Tarea | Qué se hace | Cubre | Depende de | Paralelo con | Estado |
|---|---|---|---|---|---|
| T-00 | Prerrequisitos que hoy no existen y no son parte de esta spec: Almacén de búsqueda de la spec 027 y elegibilidad de la 028 (hoy no implementados); `disponibleHasta` (HU-019): hoy solo existe en las semillas | §10 | — | T-01 | no aplica por ahora: el Tech Lead regenera el cliente al final; se usan llamadas a mano con `enviarJson` (spec 026, D-01) |
| T-01 | Vendorizar las rutas de backend 046 y regenerar el cliente Dart | §4 | Backend 046 publicado en OpenAPI | T-02 | parcial: dominio de Explorar en `features/explorar/domain/explorar.dart`; el del perfil va con la parte 2 |
| T-02 | Dominio: entidades, reglas y errores | §4 · CA-01, CA-04, CA-09, CA-13, CA-17, CA-21, CA-25, CA-30, CA-33, CA-36, CA-38, CA-40, CA-43 | — | T-01 | pendiente |
| T-03 | Repositorio de `POST /api/v1/tecnicos` (TEC-01) y mapeo de errores | §4 · CA-01 a CA-12, CA-17 a CA-42 | T-01, T-02 | otras rutas | pendiente |
| T-04 | Repositorio de `GET /api/v1/tecnicos` (TEC-02) y mapeo de errores | §4 · CA-01 a CA-12, CA-17 a CA-42 | T-01, T-02 | otras rutas | pendiente |
| T-05 | Repositorio de `GET /api/v1/tecnicos/autocompletar` (TEC-03) y mapeo de errores | §4 · CA-09 a CA-12 | T-01, T-02 | otras rutas | pendiente |
| T-06 | Repositorio de `GET /api/v1/mapa/tecnicos` (TEC-04) y mapeo de errores | §4 · CA-13 a CA-16 | T-01, T-02 | otras rutas | pendiente |
| T-07 | Repositorio de `GET /api/v1/tecnicos/{id}` (TEC-05) y mapeo de errores | §4 · CA-17 a CA-29 | T-01, T-02 | otras rutas | pendiente |
| T-08 | Repositorio de `GET /api/v1/tecnicos/{id}/llega-a-mi-colonia` (TEC-06) y mapeo de errores | §4 · CA-21 a CA-24 | T-01, T-02 | otras rutas | pendiente |
| T-09 | Repositorio de `GET /api/v1/tecnicos/{id}/fotos-trabajos` (TEC-07) y mapeo de errores | §4 · CA-25 a CA-29 | T-01, T-02 | otras rutas | pendiente |
| T-10 | Repositorio de `PUT /api/v1/tecnicos/me` (TEC-08) y mapeo de errores | §4 · CA-30 a CA-42 | T-01, T-02 | otras rutas | hecha contra el contrato (KNOCK-57, C3): `MiPerfilRepositoryApi.guardar` envía solo lo cambiado; 401, 404 y 422 (`trade_invalid` aparte) llegan como `Failure`. Pruebas: `test/features/tecnico/mi_perfil_test.dart`. Sin probar contra el backend desplegado |
| T-11 | Repositorio de `PUT /api/v1/tecnicos/me/disponibilidad` (TEC-09) y mapeo de errores | §4 · CA-33 a CA-35 | T-01, T-02 | otras rutas | pendiente |
| T-12 | Repositorio de `GET /api/v1/tecnicos/me/horarios` (TEC-10) y mapeo de errores | §4 · CA-36 a CA-39 | T-01, T-02 | otras rutas | pendiente |
| T-13 | Repositorio de `PUT /api/v1/tecnicos/me/horarios` (TEC-11) y mapeo de errores | §4 · CA-36 a CA-39 | T-01, T-02 | otras rutas | pendiente |
| T-14 | Repositorio de `GET /api/v1/tecnicos/me/reputacion` (TEC-13) y mapeo de errores | §4 · CA-40 a CA-42 | T-01, T-02 | otras rutas | pendiente |
| T-15 | Repositorio de `GET /api/v1/explorar` (TEC-14) y mapeo de errores | §4 · CA-43 a CA-45 | T-01, T-02 | otras rutas | hecha contra el contrato (#104; CI en verde): `ExplorarRepositoryApi` (filtro `todo`, `auto`, `agua` o `luz`; 401 y 422; el token va solo si hay sesión). Sin probar contra el backend desplegado |
| T-16 | Pantalla «Registrarse como técnico»: estados, textos es/en, 48 dp y semántica | §7 · CA-46 | T-02 y su repositorio | otras pantallas | parcial (KNOCK-57): los oficios muestran cargando, vacío y falla con reintento, y sin conexión el mismo botón vuelve a enviar (CA-46). Textos de la maqueta; los nuevos en ARB |
| T-17 | Pantalla «Inicio (lista)»: estados, textos es/en, 48 dp y semántica | §7 · CA-47 | T-02 y su repositorio | otras pantallas | en revisión (KNOCK-90): cargando, vacío, falla, sin conexión y copia con fecha (CA-04 a CA-08 y CA-47) |
| T-18 | Pantalla «Buscar»: estados, textos es/en, 48 dp y semántica | §7 · CA-48 | T-02 y su repositorio | otras pantallas | en revisión (KNOCK-90): vacío con «Reintentar» (CA-48) |
| T-19 | Pantalla «Explorar»: estados, textos es/en, 48 dp y semántica | §7 · CA-49, CA-53 | T-02 y su repositorio | otras pantallas | en revisión: la pestaña Explorar de la maqueta muestra los bloques reales (`explorar_real.dart`) con carga, vacío, error con Reintentar y copia sin conexión; textos de la maqueta, sin ARB (spec 045) |
| T-20 | Pantalla «Inicio (barra de búsqueda)»: estados, textos es/en, 48 dp y semántica | §7 · CA-50 | T-02 y su repositorio | otras pantallas | parcial (KNOCK-90): sugerencias con cargando, vacío, falla y sin conexión (CA-10 y CA-50). CA-12 (copia sin conexión) sin hacer: choca con la spec 021, R-05 |
| T-21 | Pantalla «Inicio (mapa)»: estados, textos es/en, 48 dp y semántica | §7 · CA-51 | T-02 y su repositorio | otras pantallas | en revisión (KNOCK-90): 422 y copia sin conexión en memoria (CA-15 y CA-16) |
| T-22 | Pantalla «Perfil del técnico»: estados, textos es/en, 48 dp y semántica | §7 · CA-52 | T-02 y su repositorio | otras pantallas | en revisión (KNOCK-90): sin servicios o sin fotos hay «Reintentar» (CA-23, CA-24, CA-27, CA-29 y CA-52) |
| T-23 | Pantalla «Explorar (Trabajos reales)»: estados, textos es/en, 48 dp y semántica | §7 · CA-53 | T-02 y su repositorio | otras pantallas | parcial: el bloque «Trabajos reales» de Explorar sale de `/explorar`; la pantalla propia con TEC-07 sigue pendiente |
| T-24 | Pantalla «Mi perfil público»: estados, textos es/en, 48 dp y semántica | §7 · CA-54 | T-02 y su repositorio | otras pantallas | parcial (KNOCK-57): perfil propio, horarios y oficios conectados. Foto (KNOCK-302, 2026-11-30): «Subir foto» la sube como `perfil` (backend 032), toma la `url` de la confirmación y la guarda con un `PUT tecnicos/me` de solo `fotoUrl`; tras el interruptor `SUBIDA_DE_FOTOS`; se ve en el perfil público. Falta: textos en el ARB y la prueba de 48 dp |
| T-25 | Pantalla «Mi negocio»: estados, textos es/en, 48 dp y semántica | §7 · CA-55 | T-02 y su repositorio | otras pantallas | pendiente |
| T-26 | Pantalla «Trabajo»: estados, textos es/en, 48 dp y semántica | §7 · CA-53, CA-56 | T-02 y su repositorio | otras pantallas | en revisión (KNOCK-57): cargando, falla, sin conexión y sin visitas con «Reintentar» (CA-56) |
| T-27 | Pantalla «Mi reputación»: estados, textos es/en, 48 dp y semántica | §7 · CA-57 | T-02 y su repositorio | otras pantallas | pendiente |
| T-28 | Registros sin datos personales y borrado local al cerrar sesión | §5, §6 · CA-02, CA-05, CA-08, CA-10, CA-12, CA-14, CA-16, CA-18, CA-20, CA-22, CA-24, CA-26, CA-29, CA-31, CA-34, CA-37, CA-39, CA-41 a CA-42, CA-44 a CA-45, CA-58 a CA-60 | T-02 | — | parcial: la copia de Explorar vive en memoria y se borra al abrir o cerrar sesión; no se registra nada |
| T-30 | Enmienda 2026-11-27 (perfil propio): `GET /api/v1/tecnicos/me` (TEC-15), edición precargada y solo cambios | Enmienda · CA-G01, CA-G02 | Backend 046 TEC-15 | T-24 | hecha contra el contrato (KNOCK-57, C3): `MiPerfilRepositoryApi.leer`, `cambiosDelPerfil` y `erroresDeEdicion` en `features/tecnico/domain/mi_perfil.dart`. Nada se guarda en disco ni en caché |
| T-29 | Gates: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace`, `codemap.py` y `Memoria.md` | §11 | todas | — | pendiente |
| T-31 | Enmienda 2026-12-01 (KNOCK-288): «Dejar de ser técnico» en Mi negocio (`DELETE /tecnicos/me`) con confirmación `ELIMINAR`; tras el 204 la app queda como cliente sin cerrar sesión y borra la caché del perfil de técnico; el 409 se explica (PRO-A1 y PRO-A2) | Enmienda · PRO-A1, PRO-A2 · CA-E01, CA-E02 | T-30 | — | hecha (`dejar_de_ser_tecnico_real_test.dart`, `CA_036_E01` y `CA_036_E02`); repositorio escrito a mano (ADR-007) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
