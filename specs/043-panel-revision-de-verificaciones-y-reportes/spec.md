# Spec 043 — Panel web: revisión de verificaciones de identidad y reportes

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Origen:** `Documentacion/00_Profesores/Desarrollo_Movil/Entregables/Knock_Endpoints_CRUD.xlsx` (revisión 2026-11-02): endpoints VER-03, VER-04, VER-05, REP-04, REP-05.
> **Claves de trabajo:** KNOCK-266 (tarea paraguas de las specs de los endpoints del Excel) · **Sprint:** por definir · **Prioridad:** por definir
> **Otra parte en:** knock-backend (spec 053) y spec 033 (sesión del panel y permisos). **Skills:** `angular-panel`, `api-client-contract`, `testing-strategy-frontend`, `security-core`
> **Contrato:** `contracts/openapi.v1.json` todavía **no** incluye estas rutas; las fija backend 053 y se vendorizan antes de implementar (spec 006). El cliente TypeScript se genera, no se escribe a mano.
> **Permiso del panel:** `verification:review y reports:resolve` (spec 023).

## 1. Objetivo
Definir las pantallas del **panel web interno** (Angular, carpeta `panel/`) que consumen el contrato de backend 053 con los permisos y el doble factor de la spec 023: Como personal de verificación o moderación, quiero revisar las verificaciones de identidad y resolver reportes con apelación, para mantener la confianza en la plataforma.

## 2. Historia y casos de prueba
**Historia:** Como personal de verificación o moderación, quiero revisar las verificaciones de identidad y resolver reportes con apelación, para mantener la confianza en la plataforma.

