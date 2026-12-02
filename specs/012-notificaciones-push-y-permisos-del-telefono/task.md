# Tareas 012 — Notificaciones push y permisos del teléfono

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Integrar el servicio de notificaciones y el registro del identificador | R-01 · CA-01, CA-02 | hecha (pruebas nombradas CA_012_01, CA_012_02, CA_012_B01 y CA_012_B02; `firebase_messaging` y `/dispositivos` tras `NOTIFICACIONES_PUSH`, apagado; CA-E01 sin prueba con su identificador; sin probar en teléfono ni contra el backend desplegado) |
| T-02 | Implementar la navegación desde una notificación | R-02 · CA-03 | hecha (pruebas nombradas: `navegacion_notificaciones_test.dart`) |
| T-03 | Implementar las reglas de contenido y el modo chat en vivo | R-03, R-04 · CA-05 | parcial (contenido: `contenido_notificacion_test.dart`, CA_012_05; el modo chat en vivo no se verificó) |
| T-04 | Implementar las preferencias de avisos | R-05 | parcial (`app/lib/core/preferencias/almacen_avisos.dart` y `seccion_avisos_test.dart`; sin criterio propio) |
| T-05 | Implementar la solicitud de permisos con aviso previo y alternativas | R-06, R-07, R-08 · CA-04 | hecha (`gestor_permisos.dart`, `permiso_notificaciones.dart` y CA_012_04 en `selector_de_zona_test.dart`; `POST_NOTIFICATIONS` en el manifiesto y en `CA_028_09`; sin probar en teléfono) |
| T-06 | Enmienda 2026-12-01 (KNOCK-288): suscribir y desuscribir los temas `promociones`, `encuestas` y `recomendaciones` de FCM según `GET /me/consentimientos`, con prefijo `KNOCK_TEMAS_PREFIJO`, reconciliando al abrir la app, al iniciar o cerrar sesión, al cambiar el permiso y tras cada `PUT` (TEM-01 a TEM-03; TEM-04 es de la landing) | TEM-01, TEM-02, TEM-03 · CA-E01, CA-E02, CA-E03 | hecha (`temas_por_consentimiento_test.dart`, `CA_012_E01`, `CA_012_E02` y `CA_012_E03`; `servicio_notificaciones_fcm_test.dart`) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
