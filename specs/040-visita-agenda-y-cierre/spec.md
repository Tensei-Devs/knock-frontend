# Spec 040 — Visita: agenda, reprogramación, cancelación, cliente ausente, cierre y permiso de fotos (pantallas)

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Origen:** `Documentacion/00_Profesores/Desarrollo_Movil/Entregables/Knock_Endpoints_CRUD.xlsx` (revisión 2026-11-02): endpoints VIS-02, VIS-04, VIS-05, VIS-06, VIS-07, VIS-09, VIS-10, VIS-11.
> **Claves de trabajo:** KNOCK-266 (tarea paraguas de las specs de los endpoints del Excel) · **Sprint:** por definir · **Prioridad:** por definir
> **Otra parte en:** knock-backend (spec 050). **Skills:** `flutter-clean-architecture`, `api-client-contract`, `testing-strategy-frontend`, `security-core`
> **Contrato:** `contracts/openapi.v1.json` todavía **no** incluye estas rutas; las fija backend 050 y se vendoriza antes de implementar (spec 006).

## 1. Objetivo
Definir las pantallas, los estados y el consumo del contrato de backend 050 en la app móvil: Como cliente o técnico, quiero ver mi agenda y poder reprogramar, cancelar, marcar ausencia, terminar o dejar el trabajo sin terminar, para cerrar cada visita con claridad.

## 2. Historia y casos de prueba
**Historia:** Como cliente o técnico, quiero ver mi agenda y poder reprogramar, cancelar, marcar ausencia, terminar o dejar el trabajo sin terminar, para cerrar cada visita con claridad.

- **CA-01:** Dada una respuesta correcta de `GET /api/v1/agenda`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-02:** Dada una respuesta 401 de `GET /api/v1/agenda`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-03:** Dadas las respuestas 403 de `GET /api/v1/agenda`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-04:** Dado un listado de `/api/v1/agenda`, cuando la persona llega al final, entonces pide la página siguiente con el cursor y no repite elementos. · Verificación: prueba de widget con repositorio falso.
- **CA-05:** Dada una respuesta correcta de `POST /api/v1/visitas/{id}/reprogramar`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-06:** Dada una respuesta 401 de `POST /api/v1/visitas/{id}/reprogramar`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-07:** Dadas las respuestas 403, 409 `visit_not_reschedulable` de `POST /api/v1/visitas/{id}/reprogramar`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-08:** Dada una respuesta correcta de `POST /api/v1/visitas/{id}/reprogramar/respuesta`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-09:** Dada una respuesta 401 de `POST /api/v1/visitas/{id}/reprogramar/respuesta`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-10:** Dadas las respuestas 403, 409 `no_pending_proposal` de `POST /api/v1/visitas/{id}/reprogramar/respuesta`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-11:** Dada una respuesta correcta de `POST /api/v1/visitas/{id}/cancelar`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-12:** Dada una respuesta 401 de `POST /api/v1/visitas/{id}/cancelar`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-13:** Dadas las respuestas 403, 409 `visit_already_closed` de `POST /api/v1/visitas/{id}/cancelar`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-14:** Dada una respuesta correcta de `POST /api/v1/visitas/{id}/cliente-ausente`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-15:** Dada una respuesta 401 de `POST /api/v1/visitas/{id}/cliente-ausente`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-16:** Dadas las respuestas 403, 409 `outside_arrival_window` de `POST /api/v1/visitas/{id}/cliente-ausente`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-17:** Dada una respuesta correcta de `POST /api/v1/visitas/{id}/terminar`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-18:** Dada una respuesta 401 de `POST /api/v1/visitas/{id}/terminar`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-19:** Dadas las respuestas 403, 409 `visit_not_in_progress`, 422 de `POST /api/v1/visitas/{id}/terminar`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-20:** Dada una respuesta correcta de `POST /api/v1/visitas/{id}/no-terminado`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-21:** Dada una respuesta 401 de `POST /api/v1/visitas/{id}/no-terminado`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-22:** Dadas las respuestas 403, 409 `report_window_closed` de `POST /api/v1/visitas/{id}/no-terminado`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-23:** Dada una respuesta correcta de `PUT /api/v1/visitas/{id}/permiso-fotos`, cuando la app la recibe, entonces la pantalla muestra el resultado y el modelo de la app no incluye campos que el contrato no declara. · Verificación: prueba unitaria del repositorio con el cliente generado.
- **CA-24:** Dada una respuesta 401 de `PUT /api/v1/visitas/{id}/permiso-fotos`, cuando la app la recibe, entonces cierra la sesión local y manda a la entrada, sin mostrar datos. · Verificación: prueba unitaria.
- **CA-25:** Dadas las respuestas 403 de `PUT /api/v1/visitas/{id}/permiso-fotos`, cuando la app las recibe, entonces muestra el mensaje del catálogo de errores (en español e inglés) y conserva lo que la persona escribió. · Verificación: prueba de widget por código.
- **CA-26:** Dada la pantalla «Trabajo», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-27:** Dada la pantalla «Inicio (Mi agenda)», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-28:** Dada la pantalla «Visita», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-29:** Dada la pantalla «Cita», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-30:** Dada la pantalla «Trabajo (Cancelar la visita)», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-31:** Dada la pantalla «Trabajo (El cliente no estaba)», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-32:** Dada la pantalla «Terminar servicio», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-33:** Dada la pantalla «Actividad (No se terminó)», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-34:** Dada la pantalla «Calificar», cuando carga, está vacía, falla o no hay conexión, entonces muestra cada estado con su texto y un botón de reintentar. · Verificación: prueba de widget por estado.
- **CA-35:** Dados el español y el inglés, cuando se muestran las pantallas de esta spec, entonces todos los textos salen del ARB del idioma activo, sin texto fijo en el código. · Verificación: prueba de widget por idioma.
- **CA-36:** Dadas las pantallas de esta spec, cuando se miden, entonces los controles tienen al menos 48 dp, descripción semántica y funcionan con texto al 200 %. · Verificación: guía de accesibilidad de Flutter.
- **CA-37:** Dada cualquier operación, cuando se inspeccionan los registros de la app, entonces no aparecen datos personales de la persona. · Verificación: prueba unitaria del registro.

