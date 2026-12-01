# Spec 051 — Sugerencia de oficio a partir de la foto de la solicitud, con análisis de imágenes de Azure

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Claves de trabajo:** KNOCK-266 · **Sprint:** 5 · **Responsable:** por asignar
> **Otra parte en:** knock-backend, spec 067 (allí están el texto del profesor, la comparación de servicios de Azure y la decisión principal; los nombres compartidos están en su §5.1)
> **Fuentes:** specs 015 (formulario de la solicitud, R-03, R-07 y R-10), 013 y 020 (fotos privadas), 002, 009, 014, 021 y 042 · backend 062 y 067
> **Skills:** `flutter-clean-architecture`, `api-client-contract`, `testing-strategy-frontend`, `security-core`

## 1. Objetivo
Que la función de aprendizaje automático administrada de Azure que fija la spec 067 se pueda usar y demostrar en el teléfono: la persona que no sabe qué oficio elegir toca «Sugerir oficio con mi foto», acepta enviar la foto, ve hasta tres oficios sugeridos y decide si usa alguno. La app no tiene modelo propio y no entrena nada: solo consume la ruta. Solo se implementa si se aprueba la 067 con su opción A.

**Qué es y qué no es** (se dice igual en pantalla, documentos y demostración): el etiquetado de la foto es aprendizaje automático preentrenado de Azure; la tabla que lo traduce a oficios, el respaldo por palabras de la descripción (spec 021 y backend 027) y el orden «Recomendadas» son **reglas**, y no se presentan como aprendizaje automático.

## 2. Historia y casos de prueba
**Historia:** Como persona que no sabe qué oficio necesita, quiero que Knock mire la foto de mi problema y me sugiera el oficio, para elegir más rápido.

- **CA-01:** Dado `SUGERENCIA_OFICIO` sin definir, entonces el formulario de la solicitud se ve y funciona como hoy y la app no llama a la ruta ni sube fotos antes de enviar la solicitud. · Verificación: prueba de widget.
- **CA-02:** Dada la función encendida, sesión y al menos una foto elegida en el paso «Qué pasa» (spec 015), cuando se muestra el paso, entonces aparece «Sugerir oficio con mi foto»; sin foto no aparece, y nada se envía mientras la persona escribe o elige fotos. · Verificación: prueba de widget.
- **CA-03:** Dado «Sugerir oficio con mi foto», cuando se toca, entonces se muestra primero el aviso de §7 (la foto se envía a un servicio de análisis de imágenes de Azure que la procesa fuera de México, solo si se acepta ahora, y Knock no la guarda para esto) con «Enviar la foto» y «No enviar»; «No enviar» no sube ni llama a nada. El consentimiento vale para esa única llamada y la app no lo recuerda. · Verificación: prueba de widget.
- **CA-04:** Dado «Enviar la foto», cuando se acepta, entonces la app usa la foto principal ya preparada (spec 015, R-03), la sube por el flujo de fotos privadas si aún no estaba subida y reutiliza ese mismo `archivoId` al enviar la solicitud (sin subirla dos veces), y llama **una sola vez** a `POST /api/v1/asistente/sugerencia-oficio` con `archivoId`, `consentimientoAnalisisFoto: true` y, solo si mide de 8 a 500 caracteres, el `texto` de la descripción. El botón queda deshabilitado mientras responde. · Verificación: prueba unitaria del controlador y de widget.
- **CA-05:** Dado `fuente = azure_vision` y `estado = sugerido`, entonces muestra hasta 3 oficios en el orden recibido, con el rótulo «Sugerencia automática» de §7 siempre visible, sin mostrar `puntaje` ni ningún porcentaje. · Verificación: prueba de widget.
- **CA-06:** Dado `fuente = sinonimos` y `estado = sugerido`, entonces muestra los oficios con el rótulo de reglas de §7 («coincide con las palabras de tu descripción») y **nunca** el rótulo de análisis de la foto ni la palabra «automática» o «inteligencia artificial». · Verificación: prueba de widget.
- **CA-07:** Dado `estado = sin_sugerencia` (`fuente = ninguna`), con cualquier `motivoRespaldo` (`disabled`, `unavailable`, `limit` o `no_match`), entonces muestra el texto neutro de §7 y la elección manual del oficio, sin nombrar el motivo ni reintentar. · Verificación: prueba de widget por motivo.
- **CA-08:** Dada una sugerencia, cuando la persona toca un oficio, entonces ese oficio queda elegido en el formulario (el mismo valor que el paso «Oficio» de la spec 015) y puede cambiarlo; sin tocar nada, el oficio elegido antes no cambia, y la sugerencia no envía ni crea la solicitud. · Verificación: prueba de widget.
- **CA-09:** Dados `404 photo_not_found`, `422` (`errors.consentimientoAnalisisFoto`, `errors.texto` o `errors.archivoId`), `413`, `429` (con `Retry-After`) o falta de red, entonces conserva lo escrito y las fotos, muestra el texto de §7 que corresponde, no reintenta sola y el formulario sigue funcionando; una falla al subir o confirmar la foto (moderación incluida) se trata como en la spec 015 (CA-22). Nunca muestra un resultado local como si fuera de Azure. · Verificación: prueba de widget por código.
- **CA-10:** Dado un `401`, entonces aplica el manejo de sesión de la spec 002. · Verificación: prueba unitaria.
- **CA-11:** Dados registros, caché, almacenamiento, borrador local y reportes de errores, entonces no aparecen la foto, las sugerencias, el `archivoId`, el texto de la descripción ni el hecho de haber aceptado el envío; la ruta queda fuera de la caché de respuestas y al cerrar sesión o descartar el borrador no queda nada de la sugerencia. · Verificación: prueba de seguridad del cliente.
- **CA-12:** Dados español e inglés, lector de pantalla y texto al 200 % en 320 × 640, entonces los textos salen del ARB, los controles miden 48 dp como mínimo, el aviso devuelve el foco al botón al cerrarse, el rótulo se lee junto a las sugerencias y el resultado se anuncia al lector. · Verificación: prueba de accesibilidad.
- **CA-13:** Dada la foto de la solicitud, cuando se pide la sugerencia, entonces la app no manda la foto por ninguna otra ruta que las de subida privada de la spec 015 (nunca a Azure ni a un tercero directamente) y no agrega ninguna dependencia de análisis de imágenes. · Verificación: prueba de seguridad del cliente y de dependencias.

