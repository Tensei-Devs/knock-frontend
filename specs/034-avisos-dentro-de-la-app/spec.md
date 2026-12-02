# Spec 034 — Avisos dentro de la app y preferencias de avisos (pantallas)

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Origen:** `Documentacion/00_Profesores/Desarrollo_Movil/Entregables/Knock_Endpoints_CRUD.xlsx` (revisión 2026-11-02): endpoints AVI-01, AVI-02, AVI-03, AVI-04, PRE-01.
> **Claves de trabajo:** KNOCK-266 (tarea paraguas de las specs de los endpoints del Excel) · **Sprint:** por definir · **Prioridad:** por definir
> **Otra parte en:** knock-backend (spec 044). **Skills:** `flutter-clean-architecture`, `api-client-contract`, `testing-strategy-frontend`, `security-core`
> **Contrato:** `contracts/openapi.v1.json` todavía **no** incluye estas rutas; las fija backend 044 y se vendoriza antes de implementar (spec 006).

## 1. Objetivo
Definir las pantallas, los estados y el consumo del contrato de backend 044 en la app móvil: Como persona, quiero ver mis avisos dentro de la app y marcarlos como leídos, para enterarme de mis solicitudes sin depender solo del teléfono.

## 2. Historia y casos de prueba
**Historia:** Como persona, quiero ver mis avisos dentro de la app y marcarlos como leídos, para enterarme de mis solicitudes sin depender solo del teléfono.

- **CA-01:** Dada una respuesta correcta de `GET /api/v1/avisos`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-02:** Dada una respuesta 401 de `GET /api/v1/avisos`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-03:** Dado un listado de `/api/v1/avisos`, cuando la persona llega al final, entonces pide la página siguiente con el cursor y no repite elementos. · Verificación: prueba de widget con repositorio falso.
- **CA-04:** Dada una respuesta correcta de `GET /api/v1/avisos/no-leidos/contador`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-05:** Dada una respuesta 401 de `GET /api/v1/avisos/no-leidos/contador`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-06:** Dada una respuesta correcta de `POST /api/v1/avisos/{id}/leido`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-07:** Dada una respuesta 401 de `POST /api/v1/avisos/{id}/leido`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-08:** Dadas las respuestas 403, 404 `notice_not_found` de `POST /api/v1/avisos/{id}/leido`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-09:** Dada una respuesta correcta de `POST /api/v1/avisos/leidos`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-10:** Dada una respuesta 401 de `POST /api/v1/avisos/leidos`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-11:** Dada una respuesta correcta de `GET /api/v1/me/preferencias-avisos`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-12:** Dada una respuesta 401 de `GET /api/v1/me/preferencias-avisos`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-13:** Dada la pantalla «Avisos», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-14:** Dada la pantalla «Mi cuenta», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-15:** Dada la pantalla «Inicio», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-16:** Dada la pantalla «Configuración», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-17:** Dada la pantalla «Qué avisos recibir», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-18:** Dados el español y el inglés, cuando se muestran las pantallas de esta spec, entonces todos los textos salen del ARB del idioma activo, sin texto fijo en el código. · Verificación: prueba de widget por idioma.
- **CA-19:** Dadas las pantallas de esta spec, cuando se miden, entonces los controles tienen al menos 48 dp, descripción semántica y funcionan con texto al 200 %. · Verificación: guía de accesibilidad de Flutter.
- **CA-20:** Dada cualquier operación, cuando se inspeccionan los registros de la app, entonces no aparecen datos personales de la persona. · Verificación: prueba unitaria del registro.

## 3. Alcance / No-alcance

**Dentro (este repositorio, capa Mobile)**
- Pantalla «Avisos» (endpoints AVI-01, AVI-03, AVI-04).
- Pantalla «Mi cuenta» (endpoints AVI-02).
- Pantalla «Inicio» (endpoints AVI-02).
- Pantalla «Configuración» (endpoints PRE-01).
- Pantalla «Qué avisos recibir» (endpoints PRE-01).
- Repositorio, estado y mapeo de errores de cada ruta, con textos en español e inglés.

**Fuera**
- El servidor: lo define backend 044.
- Notificaciones push y permisos del teléfono (spec 012) y el cliente generado (spec 006).
- Cambios de diseño fuera de la maqueta (spec 014).

## 4. Contrato API y eventos
La app **consume**; el contrato lo fija backend 044 y se vendoriza en `contracts/openapi.v1.json` para regenerar el cliente Dart (spec 006).