## 3. Alcance / No-alcance

**Dentro (este repositorio, capa Mobile)**
- Pantalla «Trabajo» (endpoints VIS-02, VIS-04, VIS-05).
- Pantalla «Inicio (Mi agenda)» (endpoints VIS-02).
- Pantalla «Visita» (endpoints VIS-04, VIS-05, VIS-06).
- Pantalla «Cita» (endpoints VIS-04, VIS-05, VIS-06).
- Pantalla «Trabajo (Cancelar la visita)» (endpoints VIS-06).
- Pantalla «Trabajo (El cliente no estaba)» (endpoints VIS-07).
- Pantalla «Terminar servicio» (endpoints VIS-09).
- Pantalla «Actividad (No se terminó)» (endpoints VIS-10).
- Pantalla «Calificar» (endpoints VIS-11).
- Repositorio, estado y mapeo de errores de cada ruta, con textos en español e inglés.

**Fuera**
- El servidor: lo define backend 050.
- Notificaciones push y permisos del teléfono (spec 012) y el cliente generado (spec 006).
- Cambios de diseño fuera de la maqueta (spec 014).

## 4. Contrato API y eventos
La app **consume**; el contrato lo fija backend 050 y se vendoriza en `contracts/openapi.v1.json` para regenerar el cliente Dart (spec 006).

| Método y ruta | Uso en la app | Cuerpo / parámetros | Respuesta | Errores que la app distingue |
|---|---|---|---|---|
| `GET /api/v1/agenda` | Agenda del técnico: próximas visitas y solicitudes nuevas (Mi agenda) | Query: desde, hasta | 200 | 200; 401; 403 |
| `POST /api/v1/visitas/{id}/reprogramar` | Una parte propone otra fecha | Ruta: id. Cuerpo: fechaHora | 200 | 200; 400; 401; 403; 409 |
| `POST /api/v1/visitas/{id}/reprogramar/respuesta` | La otra parte confirma o rechaza | Ruta: id. Cuerpo: acepta | 200 | 200; 400; 401; 403; 409 |
| `POST /api/v1/visitas/{id}/cancelar` | Cancela con motivo obligatorio. Gratis con más de 24 h; menos queda como cancelación tardía y se av… | Ruta: id. Cuerpo: motivo | 200 | 200; 400; 401; 403; 409 |
| `POST /api/v1/visitas/{id}/cliente-ausente` | El técnico registra que el cliente no estaba, sin penalizar. Solo dentro de la ventana de la cita | Ruta: id | 200 | 200; 401; 403; 409 |
| `POST /api/v1/visitas/{id}/terminar` | El técnico termina con fotos (mínimo 1) y qué hizo. No hay confirmación del cliente | Ruta: id. Cuerpo: descripcion, recomendacion, fotos | 200 | 200; 400; 401; 403; 409; 422 |
| `POST /api/v1/visitas/{id}/no-terminado` | El cliente reporta que no se terminó (hasta 7 días después) | Ruta: id. Cuerpo: texto | 201 | 201; 400; 401; 403; 409 |
| `PUT /api/v1/visitas/{id}/permiso-fotos` | El cliente autoriza o no publicar las fotos del trabajo | Ruta: id. Cuerpo: permiso | 200 | 200; 401; 403 |