## 3. Alcance / No-alcance
**Dentro:** el botón, el aviso de envío, la lista de sugerencias y su rotulado en el paso «Qué pasa» del formulario de la solicitud (spec 015), real o integrado en el diseño de la maqueta.

**Fuera**
- Modelo dentro del teléfono, entrenar o ajustar nada, voz, y analizar varias fotos (se usa la principal).
- Cambiar el orden de los pasos de la spec 015: la sugerencia se ofrece en el paso 2, con el paso 1 ya elegido; tomar «No sé cuál» como paso previo sería otra enmienda de la 015 (§13).
- La búsqueda por texto de Inicio (spec 021), que no cambia, y el asistente generativo (spec 042).
- Cambiar «Recomendadas», crear la solicitud sola o filtrar técnicos sin que la persona elija.

## 4. Contrato API y eventos
| Método y ruta | Cuerpo | Respuesta | Errores que la app distingue |
|---|---|---|---|
| `POST /api/v1/asistente/sugerencia-oficio` | `{ archivoId, consentimientoAnalisisFoto: true, texto? }` | `200 { estado: sugerido \| sin_sugerencia, fuente: azure_vision \| sinonimos \| ninguna, motivoRespaldo?, sugerencias[{ oficioClave, nombre, puntaje? }] }` | `400`, `401`, `404 photo_not_found`, `413`, `422`, `429` |

- La app solo lee `estado`, `fuente` y `oficioClave` y `nombre` de cada sugerencia; ignora `puntaje` y `motivoRespaldo` para decidir qué mostrar (CA-05 a CA-07).
- Con la función apagada en el servidor la respuesta es `200` con `fuente = ninguna`, no un error: la app muestra CA-07.
- Las subidas de fotos son las de la spec 015 (enmienda de rutas publicadas, backend 062); no cambian.
- El contrato lo fija la spec 067 y se vendoriza antes de implementar (spec 006), o se escribe a mano bajo las condiciones de la excepción vigente (ADR-007).

## 5. Modelo de datos local
Nada nuevo se guarda en el teléfono. La sugerencia, el `archivoId` y el consentimiento viven en memoria mientras el formulario está abierto. El borrador local de la spec 015 no los incluye; solo conserva, como siempre, el oficio que la persona haya elegido.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso |
|---|---|---|
| La foto sale a un tercero sin que la persona lo sepa | Aviso con destino y región, aceptación por llamada, sin recordarla | CA-03 |
| La foto o el texto quedan en el teléfono o en registros | Solo memoria; sin registros ni caché | CA-11 |
| La foto llega a Azure sin pasar por Knock | La app solo sube por la ruta privada de la 015; Azure lo llama el servidor | CA-13 |
| La persona cree que la sugerencia es segura o que las reglas son un modelo | Rótulo por fuente; nunca puntaje; elección manual | CA-05 a CA-08 |
| Envíos repetidos que gastan la cuota gratuita | Un envío a la vez, sin reintento y sin envío mientras escribe | CA-02, CA-04, CA-09 |
| Mostrar un oficio sin que la persona lo elija | La sugerencia no cambia nada hasta tocarla | CA-08 |

