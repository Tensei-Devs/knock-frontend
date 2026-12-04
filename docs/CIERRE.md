# Cierre: tareas, criterios y evidencias del front

Para cerrar las tarjetas sin volver a investigar. «En vivo» significa contra el backend desplegado con las cuentas de números de prueba; los pasos son los de `app/integration_test/recorrido_real_test.dart`.

| Tarjeta | Tarea | Criterios | Integrado en | Evidencia en pruebas | En vivo |
|---|---|---|---|---|---|
| HU-039 (KNOCK-92) | El cliente ve las fotos y autoriza publicarlas en el perfil y en Explorar; puede retirarlas | CA1 y CA3; en CA3 autoriza el cliente (specs 046 y 050 del backend) | #303; backend #542 | `permiso_fotos_real_test.dart`, `explorar_real_test.dart` | Pasos 16 y `17b` |
| HU-014 (KNOCK-90) | Fotos de trabajos reales en Explorar, con título, técnico y calificación | CA3 y CA5 | #303 | `explorar_real_test.dart` (CA_036_53) | Paso `17b` |
| HU-038 (KNOCK-85) | Llegada con código; tras tres errores, bloqueo, aviso al cliente y reporte | CA1 a CA3 | backend #545; #303 y #304 | `bandeja_avisos_nuevos_test.dart`, `catalogo_avisos_test.dart` | Pasos 15 y `23b` |
| KNOCK-288 | Avisos de la bandeja abren su destino según `destino.pantalla`; «No fui yo» vuelve a ofrecerse | spec 034 CA-E01, CA-E03 y CA-E04; spec 029 CA-E02 | #304 | `bandeja_avisos_nuevos_test.dart`, `bandeja_opinion_nueva_test.dart`, `avisos_reales_test.dart` | Paso 23 |
| KNOCK-288 | Chat en vivo solo por WebSocket (dos réplicas de mensajería) | spec 026 | #303 | `app/test/features/mensajes/` | Pasos 10 y 14 |
| KNOCK-288 | Paridad con la maqueta: Trabajo, perfil del técnico, cotizaciones, mensajes, mapa, animaciones y aviso con la app abierta | CA_020_12, CA-024-17, R-05 | #303 | `app/test/features/maqueta/` | Recorrido de punta a punta |

## No cubierto

| Tarjeta | Qué falta |
|---|---|
| HU-041 (KNOCK-122) | CA1 no se cumple completo: se registra y se avisa al técnico (spec 064, D-01), sin reporte de gravedad media ni elección de otra cotización. No cerrar como terminada. |
