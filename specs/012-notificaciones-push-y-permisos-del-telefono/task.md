# Tareas 012 — Notificaciones push y permisos del teléfono

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Integrar el servicio de notificaciones y el registro del identificador | R-01 · CA-01, CA-02 | parcial: las pruebas CA_012_01 y CA_012_02 corren contra `RegistroDispositivosSimulado`; sin `firebase_messaging` ni llamada a `/dispositivos` |
| T-02 | Implementar la navegación desde una notificación | R-02 · CA-03 | hecha (pruebas nombradas: `navegacion_notificaciones_test.dart`) |
| T-03 | Implementar las reglas de contenido y el modo chat en vivo | R-03, R-04 · CA-05 | parcial (contenido: `contenido_notificacion_test.dart`, CA_012_05; el modo chat en vivo no se verificó) |
| T-04 | Implementar las preferencias de avisos | R-05 | parcial (`app/lib/core/preferencias/almacen_avisos.dart` y `seccion_avisos_test.dart`; sin criterio propio) |
| T-05 | Implementar la solicitud de permisos con aviso previo y alternativas | R-06, R-07, R-08 · CA-04 | parcial (`gestor_permisos.dart` y CA_012_04 en `selector_de_zona_test.dart`; sin `POST_NOTIFICATIONS`) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