## 5. Modelo de datos local
No se guarda nada en el teléfono salvo lo marcado como «caché» en §4: la última copia de lo que el Excel declara cacheable, en el almacén de la app, sin direcciones exactas, teléfonos ni coordenadas, y se borra al cerrar la sesión.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso que lo prueba |
|---|---|---|
| Datos de otra persona en pantalla | La app pide solo lo suyo y trata 403 y 404 como «no disponible» | CA-03, CA-07, CA-10, CA-13, CA-16, CA-19, CA-22, CA-25 |
| Sesión vencida con datos visibles | 401 cierra la sesión y borra la copia local | CA-02, CA-06, CA-09, CA-12, CA-15, CA-18, CA-21, CA-24 |
| Datos personales en registros | El registro no incluye teléfono, dirección ni textos escritos | CA-37 |
| Texto fijo o inaccesible | Textos en ARB; 48 dp y semántica | CA-35 a CA-36 |

## 7. Pantallas, textos y accesibilidad
| Pantalla | Estados | Endpoints | Textos nuevos (ARB) |
|---|---|---|---|
| Trabajo | carga, con datos, vacío, error, sin conexión | VIS-02, VIS-04, VIS-05 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Inicio (Mi agenda) | carga, con datos, vacío, error, sin conexión | VIS-02 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Visita | carga, con datos, vacío, error, sin conexión | VIS-04, VIS-05, VIS-06 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Cita | carga, con datos, vacío, error, sin conexión | VIS-04, VIS-05, VIS-06 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Trabajo (Cancelar la visita) | carga, con datos, vacío, error, sin conexión | VIS-06 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Trabajo (El cliente no estaba) | carga, con datos, vacío, error, sin conexión | VIS-07 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Terminar servicio | carga, con datos, vacío, error, sin conexión | VIS-09 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Actividad (No se terminó) | carga, con datos, vacío, error, sin conexión | VIS-10 | claves `visita*` en `app_es.arb` y `app_en.arb` |
| Calificar | carga, con datos, vacío, error, sin conexión | VIS-11 | claves `visita*` en `app_es.arb` y `app_en.arb` |

**Mensajes por código:** cada código distinguido en §4 usa el texto del catálogo de errores de la spec 015 (`errorSinConexion`, `errorServicio`, `errorSesion`, `errorDemasiadosIntentos`, `errorNoEncontrado`) y agrega los propios de esta spec en ambos idiomas.

## 8. Pruebas, gates y límites
| Tipo | ¿Aplica? | Motivo / herramienta |
|---|---|---|
| Unitarias (UM) | Sí | Dominio, mapeo de respuestas y errores, borrado local |
| Widget (W) | Sí | Cada pantalla y estado, idiomas, accesibilidad |
| Aceptación (ACC) | Sí | CA-01 a CA-37 |
| Contrato (CON) | Sí | Cliente generado contra `contracts/openapi.v1.json` (spec 006) |
| Integración / E2E | No aplica | Se cubre con el humo manual en teléfono al integrar con el backend |

Puertas de CI: `flutter analyze` sin advertencias, `dart format`, `flutter test`, `sdd_lint --trace 040`, mapa de arquitectura y análisis de dependencias.

## 9. Arquitectura y componentes
- `features/visita/` con `domain/` (entidades y reglas), `data/` (repositorio sobre el cliente generado y su versión simulada) y `presentation/` (pantallas y estado con Riverpod).
- Rutas con go_router bajo la sección que corresponda; sin cambios en `contracts/` salvo la vendorización.

