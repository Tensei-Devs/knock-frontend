# Spec 052 — Bloquear desde el chat, por conversación (pantallas)

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Claves de trabajo:** KNOCK-266 (relacionada con KNOCK-96) · **Sprint:** 5 · **Responsable:** por asignar
> **Otra parte en:** knock-backend, spec 066 «Bloquear a la otra parte desde una conversación» (rutas por `conversacionId`; la app no conoce el identificador de la otra persona y recibe un `bloqueoId` opaco y una `etiqueta`)
> **Fuentes:** specs 033 (bloqueos y reportes, D-03), 047 (chat; CA-15 y §13), 009, 026 · backend 030 (R-06), 043 y 066 (§5.1, nombres compartidos)
> **Enmiendas que acompañan a esta spec (firmadas el 2026-11-28):** 047 (CA-15 y el riesgo de §13) y 033 (rutas nuevas y lista de bloqueados). Con ellas firmadas, esta spec no contradice el menú del chat aprobado.
> **Skills:** `flutter-clean-architecture`, `api-client-contract`, `testing-strategy-frontend`, `security-core`
> **Contrato:** `contracts/openapi.v1.json` todavía **no** incluye las rutas; las fija backend 066 y se vendorizan antes de implementar (spec 006), o se escriben a mano bajo las condiciones del ADR-007 (vigente hasta 2026-12-15).

## 1. Objetivo
Que el cliente y el técnico puedan bloquear a la otra parte desde el menú del chat, aunque todavía no se haya elegido una cotización, y deshacerlo después. La conversación no entrega el identificador de la otra persona (backend 030, R-06), así que la app bloquea **por conversación**; recibe solo un identificador opaco del bloqueo y la etiqueta que el chat ya mostraba, y nunca llega a conocer quién es.

## 2. Historia y casos de prueba
**Historia:** Como persona en un chat, quiero bloquear a la otra parte sin tener que elegirla antes, para dejar de recibir sus mensajes y poder deshacerlo si me equivoco.