## 7. Pantallas, textos y accesibilidad
| Situación | Español | Inglés |
|---|---|---|
| Botón | Sugerir oficio con mi foto | Suggest a trade from my photo |
| Título del aviso | ¿Usar tu foto para sugerirte el oficio? | Use your photo to suggest the trade? |
| Cuerpo del aviso | Para sugerirte un oficio, Knock enviará esta foto a un servicio de inteligencia artificial de Microsoft (Azure) que la analiza fuera de México. Solo se envía si aceptas ahora y Knock no la guarda para esto. | To suggest a trade, Knock will send this photo to a Microsoft (Azure) artificial intelligence service that analyzes it outside Mexico. It is only sent if you accept now and Knock doesn’t keep it for this. |
| Acciones del aviso | Enviar la foto · No enviar | Send the photo · Don’t send |
| Rótulo `azure_vision` | Sugerencia automática a partir de tu foto, hecha con inteligencia artificial de Microsoft. Puede equivocarse; tú eliges. | Automatic suggestion from your photo, made with Microsoft artificial intelligence. It can be wrong; you choose. |
| Rótulo `sinonimos` | Coincide con las palabras de tu descripción. No es un análisis de tu foto. Tú eliges. | Matches the words in your description. It is not an analysis of your photo. You choose. |
| `sin_sugerencia` | No estamos seguros. Elige el oficio que mejor describa tu problema. | We’re not sure. Choose the trade that best describes your problem. |
| `404 photo_not_found` | No pudimos usar esa foto. Prueba con otra o elige el oficio. | We couldn’t use that photo. Try another or choose the trade. |
| `422`, `413` | No pudimos pedir la sugerencia. Revisa tu descripción y tu foto. | We couldn’t request the suggestion. Check your description and photo. |
| `429` | Hiciste muchas consultas. Espera {segundos} segundos. | Too many requests. Wait {segundos} seconds. |
| Sin red | La sugerencia no está disponible. Puedes elegir el oficio. | The suggestion isn’t available. You can choose the trade. |

El texto exacto del aviso sobre lo que conserva Azure de la imagen se completa con la documentación vigente de Microsoft antes de encender la función (backend 067, R-12); hasta entonces el cuerpo del aviso no se da por definitivo.