## 10. Dependencias con otras specs
- Backend 050 (contrato) y las specs 006, 009, 010, 014 y 026 de este repositorio.
- Backend 022.
- Backend 031.
- Backend 032.
**Prerrequisitos que hoy no existen (trabajo pendiente, no capacidades implementadas):**
- Ciclo de la visita de las specs 021 y 022 y tareas de la 054 (hoy no implementados)
- Moderación e imágenes de las specs 031 y 032 (hoy no implementadas)

## 11. Definición de terminado
- Los criterios de aceptación están cubiertos por pruebas en verde y `sdd_lint --trace 040` sin faltantes.
- CI en verde, un par revisó el cambio y `Memoria.md` al día.
- Humo manual en teléfono con el backend desplegado.

## 12. Decisiones tomadas sin consulta
- **D-01:** Mientras el backend no publique el contrato se usa un repositorio simulado con las mismas reglas.
- **D-02:** Una pantalla por cada nombre de «Pantallas que lo usan» del Excel; los nombres exactos se afinan con la maqueta.
- **D-03:** El permiso de fotos se pregunta al cliente al terminar la visita, con el texto de consentimiento de la spec 012.
- **D-04:** La agenda del técnico y sus acciones (reprogramar, cancelar, ausente, terminar) viven en la pestaña Trabajo (spec 019).
- **D-05:** Las correcciones de la revisión del 2026-11-13 están en la §14 de la spec de backend 050 y se reflejan en esta spec.

## 13. Riesgos y dudas abiertas
- Sin dudas abiertas: todas las decisiones de esta spec quedaron resueltas en el cierre del 2026-11-13.
- Los estados de la visita son los de la spec 021 y se reflejan en la spec 016.

## Nota de enmienda (2026-11-26, persona ajena a la visita e id mal formado)

- **Estado de esta enmienda:** FIRMADA (2026-11-26) en la línea «Enmienda 2026-11-26» de la sección Aprobación. La aprobación original se conserva.
- En reprogramar, responder la reprogramación, cancelar, «no terminado» y permiso de fotos, una persona ajena a la visita recibe **404**, igual que una visita inexistente (backend 050, CA-08, 14, 20, 37 y 43). La app lo muestra como «no disponible». El 403 queda para las rutas que exigen perfil de técnico.
- Un id de visita mal formado o un `permiso` que no es booleano responden **400**.

## Nota de enmienda (2026-11-26, el técnico no se presentó)

- **Estado de esta enmienda:** FIRMADA (2026-11-26) en la línea «Enmienda 2026-11-26 (rutas publicadas)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Momento de redacción:** se redacta el 2026-11-26, **después** de que la ruta existe en el backend (contrato `docs/openapi.*.json` de `origin/develop` de knock-backend). En `sprint-05` no se encontró código de la app que la llame.
- Fuente: backend 064 y su enmienda firmada del 2026-11-24.

| Método y ruta | Cuerpo | Respuesta | Errores |
|---|---|---|---|
| `POST /api/v1/visitas/{id}/tecnico-ausente` | sin cuerpo; solo el cliente dueño | `200` `{ visitaId, estado: "no_presentado", quienFalto: "tecnico" }`; repetir da `200` | `400`, `401`, `404`, `409 outside_arrival_window`, `429` |

- La ventana es la misma de «cliente ausente»: desde 15 minutos hasta 2 horas después de la hora de la cita, con la visita `confirmada`. La decide el servidor.
- El OpenAPI publicado lista además `403`, `413` y `422`; backend 064 no los describe. La app los trata con el error genérico.
- **CA-E01:** Dado el cliente dueño, cuando confirma que el técnico no llegó y recibe `200`, entonces la app muestra la visita como no presentada por el técnico. El técnico no ve esta acción. · Verificación: prueba de widget por rol.
- **CA-E02:** Dado un `409 outside_arrival_window` o un `404`, cuando llega, entonces la app muestra el mensaje del catálogo y vuelve a leer la visita. · Verificación: prueba de widget por código.
- **Decisión pendiente:** si el botón se oculta fuera de la ventana o se muestra en toda visita `confirmada` y decide el servidor; y su texto de confirmación.

## Nota de enmienda (2026-11-27, permiso de fotos y su texto)