- **CA-01:** Dado `BLOQUEO_EN_CHAT` sin definir, entonces el menú del chat es el de la spec 047 (CA-15), sin cambios, y la app no llama a las rutas de esta spec. · Verificación: prueba de widget.
- **CA-02:** Dada la función encendida y una conversación abierta o cerrada que se puede leer, cuando se abre el menú, entonces ofrece «Bloquear» al cliente y al técnico, con o sin `visitaId`; «Reportar» y «Ver su perfil» siguen como en la spec 047. Si no hay ninguna opción, el menú no aparece. · Verificación: prueba de widget por rol y por estado.
- **CA-03:** Dado «Bloquear», cuando se toca, entonces se muestra una confirmación con el texto de §7 que dice qué pasa (no podrán escribirse, no se le avisa) y dos acciones, «Sí, bloquear» y «Cancelar»; cancelar no llama a nada. · Verificación: prueba de widget.
- **CA-04:** Dado «Sí, bloquear», cuando se confirma, entonces sale **una sola** petición `POST /api/v1/me/bloqueos/conversaciones/{conversacionId}` sin cuerpo, el botón queda deshabilitado mientras responde y la app no manda ningún identificador de persona. · Verificación: prueba unitaria del repositorio y de widget.
- **CA-05:** Dado un `201 { bloqueoId }`, entonces se muestra «Bloqueaste a esta persona.» con «Deshacer» durante 10 segundos como conveniencia, se relee el detalle de la conversación una vez y se muestra lo que el servidor diga: la app no la cierra ni la oculta por su cuenta. El `bloqueoId` vive solo en memoria mientras dura el aviso. · Verificación: prueba de widget con reloj falso.
- **CA-06:** Dado «Deshacer» (o «Desbloquear» en una fila de la lista de CA-09), cuando se toca, entonces sale **una sola** petición `DELETE /api/v1/me/bloqueos/{bloqueoId}` y con `204` se muestra «Desbloqueaste a esta persona. Puede tardar hasta un minuto en poder escribirse de nuevo.» · Verificación: prueba unitaria y de widget.
- **CA-07:** Dados los errores, entonces: `404 conversation_not_found` y `422` por `conversacionId` muestran «Esta conversación ya no está disponible.» (igual en ambos, sin decir si existe); `409 already_blocked` «Ya habías bloqueado a esta persona.» y no se ofrece «Deshacer» (no llega `bloqueoId`; se puede desbloquear desde la lista); `404 block_not_found` al deshacer «Esa persona ya no estaba bloqueada.»; `429` (con `Retry-After`) la espera de la spec 009 (R-09); `503 messaging_unavailable` o falta de red «No pudimos bloquear ahora; no se cambió nada. Intenta de nuevo en un momento.» Ningún error reintenta solo. · Verificación: prueba de widget por código.
- **CA-08:** Dado un `401`, entonces se aplica el manejo de sesión de la spec 002. · Verificación: prueba unitaria.
- **CA-09:** Dada la pantalla «Personas bloqueadas» (spec 033), cuando carga, entonces tiene dos secciones: las personas bloqueadas por perfil o visita (`GET /api/v1/me/bloqueos`, spec 033) y las **bloqueadas desde un chat** (`GET /api/v1/me/bloqueos/conversaciones`), cada una paginada por cursor y con sus estados de carga, vacío, error y sin conexión. Cada fila de chat muestra la `etiqueta` tal cual llega (por ejemplo «Marcos R. · Plomería») y la fecha, sin completarla, buscar otros datos ni inferir quién es; «Desbloquear» usa el `bloqueoId` de la fila. El `bloqueoId` no se muestra ni se escribe en registros o rutas visibles. · Verificación: prueba de widget y de seguridad del cliente.
- **CA-10:** Dados registros, reportes de errores, caché y disco, cuando se revisan, entonces no contienen identificadores de conversación ni de bloqueo, etiquetas, nombres ni el hecho de haber bloqueado; las rutas quedan fuera de la caché de respuestas y al cerrar sesión no queda nada en memoria. · Verificación: prueba de seguridad del cliente.
- **CA-11:** Dados español e inglés, lector de pantalla y texto al 200 % en 320 × 640, entonces los textos salen del ARB, los controles miden al menos 48 dp, el diálogo devuelve el foco al menú, el resultado se anuncia al lector y cada fila de la lista se lee con su etiqueta y su fecha (el aviso con «Deshacer» no es la única forma de deshacer: la lista siempre está disponible). · Verificación: pruebas de widget y de accesibilidad.
- **CA-12:** Dada la función encendida y una conversación con `visitaId`, cuando se bloquea, entonces se usa **la ruta por conversación** y no el flujo por visita de la spec 033; no hay dos caminos para lo mismo desde el chat. · Verificación: prueba de widget.

## 3. Alcance / No-alcance
**Dentro:** «Bloquear» y «Deshacer» desde el menú del chat de la spec 047, la confirmación, los errores, y la sección de bloqueos de chat en «Personas bloqueadas» de la spec 033.

**Fuera**
- Reportar desde el chat antes de elegir cotización (backend 066 §2.3: falta decidir qué recibe el panel); «Reportar» sigue como en la spec 047.
- Agregar identificadores de la otra persona a la conversación o a los mensajes (la spec 030 del backend no cambia).
- El servidor, el panel y las reglas de moderación.

## 4. Contrato API y eventos
Nombres tal como los fija backend 066, §5.1:

| Método y ruta | Cuerpo | Respuesta | Errores que la app distingue |
|---|---|---|---|
| `POST /api/v1/me/bloqueos/conversaciones/{conversacionId}` | ninguno | `201 { bloqueoId }` | `401`, `404 conversation_not_found`, `409 already_blocked`, `422`, `429`, `503 messaging_unavailable` |
| `GET /api/v1/me/bloqueos/conversaciones` | `cursor?`, `limite?` (1 a 50; la app pide 20) | `200 { items: [{ bloqueoId, etiqueta, bloqueadoEn }], nextCursor? }` | `400` (cursor ilegible), `401`, `422`, `429` |
| `DELETE /api/v1/me/bloqueos/{bloqueoId}` | ninguno | `204` (sirve para cualquier origen) | `401`, `404 block_not_found`, `422`, `429` |
| `GET /api/v1/me/bloqueos` (spec 033, BLO-03) | — | como hoy, más `bloqueoId` por elemento; **sin** los bloqueos hechos por conversación | como en la spec 033 |