## 8. Pruebas, gates y límites
Unitarias (controlador, mapeo de fuentes y errores), widget (botón, aviso, tres fuentes, errores por código, idiomas, accesibilidad), seguridad del cliente y recorrido en teléfono contra el entorno desplegado, con una foto real de prueba. Puertas: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 051` (no basta como evidencia: cada CA debe tener su prueba por nombre), `codemap.py --check`.

## 9. Arquitectura y componentes
Se amplía la función de solicitudes de `app/lib/features/actividad/` (controlador del formulario y paso «Qué pasa») y su integración en la maqueta (`app/lib/features/maqueta/solicitudes_reales.dart`) con un puerto de sugerencia, su implementación sobre el transporte común y los textos. Reutiliza `subirFoto` y el mapa de fotos ya subidas del formulario. La ruta queda fuera de la caché de respuestas. El interruptor `SUGERENCIA_OFICIO` va en `core/config/`. Sin dependencia nueva, permiso ni cambio de manifiesto.

## 10. Dependencias con otras specs
- Backend 067 (ruta, topes y respaldo; sus interruptores son `SugerenciaOficio:Habilitado` y la variable de Terraform `enable_azure_vision`, ambos apagados), 062 y 020 (fotos privadas); frontend 002, 006, 009, 013, 014, 015, 020, 021 y 042. Según la spec 011, una función completa vale 5 puntos de la app.
- **Spec 015:** esta spec no la enmienda. La sugerencia es una función añadida en su paso 2 y reutiliza la foto ya preparada y la subida privada; sin ella la 015 no cambia. Subir la foto antes de enviar la solicitud ya es lo que la 015 dice (R-03); lo nuevo es que puede quedar subida sin que la solicitud se envíe, y su caducidad y borrado son del servidor (§13).
- **Aviso de privacidad:** debe decir que la foto se procesa en un servicio de Azure fuera de México solo si la persona acepta, y qué conserva Azure (spec 004, landing; backend 067, R-12). Esta spec no cambia el texto del aviso ni la spec 028.
- **Resto de la protección del cliente:** sin relación con 048, 049 y 050 ni con el encabezado de App Check (aplica igual a esta petición si `APP_CHECK` está encendido). Con 048, la pantalla del formulario no es sensible y se puede capturar.

| Interruptor al compilar | Valor por omisión | Dueño | Efecto |
|---|---|---|---|
| `SUGERENCIA_OFICIO` | apagado | esta spec | muestra el botón y llama a la ruta |

## 11. Definición de terminado
CA-01 a CA-13 con pruebas en verde, CI en verde, revisión de una persona, backend 067 aprobado, recurso de Azure autorizado y desplegado con la función encendida, aviso de privacidad actualizado, recorrido real en teléfono con foto y `Memoria.md` al día.

## 12. Decisiones pendientes de quien aprueba
- **D-01:** Depende de las decisiones D-01 a D-03 de la spec 067 (servicio de Azure, región fuera de México y quién autoriza el recurso). Sin ellas no se escribe código.
- **D-02:** ¿La compilación publicada lleva `SUGERENCIA_OFICIO` encendido? *Propuesta: solo cuando el servidor desplegado la tenga encendida, el aviso de privacidad esté actualizado y se haya probado.*
- **D-03:** ¿La sugerencia se ofrece también en un paso previo «No sé cuál» (HU-057)? Exigiría una enmienda de la spec 015. *Propuesta: no ahora; primero en el paso 2.*

## 13. Decisiones tomadas sin consulta, riesgos y dudas
- **Con botón y aceptación por llamada**, no automática al elegir la foto: se cuida la privacidad y la cuota gratuita.
- **En el paso 2 del formulario** y no en la búsqueda de Inicio, porque la ruta analiza la foto de la solicitud. Alternativa: un paso nuevo antes del oficio.
- **Se manda el texto de la descripción** solo para que el servidor pueda usar su respaldo por palabras; la foto es lo único que el servidor envía a Azure.
- **Riesgo:** una foto subida para la sugerencia puede quedar sin solicitud si la persona abandona el formulario; la app no tiene ruta para borrarla. Quien aprueba debe confirmar con backend 062/067 que los archivos sin usar caducan y se borran.
- **Riesgo:** un modelo general de etiquetas no está entrenado para oficios; puede acertar poco (backend 067, R-13 mide cuánto).
- **Sin probar:** nada contra el servidor desplegado; el recurso de Azure no existe todavía.
- **Estimación sin medir:** 4 a 6 horas de app y pruebas, sin contar CI, revisión ni despliegue.

## Nota de enmienda (2026-11-29, decisiones pendientes)

- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (decisiones pendientes)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** la spec está Aprobada y §12 sigue sin registro de respuesta; la app ya tiene la función detrás del interruptor.
- **E-01:** D-01 depende de D-01 a D-03 de la spec 067 del backend, que allí siguen redactadas como propuestas: **pendiente**. D-02 (publicar con `SUGERENCIA_OFICIO` encendido) y D-03 (paso previo «No sé cuál», que exigiría enmendar la spec 015): **pendientes**. · Responsable: José Julián Hernández Hernández (quien aprueba).
- **E-02:** Mientras tanto `SUGERENCIA_OFICIO` sigue apagado por omisión (CA-01) y no hay paso «No sé cuál».
- **Nota de hecho:** D-01 dice «sin ellas no se escribe código», y el código de la app ya existe con el interruptor apagado (Memoria, 2026-11-28). Quien aprueba lo acepta al firmar o lo pide retirar.

## Nota de enmienda (2026-12-01, redacción del aviso de la foto)

- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-12-01 (redacción del aviso)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta.
- **Motivo:** en pruebas con un teléfono real, el título «¿Enviar tu foto a un servicio de Azure?» no se entiende para quien no conoce el nombre del proveedor.
- **Cambio:** el título, el cuerpo del aviso y el rótulo `azure_vision` (§ de textos) dicen «inteligencia artificial de Microsoft (Azure)» y explican para qué se usa la foto. Se conserva lo que exige el aviso de privacidad: se menciona al proveedor, el análisis ocurre fuera de México, solo se envía si la persona acepta y no se guarda para esto.
- **Sin cambio:** botón, acciones, condiciones de envío, contrato y rótulos `sinonimos` y `sin_sugerencia`.

## Aprobación
- [x] Revisor 1 — nombre: Julián Hernández fecha: 2026-11-28
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-29 (decisiones pendientes) — nombre: Julián Hernández fecha: 2026-11-29
- [x] Enmienda 2026-12-01 (redacción del aviso) — nombre: Julián Hernández fecha: 2026-12-01
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
