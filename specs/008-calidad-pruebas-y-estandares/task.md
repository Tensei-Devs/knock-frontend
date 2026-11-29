# Tareas 008 — Calidad, pruebas y estándares

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Configurar los lints de Dart | R-01 · CA-01 | hecha (pruebas nombradas: `lints_estrictos_test.dart`) |
| T-02 | Configurar ESLint y Prettier | R-01 · CA-01 | hecha (`panel/eslint.config.js` y `panel/.prettierrc`) |
| T-03 | Definir el esquema de nombres de pruebas con el ID del criterio | R-03 | hecha (las pruebas de la app llevan el identificador `CA_NNN_NN`) |
| T-04 | Configurar la cobertura y su umbral | R-04 · CA-03 | hecha (pruebas nombradas: `cobertura_test.dart`) |
| T-05 | Agregar las pruebas de los cuatro estados y de accesibilidad | R-05, R-06 · CA-02 | hecha (pruebas nombradas: `accesibilidad_test.dart`) |
| T-06 | Documentar la definición de terminado y el registro de dependencias | R-02, R-07 | parcial (`CONTRIBUTING.md` §4 define lo terminado; el registro de dependencias no se verificó) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