| Método y ruta | Uso en la app | Cuerpo / parámetros | Respuesta | Errores que la app distingue |
|---|---|---|---|---|
| `GET /api/v1/avisos` | Lista los avisos de la persona | Query: cursor, limite, leido, comoRol | 200 | 200; 401 |
| `GET /api/v1/avisos/no-leidos/contador` | Cantidad de avisos sin leer, para el puntito de la campana | Ninguno | 200 | 200; 401 |
| `POST /api/v1/avisos/{id}/leido` | Marca un aviso como leído | Ruta: id | 204 | 204; 401; 403; 404 |
| `POST /api/v1/avisos/leidos` | Marca todos como leídos | Ninguno | 204 | 204; 401 |
| `GET /api/v1/me/preferencias-avisos` | Devuelve las preferencias | Ninguno | 200 | 200; 401 |

## 5. Modelo de datos local
No se guarda nada en el teléfono salvo lo marcado como «caché» en §4: la última copia de lo que el Excel declara cacheable, en el almacén de la app, sin direcciones exactas, teléfonos ni coordenadas, y se borra al cerrar la sesión.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso que lo prueba |
|---|---|---|
| Datos de otra persona en pantalla | La app pide solo lo suyo y trata 403 y 404 como «no disponible» | CA-08 |
| Sesión vencida con datos visibles | 401 cierra la sesión y borra la copia local | CA-02, CA-05, CA-07, CA-10, CA-12 |
| Datos personales en registros | El registro no incluye teléfono, dirección ni textos escritos | CA-20 |
| Texto fijo o inaccesible | Textos en ARB; 48 dp y semántica | CA-18 a CA-19 |

## 7. Pantallas, textos y accesibilidad
| Pantalla | Estados | Endpoints | Textos nuevos (ARB) |
|---|---|---|---|
| Avisos | carga, con datos, vacío, error, sin conexión | AVI-01, AVI-03, AVI-04 | claves `avisos*` en `app_es.arb` y `app_en.arb` |
| Mi cuenta | carga, con datos, vacío, error, sin conexión | AVI-02 | claves `avisos*` en `app_es.arb` y `app_en.arb` |
| Inicio | carga, con datos, vacío, error, sin conexión | AVI-02 | claves `avisos*` en `app_es.arb` y `app_en.arb` |
| Configuración | carga, con datos, vacío, error, sin conexión | PRE-01 | claves `avisos*` en `app_es.arb` y `app_en.arb` |
| Qué avisos recibir | carga, con datos, vacío, error, sin conexión | PRE-01 | claves `avisos*` en `app_es.arb` y `app_en.arb` |

**Mensajes por código:** cada código distinguido en §4 usa el texto del catálogo de errores de la spec 015 (`errorSinConexion`, `errorServicio`, `errorSesion`, `errorDemasiadosIntentos`, `errorNoEncontrado`) y agrega los propios de esta spec en ambos idiomas.

## 8. Pruebas, gates y límites
| Tipo | ¿Aplica? | Motivo / herramienta |
|---|---|---|
| Unitarias (UM) | Sí | Dominio, mapeo de respuestas y errores, borrado local |
| Widget (W) | Sí | Cada pantalla y estado, idiomas, accesibilidad |
| Aceptación (ACC) | Sí | CA-01 a CA-20 |
| Contrato (CON) | Sí | Cliente generado contra `contracts/openapi.v1.json` (spec 006) |
| Integración / E2E | No aplica | Se cubre con el humo manual en teléfono al integrar con el backend |

Puertas de CI: `flutter analyze` sin advertencias, `dart format`, `flutter test`, `sdd_lint --trace 034`, mapa de arquitectura y análisis de dependencias.

## 9. Arquitectura y componentes
- `features/avisos/` con `domain/` (entidades y reglas), `data/` (repositorio sobre el cliente generado y su versión simulada) y `presentation/` (pantallas y estado con Riverpod).
- Rutas con go_router bajo la sección que corresponda; sin cambios en `contracts/` salvo la vendorización.

## 10. Dependencias con otras specs
- Backend 044 (contrato) y las specs 006, 009, 010, 014 y 026 de este repositorio.
- Backend 026.
- Backend 037.
**Prerrequisitos que hoy no existen (trabajo pendiente, no capacidades implementadas):**
- Despachador de avisos de la spec 037, único que crea avisos (hoy no implementado)

## 11. Definición de terminado
- Los criterios de aceptación están cubiertos por pruebas en verde y `sdd_lint --trace 034` sin faltantes.
- CI en verde, un par revisó el cambio y `Memoria.md` al día.
- Humo manual en teléfono con el backend desplegado.

