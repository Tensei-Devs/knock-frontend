# Tareas 001 — Arquitectura de la app móvil

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Crear el proyecto Flutter y fijar la versión | R-01 | hecha (`app/pubspec.yaml`: `environment` fija las versiones de Dart y Flutter) |
| T-02 | Configurar go_router y la barra de pestañas | R-02, R-04 · CA-03 | hecha (`app/lib/core/router/app_router.dart`; `test/arquitectura/navegacion_test.dart`, CA_001_03) |
| T-03 | Crear las cinco funciones con sus capas vacías | R-02, R-03 | hecha (`test/arquitectura/capas_test.dart`, CA_001_01) |
| T-04 | Implementar el estado de pantalla de cuatro tipos | R-05 | pendiente |
| T-05 | Escribir las pruebas de dependencias entre capas | R-03, R-06 · CA-02 | hecha (`test/arquitectura/capas_test.dart`, CA_001_02) |
| T-06 | Documentar la estructura en `docs/arquitectura-app.md` | R-02 · CA-01 | pendiente (`docs/arquitectura-app.md` no existe) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
