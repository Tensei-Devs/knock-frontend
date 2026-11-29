# Tareas 002 — Piezas comunes de la app

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Configurar la generación del cliente de la API | R-01 | parcial: `app/packages/knock_api` existe pero el cliente no se regenera; las llamadas van a mano por la excepción ADR-007 (vence 2026-12-15) |
| T-02 | Implementar el componente de sesión | R-02 · CA-01 | hecha (pruebas nombradas: `sesion_test.dart`) |
| T-03 | Implementar el manejo común de errores | R-03 · CA-02 | hecha (pruebas nombradas: `mensaje_failure_test.dart`, `mensajes_failure_test.dart`, `obtener_json_test.dart`) |
| T-04 | Configurar los archivos de traducción (es, en) | R-04 | hecha (`app/lib/l10n/app_es.arb` y `app_en.arb`) |
| T-05 | Definir los tokens del tema claro y oscuro | R-05 · CA-03 | hecha (pruebas nombradas: `tema_oscuro_test.dart`) |
| T-06 | Implementar la caché con revalidación por ETag y su borrado al cerrar sesión | R-06 · CA-04 | hecha (pruebas nombradas: `perfil_flujo_test.dart`, `sesion_test.dart`) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
