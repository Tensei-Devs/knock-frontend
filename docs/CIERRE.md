# Cierre: tareas, criterios y evidencias del front

Para cerrar las tarjetas sin volver a investigar. «En vivo» significa contra el backend desplegado con las cuentas de números de prueba; los pasos son los de `app/integration_test/recorrido_real_test.dart`.

| Tarjeta | Tarea | Criterios | Integrado en | Evidencia en pruebas | En vivo |
|---|---|---|---|---|---|
| HU-039 (KNOCK-92) | El cliente ve las fotos y autoriza publicarlas en el perfil y en Explorar; puede retirarlas | CA1 y CA3; en CA3 autoriza el cliente (specs 046 y 050 del backend) | #303; backend #542 | `permiso_fotos_real_test.dart`, `explorar_real_test.dart` | Pasos 16 y `17b`: pasan en tablet (4-dic) |
| HU-014 (KNOCK-90) | Fotos de trabajos reales en Explorar, con título, técnico y calificación | CA3 y CA5 | #303 | `explorar_real_test.dart` (CA_036_53) | Paso `17b`: pasa en tablet (4-dic) |
| HU-038 (KNOCK-85) | Llegada con código; tras tres errores, bloqueo, aviso al cliente y reporte | CA1 a CA3 | backend #545; #303, #304 y #305 | `bandeja_avisos_nuevos_test.dart`, `catalogo_avisos_test.dart` | Pasos 15 y `23b`: pasan en tablet (4-dic) |
| KNOCK-288 | Avisos de la bandeja abren su destino según `destino.pantalla`; «No fui yo» vuelve a ofrecerse | spec 034 CA-E01, CA-E03 y CA-E04; spec 029 CA-E02 | #304 y #305 | `bandeja_avisos_nuevos_test.dart`, `bandeja_opinion_nueva_test.dart`, `avisos_reales_test.dart`, `bandeja_avisos_navegacion_test.dart` | Paso 23: pasa en tablet (4-dic) |
| KNOCK-288 | Chat en vivo solo por WebSocket (dos réplicas de mensajería) | spec 026 | #303 | `app/test/features/mensajes/` | Pasos 10 y 14: pasan en tablet (4-dic), y con dos réplicas de Mensajería (4-dic) |
| KNOCK-288 | Paridad con la maqueta: Trabajo, perfil del técnico, cotizaciones, mensajes, mapa, animaciones y aviso con la app abierta | CA_020_12, CA-024-17, R-05 | #303 | `app/test/features/maqueta/` | Recorrido de punta a punta |

Evidencia del recorrido: tablet Samsung SM-X110 (Android 16), 4-dic, app `e9fec0f6`, backend `d5a34680`: 32 pasos bien y 1 fallo (24); el 24 pasó aparte tras limpiar las citas de prueba acumuladas.

## No cubierto

| Tarjeta | Qué falta |
|---|---|
| HU-041 (KNOCK-122) | CA1 no se cumple completo: se registra y se avisa al técnico (spec 064, D-01), sin reporte de gravedad media ni elección de otra cotización. No cerrar como terminada. |
| HU-038 (KNOCK-85) | Una visita bloqueada no se desbloquea desde la API (spec 022, riesgo anotado): queda «confirmada» hasta que alguna parte la cancela y mientras tanto el técnico no puede dejar de serlo. |