- **CA-01:** Dada una respuesta correcta de `GET /api/v1/admin/verificaciones`, cuando el panel la recibe, entonces muestra el resultado con los campos del contrato y ninguno que el contrato no declara. · Verificación: prueba del servicio con el cliente TypeScript generado.
- **CA-02:** Dada una persona sin el permiso de la ruta, cuando intenta abrir la pantalla de `/api/v1/admin/verificaciones`, entonces la guarda la bloquea, el menú no la muestra y, si el servidor responde 403 `insufficient_permission`, aparece «Sin permiso» sin revocar la sesión. · Verificación: prueba de guarda y de componente.
- **CA-03:** Dado un 401 de `GET /api/v1/admin/verificaciones`, cuando el panel lo recibe, entonces revoca la sesión local y vuelve al acceso. · Verificación: prueba del interceptor.
- **CA-04:** Dado un listado de `/api/v1/admin/verificaciones`, cuando la persona avanza, entonces el panel pide la página siguiente con el cursor y no repite elementos. · Verificación: prueba de componente.
- **CA-05:** Dada una respuesta correcta de `GET /api/v1/admin/verificaciones/{id}`, cuando el panel la recibe, entonces muestra el resultado con los campos del contrato y ninguno que el contrato no declara. · Verificación: prueba del servicio con el cliente TypeScript generado.
- **CA-06:** Dada una persona sin el permiso de la ruta, cuando intenta abrir la pantalla de `/api/v1/admin/verificaciones/{id}`, entonces la guarda la bloquea, el menú no la muestra y, si el servidor responde 403 `insufficient_permission`, aparece «Sin permiso» sin revocar la sesión. · Verificación: prueba de guarda y de componente.
- **CA-07:** Dado un 401 de `GET /api/v1/admin/verificaciones/{id}`, cuando el panel lo recibe, entonces revoca la sesión local y vuelve al acceso. · Verificación: prueba del interceptor.
- **CA-08:** Dadas las respuestas 404, 410 de `GET /api/v1/admin/verificaciones/{id}`, cuando el panel las recibe, entonces muestra el mensaje del catálogo de traducciones y conserva lo escrito; en 429 respeta `Retry-After` y no reintenta solo. · Verificación: prueba de componente por código.
- **CA-09:** Dada una respuesta correcta de `POST /api/v1/admin/verificaciones/{id}/decision`, cuando el panel la recibe, entonces muestra el resultado con los campos del contrato y ninguno que el contrato no declara. · Verificación: prueba del servicio con el cliente TypeScript generado.
- **CA-10:** Dada una persona sin el permiso de la ruta, cuando intenta abrir la pantalla de `/api/v1/admin/verificaciones/{id}/decision`, entonces la guarda la bloquea, el menú no la muestra y, si el servidor responde 403 `insufficient_permission`, aparece «Sin permiso» sin revocar la sesión. · Verificación: prueba de guarda y de componente.
- **CA-11:** Dado un 401 de `POST /api/v1/admin/verificaciones/{id}/decision`, cuando el panel lo recibe, entonces revoca la sesión local y vuelve al acceso. · Verificación: prueba del interceptor.
- **CA-12:** Dadas las respuestas 404, 409 de `POST /api/v1/admin/verificaciones/{id}/decision`, cuando el panel las recibe, entonces muestra el mensaje del catálogo de traducciones y conserva lo escrito; en 429 respeta `Retry-After` y no reintenta solo. · Verificación: prueba de componente por código.
- **CA-13:** Dada una acción `POST /api/v1/admin/verificaciones/{id}/decision`, cuando la persona la confirma, entonces el panel pide confirmación antes de enviarla, bloquea el botón mientras responde y muestra el resultado; el servidor registra la auditoría. · Verificación: prueba de componente.
- **CA-14:** Dada una respuesta correcta de `GET /api/v1/admin/reportes`, cuando el panel la recibe, entonces muestra el resultado con los campos del contrato y ninguno que el contrato no declara. · Verificación: prueba del servicio con el cliente TypeScript generado.
- **CA-15:** Dada una persona sin el permiso de la ruta, cuando intenta abrir la pantalla de `/api/v1/admin/reportes`, entonces la guarda la bloquea, el menú no la muestra y, si el servidor responde 403 `insufficient_permission`, aparece «Sin permiso» sin revocar la sesión. · Verificación: prueba de guarda y de componente.
- **CA-16:** Dado un 401 de `GET /api/v1/admin/reportes`, cuando el panel lo recibe, entonces revoca la sesión local y vuelve al acceso. · Verificación: prueba del interceptor.
- **CA-17:** Dado un listado de `/api/v1/admin/reportes`, cuando la persona avanza, entonces el panel pide la página siguiente con el cursor y no repite elementos. · Verificación: prueba de componente.
- **CA-18:** Dada una respuesta correcta de `POST /api/v1/admin/reportes/{id}/decision`, cuando el panel la recibe, entonces muestra el resultado con los campos del contrato y ninguno que el contrato no declara. · Verificación: prueba del servicio con el cliente TypeScript generado.
- **CA-19:** Dada una persona sin el permiso de la ruta, cuando intenta abrir la pantalla de `/api/v1/admin/reportes/{id}/decision`, entonces la guarda la bloquea, el menú no la muestra y, si el servidor responde 403 `insufficient_permission`, aparece «Sin permiso» sin revocar la sesión. · Verificación: prueba de guarda y de componente.
- **CA-20:** Dado un 401 de `POST /api/v1/admin/reportes/{id}/decision`, cuando el panel lo recibe, entonces revoca la sesión local y vuelve al acceso. · Verificación: prueba del interceptor.
- **CA-21:** Dadas las respuestas 404 de `POST /api/v1/admin/reportes/{id}/decision`, cuando el panel las recibe, entonces muestra el mensaje del catálogo de traducciones y conserva lo escrito; en 429 respeta `Retry-After` y no reintenta solo. · Verificación: prueba de componente por código.
- **CA-22:** Dada una acción `POST /api/v1/admin/reportes/{id}/decision`, cuando la persona la confirma, entonces el panel pide confirmación antes de enviarla, bloquea el botón mientras responde y muestra el resultado; el servidor registra la auditoría. · Verificación: prueba de componente.
- **CA-23:** Dada la pantalla «Panel de administración», cuando carga, está vacía, falla, no hay conexión o espera, entonces muestra cada estado con su texto. · Verificación: prueba de componente por estado.
- **CA-24:** Dados los datos de las personas y los enlaces de fotos, cuando se inspeccionan el almacenamiento del navegador, la consola y los reportes de errores, entonces no aparece ningún dato personal, token ni enlace firmado. · Verificación: prueba de componente y revisión de registros.
- **CA-25:** Dadas las pantallas de esta spec, cuando se evalúan, entonces cumplen contraste AA y se operan solo con teclado, con foco visible y etiquetas. · Verificación: prueba de accesibilidad del panel.
- **CA-26:** Dados los textos de esta spec, cuando se muestran, entonces salen del catálogo de traducciones del panel y los colores del tema, sin texto fijo. · Verificación: prueba de componente.