## 12. Decisiones tomadas sin consulta
- **D-01:** Mientras el backend no publique el contrato se usa un repositorio simulado con las mismas reglas.
- **D-02:** Una pantalla por cada nombre de «Pantallas que lo usan» del Excel; los nombres exactos se afinan con la maqueta.
- **D-03:** La campana muestra el contador y abre la lista; tocar un aviso lo marca como leído y abre su destino.
- **D-04:** Las correcciones de la revisión del 2026-11-13 están en la §14 de la spec de backend 044 y se reflejan en esta spec.

## 13. Riesgos y dudas abiertas
- Sin dudas abiertas: todas las decisiones de esta spec quedaron resueltas en el cierre del 2026-11-13.

## Nota de enmienda (2026-11-26, tipo sistema y avisos sin rol)

- **Estado de esta enmienda:** FIRMADA (2026-11-26) en la línea «Enmienda 2026-11-26» de la sección Aprobación. La aprobación original se conserva.
- El tipo `sistema` no se puede apagar, igual que `seguridad`: las preferencias lo muestran activo y deshabilitado.
- `comoRol` puede venir nulo (aviso común). La app muestra los avisos comunes tanto en la vista de cliente como en la de técnico.
- Depende de que el backend 044 con esta regla esté fusionado y en el contrato.

## Nota de enmienda (2026-11-30, estados del contador)

- **Estado de esta enmienda:** propuesta; vale desde que se firma la línea «Enmienda 2026-11-30 (estados del contador)» de la sección Aprobación. Mientras no esté firmada es solo una propuesta; la aprobación original y las enmiendas firmadas se conservan.
- **Motivo:** CA-14, CA-15 y CA-16 piden que «Mi cuenta», «Inicio» y «Configuración» muestren carga, vacío, falla y sin conexión con texto y «Reintentar», pero esas pantallas solo alojan el contador de la campana; sin datos o con falla el contador no muestra nada y no hay contenido que reintentar; los cuatro estados los cubre CA-13 en «Avisos».
- **E-01:** CA-14, CA-15 y CA-16 se reemplazan por un criterio por pantalla con este texto: «Dado que «<pantalla>» no carga los avisos, cuando el contador no tiene datos, está cargando o falla, entonces no muestra número ni mensaje de error y la pantalla sigue usable sin él. · Verificación: prueba de widget por estado del contador.»
- **E-02:** el reintento y el texto de cada estado se mantienen solo en «Avisos» (CA-13).
- **Efecto:** no cambia código ni contrato.

## Nota de enmienda (2026-12-01, opinión nueva)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (opinión nueva)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-01 (B5); el backend agrega el aviso `opinion_nueva` (spec 051 del backend, enmienda del mismo día).
- **AVI-A1:** la bandeja muestra el tipo `opinion_nueva` con el texto que manda el servidor y el icono de opiniones. Al tocarlo, el técnico abre su reputación («Reputación» en Trabajo). La notificación push del mismo tipo lleva al mismo lugar.
- **AVI-A2:** la preferencia de la categoría `visitas` también rige este aviso; no se agrega ningún interruptor nuevo.
- **CA-E01:** Dado un aviso `opinion_nueva`, cuando el técnico lo toca en la bandeja o en la notificación, entonces se abre su reputación y el aviso queda leído.
- **CA-E02:** Dado un tipo de aviso desconocido, cuando llega, entonces se muestra con su texto y sin destino, como hoy.
- **No cambia:** los demás tipos ni el contador.

## Nota de enmienda (2026-12-01, avisos de eliminación y recordatorio)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (avisos de eliminación y recordatorio)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-02 (backend 037, PRE-02).
- **AVI-A3:** la bandeja muestra `cuenta_no_disponible`, `tecnico_no_disponible` y `visita_recordatorio` con el texto que manda el servidor. `visita_recordatorio` abre la visita o la cita; los otros dos abren la actividad sin destino.
- **AVI-A4:** las preferencias por categoría de «Avisos» siguen siendo las del servidor; tras esta enmienda del backend (PRE-01) surten efecto en el push.
- **CA-E03:** Dado un aviso `visita_recordatorio`, cuando se toca, entonces se abre la visita.
- **CA-E04:** Dado un aviso `tecnico_no_disponible`, cuando llega, entonces se muestra con su texto y no ofrece acciones.
- **No cambia:** los demás tipos.

## Aprobación
- [x] Revisor 1 — nombre: José Julián Hernández Hernández fecha: 2026-11-14
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-26 — nombre: José Julián Hernández Hernández fecha: 2026-11-26
- [x] Enmienda 2026-11-30 (estados del contador) — nombre: Julián Hernández fecha: 2026-11-30
- [x] Enmienda 2026-12-01 (opinión nueva) — nombre: Julián Hernández fecha: 2026-12-01
- [x] Enmienda 2026-12-01 (avisos de eliminación y recordatorio) — nombre: Julián Hernández fecha: 2026-12-01
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
