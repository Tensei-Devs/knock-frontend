# Tareas 009 — Seguridad y configuración del cliente

> **Estado:** en curso; estados de las tareas verificados el 2026-11-29 contra las pruebas con identificador de criterio (`CA_NNN_NN`) de `origin/sprint-05`, sin ejecutar Flutter. «hecha» = todos los criterios de la tarea tienen prueba nombrada; «parcial» = solo algunos o la prueba corre contra un doble; lo demás sigue pendiente. Las tareas «Prerrequisitos» y «Gates» no se verificaron aquí.

| Tarea | Qué se hace | Cubre | Estado |
|---|---|---|---|
| T-01 | Configurar la lectura de claves desde archivos locales y variables | R-01 · CA-01 | hecha (pruebas nombradas: `seguridad_cliente_test.dart`) |
| T-02 | Configurar el almacenamiento seguro de la sesión y su borrado | R-02 · CA-02 | hecha (pruebas nombradas: `sesion_segura_test.dart`) |
| T-03 | Configurar HTTPS estricto y la política de contenido del panel | R-03, R-06 | parcial (`panel/Caddyfile` trae `Content-Security-Policy` y el manifiesto Android fija `usesCleartextTraffic="false"`; sin prueba nombrada) |
| T-04 | Escribir las pruebas de permisos negados y de seguridad negativa | R-04, R-05 · CA-03 | hecha (pruebas nombradas: `seguridad_cliente_test.dart`) |
| T-05 | Generar y guardar el identificador de dispositivo y enviarlo al iniciar sesión | R-07 · CA-04 | hecha (pruebas nombradas: `sesion_segura_test.dart`) |
| T-06 | Mostrar el aviso de privacidad antes del primer inicio de sesión y enviar `aceptaAviso` | R-08 · CA-05 | hecha (pruebas nombradas: `sesion_segura_test.dart`) |
| T-07 | Manejar la respuesta 429 con `Retry-After` en el cliente de la API | R-09 · CA-06 | hecha (pruebas nombradas: `espera_por_limite_test.dart`) |

## Definición de terminado
- Los criterios de aceptación de `spec.md` están cubiertos por pruebas en verde.
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día.