- La ruta interna de Mensajería es del backend y la app no la conoce.
- Las respuestas llevan `Cache-Control: private, no-store` (backend 066, R-15); la app no las guarda aunque el cliente las deje pasar.
- Un bloqueo repetido responde `409` (no `201`): la app lo trata como «ya estaba bloqueado» y no como falla.
- `POST` y `DELETE` comparten el límite de 30 por hora por persona; la lista usa el de lectura de seguridad.

## 5. Modelo de datos local
Nada se guarda en el teléfono. El estado de la confirmación, el aviso y el `bloqueoId` del aviso viven en memoria mientras la pantalla está abierta.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso |
|---|---|---|
| Averiguar quién es la otra persona por el bloqueo o por la lista | La app manda solo `conversacionId`, recibe un `bloqueoId` opaco y una etiqueta que el chat ya mostraba, y no completa ni busca nada más | CA-04, CA-09 |
| Bloquear a alguien por error | Confirmación y «Deshacer» | CA-03, CA-05, CA-06 |
| Averiguar si una conversación o un bloqueo ajeno existe | Un solo texto para los errores equivalentes | CA-07 |
| Datos en registros o en disco | Solo memoria; sin ids ni etiquetas en registros | CA-10 |
| Doble envío | Un envío a la vez y sin reintento | CA-04, CA-07 |
| Dos caminos para bloquear con resultados distintos | Con la función encendida, solo la ruta por conversación | CA-12 |

## 7. Pantallas, textos y accesibilidad
| Pantalla | Estados |
|---|---|
| Menú del chat (spec 047) con «Bloquear» y diálogo de confirmación | cerrado, confirmando, enviando, bloqueado con «Deshacer», error |
| «Personas bloqueadas» (spec 033) | por sección: carga, con datos, vacío, error, sin conexión |

| Situación | Español | Inglés |
|---|---|---|
| Opción del menú | Bloquear | Block |
| Título de la confirmación | ¿Bloquear a esta persona? | Block this person? |
| Texto de la confirmación | No podrán escribirse. No se le avisa que la bloqueaste. Puedes deshacerlo. | You won’t be able to message each other. They aren’t told you blocked them. You can undo this. |
| Acciones | Sí, bloquear · Cancelar | Yes, block · Cancel |
| Enviando | Bloqueando… | Blocking… |
| Resultado | Bloqueaste a esta persona. · Deshacer | You blocked this person. · Undo |
| Deshecho | Desbloqueaste a esta persona. Puede tardar hasta un minuto en poder escribirse de nuevo. | You unblocked this person. It may take up to a minute before you can message each other again. |
| `404 conversation_not_found` y `422` | Esta conversación ya no está disponible. | This chat is no longer available. |
| `409 already_blocked` | Ya habías bloqueado a esta persona. | You had already blocked this person. |
| `404 block_not_found` | Esa persona ya no estaba bloqueada. | That person wasn’t blocked. |
| `429` | Hiciste muchas acciones. Espera {segundos} segundos. | Too many actions. Wait {segundos} seconds. |
| `503` o sin red | No pudimos bloquear ahora; no se cambió nada. Intenta de nuevo en un momento. | We couldn’t block right now; nothing was changed. Try again shortly. |
| Sección de la lista | Bloqueadas desde un chat | Blocked from a chat |
| Sección vacía | No has bloqueado a nadie desde un chat. | You haven’t blocked anyone from a chat. |

Se reutilizan las claves `bloqueos*` y `conversacionBloquear` que ya existen cuando el texto coincide (por ejemplo «Ya habías bloqueado a esta persona.», «Desbloquear» y «Cancelar»); solo se agregan las que faltan, en ambos idiomas. Se dice «esta persona» sin género.