## 3. Alcance / No-alcance

**Dentro (panel web)**
- Pantalla «Panel de administración» (endpoints VER-03, VER-04, VER-05, REP-04, REP-05).
- Guardas por permiso, estados, confirmaciones y mensajes de error de cada ruta.

**Fuera**
- La app móvil: sus pantallas son de otras specs.
- La sesión del panel, el TOTP y los permisos: spec 023 y backend 033.
- La lógica del servidor y la auditoría: backend 053 y 033.

## 4. Contrato API y eventos
El panel **consume**; el contrato lo fija backend 053.

| Método y ruta | Uso en el panel | Cuerpo / parámetros | Respuesta | Errores que el panel distingue |
|---|---|---|---|---|
| `GET /api/v1/admin/verificaciones` | Cola de revisión del panel: verificaciones de identidad y recuperaciones de acceso | Query: tipo (identidad/recuperacion), estado, desde, hasta | 200 | 200; 401; 403 |
| `GET /api/v1/admin/verificaciones/{id}` | Abre una verificación; entrega enlaces de 5 minutos a las fotos y registra quién las abrió | Ruta: id | 200 | 200; 401; 403; 404; 410 (fotos ya destruidas) |
| `POST /api/v1/admin/verificaciones/{id}/decision` | Aprueba o rechaza con motivo; en una verificación destruye la llave de las fotos y en una recuperac… | Cuerpo: decision (aprobada/rechazada), motivo | 200 | 200; 400; 401; 403; 404; 409 |
| `GET /api/v1/admin/reportes` | Cola de moderación | Query: gravedad, estado, desde, hasta | 200 | 200; 401; 403 |
| `POST /api/v1/admin/reportes/{id}/decision` | Asigna la gravedad (la respuesta se deriva de ella: suspensión preventiva, ocultar, advertencia o m… | Cuerpo: gravedad (critica/alta/media/baja), motivo | 200 | 200; 400; 401; 403; 404 |

## 5. Modelo de datos local
No se guarda nada en el navegador: los tokens y los permisos viven solo en memoria (spec 023, R-03). Los datos de las personas y los enlaces firmados no se guardan ni se cachean; se descartan al cambiar de pantalla.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso que lo prueba |
|---|---|---|
| Acceder sin el permiso | Guarda por permiso en la ruta y el servidor lo vuelve a verificar | CA-02, CA-06, CA-10, CA-15, CA-19 |
| Sesión revocada con datos en pantalla | 401 revoca la sesión local | CA-03, CA-07, CA-11, CA-16, CA-20 |
| Datos personales o enlaces firmados filtrados | Nada en almacenamiento, consola ni reportes de errores | CA-24 |
| Acción destructiva por error | Confirmación previa y botón bloqueado mientras responde | CA-13, CA-22 |
| Pantalla inaccesible | Contraste AA y teclado | CA-25 a CA-26 |

## 7. Pantallas, textos y accesibilidad
| Pantalla | Estados | Endpoints | Permiso |
|---|---|---|---|
| Panel de administración | carga, con datos, vacío, error, sin conexión, espera | VER-03, VER-04, VER-05, REP-04, REP-05 | verification:review y reports:resolve |

**Mensajes:** los códigos `insufficient_permission`, `permissions_changed` e `invalid_session` usan los textos de la spec 023; los propios de esta spec van en el catálogo de traducciones del panel.

## 8. Pruebas, gates y límites
| Tipo | ¿Aplica? | Motivo / herramienta |
|---|---|---|
| Unitarias | Sí | Servicios con el cliente generado, guardas e interceptor |
| Componente | Sí | Cada pantalla y estado, teclado y contraste |
| Aceptación | Sí | CA-01 a CA-26 |
| Contrato | Sí | Cliente TypeScript generado contra `contracts/openapi.v1.json` (spec 006) |
| E2E de humo | Sí | Entrada al panel y apertura de la pantalla con el backend de pruebas |

Puertas de CI: lint, tipos, pruebas, build y E2E de humo del panel, `sdd_lint --trace 043` y análisis de dependencias.

## 9. Arquitectura y componentes
- `panel/src/app/features/revision-de-verificaciones-y-reportes/` con servicios sobre el cliente TypeScript generado, componentes de lista, detalle y acción, y rutas con el permiso en sus datos de ruta.
- Los componentes no usan `HttpClient` ni `innerHTML` (spec 003).

## 10. Dependencias con otras specs
- Backend 053 (contrato), backend 033 (sesión y permisos) y las specs 003, 006 y 023 del panel.
- Backend 025.
- Backend 031.
- Backend 033.

## 11. Definición de terminado
- Los criterios de aceptación están cubiertos por pruebas en verde y `sdd_lint --trace 043` sin faltantes.
- CI en verde, un par revisó el cambio y `Memoria.md` al día.
- Humo manual en el panel desplegado con una cuenta con el permiso.

## 12. Decisiones tomadas sin consulta
- **D-01:** Una pantalla de lista y detalle por recurso, con la acción en el detalle.
- **D-02:** Las acciones que cambian el estado piden confirmación; el servidor audita (spec 033).
- **D-03:** La cola de verificaciones incluye las recuperaciones de acceso (backend 039) con el filtro `tipo`.
- **D-04:** Al decidir un reporte el moderador elige la gravedad (crítica, alta, media o baja) y la respuesta se aplica según el Excel: suspensión preventiva, ocultar, advertencia o mediación.
- **D-05:** Las colas muestran los últimos 30 días por omisión y se paginan por cursor.

## 13. Riesgos y dudas abiertas
- Sin dudas abiertas: todas las decisiones quedaron resueltas en el cierre del 2026-11-13.
- Dependencias: el panel con doble factor y los permisos `verification:review` y `reports:resolve` (spec 023 y backend 033).

## Nota de enmienda (2026-11-30, ver las fotos)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-11-30 (ver las fotos)» de la sección Aprobación, y depende de la enmienda del mismo día de la spec 053 del backend (VER-06), también sin firma y con su PR sin fusionar. La aprobación original se conserva.
- **Motivo (KNOCK-86, HU-067):** el panel no podía mostrar las fotos porque el enlace de VER-04 entregaba el archivo cifrado. El backend 053 (enmienda 2026-11-30) ahora descifra en el servidor con la ruta `GET /api/v1/admin/verificaciones/{id}/fotos/{tipo}` y VER-04 entrega, por foto, una ruta firmada de 5 minutos.
- **Contrato:** se vendoriza la ruta nueva y se regenera el cliente TypeScript (spec 006). El resto de `contracts/openapi.v1.json` no se toca: lo trae el PR automático del contrato.
- **CA-05 (se lee así):** al abrir una verificación el panel conserva de cada foto solo el tipo, el vencimiento y el pase (`vence` y `firma` de la ruta); la ruta firmada no se guarda.
- **CA-24 (se lee así):** además de lo que ya dice, la foto vive solo en memoria como imagen del documento: no se guarda en almacenamiento, no se escribe en consola ni en reportes de errores, y se descarta al ocultarla, al decidir, al vencer su enlace y al salir de la pantalla.
- **CA-27:** Dada una verificación abierta, cuando la persona pulsa «Ver foto», entonces el panel pide esa foto con su pase, la muestra con texto alternativo y nada la pide antes; «Ocultar foto» la quita. · Verificación: prueba de componente y del servicio.
- **CA-28:** Dada una foto abierta, cuando vence su enlace, entonces el panel la oculta sola y avisa que hay que abrir la verificación de nuevo. · Verificación: prueba de componente.
- **CA-29:** Dadas las respuestas 403 `photo_link_invalid`, 404 `photo_not_found` y 410 `photo_link_expired` o `photos_destroyed` de `GET /api/v1/admin/verificaciones/{id}/fotos/{tipo}`, cuando el panel las recibe, entonces muestra el mensaje del catálogo de traducciones y ninguna imagen; en 429 respeta `Retry-After` y no reintenta solo. · Verificación: prueba de componente por código.
- **Pantalla:** cada foto tiene su botón «Ver foto» (una petición, una auditoría de quién la vio) y avisa que cada foto abierta queda registrada con el nombre de quien la abre.
- **Riesgos y dudas abiertas:** (1) La imagen se guarda en memoria como dirección `data:` porque la política de contenido del panel solo permite imágenes `self` y `data:`; usar `blob:` pediría cambiar el encabezado (decisión de José). (2) El contrato declara el cuerpo de la imagen como texto y el cliente generado lo tipa `string`: el servicio lo trata como `Blob` con una conversión explícita; corregir el tipo es del backend. (3) Quien tiene la pantalla abierta puede capturarla: el control es el registro del servidor. (4) El panel pide la foto con `Accept: image/jpeg` aunque el servidor responda PNG: el servidor no negocia el contenido.

## Nota de enmienda (2026-12-01, apelaciones y opiniones)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (apelaciones y opiniones)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-01: el panel entra en el alcance y debe completar la moderación de opiniones y la resolución de apelaciones. Hoy el panel no tiene pantalla para `POST /api/v1/admin/opiniones/{id}/ocultar` y `/mostrar` ni para `POST /api/v1/admin/apelaciones/{id}/resolucion`, y la cola de reportes no muestra a qué se refiere cada reporte. Depende de las enmiendas del 2026-12-01 de las specs 053 (PAN-01 y PAN-02), 060 (APE-01) y 061 (OPI-01) del backend; su contrato se vendoriza antes de implementar (spec 006).
- **PAN-F01 · Detalle de reporte:** desde la cola se abre el detalle (`GET /api/v1/admin/reportes/{id}`) con motivo, descripción, referencia, evidencia y, si la hay, la apelación con su texto. Allí se decide con REP-05, como hoy. Si `referencia.tipo` es `opinion`, ofrece «Ver opinión».
- **PAN-F02 · Detalle de opinión:** muestra calificación, texto, fotos y estado (`GET /api/v1/admin/opiniones/{id}`). Acciones «Ocultar» (pide un motivo de 8 a 300 caracteres) y «Mostrar», con confirmación previa. Solo con `reviews:moderate`.
- **PAN-F03 · Apelaciones de suspensión:** pantalla nueva con la lista (`GET /api/v1/admin/apelaciones`, filtro por estado, paginación por cursor), el detalle (PAN-F01) y la resolución «Aceptar» o «Rechazar» con confirmación (`POST /api/v1/admin/apelaciones/{id}/resolucion`). Muestra la marca «misma persona». Solo con `reports:resolve`.
- **PAN-F05 · Reportes de respuestas del asistente:** si `referencia.tipo` es `respuesta_asistente`, el detalle muestra la función y el texto reportado y avisa que la decisión no afecta ninguna cuenta (backend 053, PAN-04).
- **PAN-F06 · Recuperaciones:** el caso de recuperación de acceso muestra «actividad reciente: sí/no» y, si aplica, que la aprobación queda en espera y surte efecto a las 24 horas; un caso rechazado por el titular aparece como tal y no se puede aprobar (backend 039, SEL-03).
- **PAN-F04:** el menú muestra cada pantalla solo con su permiso, y la guarda bloquea la ruta sin él (como CA-02).
- **CA-E01 a CA-E04 (por cada una de las cuatro operaciones nuevas):** iguales a CA-01 a CA-04 y CA-08 de esta spec: campos solo del contrato, guarda y «Sin permiso» ante 403 sin revocar la sesión, 401 revoca y vuelve al acceso, cursor sin repetir elementos y mensaje del catálogo para 404, 409 y 422, respetando `Retry-After` en 429.
- **CA-E05:** Dada «Ocultar», «Mostrar», «Aceptar» o «Rechazar», cuando la persona confirma, entonces el panel pide confirmación antes de enviar, bloquea el botón mientras responde y muestra el resultado.
- **CA-E06:** Dado el texto de una apelación, de un reporte o de una opinión, cuando se inspeccionan el almacenamiento del navegador, la consola y los reportes de errores, entonces no aparece (como CA-24).
- **CA-E07:** Dadas las pantallas nuevas, cuando se evalúan, entonces cumplen contraste AA y se operan solo con teclado (como CA-25), con el estilo mínimo del panel (KNOCK-267).
- **Decisiones tomadas sin consulta:** el detalle de opinión se abre desde el reporte y no desde una lista propia de opiniones (alternativa: una cola de opiniones aparte, que el backend no ofrece).
- **No cambia:** verificaciones, catálogo, acceso ni sesión del panel.

## Aprobación
- [x] Revisor 1 — nombre: José Julián Hernández Hernández fecha: 2026-11-14
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-30 (ver las fotos) — nombre: Julián Hernández fecha: 2026-11-30
- [x] Enmienda 2026-12-01 (apelaciones y opiniones) — nombre: Julián Hernández fecha: 2026-12-01
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
