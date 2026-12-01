# Tareas 010 — Caché y trabajo sin conexión

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Definir la interfaz de caché y su implementación | R-01, R-03 | hecha (`app/lib/core/cache/almacen_cache.dart` y `revalidador_etag.dart`) |
| T-02 | Implementar la revalidación con `ETag` | R-02 · CA-01 | hecha (pruebas nombradas: `oficios_repository_api_test.dart`, `revalidador_etag_test.dart`) |
| T-03 | Excluir de la caché las listas personales | R-04 | pendiente (sin evidencia verificada) |
| T-04 | Implementar el borrado completo al cerrar sesión | R-05 · CA-03 | hecha (pruebas nombradas: `revalidador_etag_test.dart`) |
| T-05 | Implementar los borradores | R-06 | hecha (`app/lib/core/preferencias/almacen_borrador_solicitud.dart`, borrador de la spec 015) |
| T-06 | Implementar la base local y la cola de envío con identificador único | R-07, R-08 · CA-02, CA-04 | pendiente (CA_010_02 y CA_010_04 sin prueba nombrada) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