- **Estado de esta enmienda:** FIRMADA (2026-11-27) en la línea «Enmienda 2026-11-27 (permiso de fotos)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** D-03 remite a «el texto de consentimiento de la spec 012», que no existe en esa spec. Esta enmienda reemplaza esa referencia.
- **Fuentes del texto:** `docs/descripcion-del-proyecto.md` («Las fotos del trabajo pasan al perfil del técnico y a Explorar solo con permiso del cliente») y backend 050, R-30 (por omisión, no; solo con permiso y moderación; el permiso se puede revocar). **La redacción exacta de la tabla es PROPUESTA** de quien redactó esta enmienda.
- **Dónde:** en la visita o cita del cliente, solo cuando su `estado` es `terminada`. El técnico no la ve.
- **Control:** un interruptor apagado cuando `permisoFotos` es `false` o no viene. Nunca se enciende solo, no bloquea calificar y no es requisito de ninguna otra acción.
- **Contrato:** `PUT /api/v1/visitas/{id}/permiso-fotos` con `{ permiso: true|false }`; `200` `{ visitaId, permiso }`; `400`, `401`, `404`, `409 visit_not_in_progress`, `422`, `429`. El valor actual llega en `permisoFotos` de `GET /api/v1/visitas/{id}`.

| Clave ARB | Español (propuesta) | Inglés (propuesta) |
|---|---|---|
| `visitaPermisoFotosTitulo` | Fotos del trabajo | Photos of the job |
| `visitaPermisoFotosCasilla` | Permitir que estas fotos se muestren en el perfil del técnico y en Explorar | Allow these photos to be shown on the technician’s profile and in Explore |
| `visitaPermisoFotosDetalle` | Es opcional. Solo se muestran con tu permiso y después de una revisión de contenido. Puedes cambiar tu respuesta. | This is optional. They are shown only with your permission and after a content review. You can change your answer. |
| `visitaPermisoFotosGuardado` | Guardamos tu respuesta. | Your answer was saved. |

- **CA-P01:** Dada una visita `terminada` sin `permisoFotos`, cuando el cliente la abre, entonces ve el interruptor apagado con estos textos; el técnico no lo ve y en otro estado no aparece. · Verificación: prueba de widget por rol y estado.
- **CA-P02:** Dado un cambio del interruptor, cuando el servidor responde `200`, entonces la app muestra el valor devuelto; ante cualquier error el interruptor vuelve al valor anterior, muestra el mensaje del catálogo y no reintenta sola. · Verificación: prueba de widget por código.
- **Riesgo abierto:** en `origin/develop` de knock-backend el permiso se guarda y emite `PermisoFotosCambiado`, pero no se encontró quién publique o retire las fotos (`docs/events.md`: consumidor pendiente). Por eso el texto no promete plazos ni retiro de fotos ya publicadas.

## Nota de enmienda (2026-11-27, responder una reprogramación)

- **Estado de esta enmienda:** FIRMADA (2026-11-27) en la línea «Enmienda 2026-11-27 (responder reprogramación)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** la app no puede mostrar qué fecha se propone ni quién la propone: `GET /api/v1/visitas/{id}` solo trae `reprogramacionPendiente`.
- **Depende de una enmienda del backend (spec 050, «propuesta visible»), firmada el 2026-11-27 e incluida en el contrato del backend (`propuestaReprogramacion`):** agregar `propuestaReprogramacion { fechaHora, propuestaPor, venceEn }` a la vista de la visita. Los nombres se confirman al firmarla.
- Mientras el campo no venga, la app **no** ofrece aceptar ni rechazar: conserva el aviso actual. Nadie responde a ciegas.
- Con el campo: si `propuestaPor` es distinto del `rol`, muestra «Proponen mover la cita al {fecha} a las {hora}» (zona de la ciudad) con «Aceptar» y «Rechazar»; si es igual, muestra la fecha propuesta y «Esperando respuesta».
- **Contrato:** `POST /api/v1/visitas/{id}/reprogramar/respuesta` con `{ acepta }`; `200` `{ visitaId, aceptada, fechaHora, reprogramaciones }`; `400`, `401`, `404`, `409 no_pending_proposal`, `422`, `429`.

| Clave ARB | Español (propuesta) | Inglés (propuesta) |
|---|---|---|
| `visitaPropuestaRecibida` | Proponen mover la cita al {fecha} a las {hora}. | They propose moving the appointment to {fecha} at {hora}. |
| `visitaPropuestaAceptar` | Aceptar | Accept |
| `visitaPropuestaRechazar` | Rechazar | Decline |
| `visitaPropuestaCerrada` | Esa propuesta ya no está vigente. | That proposal is no longer open. |