## 8. Pruebas, gates y límites
Unitarias (repositorio y mapeo de errores), widget (menú por rol, confirmación, aviso con reloj falso, errores por código, lista por sección, idiomas), seguridad del cliente y recorrido manual con dos cuentas contra el entorno con backend 066 desplegado. Puertas: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 052` (no basta como evidencia: cada CA debe tener su prueba por nombre), `codemap.py --check`.

## 9. Arquitectura y componentes
Se amplía `app/lib/features/reportes/` (el repositorio y el controlador de bloqueos que hoy sirven a la spec 033) con las tres acciones nuevas, y el menú de `app/lib/features/maqueta/conversacion_real.dart` con la opción y la confirmación. La pantalla «Personas bloqueadas» (`bloqueos_reales.dart`) suma la segunda sección. El interruptor `BLOQUEO_EN_CHAT` va en `core/config/` junto a los demás. Sin dependencia nueva, permiso ni cambio de manifiesto.

## 10. Dependencias con otras specs
- Backend 066 (rutas y nombres), 043 (bloqueo y lista, con su enmienda del 2026-11-28), 030 y 056; frontend 002, 006, 009, 026, 033 y 047.
- **Enmienda de la 047** (firmada el 2026-11-28): reemplaza CA-15 («Bloquear» solo al cliente con `visitaId`) y el riesgo «Bloquear y reportar antes de elegir no es posible» de §13 en lo que toca al bloqueo. Línea de firma: «Enmienda 2026-11-28 (bloquear desde el chat)».
- **Enmienda de la 033** (firmada el 2026-11-28): agrega las tres rutas, aclara que su D-03 («Bloquear» con «Deshacer» inmediato) también aplica en el chat sin conocer a la otra persona, y fija que «Personas bloqueadas» tiene la sección de chat. Línea de firma: «Enmienda 2026-11-28 (bloqueo desde el chat)».
- Sin tocar 016, 018, 028 ni 048 a 051. El aviso de privacidad no cambia: el bloqueo ya existe.

| Interruptor al compilar | Valor por omisión | Dueño | Efecto |
|---|---|---|---|
| `BLOQUEO_EN_CHAT` | apagado | esta spec | muestra «Bloquear» por conversación a los dos roles y la sección de chat en la lista |

El servidor no tiene interruptor propio para estas rutas (backend 066).

## 11. Definición de terminado
CA-01 a CA-12 con pruebas en verde, CI en verde, revisión de una persona, enmiendas firmadas, backend 066 y su enmienda a la 043 aprobados y desplegados, recorrido con dos cuentas (bloquear, verlo en la lista, deshacer y volver a escribir) y `Memoria.md` al día.

## 12. Decisiones pendientes de quien aprueba
- **D-01:** ¿Cuándo se enciende `BLOQUEO_EN_CHAT` en la publicada? *Propuesta: cuando el servidor desplegado tenga las rutas y se haya hecho el recorrido.*
- **D-02:** ¿Se acepta el aviso de 10 segundos con «Deshacer»? Es conveniencia; la lista de bloqueados siempre permite desbloquear. *Propuesta: sí.*
- Las decisiones de fondo (cómo se resuelve la otra parte, qué se muestra en la lista y si se bloquea desde una conversación cerrada) las firma backend 066 (su §13); esta spec las sigue: si cambian, cambian CA-02, CA-09 y §7.

## 13. Decisiones tomadas sin consulta, riesgos y dudas
- **Una sola ruta desde el chat con la función encendida** (CA-12), en vez de conservar el flujo por visita. Alternativa: dejar los dos.
- **Dos secciones en la lista** porque el servidor separa los bloqueos por origen (BLO-03 ya no trae los de chat). Alternativa: unir las dos listas en la app, que obligaría a mezclar cursores.
- **Sin cerrar la conversación por cuenta de la app:** el efecto llega del servidor por evento y puede tardar unos segundos (backend 066, §15); la app muestra lo que lea.
- **Riesgo:** dos bloqueos de chat con la misma etiqueta se distinguen solo por la fecha (backend 066, §15).
- **Sin probar** contra el servidor desplegado: las rutas no existen aún.
- **Estimación sin medir:** 5 a 7 horas de app y pruebas, sin contar CI ni revisión.

## Nota de enmienda (2026-11-29, decisiones pendientes)

- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (decisiones pendientes)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** la spec está Aprobada y §12 sigue sin registro de respuesta.
- **E-01:** D-01 (cuándo encender `BLOQUEO_EN_CHAT` en la publicada) queda **pendiente**: sigue apagado por omisión. · Responsable: José Julián Hernández Hernández (quien aprueba).
- **E-02:** D-02 se acepta según su propuesta: aviso de 10 segundos con «Deshacer», como ya está implementado (Memoria, 2026-11-28); la lista de bloqueados siempre permite desbloquear.
- **Estado verificado el 2026-11-29:** implementada en la app detrás del interruptor; falta el recorrido con dos cuentas contra el backend 066 desplegado.

## Aprobación
- [x] Revisor 1 — nombre: Julián Hernández fecha: 2026-11-28
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-29 (decisiones pendientes) — nombre: Julián Hernández fecha: 2026-11-29
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