- **CA-R01:** Dada una visita con `reprogramacionPendiente` y sin `propuestaReprogramacion`, cuando se abre, entonces se ve el aviso actual y no hay botones para responder. · Verificación: prueba de widget.
- **CA-R02:** Dada una propuesta de la otra parte, cuando la persona acepta o rechaza, entonces sale una sola petición y, con `200`, la app vuelve a leer la visita; con `409 no_pending_proposal` muestra `visitaPropuestaCerrada` y vuelve a leerla. · Verificación: prueba de widget por rol y código.

## Nota de enmienda (2026-11-27, botón y confirmación de técnico ausente)

- **Estado de esta enmienda:** FIRMADA (2026-11-27) en la línea «Enmienda 2026-11-27 (técnico ausente)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Resuelve** la decisión pendiente de la nota «el técnico no se presentó».
- El botón se muestra al cliente en toda visita `confirmada`; la ventana la decide el servidor (`409 outside_arrival_window`). La app no la calcula.
- Antes de enviar hay una hoja de confirmación.

| Clave ARB | Español | Inglés |
|---|---|---|
| `visitaTecnicoAusenteBoton` | El técnico no se presentó | The technician didn’t show up |
| `visitaTecnicoAusenteExplicacion` | Confirma solo si el técnico no llegó. Se puede registrar desde 15 minutos hasta 2 horas después de la hora de la cita. | Confirm only if the technician didn’t arrive. You can record it from 15 minutes up to 2 hours after the appointment time. |
| `visitaTecnicoAusenteConfirmar` | Registrar que no llegó | Record that they didn’t arrive |
| `visitaTecnicoAusenteRegistrada` | Registraste que el técnico no se presentó. | You recorded that the technician didn’t show up. |
| `visitaAusenteFueraDeVentana` | Ahora no se puede registrar: solo dentro de la ventana de la cita. | This cannot be recorded now: only within the appointment window. |

- **CA-T01:** Dado el cliente en una visita `confirmada`, cuando toca el botón, entonces ve la confirmación y solo al confirmar se envía la petición; el técnico y los demás estados no ven el botón. · Verificación: prueba de widget por rol y estado.

## Nota de enmienda (2026-12-01, pines de la agenda)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (pines de la agenda)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-01 (B6): la agenda del técnico muestra sus trabajos como pines en el mapa, respetando el diseño de la pantalla 49 de la maqueta (pin naranja con la hora para las visitas y «Nueva» en blanco con borde naranja para las solicitudes nuevas, y el chip «Mi agenda» que ajusta la cámara a los puntos). Depende de la enmienda del 2026-12-01 de la spec 050 del backend (`zona`).
- **AGE-A1:** cada elemento de `GET /api/v1/agenda` con `zona` se dibuja como pin en `zona.lat`/`zona.lng`. Los que no traen `zona` siguen solo en la lista. Tocar un pin abre la misma tarjeta o detalle que en la lista.
- **AGE-A2:** el pin marca la zona aproximada (centro de la colonia) y la app no muestra ni calcula la dirección a partir de él.
- **CA-E01:** Dadas una visita con `zona` y una solicitud nueva con `zona`, cuando se abre «Mi agenda», entonces aparecen dos pines con el estilo de la maqueta y la cámara los encuadra.
- **CA-E02:** Dado un elemento sin `zona`, cuando se abre la agenda, entonces aparece en la lista y no en el mapa.
- **No cambia:** la lista, la reprogramación ni el cierre.

## Aprobación
- [x] Revisor 1 — nombre: José Julián Hernández Hernández fecha: 2026-11-14
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-26 — nombre: José Julián Hernández Hernández fecha: 2026-11-26
- [x] Enmienda 2026-11-26 (rutas publicadas) — nombre: Julián Hernández fecha: 2026-11-26
- [x] Enmienda 2026-11-27 (permiso de fotos) — nombre: Julián Hernández fecha: 2026-11-27
- [x] Enmienda 2026-11-27 (responder reprogramación) — nombre: Julián Hernández fecha: 2026-11-27
- [x] Enmienda 2026-11-27 (técnico ausente) — nombre: Julián Hernández fecha: 2026-11-27
- [x] Enmienda 2026-12-01 (pines de la agenda) — nombre: Julián Hernández fecha: 2026-12-01
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
