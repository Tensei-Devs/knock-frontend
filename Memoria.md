# Memoria — knock-frontend

## 2026-12-04 — Desde «Avisos», la visita y Trabajo se abren yendo a la pestaña (specs 034 y 045, KNOCK-288)
- **Qué cambió:** tocar un aviso de visita ya no apila la pantalla sobre «Avisos»; va a ella. La reputación se sigue apilando.
- **Por qué:** «Avisos» está encima de las pestañas y apilar una ruta de las pestañas repetía su página: el navegador quedaba roto. Lo destapó el recorrido real en tablet.
- **A evitar:** `push` hacia una ruta del `StatefulShellRoute` desde una pantalla que está encima de él; las pruebas de navegación deben montar las pestañas.

## 2026-12-04 — La bandeja usa la pantalla de destino, no el nombre del evento (specs 034 y 029, KNOCK-288)
- **Qué cambió:** el destino, el icono y «No fui yo» de cada aviso de la bandeja salen de `destino.pantalla` y `destino.id`.
- **Por qué:** el backend (044) guarda en `tipo` la categoría (`visitas`, `seguridad`, `sistema`) y la app buscaba el nombre del evento: con datos reales el recordatorio, la visita bloqueada y la opinión nueva no abrían nada y «No fui yo» no aparecía. Las pruebas pasaban porque simulaban un `tipo` que el servidor nunca envía; lo destapó el paso 23 del recorrido real.
- **Decisión:** la cuenta y el técnico no disponibles comparten icono porque el servidor no los distingue. El recorrido real exige el dispositivo en la zona America/Mexico_City.
- **A evitar:** escribir pruebas con respuestas del servidor que no se hayan comprobado contra el backend.

## 2026-12-03 — Chat en vivo solo por WebSocket (spec 026, KNOCK-288)
- **Qué cambió:** el canal `/hubs/chat` salta la negociación y usa solo WebSocket.
- **Por qué:** mensajería corre con dos réplicas en la evaluación y no hay afinidad de sesión.
- **A evitar:** subir mensajería a dos réplicas con una app publicada que aún negocie.

## 2026-12-02 — Aviso de privacidad: comprobación de integridad activa y trazabilidad (specs 004, 014 y 026, KNOCK-288)
- **Qué cambió:** el aviso `/privacidad/` dice que la versión publicada de Android activa App Check con Play Integrity, que el servidor no la exige y que sin token la petición sale igual; sigue en 1.2 con fecha 2026-12-02. Notas de enmienda sin firma en las specs 004, 014 y 026.
- **Por qué:** el texto decía «Hoy no está activa»; la versión no sube porque el tratamiento ya estaba descrito y subirla obliga a cambiar Identidad y la app.
- **A evitar:** publicar la app con `APP_CHECK=true` antes de que el aviso esté publicado y sin el recorrido de CA-09 de la spec 050; anunciar la fijación de certificado o la política de teléfono modificado como activas.
## 2026-12-02 — Identidad visual del panel administrativo (spec 023, KNOCK-75)

- El panel reutiliza los SVG oficiales y Nunito de la landing, con su licencia OFL. Los tokens de marca siguen el tema del sistema y se comparten entre navegación, pantallas públicas, filtros, formularios, tablas y estados. Los recursos son locales. El cambio se limita a la presentación y las pruebas de navegador.
- Se conservan las secciones y sus puntos de entrada. Métricas sigue como entrada pendiente de menú. Opiniones se abre desde los reportes que la referencian.
- Pasaron lint, comprobación de tipos, 221 pruebas de Angular, 11 de arquitectura y el build. El aviso existente por el tamaño inicial se mantiene (533.40 kB). Las pruebas de navegador adjuntan capturas con datos ficticios al informe de Playwright en CI. Chromium, Firefox y Chrome instalado no pudieron iniciarse localmente, por lo que la comparación visual previa queda pendiente.

## 2026-12-02 — Seguridad móvil: bloqueo local, fijación de certificado, teléfono modificado y diagnóstico de App Check (specs 048B, 049 y 050, KNOCK-288)
- **Qué cambió:** (1) **Bloqueo local** (048, parte B): ajuste «Bloquear Knock…» en Configuración, pantalla de bloqueo por encima del router, vuelve a pedirse tras 60 s en segundo plano o al arrancar, «Cerrar sesión» siempre disponible y apaga el bloqueo; solo se guarda `knock.bloqueo.activo` en el almacén seguro. (2) **Fijación de certificado** (049, enmienda sin firma): `FIJACION_TLS=exigir` limita la confianza del origen de la API a 8 raíces (DigiCert y Microsoft) con caducidad `FIJACION_TLS_VENCE`, vuelve a la validación normal si falla la configuración y no cubre el chat en vivo; `OBSERVAR_TLS` mide en conexión aparte. (3) **Teléfono modificado** (049): canal `knock/integridad` con cinco señales, política `POLITICA_DISPOSITIVO` (`observar` por omisión, `aviso`, `limitar`). (4) **App Check** (050): no se reescribió; con `DIAGNOSTICO_SEGURIDAD=true` anota si hubo token.
- **Dependencia nueva (evaluada):** `local_auth` 3.0.2, BSD-3-Clause, editor flutter.dev, con `local_auth_android` 2.3.1, `local_auth_darwin` 2.0.5, `local_auth_windows` 2.0.2 y `local_auth_platform_interface` 1.1.0 (mismo repositorio flutter/packages, misma licencia). Sin envío de datos a un proveedor ni costo. Falta su `pkg:pub` en `allow-dependencies-licenses` de `ci-pr.yml` y en `security/exceptions.yaml` (EXC-002): archivos protegidos, requieren autorización.
- **Decisión:** el juego de raíces solo trae raíces públicas con su huella SHA-256 y su fuente; las de Azure se contrastaron con el listado oficial por SHA-1 y la de Microsoft TLS Root G2 por su llave pública contra la cadena que sirve el gateway (2026-12-02: hoja, Microsoft TLS G2 RSA CA OCSP 04, Microsoft TLS RSA Root G2, DigiCert Global Root G2). Una comprobación en vivo con el contexto fijado dio `coincide`.
- **Decisión:** la política de dispositivo es proporcionada: el riesgo `alto` (root, firma distinta o app depurable) avisa o limita solo la verificación de identidad y la descarga de datos; claves de prueba y otro instalador (el teléfono con microG) valen `medio` y no cambian nada; `sin_dato` nunca suma riesgo.
- **A evitar:** encender `FIJACION_TLS` en la publicada sin las cinco condiciones de la spec 049 §9 y sin renovar `FIJACION_TLS_VENCE` en cada publicación; fijar la hoja o una intermedia; bloquear por las señales.
- **Pendiente:** firmar la enmienda de la spec 049; autorizar la licencia de `local_auth` en el CI; recorrido en teléfono (huella, PIN, segundo plano, microG); pantalla de diagnóstico (049, CA-11); pasar `APP_CHECK`, `FIJACION_TLS` o `POLITICA_DISPOSITIVO` en `publish-android.yml` (protegido); registrar la app en App Check y el aviso de privacidad (landing) con la biometría y la comprobación con Google. Sin compilar APK ni emulador: solo `flutter analyze`, formato y pruebas dirigidas.
## 2026-12-02 — Recorrido en teléfono: pasos 19 a 28 (KNOCK-288, specs 034, 012, 029, 042 y 036)
- **Qué cambió:** `recorrido_real_test.dart` pasa de 18 a 28 pasos, solo en pruebas (la app no cambia). 19 y 20: un aviso por categoría y el consentimiento de promociones se cambian, se leen de nuevo del servidor y se restauran (034 AVI-A4, 012 TEM-01/02 hasta el `PUT`). 21: exportación de datos (029 CA-10 a CA-12; se omite con `EXPORTACION_DE_DATOS` apagado). 22: «Usar en mi solicitud» (042 USO-01). 23: recordatorio de visita en la bandeja (034 CA-E03; se omite con su motivo si el servidor no lo genera en 3 minutos). 24: «Dejar de ser técnico» (036 PRO-A1/A2; el paso 06 vuelve a registrar al técnico en la siguiente corrida). 25 a 28, con un tercer número de prueba (`E2E_NUEVO_NUMERO` y `E2E_NUEVO_CODIGO`, opcional): registro sin datos precargados, baja programada y cancelada, «Eliminar ahora» (029 CA-E03/E05) y rechazo del inicio de sesión posterior. «Usar borrador» (042 USO-02) y «Sugerir respuesta» (USO-03) se anotan como subpasos de los pasos 10 y 14, que son los que tienen el chat abierto.
- **Decisión:** `ConfigRecorrido` ganó `nuevoNumero` y `nuevoCodigo`, con las mismas reglas de rango ficticio y distintos de los otros dos; se ocultan en los mensajes. `_paso` acepta `_Omitir` para omitir con motivo a media ejecución, y `_subpaso` reúne lo que antes hacía a mano la sugerencia de oficio. `ejecutar_evaluacion.ps1` espera 28 pasos: 1 a 18 deben ser OK; 19 a 28 pueden ser OMITIDOS con motivo, no FALLO; `-Interactivo` guía las verificaciones manuales.
- **A evitar:** dar por probado el recorrido: no se ha ejecutado en teléfono. Se desconoce cómo rechaza el servidor el inicio de sesión de una cuenta eliminada (el paso 28 espera un error visible en el campo del código o un aviso rojo) y si deja reutilizar el número.
- **Pendiente (manual guiado):** push en segundo plano, suscripción a temas de FCM, recordatorio como push, SMS real y selfie e INE reales. La etiqueta de puntos es `puntos-app-0` (solo pruebas), según la spec 011 R-03.

## 2026-12-02 — Moderación de reportes, opiniones y apelaciones (spec 043, KNOCK-133)

- Se reutilizan las operaciones generadas del contrato que incluye el backend #513. El panel abre detalles de reportes con referencia, evidencia y apelación. Las respuestas reportadas del asistente muestran su función y texto, junto con el alcance de la decisión.
- El permiso `reports:resolve` abre la cola de apelaciones y su detalle. El permiso `reviews:moderate` habilita el enlace a la opinión desde el reporte y protege su ruta. La resolución, ocultación y restauración piden confirmación y bloquean el envío hasta la respuesta.
- El detalle de recuperación muestra si hubo actividad reciente y cuándo surte efecto una aprobación en espera. Los casos rechazados por la persona titular ya no ofrecen aprobar.
- El panel abre los enlaces temporales de fotos y evidencia por HTTPS y sin referencia del panel. Los textos se muestran con interpolación y quedan en memoria de la pantalla. Con el proveedor actual, el backend #513 devuelve evidencia de reporte vacía porque falta la lectura de esos archivos. La marca «Misma persona» de la cola llega con las apelaciones resueltas.
- Queda pendiente el humo desplegado con permisos reales, doble factor y datos de prueba. La prueba de navegador simula la API.
- Validación local del panel: 212 pruebas Angular y 11 de arquitectura aprobadas, cobertura de 91.28 % de líneas y 80.31 % de ramas. Build aprobado con aviso de tamaño inicial de 531.84 kB y 8/8 pruebas de humo en Chromium.

## 2026-12-01 — Eliminar ahora, dejar de ser técnico, temas de FCM, texto de IA en los campos y avisos nuevos (specs 029, 036, 012, 042 y 034, KNOCK-288)
- **Qué cambió:** «Eliminar ahora» en el paso 2 de eliminar la cuenta (`POST /me/eliminacion/inmediata`, confirmación `ELIMINAR`, mismo SMS si la sesión pasa de 24 h, 409 explicado); tras el 202 se cierra la sesión, se desuscriben los temas, se borran la caché, los avisos elegidos y el celular recordado y se vuelve a la previa con «Tu cuenta se eliminó…». «Dejar de ser técnico» en Mi negocio (`DELETE /tecnicos/me`, `ELIMINAR`; tras el 204 `esTecnico = false`, sesión abierta, caché del perfil de técnico borrada). Suscripción a los temas `promociones`, `encuestas` y `recomendaciones` según `GET /me/consentimientos` con sesión y permiso (reconcilia al abrir, al iniciar o cerrar sesión, al cambiar el permiso y tras cada `PUT`); prefijo `KNOCK_TEMAS_PREFIJO`. «Usar en mi solicitud», «Usar borrador» y «Sugerir respuesta» / «Usar en el mensaje». Avisos `visita_recordatorio`, `cuenta_no_disponible` y `tecnico_no_disponible` en la bandeja.
- **Decisión:** los repositorios nuevos se escribieron a mano (`eliminarAhora`, `dejarDeSerTecnico`) con `enviarJson`, porque el cliente generado aún no trae las rutas. Cuando el contrato del backend se fusione hay que pasarlos al cliente generado (ADR-007 vence el 15-dic).
- **Decisión:** `FuenteFcm` y `ServicioNotificaciones` ganan `suscribirTema` y `desuscribirTema`. Un tema cuya desuscripción falla se recuerda en el almacén seguro (`knock.temas.suscritos`) y se reintenta en la siguiente reconciliación (TEM-03); sin poder leer los consentimientos no se toca nada.
- **Decisión:** el formulario de cotizar no tiene campos de tiempo, día ni nota (la nota no existe mientras no haya moderación y el día es una lista de fechas), así que «Usar borrador» pone solo el precio (dentro de los topes de la app) y muestra el resto aparte, con «Reportar respuesta». «Sugerir respuesta» usa el asistente existente (`POST /asistente/conversaciones`) con los últimos mensajes del chat, sin operación nueva. Las notas de IA usadas siguen con «Reportar respuesta» hasta que se envía lo que las contiene.
- **Decisión:** `cuenta_no_disponible` y `tecnico_no_disponible` solo se muestran (icono y texto del servidor); tocarlos los marca leídos y no navega ni ofrece acciones (CA-E04). `visita_recordatorio` abre la visita del cliente (`/actividad/visita/{destino.id}`) y, al técnico, Trabajo. Las preferencias por categoría ya usaban `GET/PUT /me/preferencias-avisos`.
- **A evitar:** dar por probado el borrado completo: lo que no vive en el teléfono (otros servicios) lo termina el servidor y la app no promete que haya terminado.
- **Pendiente:** el push de `visita_recordatorio` no tiene evento en la carga del aviso (solo la bandeja); la guarda del modo tienda no cambió porque no se agregaron rutas.

## 2026-11-30 — Al cerrar sesión no quedan datos de la cuenta anterior en la interfaz (specs 002 y 026, KNOCK-100)
- **Qué cambió:** al cerrarse la sesión con servidor, el router pide a la maqueta olvidar nombre, colonia, código postal, dirección, foto y registro de técnico que tenía en memoria (`PantallasMaqueta.olvidarCuenta`), por cualquier camino de cierre.
- **Por qué:** «Mi cuenta» solo rellena el nombre cuando está vacío, así que la cuenta siguiente veía el nombre y la colonia de la anterior, y el registro de técnico decía «Ya tienes cuenta de técnico».
- **A evitar:** copiar datos de la cuenta a un estado global sin borrarlos al cerrar la sesión.
- **Pendiente:** otros datos de ejemplo de la maqueta en memoria (guardados, contactos, avisos) no se revisaron aquí.
## 2026-11-30 — El técnico del recorrido va antes que la solicitud (KNOCK-100)
- **Qué cambió:** en `recorrido_real_test.dart` el técnico entra, se registra y enciende «Disponible hoy» (pasos 05 y 06) antes de que el cliente cree la solicitud (07 y 08); si ya es técnico se pregunta con `GET /tecnicos/me` y antes de abrir Trabajo se espera a que la app tenga la pestaña.
- **Por qué:** en la corrida del 30-nov el alta fue después de la solicitud y el reparto no podía incluirlo (`disponibleHasta` nace apagado y la ampliación es a los 15 minutos).
- **A evitar:** leer `esTecnicoProvider` justo al abrir la app: se llena cuando responde el servidor.
- **Pendiente:** no se ha vuelto a correr en teléfono. La corrección de la app que conserva la pestaña Trabajo (KNOCK-48) ya está en sprint-05 y los pasos de Trabajo dependen de ella.

## 2026-11-30 — Recorrido automático en teléfono contra desarrollo (KNOCK-100)
- **Qué cambió:** `app/integration_test/recorrido_real_test.dart` recorre cliente y técnico contra el backend de desarrollo con números de prueba de Firebase; es opcional y se omite sin los `E2E_*` (ver `app/README.md`). No cambia código de la app. Dependencia de desarrollo declarada: `image_picker_platform_interface` 2.11.2 (equipo de Flutter, BSD-3-Clause; ya entraba como transitiva y en EXC-002), para sustituir el selector de fotos del sistema.
- **Decisión:** la entrada usa `appVerificationDisabledForTesting` solo en el arnés y solo con números del rango ficticio; los datos llegan por `--dart-define-from-file` desde un archivo fuera del repositorio.
- **A evitar:** dar el recorrido por probado: no se ha ejecutado en teléfono ni contra el backend.
- **Pendiente:** primera corrida en un teléfono con las cuentas de prueba y ajustar lo que falle.
## 2026-11-30 — Foto del perfil público del técnico (spec 036, KNOCK-302)
- **Qué cambió:** en «Tu perfil público» (datos reales), «Subir foto» / «Cambiar foto» elige una foto, la sube con `SubidaDeFotosApi` como `perfil` (backend 032; sin metadatos), toma la `url` https de la confirmación (`subirPublica`) y la guarda con un `PUT tecnicos/me` que lleva solo `fotoUrl`. El perfil público (`PerfilPublicoReal`) muestra la foto con su etiqueta accesible, y `Av` acepta una foto remota (`photoUrl`) encima de las iniciales.
- **Decisión:** la foto se guarda sola y no toca lo que la persona esté escribiendo en el formulario. Va tras el interruptor `SUBIDA_DE_FOTOS`: apagado, sigue el aviso «Tu foto se cambia después». No hay «Quitar foto»: el backend no acepta `fotoUrl` vacío.
- **A evitar:** guardar en `fotoUrl` una dirección que no venga de la confirmación (el backend solo acepta su host de imágenes); probarlo contra el entorno desplegado sin el interruptor encendido.

## 2026-11-30 — KNOCK-303 · Volver a pedir
- Desde el detalle, el permiso del servidor habilita la apertura del formulario con oficio, descripción y franja. La fecha queda sin elegir. Si es a domicilio se requiere seleccionar una dirección guardada. Las fotos se agregan de nuevo.
## 2026-11-30 — La pestaña Trabajo sigue ahí después del alta de técnico (specs 026 y 036, KNOCK-48)
- **Qué cambió:** si `GET /me` dice `esTecnico: false`, la app pregunta por el perfil de técnico (`GET /tecnicos/me`) antes de quitar la pestaña: con perfil la deja, con 404 la quita y ante otro error no la cambia. El rol se olvida al abrir o cerrar sesión.
- **Por qué:** el alta guarda el perfil en Mercado y nada en el backend pone `usuarios.esTecnico` en verdadero; al recargar el perfil tras el alta, la app quitaba Trabajo y la bandeja del técnico no se pedía.
- **A evitar:** tomar `GET /me` como única fuente del rol mientras Identidad no reciba el alta.
- **Pendiente (decide una persona):** que el backend marque `esTecnico` al registrar (también lo usan la suspensión preventiva, spec 059, y la recuperación de acceso); hecho eso, esta consulta sobra. La spec 026 dice que el rol sale de `GET /me`: falta su enmienda.
## 2026-11-30 — Buscar dice que no salió cuando el servidor rechaza la colonia (spec 021, KNOCK-66)
- **Qué cambió:** ante `colonia_not_found`, además de «Elegir mi zona» (CA-17), la pantalla muestra «La búsqueda no está disponible en este momento» con Reintentar.
- **Por qué:** en el recorrido real contra dev la colonia ya estaba elegida y el servidor la rechazaba por un defecto suyo (se corrige en el backend); la pantalla solo pedía elegir la zona y volver a elegirla daba el mismo resultado.
- **A evitar:** tratar todo rechazo del servidor como un dato que falta en la persona.

## 2026-11-30 — Criterios restantes de perfil, horarios y exploración (spec 036, KNOCK-57 y KNOCK-90)
- **Corregido:** la lista de Inicio y el mapa guardan en memoria la última copia y la muestran con su fecha sin conexión (CA-08, CA-16); las sugerencias ya muestran cargando, vacío y falla con reintento, y su 401 no toca la sesión (CA-10, CA-50); el 422 de la lista usa el catálogo de errores; los estados vacíos de lista, Buscar, perfil, Trabajos reales, Trabajo y oficios del registro tienen reintento; «Tu perfil público» cambia los oficios; un servicio popular abre la solicitud con categoría y texto (HU-014, CA2).
- **Decisión:** las copias de lista y mapa comparten el almacén en memoria del perfil público, que se vacía al abrir o cerrar sesión; la clave de la lista no lleva coordenadas. El texto del servicio popular es su nombre: el contrato no trae otra frase.
- **A evitar:** nombrar varios criterios como `CA_036_17_21_25` (la traza solo reconoce el identificador completo de cada uno).
- **Pendiente (decide una persona):** CA-12 pide copia de las sugerencias y la spec 021 (R-05) prohíbe guardar lo buscado; CA-55 «Mi negocio» hoy es un grupo de accesos sin datos que cargar; CA-58 pide ARB en pantallas de la maqueta cuyos textos siguen la spec 045; la foto del perfil necesita que la subida de fotos devuelva la dirección pública.
## 2026-11-30 — Entradas al asistente, aviso y App Check para publicar con todo encendido (specs 042, 050 y 004, KNOCK-288)
- **Qué cambió:** el chat del técnico abre «Resumen de la conversación», «Borrador de cotización» y «Bitácora del trabajo»; «Cotizar» abre «Rango de precio» e «Iniciar trabajo», la bitácora (el `solicitudId` sale del resumen de Trabajo, `VisitaProxima`). Todo solo con `ASISTENTE_IA`, sesión y API; resumen y borrador, además, solo en conversaciones abiertas. El aviso 1.1 dice cómo son hoy las notificaciones y la descarga de datos, y que el resumen y el borrador envían a Azure OpenAI el texto del chat, con mensajes del cliente (backend PR 484). De la spec 050 entran el interruptor `APP_CHECK` (apagado), el puerto `ProveedorDeAppCheck` y el encabezado en el transporte común (CA-01 a CA-05, CA-07 y CA-08).
- **Decisión:** el aviso se corrige sin subir de versión porque la 1.1 no se ha publicado (el sitio sirve la 1.0) y la versión va atada a la app y al backend. No se agrega `firebase_app_check`: sus tres paquetes exigen ampliar EXC-002 y `ci-pr.yml`, que son protegidos; sin él, `APP_CHECK` encendido no manda nada.
- **A evitar:** creer que encender un interruptor enciende la función. Hoy responden 503 el resumen y el borrador (hasta fusionar y desplegar el PR 484 del backend), la verificación (sin almacén de fotos) y la exportación nunca queda lista (sin almacén); el push registra el teléfono pero no se muestra nada (spec 024, T-09 y T-10); el bloqueo desde el chat necesita el backend promovido, o el cliente pierde el bloqueo que hoy tiene.
- **Pendiente:** autorizar la excepción de licencias; promover la landing y el backend; cambiar `publish-android.yml`; recorrido en teléfono (incluido CA-09 de la 050).

## 2026-11-30 — La espera por 429 del asistente ya no detiene la app (specs 009, 042 y 051, KNOCK-99)
- **Qué cambió:** `ClienteConEspera` separa dos esperas: un 429 de `/asistente/*` hace esperar solo a esas rutas; un 429 de cualquier otra sigue deteniendo todas. `DemasiadosIntentosFailure` lleva el `code`, y las pantallas del asistente muestran el texto del límite diario solo con `ai_daily_limit_reached`.
- **Decisión:** la spec 009 (R-09, CA-06) prohíbe reintentar antes de `Retry-After` y no fija el alcance; la 042 (D-04) y la 051 (CA-09) piden que el flujo manual siga disponible tras un 429 del asistente. El tope de 1 hora de la espera no cambia.
- **A evitar:** una sola marca de espera para toda la app: un límite de una función opcional deja sin servicio al resto.
- **Pendiente:** la revisión de José de la lectura de CA-06; el límite diario también hace esperar a bitácora y rango, que no usan IA.

## 2026-11-30 — Criterios restantes del asistente de IA (spec 042, KNOCK-99, KNOCK-106 y KNOCK-107)
- **Qué cambió:** el repositorio del asistente usa `AsistenteApi` del cliente generado (las cinco rutas ya están en el contrato); resumen, rango y bitácora vacíos muestran «Reintentar»; «Atrás» de las pantallas del asistente sale del ARB. Pruebas nuevas por ruta, código de error, estado, idioma y accesibilidad. El interruptor `ASISTENTE_IA` sigue apagado.
- **Decisión:** la respuesta se sigue leyendo a mano (no con los modelos generados) para rechazar lo que no cumple el contrato. En la bitácora vacía, «Reintentar» desaparece al escribir, para no borrar lo escrito.
- **A evitar:** leer el OK de la traza en CA-23 y CA-25 como «Cotizar» e «Iniciar trabajo» integradas: se prueban las vistas propias del asistente, que ningún enlace abre todavía. Encender el asistente sin revisar el 429: `ClienteConEspera` detiene **todas** las llamadas de la app hasta una hora y no distingue `ai_daily_limit_reached`.
- **Pendiente:** el backend `sprint-05` no tiene conversaciones ni referencia de mercado para el asistente (ASI-02 a ASI-04 responden 503); integrar rango y bitácora en «Cotizar» e «Iniciar trabajo» requiere una enmienda; humo en teléfono.

## 2026-11-29 — Mi actividad con estados, último mensaje y páginas (spec 020, KNOCK-69 y KNOCK-73)
- **Avance:** Actividad de la maqueta pide `GET /solicitudes` de 20 en 20 con el cliente generado y trae la página siguiente al llegar al final o con «Cargar más». Separa «En curso» y «Terminados»; cada tarjeta muestra la etiqueta y la acción de su estado (§7), el último mensaje y los no leídos de `GET /conversaciones`, y el vacío invita a pedir la primera cotización. 429, 5xx y las demás fallas se avisan con su texto en Actividad y en Conversaciones, sin reintento automático.
- **Decisión:** la regla (orden, acción por estado y resumen de mensajes) vive en `domain/`; la pantalla es la de la maqueta (spec 045, E-01 y E-03), no se modifica `actividad_screen.dart`. La spec pide la ruta `/actividad/solicitud/:id/cotizaciones`; en la maqueta su equivalente es `/m/comparar/:id`. El resumen de mensajes lee como máximo 5 páginas y se vuelve a pedir cuando cambia el contador del servidor.
- **A evitar:** dar por hecho que los parámetros de la consulta van en minúsculas (el cliente generado manda `Limit` y `Cursor`); guardar en disco el último mensaje o el nombre.
- **Pendiente:** «Volver a pedir» desde la tarjeta abre el detalle hasta que la spec 025 prellene el formulario; falta el recorrido en `integration_test` y en un teléfono con datos de prueba (T-09). Una solicitud de un oficio que la maqueta no dibuja (distinto de `mec`, `plo` y `ele`) sigue sin mostrarse.

## 2026-11-30 — Pruebas por ruta de la cuenta y de la recuperación de acceso (spec 029, KNOCK-104)
- **Qué cambió:** pruebas con identificador para CA-04 (confirmar el cambio de número), CA-06 (409 y 429 al confirmar, con el código conservado), CA-08 (enmienda 2026-11-29: un 401 de `POST /recuperacion-acceso` sale sin token y no cierra la sesión que hubiera), CA-09 (429 en la recuperación), CA-22 (cancelar la eliminación), CA-25 («Mis datos»: carga, falla, sin conexión y vacío con «Reintentar») y CA-26 (recuperación sin conexión que se reintenta). Solo cambia `app/test` y el estado de las tareas.
- **Por qué:** la traza (`sdd_lint.py --trace 029`) los daba sin prueba y el comportamiento ya existía.
- **A evitar:** leer CA-08 como el resto de los 401: esa ruta es pública y su 401 no dice nada de la sesión; «Mis datos» solo carga las direcciones (spec 030), que es lo único con estados propios.
## 2026-11-30 — Pruebas de estados, idiomas y accesibilidad de la spec 040 (KNOCK-92)
- **Qué cambió:** pruebas nombradas para CA-03, CA-04, CA-26, CA-29 a CA-36 y CA-T01 de la agenda, la cita, las hojas de cancelar, «El cliente no estaba», terminar, «No se terminó» y calificar. Sin conexión, cada hoja conserva lo escrito o elegido y el mismo botón vuelve a enviar; la agenda muestra carga, error y vacío con «Reintentar» y su 403 sale del catálogo en español e inglés.
- **Corregido al probar CA-36:** el botón de cerrar de toda hoja medía 44 dp y no tenía etiqueta (ahora 48 dp y «Cerrar»); a 320 dp con texto al 200 % se desbordaban la fila del técnico de la visita y los chips de motivo (ahora envuelven).
- **A evitar:** leer «Reintentar» en las hojas como un botón aparte: es el mismo botón de confirmar, que se reactiva tras un error.
- **Pendiente:** el recorrido con técnico y cliente reales y T-20 (borrado local al cerrar sesión no tiene prueba nueva aquí).
## 2026-11-30 — Avisos dentro de la app: textos en ARB y pruebas de contrato (spec 034, KNOCK-105)
- **Qué cambió:** «Avisos» y «Qué avisos recibir» tomaban sus textos fijos en español del código; ahora salen de los ARB en español e inglés (CA-18). Pruebas nuevas por ruta del repositorio (CA-01, CA-06, CA-09, CA-11), de idioma y de 48 dp con texto al 200 % (CA-19).
- **A evitar:** volver a escribir texto en `avisos_reales.dart` (`textoDeTipo` ahora recibe `AppLocalizations`).
- **Pendiente:** CA-14, CA-15 y CA-16 (Mi cuenta, Inicio y Configuración con carga, vacío, falla y «Reintentar»): esas pantallas solo alojan el contador de la campana, que sin datos o con falla no muestra nada, y la bandeja ya tiene sus estados (CA-13). Falta decidir si el contador debe mostrar un texto con «Reintentar» antes de tocarlo; no se inventó.
## 2026-11-29 — Pruebas por criterio de aceptación en la app (KNOCK-266)
- **Qué cambió:** pruebas nuevas o ampliadas para 69 criterios de las specs 012, 015, 017, 019, 024, 025, 028, 029, 031, 032 y 034 a 042: cierre de sesión ante un 401 por ruta, ausencia de consola, registros y reportes de errores, privacidad de la zona, manifiesto y baja del dispositivo antes de cerrar sesión. Solo cambia `app/test`.
- **Por qué:** la traza estricta (`sdd_lint.py --trace`) los daba sin prueba.
- **A evitar:** poner el identificador de un criterio en una prueba que no lo verifica; quedan sin prueba los criterios cuyo código falta (por ejemplo, specs 024 y 017) y las rutas públicas de 029 CA-08 y 036 CA-10.

## 2026-11-29 — Ventana segura en las pantallas sensibles (spec 048, parte A, KNOCK-266)
- **Qué cambió:** `MainActivity` agrega el método `ventanaSegura` al canal `knock/pantalla` (pone o quita `FLAG_SECURE`; `capturaEnRecientes` y `modoNoche` no cambian). En Dart, `core/plataforma/ventana_segura.dart` tiene el puerto, su versión de Android y un contador compartido (`contadorDeVentanaSeguraProvider`) que marca al entrar a la primera pantalla sensible y desmarca al salir de la última; `core/widgets/pantalla_sensible.dart` es el envoltorio que lo usa al montarse y al quitarse. El interruptor `BLOQUEO_CAPTURAS` (`core/config/bloqueo_de_capturas.dart`) viene encendido por omisión. Se marcaron: `/entrar/codigo` y el paso del código de la entrada de la maqueta; la visita del cliente (`VisitaScreen` y `/m/visita/:id`) y la captura del código del técnico (`/m/tecnico/iniciar/:vid`); `/m/tecnico/verificacion/enviar` y el ejemplo de `/m/tecnico/verificacion`; `/m/privacidad`, `/m/eliminar/1` y `/m/eliminar/2`; las hojas «Mis datos», cambio de número o recuperación y formulario de dirección (`hoja(..., sensible: true)`); y las direcciones (`DireccionesReales` y `DireccionAlPedirReal`).
- **Por qué:** spec 048 §7 y las enmiendas firmadas de las specs 016 y 018 (ventana segura). El contador evita que una hoja, un diálogo o una segunda pantalla sensible desmarquen la ventana antes de tiempo; al regresar o cerrar sesión el router quita las pantallas y el contador llega a cero.
- **A evitar:** llamar al canal `ventanaSegura` directamente desde una pantalla (siempre por `PantallaSensible`); definir `BLOQUEO_CAPTURAS` en un flujo de publicación (`CA_048_04` lo revisa en `publish-android.yml`); marcar el chat, la búsqueda, las cotizaciones, el perfil público, los avisos o «Mi casa y mi auto» (CA-02). Una pantalla sensible que quede montada debajo (otra pestaña o una ruta encima) mantiene la marca. Falta el recorrido en un teléfono (captura rechazada en la publicada y permitida con `BLOQUEO_CAPTURAS=false`) y la parte B.

## 2026-11-29 — «Reintentar» en la referencia de mercado (spec 038, CA-13, KNOCK-109)
- **Qué cambió:** la tarjeta de referencia de mercado del formulario de cotizar muestra «Reintentar» cuando la petición falla o no hay conexión, y vuelve a pedir la referencia al tocarlo (`ref.invalidate` del proveedor). Pruebas `CA_038_13` (sin conexión y 500); el 403 de `CA_038_F02` comprueba que ahí no aparece.
- **Decisión:** no se ofrece con 403 ni 404, porque repetir no cambia el resultado. Se reutiliza la clave `bloqueosReintentar`, la que ya usa la misma pantalla. Sigue sin reintento automático (el proveedor tiene `retry: null`).
- **A evitar:** dar T-07 por terminada: mientras carga, la tarjeta no muestra texto (CA-13 pide un texto por estado).

## KNOCK-67 y KNOCK-70 · Resumen de Trabajo y cliente generado
- La pestaña real consulta la bandeja existente y el resumen autenticado con `TrabajoApi`. El resumen lee visitas, cotizaciones, nivel y calificación. Terminadas se abre plegada y pagina de 20 en 20, sin repetir identificadores ni descartar la página visible si falla la siguiente.
- Tras el PR #199, la cancelación usa `CancelacionApi`. Se conservan el mapeo de 409 y la espera del transporte autenticado. La ruta y `puedeVolverAPedir` siguen en el contrato ya integrado.
- Las direcciones se muestran solo para visitas vigentes a domicilio. El resumen es de memoria y se invalida al cambiar de sesión. La ausencia del cliente, la llegada, la terminación y el envío de una cotización invalidan el resumen.

## 2026-11-29 — Contrato de la API de knock-backend b44f272 sobre sprint-05 (spec 006, KNOCK-220)
- **Qué cambió:** se trae a `sprint-05` el commit automático del contrato (antes solo en el PR #175 hacia `develop`) y la prueba `CA-006-01` acepta que un mapa requerido (`additionalProperties`) se genere como `this.x = const {}`, igual que las listas.
- **Por qué:** `distribucion` (reputación) es el primer mapa requerido del contrato. El contrato combinado con el `sprint-05` del backend del 2026-11-29 es idéntico al de `b44f272`.
- **A evitar:** editar `app/packages/knock_api` a mano; el cambio trae rupturas respecto al contrato anterior y necesita la etiqueta `contrato-incompatible`, que pone el Tech Lead.
## 2026-11-29 — Trazabilidad caso ↔ prueba sin falsos OK (KNOCK-266)
- **Qué cambió:** `sdd_lint.py --trace` exige `CA_NNN_NN` con límite de dígito, reconoce `CA-E01`, `CA-08a`, las filas TC y las tablas CA, y falla con cero casos, sin pruebas o con casos sin prueba. El mantenedor autorizó modificar el script. El CI no cambia.
- **Por qué:** daba OK por subcadenas, por casos sin número de spec o con cero casos.
- **A evitar:** citar un caso sin el número de la spec y leer el OK de la traza como cobertura: solo reconoce nombres. Las specs que quedan en rojo no se corrigen en este cambio.

## 2026-11-29 — Enmienda propuesta de ADR-007: propuesta de reprogramación (KNOCK-119)
- **Qué cambió:** ADR-007 agrega una enmienda, sin firma, que permite leer a mano solo `propuestaReprogramacion { fechaHora, propuestaPor, venceEn }` en `GET /api/v1/visitas/{id}`, contra el backend en el commit `7087f375`. El vencimiento (2026-12-15) no cambia y no se agregan operaciones. En la spec 040 se corrige la frase de estado de la enmienda del 2026-11-27, que ya estaba firmada.
- **Por qué:** sin el campo la app no muestra la fecha propuesta; el contrato generado (#175) aún no puede fusionarse.
- **A evitar:** usar el campo antes de la firma de la enmienda; leer otros campos que no estén en `contract/api-89d9be3`; dejarlo escrito a mano cuando el cliente generado ya lo traiga.
## 2026-11-29 — Excepciones autorizadas y permiso de avisos de las notificaciones push (spec 012, KNOCK-60)
- **Decisión:** José Julián Hernández Hernández autorizó la ampliación de EXC-002 (`firebase_messaging` 17.1.0, `firebase_messaging_platform_interface` 4.12.0 y `firebase_messaging_web` 4.4.0, BSD-3) y EXC-006 (`deprecated_member_use` solo en `getToken` y `deleteToken`; responsable: Guillermo Rangel, vence 2027-01-25). `POST_NOTIFICATIONS` se declara en el manifiesto de la app y `CA_028_09` fija los tres permisos (spec 028, CA-E02); la prueba `CA_009_03` de la spec 009, que también fija la lista, se actualiza igual.
- **Por qué:** el backend envía a `message.token`, y la spec 028 pide fijar cada permiso en la tarea que lo agrega.
- **A evitar:** suprimir otros avisos del analizador con EXC-006; asumir que el manifiesto fusionado tiene solo los permisos del manifiesto de la app (el de `firebase_messaging` suma `WAKE_LOCK` y `ACCESS_NETWORK_STATE`).

## 2026-11-29 — Mostrar y responder la propuesta de reprogramación (KNOCK-119, spec 040, ADR-007 enmienda 2026-11-29)
- **Avance:** la visita real del cliente lee `propuestaReprogramacion { fechaHora, propuestaPor, venceEn }` de `GET /api/v1/visitas/{id}` (mapeo a mano según la enmienda del ADR-007, #181). Si la propuso el técnico, muestra «Proponen mover la cita al {fecha} a las {hora}» con «Aceptar» y «Rechazar» (una sola petición a `reprogramar/respuesta`, luego relee la visita). Si la propuso el cliente, solo muestra la fecha y que espera respuesta. Sin el campo sigue el aviso de CA-R01.
- **Decisión:** la fecha se muestra en la hora de Ciudad de México con `ZonaMexico.horaCivil`, no la del teléfono. El 409 `no_pending_proposal` se avisa con un toast (`visitaPropuestaCerrada`) porque al releer la propuesta desaparece y un mensaje dentro del bloque se perdería. Un `propuestaPor` distinto de `cliente`/`tecnico` o una fecha inválida es `DatosInvalidosFailure`. La propuesta no se guarda en la copia sin conexión.
- **A evitar:** fusionar antes de la firma de la enmienda 2026-11-29 del ADR-007; leer otros campos fuera de `contract/api-89d9be3`; dejar el mapeo a mano cuando el cliente generado (#175) traiga el campo. La vista del técnico (`VisitaDelTecnico`) todavía no muestra la propuesta.
## 2026-11-29 — Enmiendas propuestas a las specs de la app tras la auditoría (KNOCK-266)
- **Qué cambió:** notas de enmienda **sin firma** en 006 (excepción ADR-007), 026 (el contrato ya trae `/me`, sesiones, `refresh` y `logout`), 028 y 048 (lista de permisos con `POST_NOTIFICATIONS`), 045 (E-08 sustituye a E-02 y E-05 en el rótulo; cita a la spec 027) y 048 a 052 (estado de las decisiones D-xx con responsable). No se toca el ADR-007: su enmienda va en el PR #181.
- **Por qué:** son cambios de contenido normativo en specs aprobadas; requieren la firma de quien aprueba.
- **A evitar:** fusionar esta rama sin las líneas firmadas; programar con base en ellas antes de la firma.

## 2026-11-29 — Correcciones editoriales de las specs de la app tras la auditoría (KNOCK-266)
- **Qué cambió:** las 26 notas de enmienda que decían «sin firma» o «propuesta» ahora dicen «FIRMADA (fecha)» según su línea de Aprobación (sin cambiar su contenido); 048 y 052 (encabezado y §10) y la nota de `Memoria.md` sobre 016, 018, 028, 033 y 047 ya no dicen «sin firma»; «Borrador» obsoleto reemplazado por «Aprobada» en 016, 018, 019, 020, 024, 025, 028, 033, 047 y en los `plan.md`; 036 y 040 dejan de decir que sus enmiendas de backend están sin firma; las tablas de `task.md` de 001, 002, 008, 009, 010, 012, 018, 019, 020, 029, 032 a 035, 037 a 042 y 046 reflejan las pruebas con identificador de criterio que existen en `origin/sprint-05`; 016 T-01, T-03, T-05 y T-07, 022 T-01 y T-04 dejan de estar «bloqueadas»; 045 deja de citar `rotulo_no_tapa_test.dart` (retirada por E-08) y de decir «apagada por defecto»; «spec 013» ambigua pasa a «backend 013»; 012 anota que su estado real es el doble; las filas base de 015, 016 y 018 reemplazadas por una enmienda firmada quedan marcadas y 021 y 030 ya no dicen «sin fusionar».
- **Por qué:** la auditoría de las specs de la app (2026-11-29) encontró que el texto de estado no coincidía con las líneas de firma ni con el código; es corrección editorial, no cambia ningún requisito ni criterio aprobado (los cambios normativos van en una enmienda aparte, sin firmar).
- **A evitar:** marcar «hecha» una tarea sin una prueba con identificador de su criterio o el archivo citado; dejar «propuesta sin firma» en una nota cuya línea ya está marcada; editar contenido normativo de una spec aprobada sin enmienda.

## 2026-11-27 — Editar mi perfil de técnico con datos reales (KNOCK-57, spec 036, enmienda del perfil propio)
- **Avance:** «Tu perfil público» (`/m/tecnico/perfil`) abre con `GET /api/v1/tecnicos/me` y guarda con `PUT /api/v1/tecnicos/me` solo los campos cambiados (CA-G01): nombre, negocio, años, descripción, radio (a domicilio) o dirección del taller (en taller). Si la lectura falla o da 404 no hay formulario (CA-G02). Debajo quedan los servicios y horarios reales. Sin sesión o sin API sigue la maqueta.
- **Decisión:** el cálculo de cambios (`cambiosDelPerfil`) y la validación (`erroresDeEdicion`) viven en el dominio con los límites del backend 046 (nombre de 2 a 80, negocio hasta 60, años de 0 a 60, descripción hasta 300, dirección de 8 a 200). Vaciar el negocio o la descripción envía `""`, que el servidor usa para quitarlos (lo que no llega queda igual). Los saltos de línea se envían como espacios, porque el servidor rechaza los caracteres de control (422). Nada del perfil se guarda en disco ni en caché (`FutureProvider.autoDispose`); la dirección no se registra.
- **A evitar:** enviar el perfil completo en el `PUT` (pisa datos que la app no ve) o mostrar el formulario con una lectura fallida.
- **Pendiente:** textos en el ARB (hoy en español, como `horarios_reales.dart`), editar oficios y foto, prueba de 48 dp y prueba contra el backend desplegado.
## 2026-11-28 — Bloquear desde el chat, por conversación (spec 052, KNOCK-266)
- **Avance:** con `BLOQUEO_EN_CHAT` encendido (apagado por omisión), el menú del chat ofrece «Bloquear» al cliente y al técnico, con o sin visita, y sustituye al flujo por visita (CA-12). Confirma, manda un solo `POST /api/v1/me/bloqueos/conversaciones/{id}` sin cuerpo, relee la conversación una vez y ofrece «Deshacer» 10 s (`DELETE /api/v1/me/bloqueos/{bloqueoId}`). «Personas bloqueadas» suma la sección «Bloqueadas desde un chat» (`GET /me/bloqueos/conversaciones`, 20 por página), con la etiqueta tal cual llega.
- **Decisión:** 404 y 422 del bloqueo dan el mismo `NoEncontradoFailure` y en el chat se leen como «Esta conversación ya no está disponible.», sin tipo nuevo en el `Failure` sellado. El chat usa el repositorio directamente y luego invalida la lista, para no pedirla desde la conversación. `/me/bloqueos` queda fuera de la caché de respuestas (también la lista de la 033). El `SnackBar` de «Deshacer» lleva `persist: false`: con acción, Flutter lo deja fijo.
- **A evitar:** mandar identificadores de persona, completar la etiqueta o mostrar el `bloqueoId`; cerrar u ocultar la conversación por cuenta de la app.
- **Pendiente:** el recorrido con dos cuentas contra backend 066 desplegado (las rutas aún no existen) y encender el interruptor (D-01).
## 2026-11-28 — Sugerir el oficio con la foto de la solicitud (spec 051, KNOCK-266)
- **Avance:** con `SUGERENCIA_OFICIO` encendido (apagado por omisión), el paso «Qué pasa» del formulario de la maqueta ofrece «Sugerir oficio con mi foto» si hay sesión, API, subida de fotos y al menos una foto. Pide permiso cada vez (aviso de Azure fuera de México), sube la foto principal con la misma subida que usa la solicitud y llama una vez a `POST /api/v1/asistente/sugerencia-oficio`. Muestra hasta tres oficios con el rótulo de su fuente (Azure o reglas) o el texto neutro; tocar uno lo elige.
- **Decisión:** la subida se guarda en el mapa `_subidas` del formulario, así que la solicitud reutiliza el mismo `archivoId`. Solo se ofrecen los oficios que el catálogo del formulario conoce (`cats`), porque `crearSolicitudReal` lo exige. El aviso es un `AlertDialog` con `scrollable: true` para que al 200 % no se desborde. Se programó con la spec 067 del backend aprobada (opción A, Azure AI Vision); D-02 y D-03 de la 067 tocan el encendido y el recurso, no el código.
- **A evitar:** pedir la sugerencia sola al elegir la foto, mostrar el `puntaje` o llamar «automática» a la sugerencia por reglas.
- **Pendiente:** el recorrido en teléfono con foto real contra backend 067 desplegado, el texto definitivo del aviso con lo que conserva Azure (067, R-12) y encender el interruptor (D-02).

## 2026-11-28 — Borradores de specs 048 a 052: protección del cliente, chat y Azure (KNOCK-266)
- **Cambio:** specs en estado Borrador, sin código ni dependencias: 048 (capturas y bloqueo local), 049 (certificado y señales de teléfono, solo observación), 050 (App Check en observación), 051 (sugerencia de oficio a partir de la foto de la solicitud, con el análisis de imágenes de Azure) y 052 (bloquear desde el chat por conversación, nueva). Acompañan a las specs 065 a 067 del backend.
- **Enmiendas** en specs aprobadas (hoy firmadas; ver las líneas de Aprobación de cada spec): 016 y 018 (ventana segura en lugar de «sin `FLAG_SECURE`»), 028 (lista de permisos del manifiesto con `USE_BIOMETRIC`), 033 y 047 (bloqueo desde el chat). Valen desde que una persona firmó su línea.
- **Nombres acordados:** interruptores al compilar `BLOQUEO_CAPTURAS` (encendido por omisión), `OBSERVAR_TLS`, `OBSERVAR_DISPOSITIVO`, `DIAGNOSTICO_SEGURIDAD`, `APP_CHECK`, `SUGERENCIA_OFICIO` y `BLOQUEO_EN_CHAT` (apagados); encabezado `X-Firebase-AppCheck`; servidor `AppCheck__Modo` (`off` u `observe`).
- **Dueños de cambios nativos:** 048 es dueña de `FlutterFragmentActivity`, `USE_BIOMETRIC` y el canal `knock/pantalla`; 049 usa el canal `knock/integridad` sin tocar manifiesto ni Gradle; 050 y 051 no tocan el manifiesto.
- **A evitar:** presentar la observación como un control activo; llamar aprendizaje automático al respaldo por palabras o a «Recomendadas»; mostrar el `puntaje` como acierto; activar «Aplicar» de App Check en Firebase; capturar con la compilación publicada pantallas marcadas como seguras (usar la de demostración).

## 2026-11-27 — Referencia de mercado al cotizar (KNOCK-109, spec 038, enmienda de la referencia)
- **Avance:** el formulario de cotizar (`cotizar_real.dart`) muestra una tarjeta con `GET /api/v1/cotizaciones/referencia-mercado?oficio={clave}&tipoTrabajo={tipo}`: con `mercado` el rango y la mediana, con `categoria` además «Referencia general del oficio.» y con `sin_datos` el aviso. «Usar este rango» solo aparece con `p25 < p75`; cambia el formulario a rango con esos montos y no envía nada. Textos `cotizarReferencia*` en es/en.
- **Decisión:** la solicitud ahora guarda `oficioClave` (de `oficio.clave`) para la consulta. La referencia se vuelve a pedir al cambiar el tipo de precio y se descarta al salir (`autoDispose`, sin reintento automático). Una falla solo muestra el mensaje del catálogo: nunca impide cotizar (CA-F02).
- **A evitar:** mostrar de cuántas cotizaciones sale (el servidor no lo da) o bloquear el envío cuando la referencia falla.
- **Pendiente:** CA-07 (copia sin conexión con su fecha) y prueba contra el backend desplegado.
## 2026-11-27 — Pantalla del chat (KNOCK-72, spec 047)
- **Cambio:** se abre una conversación desde la lista, desde «Preguntar» en la comparación y desde «Chatear» en «Solicitudes nuevas»; muestra el historial por páginas, recibe en vivo por el canal que ya existía, envía, marca leído y muestra el motivo de cierre. Las rutas de conversaciones quedan fuera de la caché. Sin dependencias nuevas.
- **Decisiones:** el aviso del servidor queda fijo arriba; antes de reenviar un mensaje sin respuesta se relee y solo cuenta como entregado uno propio que no existiera al enviarlo; si al reconectar la primera página no enlaza con lo que había, se empieza desde ella para no dejar huecos.
- **Corregido tras una revisión independiente del código:** se relee en cada unión al canal (también la primera); lo confirmado por otro envío no cuenta como llegada del que falló; antes de un envío nuevo se concilia lo que quedó sin respuesta; con la conversación tapada o la app en segundo plano no se marca leído; la detección de huecos ya no depende del orden de llegada; al cerrar sesión se borran también los textos propios.
- **Cambio en una prueba previa:** la de la spec 045 exigía que las cotizaciones reales no ofrecieran «Preguntar»; la spec 047 lo agrega.
- **Pendiente:** probar contra dev con dos cuentas (el envío depende de la moderación encendida) y la revisión de una persona. «Ver su perfil» no aparece al entrar desde la lista porque la conversación no trae el identificador del técnico; bloquear o reportar antes de elegir requiere cambios del backend.
## KNOCK-70 — Visita existente tras intentar cancelar
- Ante un conflicto por cita confirmada, se vuelven a pedir el detalle y la comparación. «Ver mi visita» usa el identificador devuelto por la comparación y abre el recorrido real de visita o taller. El botón de cancelación queda deshabilitado.
- La prueba de widget CA-05 cubre la recarga, el enlace y la navegación. Queda ejecutarla con Flutter.

## KNOCK-70 — Espera al cancelar
- La hoja de cancelación deshabilita la confirmación durante el `Retry-After`. La espera desbloquea el botón, sin reenviar la petición. El transporte existente controla el intervalo si la persona vuelve a abrir la hoja.
- La hoja anuncia los segundos de espera del 429 y ofrece «Reintentar» ante validación rechazada o un fallo del servicio. Las pruebas de widget cubren el aviso y el botón. Queda ejecutarlas con Flutter.
## KNOCK-71 — Permiso para volver a pedir
- El repositorio real conserva el permiso del detalle de la solicitud, con falso por omisión. Solo un booleano verdadero del servidor habilita el permiso.
- Pendientes de la spec 025: conectar el permiso al formulario, conservar el prellenado con las reglas del borrador y verificar el recorrido con fotos privadas en un entorno de pruebas.

## 2026-11-26 — Lista y globo REST de conversaciones (KNOCK-73, spec 020)
- **Avance parcial:** con sesión y API, las pantallas de mensajes de cliente y técnico usan la lista real paginada. El globo existente en Actividad y Explorar consulta el contador del servidor, con tope visual `9+` y etiqueta semántica; al volver de la lista vuelve a consultar. El controlador borra datos ante 401 o cambio de sesión.
- **Sin inventar protocolo:** como el hub disponible no publica el evento de no leídos de la spec, se muestra «Sin conexión» en la lista y el contador no recibe actualizaciones en vivo. Las conversaciones no se abren ni se marcan leídas: esas pantallas esperan aprobación. El globo aún no está en todas las pestañas.
- **Pruebas:** widgets verifican ambas pantallas, contador y etiqueta, y paginación; pruebas del controlador verifican limpieza y respuesta tardía. Pendientes CA-13, CA-14 completos, accesibilidad ampliada, dispositivo y backend desplegado.

## 2026-11-26 — Paginación del dominio de conversaciones (KNOCK-73)
- **Avance:** el repositorio envía `limit=20` y el cursor del contrato; el controlador concatena páginas sin repetir ids y descarta respuestas tardías al limpiar. Once pruebas focalizadas y `flutter analyze` pasan.
- **Límite:** sigue sin conexión a pantallas, sesión ni hub; `sdd_lint --trace 020` reporta tres faltantes y las coincidencias por nombre no prueban CA-13 ni CA-14 completos.

## 2026-11-26 — REST de conversaciones, avance parcial (KNOCK-73)
- **Avance:** repositorio con lectura de la primera página, contador y marca de lectura según el contrato de #110; probado con API simulada.
- **Límite:** no está conectado a pantalla ni sesión; falta implementar la consulta de páginas siguientes y el hub real. La marca no debe ejecutarse hasta que exista una pantalla aprobada que muestre realmente los mensajes. No se envían mensajes.

## 2026-11-26 — Fundamentos de conversaciones (KNOCK-73, spec 020)
- **Avance parcial:** se recuperaron en una rama limpia las entidades y el controlador en memoria existentes, sin integrar red ni pantalla. El controlador descarta respuestas posteriores a su limpieza y conserva los datos ante un fallo.
- **Tiempo real bloqueado:** el `ChatHub` de `origin/develop` del backend consultado solo une salas de visita y no implementa `noLeidos` ni `UnirseAConversacion`. La spec 030 del backend está aprobada y el contrato de #110 incluye las rutas REST; la lectura de mensajes y su pantalla dependen de la enmienda sin firma del #131.
- **SignalR:** la evaluación preliminar de `signalr_netcore` 1.4.4 indica licencia MIT y sin avisos OSV en la consulta del 2026-11-26; faltan revisión transitiva e interoperabilidad. No se agregó ninguna dependencia.
- **Pendiente:** repositorio, interfaz, integración de sesión, protocolo real y pruebas completas de CA-13 y CA-14. No presentar el controlador aislado como integración terminada.
## 2026-11-26 — Spec 042: asistente de IA apagado (KNOCK-266)
- **Decisión:** interruptor de compilación `ASISTENTE_IA` (apagado por omisión). Encendido y con sesión y API, `/m/asistente` usa `POST /asistente/conversaciones`; las pantallas de resumen, borrador, rango y bitácora viven en `/m/tecnico/asistente/...`. Una respuesta con `origen` distinto de `proveedor` se rotula como plantilla. Apagado no se llama a la API y las pantallas de ejemplo dicen, con sesión, que no las generó una IA.
- **Pendiente:** recurso de Azure OpenAI (T-00); enlazar las rutas del técnico cuando haya chat y trabajos con identificadores reales; foto en el turno del asistente; sin probar contra el backend desplegado.
## 2026-11-26 — Mapa real y filtros de técnicos (KNOCK-55, spec 036)
- **Cambio:** el mapa de Inicio pide `GET /mapa/tecnicos` con los límites y el zoom de la cámara y pinta los grupos; un grupo de varios acerca y uno solo abre su perfil. La lista suma orden y, con ubicación, distancia y radio.
- **Pendiente:** filtro por colonia, copia sin conexión del mapa (CA-16), accesibilidad de los pines, dispositivo y backend desplegado.
## 2026-11-26 — «Trabajo», cliente ausente y terminar servicio (KNOCK-118, KNOCK-266, spec 040)
- **Cambio:** con sesión y API, «Trabajo» muestra la agenda real sin datos de ejemplo; la visita confirmada ofrece «El cliente no estaba» y la visita en curso «Terminar servicio». Las fotos se suben con propósito `trabajo` tras el interruptor `SUBIDA_DE_FOTOS` (apagado: no se puede terminar).
- **Pendiente:** solicitudes nuevas, enviadas y terminadas (spec 019, PR #101 y #102); reprogramar y cancelar del lado del técnico; llegada (KNOCK-85); dispositivo y backend desplegado.

## 2026-11-26 — Seguridad y accesibilidad de reputación (KNOCK-94)
- **Verificado:** un 401 seguido de renovación rechazada borra la sesión mediante el transporte real con API simulada; otro caso comprueba que los datos anteriores dejan de mostrarse. El reintento cumple etiquetas y objetivo táctil Android y la vista soporta texto al 200 % en la prueba.
- **Pendiente:** verificar la navegación hasta la entrada en el router completo y la accesibilidad en dispositivo; no se ha probado contra el backend desplegado.
## 2026-11-26 — Lista real de técnicos en Inicio (KNOCK-55, spec 036)
- **Cambio:** con sesión y API, Inicio consulta `GET /tecnicos` y muestra la lista paginada con filtros por oficio, disponibilidad y verificación, estados de carga, vacío y error con reintento; una tarjeta abre el perfil real mediante el puente existente de Explorar.
- **Mapa:** se ocultan los pines de ejemplo en ese modo y se avisa que el mapa de expertos aún no está disponible. No se fabrican coordenadas; faltan límites reales de cámara y conectar `GET /mapa/tecnicos`.
- **Reutilización:** se usaron el repositorio ya existente, `PaginasPorCursor`, `provDeTecnico` y la pantalla de perfil real; el controlador y el widget nuevos son necesarios para conectar la lista de Inicio.
- **Pendiente:** filtros adicionales del contrato, prueba en dispositivo y backend desplegado, estados y accesibilidad completos, y mapa real.

## 2026-11-26 — Filtros del repositorio de búsqueda (KNOCK-55)
- **Avance:** se agregan los parámetros de lista y los límites del mapa exactamente como los declara el contrato; una prueba HTTP verifica sus nombres y valores.
- **Pendiente:** no hay conexión con pantalla ni captura de límites reales del mapa; no se solicitaron posiciones inventadas y no está listo para PR.

## 2026-11-26 — Estados de Mi reputación (KNOCK-94)
- **Verificación adicional:** pruebas de widget comprueban carga, cero opiniones sin promedio inventado y copia fechada ante pérdida de conexión, además del error y reintento que ya se probaban.
- **Pendiente:** 401 hasta la navegación de entrada, accesibilidad ampliada, ejecución en dispositivo y backend desplegado. El linter de trazabilidad no sustituye esas pruebas.

## 2026-11-26 — Reputación propia (KNOCK-94, spec 036)
- **Cambio:** la pantalla «Mi reputación» consulta `GET /tecnicos/me/reputacion` con el transporte autenticado y muestra el promedio, total, distribución y nivel del servidor. No usa el id de persona ni intenta consultar opiniones propias sin id de técnico. Sin sesión o API se conserva la pantalla de ejemplo existente.
- **Copia:** la última respuesta se conserva solo en memoria para el aviso sin conexión y se descarta al cambiar o cerrar sesión. No se muestran opiniones inventadas junto con datos reales.
- **Reutilización:** se usa `PantallaSegunSesion`, los textos de opiniones y el transporte de `core/red`; se agregó un repositorio específico porque el existente requiere un id de técnico.
- **Pendiente:** verificar en dispositivo y contra el backend desplegado; las opiniones propias y respuestas necesitan el id de técnico.

## 2026-11-26 — Suite de humo en teléfono con API falsa (KNOCK-293)
- **Qué cambió:** `integration_test/` arranca con `soporte/arranque_e2e.dart` (API siempre falsa, entrada ficticia, sesión y preferencias limpias); suma recorridos de cotizaciones y visita con datos de ejemplo y, con sesión y API falsa, elegir cotización, Reintentar y cerrar sesión. Las pruebas de pestañas y configuración apagan la maqueta desde el código y la medición del mapa se omite fuera de *profile*. El comando está en `app/README.md`.
- **Por qué:** `flutter test integration_test` fallaba: la maqueta viene encendida y dos pruebas esperaban la app normal sin `--dart-define`; la del mapa solo corre con `flutter drive --profile`.
- **Pendiente:** no prueba SMS, backend desplegado, cámara, ubicación ni notificaciones.
- **A evitar:** correr la suite en un teléfono con una sesión de Knock que se quiera conservar; en la prueba de cierre de sesión, leer el Keystore sin esperar el borrado nativo.

## 2026-11-26 — Spec 018: estado de mi verificación (KNOCK-80)
- **Decisión:** con sesión y API, «Verificación de identidad» muestra el estado de `GET /me/verificacion` (sin verificar, en revisión, verificado, no verificado con motivo y consejos, fotos borradas). La capa vive en `features/verificacion/` y no en `features/trabajo/`, que está en un PR abierto.
- **Pendiente:** consentimiento, CURP, captura con revisión de calidad, subida y envío (`POST /me/verificacion`, `.../confirmar`, `.../enviar`); la subida depende del almacenamiento de Azure y del encabezado del enlace firmado (spec 018, §13). La pantalla dice que el envío todavía no está disponible.
## 2026-11-26 — Filtros del repositorio de búsqueda (KNOCK-55)
- **Avance:** se agregan los parámetros de lista y los límites del mapa exactamente como los declara el contrato; una prueba HTTP verifica sus nombres y valores.
- **Pendiente:** no hay conexión con pantalla ni captura de límites reales del mapa; no se solicitaron posiciones inventadas y no está listo para PR.

## 2026-11-26 — Lista y mapa de técnicos, avance parcial (KNOCK-55, spec 036)
- **Avance:** repositorio inicial para `GET /tecnicos` y `GET /mapa/tecnicos`, con pruebas HTTP simuladas. Los grupos son celdas agregadas, nunca se interpretan como ubicación personal.
- **Pendiente:** conectar a Inicio y al mapa, completar filtros, límites, paginación y estados; evaluar su compatibilidad con `BusquedaReal`. El repositorio aún no está cableado a producción y no se declara la integración terminada.
## 2026-11-26 — Estados de agenda (KNOCK-118)
- **Verificación adicional:** la interfaz prueba error con reintento, lista vacía y carga de una segunda página con cursor. Las acciones de finalizar y ausencia siguen sin pantalla real conectada.

## 2026-11-26 — Acciones del técnico, avance de datos (KNOCK-266, spec 040)
- **Avance:** el repositorio existente agrega cliente ausente y terminar con fotos como identificadores de archivo; dos pruebas HTTP simuladas verifican cuerpo y rutas. Confirma que la respuesta corresponde a la visita.
- **Pendiente:** no se conectó a la interfaz ni al proveedor de producción; terminar necesita fotos privadas subidas y confirmadas, no las rutas locales del selector. No declarar estas acciones integradas.

## 2026-11-26 — Agenda real en Inicio (KNOCK-118, spec 040)
- **Avance:** con sesión y API, «Mi agenda» en Inicio consulta `GET /agenda`, muestra las visitas y pagina con cursor; los marcadores simulados se ocultan. El contrato no entrega coordenadas, por lo que se explica que no hay ubicaciones en el mapa en vez de inventarlas.
- **Reutilización:** se usa el paginador común, el transporte autenticado y los componentes de la maqueta. La respuesta se conserva solo en memoria.
- **Pendiente:** terminar visita y cliente ausente, pantalla Trabajo, pruebas completas de error y accesibilidad, y recorrido contra backend; no se conecta llegada (KNOCK-85).
## 2026-11-26 — Escrituras de precio del técnico, avance parcial (KNOCK-266, spec 039)
- **Avance:** `PrecioTecnicoRepositoryApi` envía cotización final y propuesta de ajuste mediante el transporte común; verifica los identificadores de la confirmación. Las pruebas HTTP simuladas cubren ambas peticiones y una respuesta ajena.
- **Límite:** no está conectado a ninguna pantalla ni a proveedores de producción. La pantalla existente de cierre usa visitas y cotizaciones de ejemplo; no se deben enviar esos ids a la API. CA-01 y CA-07 siguen parciales.
- **Pendiente:** obtener y conectar una visita y su cotización reales, formularios, estados y validaciones, y completar pruebas de aceptación. No publicar como integración terminada.

## 2026-11-26 — Spec 029: cambio de número y recuperación de acceso (KNOCK-266)
- **Decisión:** con sesión y API, «Cambiar mi número» comprueba el número (`POST /me/cambio-numero`), Firebase manda el SMS y se confirma (`/confirmar`). Con API, «¿Ya no tienes ese número?» manda `POST /recuperacion-acceso` sin sesión.
- **Pendiente:** probar el SMS en un teléfono con Firebase y contra el backend desplegado.
## 2026-11-26 — Spec 038: «Pedir también a otros» (KNOCK-266)
- **Decisión:** una solicitud real sin cotizaciones ofrece «Pedir también a otros» (`POST /solicitudes/{id}/ampliar`) en su tarjeta de Actividad. Cuándo se puede ampliar lo decide el servidor (409 `request_not_extendable`).
- **Pendiente:** referencia del mercado y «Cotizaciones enviadas» (pantallas del técnico que dependen de la pestaña Trabajo, spec 019). Sin probar contra el backend desplegado.
## 2026-11-26 — Spec 035: detalle de un oficio y pedido de uno nuevo (KNOCK-266)
- **Decisión:** con sesión y API, el paso 2 de «Pedir cotización» muestra las frases de `GET /oficios/{clave}` (con la última copia en memoria si no hay conexión) y el alta de técnico con «Otro oficio» manda además `POST /oficios-pedidos`. Ese pedido no bloquea el alta: si falla, se avisa y se puede reintentar.
- **Pendiente:** sin probar contra el backend desplegado.
## 2026-11-26 — Spec 034: contador de avisos sin leer (KNOCK-266)
- **Decisión:** con sesión y API, la campana de Inicio y la fila «Avisos» de Mi cuenta usan `GET /avisos/no-leidos/contador`. Mientras carga o si falla no se marca nada: es un adorno, no una pantalla. Marcar leídos vuelve a pedir el contador.
- **Pendiente:** sin probar contra el backend desplegado.
## 2026-11-26 — Spec 037: servicios del técnico contra el backend 047 (KNOCK-266)
- **Decisión:** `features/tecnico/` suma los repositorios y controladores de servicios. El perfil de un técnico real los muestra y «Tu perfil público» los agrega, edita y quita. Ante `not_a_technician` ofrece crear el perfil.
- **Límite:** el contrato no deja leer el id de técnico propio; solo se conoce al crear el perfil. Sin él no se listan los servicios ya guardados.
- **Registro:** al crear el perfil, la pantalla permite agregar servicios con el id devuelto. Los textos nuevos salen del ARB (es y en).
- **Pendiente:** falta una operación para leer el id de técnico propio. Sin probar contra el backend desplegado.
## 2026-11-26 — Spec 039, lado cliente: cotización final y ajustes de precio (KNOCK-266)
- **Decisión:** con sesión y API, la visita y la cita muestran la cotización final y los ajustes pendientes (`PrecioDeVisitaReal`) con Aprobar y Rechazar. Las dos lecturas son las del backend 063; las decisiones, las de la spec 039.
- **Pendiente:** el lado del técnico (enviar la cotización final y proponer el ajuste), y decidir desde Mensajes. Sin probar contra el backend desplegado.
## 2026-11-26 — Spec 033: reportes conectados al backend 043 (KNOCK-266)
- **Decisión:** `features/reportes/` tiene los repositorios de reportes y bloqueos. Con una visita real, «Reportar un problema» envía el reporte; «Centro de ayuda» muestra «Mis reportes» con apelación.
- **Motivos:** ni la spec ni el contrato listan los valores; se tomaron de `ReportRules.Reasons` del backend. Falta que el equipo los confirme.
- **Bloqueos:** se bloquea desde el detalle de una visita real o el menú del chat con esa visita; «Centro de ayuda» lista a las personas bloqueadas y permite desbloquear.
- **Pendiente:** no se envían fotos de evidencia. Sin probar contra el backend desplegado.

## 2026-11-26 — Spec 030: direcciones del cliente (KNOCK-266)
- **Decisión:** con sesión y API, «Mis datos» lista, agrega, edita y elimina las direcciones (`/me/direcciones`) y el paso 3 de «Pedir cotización» elige una (la principal por omisión) o agrega otra; la solicitud se crea con la calle y la colonia de la elegida. Las listas solo muestran colonia y referencias (D-03). `me/direcciones` no se guarda en la caché de respuestas.
- **Límite:** la colonia de una dirección se busca por nombre en el código postal de la persona; si es de otro código postal, el envío avisa que la opción no está disponible.
- **Verificado en local (2026-11-26):** `dart format`, `flutter analyze`, `flutter test` (1165 pruebas), `sdd_lint --trace 030`, `codemap.py --check`, `check_exceptions.py` y `sync_agents.py --check` en verde; `jscpd` sin clones propios (en Windows el `ignore` no cubre `knock_api`, que es ruido preexistente). Falta el humo en teléfono con sesión.
- **Pendiente:** el contrato no pide la colonia del catálogo al guardar (es texto). Sin probar contra el backend desplegado.

## 2026-11-26 — Spec 036, parte 2: horarios del técnico contra el backend 046 (KNOCK-57)
- **Decisión:** `features/tecnico/` suma `HorariosRepositoryApi` (`GET` y `PUT /tecnicos/me/horarios`, `PUT /tecnicos/me/disponibilidad`) y `HorariosController`. Con sesión y API, «Tu perfil público» muestra los siete días con `HorariosReales` y cada interruptor se guarda al tocarlo.
- **Horas al abrir un día:** la app todavía no edita horas. Al abrir un día usa las que tenía en esa visita y, si no hay, las que muestra la maqueta (lunes a viernes 8 a 19, sábado 9 a 14). El domingo no tiene horas en la maqueta y no se puede abrir sin ellas: falta decidirlo.
- **Pendiente:** el interruptor «Disponible hoy» no se conectó: su valor actual solo llega en `GET /tecnicos/me/trabajo` (spec 019, en otro PR). Textos de la maqueta, sin ARB (spec 045). Sin probar contra el backend desplegado.

## 2026-11-26 — Specs 021 y 036: búsqueda por texto en la app (KNOCK-66)
- **Decisión:** con sesión y API, «Buscar» usa `GET /busqueda` (pausa de 400 ms, filtros en el servidor, páginas por cursor y los estados de la spec 021) y muestra las sugerencias de `GET /tecnicos/autocompletar`. Lo escrito no se guarda en `maq`, en disco ni en la caché de respuestas.
- **Pantallas conectadas:** en la maqueta (`BusquedaReal` en `pantallas_buscar.dart`) y en la app real (`InicioScreen` con barra de búsqueda → `/inicio/buscar` → `BusquedaScreen` + `TarjetaExperto`, filtros de verificados y oficios y paso a `Rutas.solicitudNueva?oficio=`).
- **Dudas entre specs:** la 021 deja fuera las sugerencias al escribir y la 036 (TEC-03) las pide; se siguió la 036. La copia sin conexión de las sugerencias (CA-12 de la 036) no se hizo porque guardaría lo escrito (021, R-05).
- **Pendiente:** E2E, mutación y humo contra el backend desplegado; filtros de la maqueta (distancia, estrellas) solo siguen en el flujo de ejemplo.

## 2026-11-22 — Comparación con el cliente generado (KNOCK-81)
- **Hecho:** la comparación usa `QuoteComparisonApi` del contrato existente, comprueba `solicitudId` y envía `Orden` como lo genera el cliente. El transporte exige sesión solo para la ruta de comparación.
- **Verificación:** pruebas de repositorio, transporte y widgets con dobles; no se verificó gateway ni entorno desplegado. La elección y la creación quedan fuera de este cambio.
- **Pendiente:** confirmar la compatibilidad del parámetro `Orden` con el gateway y comprobar el recorrido real cuando exista entorno.
## 2026-11-25 — Spec 036, parte 1: Explorar conectado al backend 046 (KNOCK-90)
- **Decisión:** `features/explorar/` tiene el dominio, `ExplorarRepositoryApi` con `enviarJson` y un simulado. La pestaña Explorar de la maqueta dibuja los bloques reales con `ExplorarReal`; los chips eligen el filtro (`mec`, `plo` y `ele` son `auto`, `agua` y `luz`).
- **Sesión opcional:** `ClienteAutenticado` manda el token a `explorar` solo si hay sesión (`_admiteSesion`). Sin sesión sale sin token y solo llegan los bloques públicos. Con sesión llegan también «Trabajos reales» y «Cerca de ti».
- **Sin conexión:** se guarda en memoria la última respuesta buena de cada filtro y se muestra con su fecha (CA-45); se borra al abrir o cerrar sesión.
- **Pendiente:** la maqueta no tiene el id real de la colonia, así que «Cerca de ti» llega vacío; los textos son de la maqueta, sin ARB.
## 2026-11-25 — Spec 031, Mi casa y mi auto conectada al backend 041 (KNOCK-117 y KNOCK-126)
- **Decisión:** la capa de datos vive en `features/mi/` (dominio, `CasaYAutoRepositoryApi` con `enviarJson` y un simulado). La pantalla «Mi casa y mi auto» de la maqueta (`MiCasaScreen`) muestra los datos reales con `CasaYAutoReal`, igual que «Dónde está abierta tu cuenta» con las sesiones.
- **Porqué:** la app arranca con la maqueta y el Tech Lead pidió no regenerar el cliente generado todavía (lo regenera él al final).
- **Cambio en la maqueta:** se quitaron los bloques simulados «Mi casa» y «Mi auto» y sus hojas de alta; la tarjeta de recordatorio queda igual.
- **A evitar:** liberar los `TextEditingController` de una hoja en `whenComplete`: la animación de cierre todavía los usa. El formulario es un `StatefulWidget` que los libera en `dispose()`.
## 2026-11-24 — Cancelación en la maqueta activa (KNOCK-70)
- El detalle real de la maqueta muestra el vencimiento y permite cancelar con motivo opcional; usa el repositorio real y refresca detalle, lista y comparación tras el éxito. Los estados cancelada y vencida aparecen en el detalle y la comparación.
- «Volver a pedir» sigue oculto hasta T-06; los recorridos con backend y la accesibilidad integral siguen en T-09 y T-08 respectivamente.
- La prueba de widget usa un repositorio falso y cubre éxito, espera, error y ambos estados cerrados. No sustituye la prueba con backend.

## 2026-11-24 — Dominio y repositorio de cancelación (KNOCK-70)
- Dominio de cancelación (`ReglaCancelacion`, `MotivoCancelacion`, `ResultadoCancelacion`) y `cancelar(id, motivo?)` en el repositorio; el cuarto motivo es `other` (spec 025, enmienda 2026-11-27).
- Al integrarlo (2026-11-27) no se incluyó la actualización del contrato: la llamada está escrita a mano por ADR-007 (vence 2026-12-15).
- La pantalla activa es la maqueta; el detalle `/actividad/solicitud/:id` usa un repositorio simulado.
- Pendiente: «Volver a pedir» (T-06), «Ver visita» ante `request_with_appointment` (CA-05), bloquear «Sí, cancelar» durante la espera de un 429 (CA-08) y los recorridos con el backend.

## 2026-11-17 — Alineación de zona y contrato (KNOCK-47)
- La T-01 de la 017 quedó cubierta por el contrato que publica el Tech Lead (KNOCK-277); se alineó con sprint-04.
- Fallos anteriores resueltos al alinear con sprint-04: el generador de dos contratos rechazaba una ruta duplicada y la prueba del manifiesto esperaba un hash de Market ausente. El contrato único y su cliente pasan `--check` y las pruebas de la app.
- La T-02 de la 017 se alineó con los modelos de KNOCK-277 (Tech Lead); el contrato de sprint-04 no coincide literalmente con `docs/openapi.v1.json` del backend: SHA-256 frontend `dff63319387d64328782a0a317df00c793e0e16a7d42ee2c6c6ef80156a0ec29`; SHA-256 backend `670b41609c4342c107a27d47999fbb2c3becb395e2b9829d25d325363f71466e`.

> Registro del proyecto: estado, decisiones con su fecha y su porqué, y errores a evitar. Los agentes la leen al empezar y agregan una entrada al terminar cada cambio. Sin datos sensibles.

## Estado actual
- Constitución `1.0.0` en borrador, `AGENTS.md`, subagentes y skills creados.
- 12 specs de la base (arquitectura, estructura del repositorio, infraestructura, rendimiento, observabilidad, versionamiento y seguridad) redactadas en **Borrador**; sus tareas **no se han ejecutado**.
- Sin código de producto todavía.

## 2026-11-13 — Specs de los endpoints que ninguna spec cubría (borradores)
- **Decisión:** se redactan en un solo cambio 15 specs de backend (039 a 053) y 16 de frontend (029 a 044, con el panel web) para 90 endpoints del Excel `Knock_Endpoints_CRUD.xlsx` que las specs 001 a 038 no cubren; salen en Borrador y sin tareas activas.
- **Porqué:** las specs numeradas cubren cerca del 30 % de los 130 endpoints del Excel; el resto se especifica de una vez para poder aprobarlas y repartirlas.
- **Cómo:** una spec por grupo de colecciones, armada con las rutas, roles, reglas de campos, paginación, caché y respuestas de cada hoja; los códigos de negocio en inglés, los plazos y las dudas de cada grupo quedan en su §15 (backend) y §13 (frontend) para confirmarse al aprobar.
- **Cierre integral (2026-11-13):** se resolvieron las 83 decisiones de la segunda revisión: se corrigieron las contradicciones con las specs 001 a 038 y el Excel (verificación opcional y disponibilidad con `disponibleHasta` en 046, cambio de número con Firebase en 039, contactos de confianza solo en la app en 042, gravedad de los reportes en 053 y otras), se eliminaron los límites sin respaldo y no queda ninguna duda abierta. El registro está en `_herramientas/REGISTRO_DE_CORRECCIONES_039_054.md`.
## 2026-11-14 — Estado real de las tareas de la spec 026 (KNOCK-248)
- **Estado:** `task.md` de la spec 026 marca como hechas T-01 a T-12 y T-14 (PR #29 y #32, verificado por la existencia de sus clases y de las pruebas `cliente_autenticado`, `renovador_sesion_api`, `perfil_repository_api`, `sesiones_repository_api`, `composicion_api` y `flujo_api_servidor_falso`); T-13 sigue pendiente. El `task.md` de la spec 016 ya lo actualizaron #54 y #55 en `sprint-04`, con más detalle; esta PR no lo cambia.
- **Porqué:** las tablas seguían en «pendiente» aunque el código ya estaba fusionado, y el avance real se medía mal.

## 2026-11-11 — El CI de la app fija la versión de Flutter (KNOCK-263)
- **Decisión:** `ci-pr.yml` (job de la app) y `publish-android.yml` fijan `flutter-version: 3.47.9` junto a `channel: stable` en `subosito/flutter-action`. 3.47.9 es la última 3.47 y la que resolvía `stable` mientras el CI estaba en verde.
- **Porqué:** el 2026-11-11 a las 19:05 UTC salió Flutter 3.50.0 (Dart 3.14) y, con `channel: stable` sin versión, `flutter pub get --enforce-lockfile` empezó a fallar (código 65) en `sprint-04` y en todo PR que corre el job de la app, sin que cambiara ningún `pubspec`. Con 3.47.7 pasa en local. Causa probable: no se pudo confirmar con el log del job (GitHub devolvió 502).
- **Cuándo migrar a 3.50.0:** en una tarea aparte, regenerando `pubspec.lock`, corrigiendo lo que cambie con Dart 3.14 y actualizando la versión de `README.md` y `app/README.md` (hoy dicen 3.47.7).
- **A evitar:** dejar `channel: stable` sin versión en un workflow que usa `--enforce-lockfile`; migrar de versión de Flutter dentro de un PR de otra tarea.

## 2026-11-11 — `sprint-04` recibe de `develop` el arreglo de publicación a Play (KNOCK-221)
- **Decisión:** se trae `develop` a `sprint-04` con un merge normal. Lo único que faltaba era el PR #26 (KNOCK-221): `publish-android.yml` pasa `API_URL` (`vars.KNOCK_API_URL`) y la configuración de Firebase (secreto `GOOGLE_SERVICES_JSON`) al build de release de Android, con su nota en `docs/PUBLICACION_ANDROID.md`. Los otros tres commits de `develop` son merges de promoción sin cambios de archivos propios.
- **Porqué:** `sprint-04` salió antes de que el #26 entrara por `sprint-03`, así que su workflow de publicación estaba desactualizado respecto de `main` y `develop`.
- **A evitar:** publicar una versión desde `sprint-04` sin este arreglo; tocar `publish-android.yml` sin revisión del Tech Lead (archivo protegido).

## 2026-10-27 — Aclaración de «Uso de IA»
- **Decisión:** la sección «Uso de IA» es del **pull request** (plantilla de PR), no de cada spec.
- **Porqué:** `@constitution-reviewer` marcó FAIL a la spec 001 por leer «todo cambio» de forma literal; la redacción era ambigua.
- **A evitar:** copiar «Uso de IA» dentro de las specs para que pase una revisión.

## 2026-10-27 — Definición de la base
- **Decisión:** el repositorio se construye con SDD; la primera etapa solo define la base y no incluye funcionalidad.
- **Porqué:** así la arquitectura y la infraestructura quedan decididas y revisadas antes de escribir la primera línea de negocio.
- **A evitar:** empezar a codificar funciones antes de que la base esté aprobada.

## 2026-10-27 — Arquitectura
- **Decisión:** **Un repositorio con tres partes independientes:** `app/` (Flutter), `panel/` (Angular) y `landing/` (sitio estático), más `contracts/` con el OpenAPI del backend.
- **Porqué:** ver `specs/001-*/spec.md` (sección Decisiones) y `docs/descripcion-del-proyecto.md`.

## 2026-10-27 — Infraestructura y escalabilidad
- **Decisión:** **La infraestructura de la nube vive en `knock-backend`;** este repositorio consume la API por su contrato OpenAPI y no crea recursos de Azure.
- **Porqué:** ver las specs de infraestructura y escalabilidad y `docs/descripcion-del-proyecto.md`.

## 2026-11-03 — Alcance de ML e IA en la app
- **Decisión:** el aprendizaje automático (ML) no es prioridad. La IA generativa será una sola función sencilla en la app, solo si Azure ya da acceso al servicio; no se invierte más en ella. No hay base de grafos: MongoDB y Redis cumplen el requisito de NoSQL.
- **Porqué:** costo cero, tiempo hasta diciembre y la cuota de Azure OpenAI de la suscripción.
- **A evitar:** escribir que el ML «se quita»: es no prioritario, no eliminado.

## 2026-11-03 — Rulesets básicos
- **Decisión:** se definieron rulesets básicos de GitHub en `.github/rulesets/` (ramas `main` y `develop` y etiquetas de versión). El profesor dijo que compartiría los suyos en una imagen; no llegó.
- **Porqué:** que ambos repositorios queden protegidos igual desde el primer día. Las comprobaciones obligatorias del CI se agregan con el spec de CI/CD.
- **A evitar:** afirmar que se aplican: en una organización gratuita no se hacen cumplir en repositorios privados.

## 2026-11-03 — Ruleset de `main` alineado con las capturas del profesor
- **Decisión:** `main.json` copia las reglas de su ruleset «Main Proteccion»: no borrar, sin force push, pull request con 1 aprobación, métodos Merge/Squash/Rebase, regla de comprobaciones obligatorias (lista vacía hasta que exista el spec de CI/CD) y revisión automática de Copilot. Se conservan dos reglas más estrictas (aprobaciones descartadas con commits nuevos e hilos resueltos) y el rol de administrador como excepción, que en el ruleset del profesor no existe.
- **Porqué:** el profesor pidió cumplir a la letra; la imagen ya llegó y reemplaza los básicos provisionales de la entrada anterior.
- **Pendiente:** «Additional approval for unattributed Copilot pull requests» no está en el JSON (parámetro sin confirmar); `copilot_code_review` y la lista vacía de comprobaciones se escribieron sin validar la importación en GitHub.
- **A evitar:** afirmar que se aplican: en una organización gratuita no se hacen cumplir en repositorios privados.

## 2026-11-04 — Spec 013: MCP del proyecto
- **Decisión:** se escribe, en Borrador, la spec de MCP que pidió el profesor al final de la secuencia (RP-72 y RP-16). Jira con el MCP oficial de Atlassian (OAuth por persona, sin tokens en el repositorio), GitHub con la CLI `gh`, y solo lectura por defecto.
- **Porqué:** hoy el repositorio no tiene MCP configurado y el uso en el equipo es personal; sin spec no hay reglas de permisos ni de secretos.
- **Pendiente:** confirmar la dirección oficial y las herramientas del servidor de Atlassian al implementar; decidir si se usa MongoDB o el MCP de Dart; Figma queda descartado porque el equipo no lo usa.
- **A evitar:** guardar tokens en la configuración o permitir escritura en Jira desde un agente sin aprobación.

## 2026-11-04 — Revisión de todas las specs antes de la firma
- **Decisión:** se revisaron las specs de arquitectura y de endpoints con comprobaciones automáticas (cada requisito y criterio tiene tarea; valores como 15 minutos, 30 días, 10 sesiones y 5 minutos coinciden entre specs) y se corrigieron las diferencias: la región West US ahora está en la spec 005, el frontend define `deviceId` y la aceptación del aviso (spec 009), y las specs de MCP cubren todos sus requisitos con tareas.
- **Porqué:** el frontend y el backend se contradecían en el contrato de inicio de sesión, y una spec afirmaba una región que la otra no fijaba.
- **Pendiente (decide una persona):** `Idempotency-Key` (el frontend lo consume y el backend no lo define), el comportamiento ante 429 y `Retry-After`, y cancelar por `jti` o `sid`. Las specs siguen en Borrador: las firma una persona.
- **A evitar:** darlas por aprobadas sin leer las dudas abiertas de la sección 9.

## 2026-11-04 — Dudas de las specs resueltas
- **Decisión:** se resolvieron las dudas abiertas para poder aprobar: cancelar sesiones por `sid` (no `jti`), una sola colección `sesiones` (no `refresh_tokens`), 429 con `Retry-After`, `Idempotency-Key` fuera de esta etapa, colonia validada siempre contra Mercado (503 si no responde), 409 en eliminación programada, 404 para sesión ajena, y MCP de MongoDB y de Dart sin activar.
- **Porqué:** las dudas bloqueaban la aprobación de las specs de sesión y de seguridad; cada decisión quedó en la sección 9 de su spec con el motivo.
- **Pendiente:** actualizar la hoja de endpoints del Excel (sesión ajena: 404) y la constitución al fusionarlas (`sid` en lugar de `jti`); avisar a Guillermo del cambio de HU-001.
- **A evitar:** dar estas decisiones por firmadas: las aprueba una persona al aprobar cada spec.

## 2026-11-04 — Una revisión de pares obligatoria
- **Decisión:** cada PR necesita una revisión de otra persona y la segunda es opcional; el Tech Lead puede aprobar sus propios PR, y su revisión es opcional si es urgente o no hay nadie disponible (anota el motivo). Los rulesets dejan de descartar aprobaciones por commits nuevos y de exigir hilos resueltos.
- **Porqué:** dos revisiones frenaban el flujo con cuatro personas; el profesor tampoco las exige en su ruleset.
- **A evitar:** que un agente apruebe o fusione: sigue prohibido.

## 2026-11-04 — El guardián y el linter reconocen las specs numeradas (KNOCK-219)
- **Decisión:** `knock-guard` y `sdd_lint` aceptan las carpetas de spec numeradas (`001-tema`) además de las `HU-`, `TT-` y `BUG-`; `sdd_lint --trace NNN` busca los criterios `CA-NN` de la spec en las pruebas por nombre (`CA_006_01`, `'CA-006-01'` o `CA_01`).
- **Porqué:** el guardián no encontraba ninguna de las 13 specs y bloqueaba todo cambio en `app/` y `panel/`; el mismo arreglo ya se hizo en el backend (PR #7).
- **Pendiente:** la cabecera `> **Jira:** KNOCK-N` en las specs (hasta entonces, `KNOCK_SPEC=<número>`), y que `ci-pr.yml` y `branch_rules.py` acepten también las specs numeradas.
- **A evitar:** pasar `KNOCK_SPEC` con un prefijo corto (`00`): resuelve en silencio la primera spec que coincida.

## 2026-11-04 — Spec 005: validador de ramas y commits al día, pruebas y flujo documentado (KNOCK-219)
- **Decisión:** `scripts/ci/branch_rules.py` acepta los ámbitos que el equipo ya usa (landing, deploy y scripts, además de app, panel, ci, docs…; fuente única `.agents/knock.json`) y un título de PR con ID opcional (`KNOCK-N · <título>`, o con HU-, TT-, BUG-, B-NNN o F-NNN); los hooks de `.githooks/` quedan ejecutables; se agrega `scripts/ci/test_branch_rules.py` (CA-01, CA-04); el README explica cómo compilar y probar; CONTRIBUTING, la plantilla de PR y `.github/rulesets/README.md` documentan la revisión de par, la aprobación del líder y el motivo (CA-06).
- **Porqué:** con `ENFORCE_BRANCH_RULES=true` los títulos de PR sin ID de spec o con B-/F-NNN y los ámbitos reales habrían fallado; los hooks sin permiso de ejecución no corrían en Linux/macOS. Mismo arreglo que el backend (PR #9).
- **Pendiente:** CA-02 (sin revisión no se fusiona) no se puede hacer cumplir mientras la organización sea gratuita y los repositorios privados; la spec 005 (R-02) dice que las ramas salen de `develop`, pero el flujo real sale de `sprint-XX` (la edita José); activar `ENFORCE_BRANCH_RULES=true` solo cuando los commits abiertos cumplan el encabezado de 100 caracteres; las pruebas del validador aún no corren en el CI.
- **A evitar:** relajar la clave KNOCK-N o la prohibición de atribución a IA; activar `ENFORCE_BRANCH_RULES` antes de revisar las ramas abiertas.

## 2026-11-04 — MCP del proyecto implementado (spec 013, KNOCK-227)
- **Decisión:** se configura un solo servidor MCP, el oficial de Atlassian (`https://mcp.atlassian.com/v1/mcp/authv2`, remoto, OAuth por persona), para leer Jira. Los archivos de Claude Code (`.mcp.json`), OpenCode (`opencode.json`), Codex (`.codex/config.toml`), Gemini (`.gemini/settings.json`) y VS Code (`.vscode/mcp.json`) se generan con `scripts/sync_agents.py`; las herramientas de escritura (Jira, Confluence, Compass) quedan denegadas y solo las de lectura de Jira permitidas. La lista aprobada está en `docs/mcp.md`. Sin Figma, sin MCP de GitHub (se usa `gh`), sin MCP de bases de datos ni de Dart.
- **Porqué:** RP-72 y RP-16; una escritura equivocada en Jira es difícil de revertir y los tokens no deben llegar al repositorio.
- **Pendiente:** T-04 (probar la consulta a Jira con y sin sesión) la hace una persona con OAuth; hasta entonces CA-02 y CA-05 son parciales. VS Code no filtra herramientas por archivo: se desmarcan a mano. La dirección y las herramientas se confirman con la documentación oficial de Atlassian. Búsqueda de secretos: `gitleaks` no estaba instalado; se usó el patrón de `.gitleaks.toml` con grep y no hubo hallazgos (el CI corre gitleaks).
- **A evitar:** editar a mano los archivos generados, guardar tokens en la configuración o permitir herramientas de escritura sin aprobación de una persona.

## 2026-11-04 — Landing: estructura, enlaces en el CI y textos legales en borrador (spec 004, KNOCK-218)
- **Decisión:** `landing/` ya existía de TT-WEB-01 (nginx sin root, cabeceras, `railway.json`, versión `landing-v1.0.0`); se completó con la ruta reservada `/eliminar-cuenta/`, un borrador de `/privacidad/` (versión 0.1, `noindex`, aviso visible de «Borrador por revisar») que solo afirma lo que dicen las specs aprobadas, `landing/tests/check_links.py` y el job `landing` del CI (pruebas, enlaces rotos y Gitleaks sobre `landing/`). Todo dato que ninguna spec fija quedó como `[POR COMPLETAR POR JOSÉ: ...]`. José autorizó `.github/**` solo para esta tarea.
- **Porqué:** la spec 004 pide rutas reservadas y que el proceso revise enlaces y claves; el texto legal queda fuera de su alcance, pero Google Play necesita una URL de política de privacidad.
- **Pendiente:** publicar en Railway (pasos de José en `landing/README.md`) y verificar CA-01 y CA-02; completar los marcadores y pasar a «vigente» antes de dar la URL a Google Play; decidir si el job `landing` entra en `needs` de `gate` (no se tocó para no chocar con KNOCK-225); la spec dice rama principal y el README sigue en `develop` por la excepción de la constitución §9; la spec 004 no menciona `/privacidad/simplificado/` ni los términos.
- **A evitar:** dar el borrador como política vigente, inventar correo, razón social o plazos, y declarar `add_header` dentro de un `location` de nginx.

## 2026-11-04 — Versionamiento por puntos: cálculo, etiqueta y tabla (KNOCK-225)
- **Decisión:** `scripts/ci/version.py` calcula la versión `X.Y.Z` y el `versionCode` (`X × 1 000 000 + Y × 10 000 + Z × 100 + n`) de `app`, `panel` y `landing`, con pruebas `CA_011_NN` en `scripts/ci/test_version.py`; el job `pr-points` de `ci-pr.yml` exige una etiqueta `puntos-<componente>-N` (exentas `release-please--*` y `dependabot/*`) y entra en las dependencias del `gate`; la tabla de puntos está en `CONTRIBUTING.md` §9 y el registro, en `docs/VERSIONES_PUBLICADAS.md` (a mano).
- **Porqué:** la spec 011 manda un cálculo reproducible y que un PR sin puntos no pase; es la misma lógica del backend (KNOCK-207), con otros componentes y con `versionCode`. El acarreo es a 10 (como en el backend) porque la spec no da otro umbral.
- **Pendiente:** T-03 (integrar versión, `versionCode` y etiqueta de Git en la publicación; depende de KNOCK-221), así que CA-04 solo queda probado en el script. Reconciliar `docs/VERSIONAMIENTO.md` (primera versión `0.1.0`, `versionCode` = número de ejecución) con la spec 011 (`1.0.0`, `versionCode` derivado). Las etiquetas `puntos-*` no existen en el repositorio y las crea una persona con permiso. `sdd_lint.py --trace 011` marca FALTA hasta que `test_globs` de `.agents/knock.json` incluya `scripts/ci/test_*.py`.
- **A evitar:** llevar el `versionCode` a mano o repetirlo (Google Play rechaza la subida); declarar puntos de menos para no subir de versión.

## 2026-11-09 — La publicación a Google Play lleva la API y Firebase (KNOCK-221)
- **Decisión:** `publish-android` pasa `--dart-define=KNOCK_API_URL` desde la variable `KNOCK_API_URL` y escribe `google-services.json` desde el secreto `GOOGLE_SERVICES_JSON`; ambos son obligatorios y el archivo se borra al terminar.
- **Porqué:** sin ellos el AAB de la tienda compilaba sin URL de la API y sin Firebase: abría, pero no se podía entrar ni llamar al backend.
- **A evitar:** subir `google-services.json` al repositorio o dejarlo en la máquina de CI; escribir la URL fija en el código.

## 2026-11-05 — Contrato vendorizado y cliente Dart generado (spec 006, KNOCK-220)
- **Decisión:** se vendoriza en `contracts/openapi.v1.json` el contrato de **Identity** (`docs/openapi.identity.v1.json` de knock-backend, rama `sprint-03`, commit de la rama `d39bc18`, último commit del archivo `b6ddcf5`, SHA-256 `5767eb9d…`), no `docs/openapi.v1.json` del backend: ese archivo **no es la unión** de los servicios, es solo `Knock.Market.Api` (colonias y oficios). La app necesita hoy `POST /api/v1/auth/firebase`. Cuando el backend publique la unión (o el gateway), se reemplaza por ella.
- **Decisión:** el cliente Dart se genera con **openapi-generator-cli 7.27.0, generador `dart`** (serialización nativa y `package:http`, sin build_runner) en `app/packages/knock_api/`, con `python app/tool/generar_cliente_api.py` (`--check` para comprobar). El jar se descarga de Maven Central a `~/.cache/knock/` (o `KNOCK_TOOL_CACHE`) y se ejecuta solo si su SHA-256 coincide con el fijado en el script.
- **Porqué:** el generador no acepta OpenAPI 3.2 («attribute openapi is unexpected»); el script normaliza en memoria a 3.1.0 con dos reglas mecánicas (versión y uniones `[null, integer, string]` de ASP.NET → `[null, integer]` sin `pattern`; cualquier otra unión detiene la generación). Sin esa regla `ProblemDetailsStatus` salía vacío y no compilaba. `dart` se prefirió a `dart-dio` porque no exige build_runner ni código `.g.dart` y deja un resultado determinista. El script también quita los `// ignore:` que escribe el generador, porque `scripts/ci/check_exceptions.py` solo exime `app/lib/l10n/generado/` (el paquete está excluido del analizador).
- **R-04 sin tocar `.github/`:** el script escribe `app/packages/knock_api/.knock-manifest.json` (SHA-256 del contrato y de cada archivo); `app/test/api/cliente_generado_test.dart` lo compara en cada `flutter test`, que el CI ya corre. Para la regeneración completa, el líder debe agregar al workflow `python app/tool/generar_cliente_api.py --check` (necesita Java 11+) y `python -m unittest app/tool/test_generar_cliente_api.py`.
- **Red de la app:** `lib/core/red/` (`clienteApiProvider`, `authApiProvider`, `transporteHttpProvider`, `urlApiProvider`, `llamarApi`/`mapearErrorApi`). URL base por `--dart-define=KNOCK_API_URL=...` (solo `https`, o `http` a `localhost`/`127.0.0.1`/`10.0.2.2`). Errores → `Failure` tipados en `core/errores/failure.dart` (401, 403 `account_suspended`, 409, 400/413/422, 429, red y 5xx).
- **Dependencias evaluadas (versión fija):**
  - `http 1.6.0` (dart.dev, BSD-3-Clause; mantenido por el equipo de Dart; sin avisos en OSV): transporte del cliente generado.
  - `crypto 3.0.8` (dev; dart.dev, BSD-3-Clause; sin avisos en OSV): SHA-256 del manifiesto en la prueba.
  - `openapi-generator-cli 7.27.0` (herramienta, no entra a la app; Apache-2.0; OpenAPITools, publicaciones mensuales; jar de Maven Central verificado por SHA-256/SHA-1). El código generado depende de `collection`, `intl` y `meta` (dart.dev, BSD-3), ya presentes por Flutter.
- **Pendiente:** cliente TypeScript del panel (T-03); cablear el `--check` en el CI (lo hace el líder); los nombres de operación salen feos (`apiVversionAuthFirebasePost`) porque el contrato no trae `operationId`: pedirlo al backend.
- **A evitar:** editar `contracts/` o `app/packages/knock_api/` a mano; vendorizar `docs/openapi.v1.json` creyendo que es la unión; subir el generador sin cambiar su SHA-256 fijado.

## 2026-11-05 — Registro e inicio de sesión conectados (KNOCK-228)
- **Decisión:** se reutiliza el diseño aprobado en persona de la rama de KNOCK-43 (pantallas «Escribe tu celular» y «Escribe el código», validación de 10 y 6 dígitos, cuenta regresiva y redirect a `/entrar`) y se conecta: Firebase Phone Auth envía y verifica el SMS, el ID token se canjea con el cliente generado en `POST /api/v1/auth/firebase` y los tokens van a `flutter_secure_storage`. La lógica vive en `lib/core/sesion/` (sesión compartida por toda la app) y la feature `entrada` solo tiene validación, controlador y pantallas, así `arquitectura_entrada_test.dart` (sin `knock_api` ni almacenamiento en la feature) sigue igual.
- **Porqué:** el líder pidió que la app consuma la API desplegada el 2026-11-05; el canje es el contrato de la spec 015 del backend.
- **Spec:** KNOCK-228 no tiene spec propia en este repositorio; se trabajó con `KNOCK_SPEC=006` por autorización del líder. Se relaciona con las specs 001 y 006 y con B-015/B-016 del backend. **El líder debe decidir la spec de la tarjeta.**
- **Firebase sin configuración:** `google-services.json` no existe todavía (lo entrega el líder; está en `.gitignore`). Gradle aplica `com.google.gms.google-services` 4.5.0 solo si el archivo existe; `iniciarFirebase()` devuelve `false` si falla y la entrada muestra un mensaje claro. Fuera de un teléfono (escritorio, `flutter test`) no se inicia Firebase ni se lee el almacenamiento seguro. Se declara `INTERNET` en el manifiesto principal (release).
- **Privacidad:** `dispositivo` es solo «Android» o «iOS» (el nombre del teléfono puede llevar el nombre de la persona); `deviceId` es un UUID v4 en almacenamiento seguro; `SesionEmitida.toString()` y `SolicitudCodigo.toString()` no muestran tokens ni celular; nada se registra.
- **Dependencias evaluadas (versión fija; OSV sin avisos el 2026-11-05):**
  - `firebase_core 5.1.0` y `firebase_auth 7.0.1` (FlutterFire, Google; BSD-3-Clause; publicaciones frecuentes): SMS y verificación del celular. Traen `_flutterfire_internals` y los paquetes de plataforma de FlutterFire (BSD-3).
  - `flutter_secure_storage 11.2.0` (BSD-3-Clause; mantenido, millones de descargas): tokens en Keystore/Keychain. Trae `path_provider`, `jni_flutter` y `objective_c` (dart.dev/flutter.dev, BSD-3).
  - `uuid 4.5.3` (MIT; ya estaba en el lockfile como transitiva): `deviceId`.
  - Plugin de Gradle `com.google.gms.google-services 4.5.0` (Google, Apache-2.0): solo se aplica con el archivo de configuración.
- **Pendiente:** el archivo de Firebase y el SHA-1 en la consola; renovar el token y cerrar sesión (spec 016, B-016) e interceptor de 401; completar el perfil cuando `perfilCompleto = false` (spec 017); probar el recorrido real en el emulador con un número de prueba de Firebase; compilar el APK de depuración (no se compiló aquí por espacio en disco); los E2E de `integration_test/` usan una entrada ficticia.
- **A evitar:** guardar tokens en `shared_preferences` o en registros; mandar el nombre del teléfono en `dispositivo`; crear un `google-services.json` inventado; pedir el SMS sin el aviso aceptado.
## 2026-11-05 — Integración continua y publicación en Google Play (spec 007, KNOCK-221)
- **Decisión:** la detección de cambios por carpeta y el resultado del `gate` pasaron del YAML a `scripts/ci/detect_changes.py` y `scripts/ci/gate.py`, con pruebas `CA_007_01` y `CA_007_02`; el job `landing` entra en `needs` del `gate`; `.github/workflows/publish-android.yml` construye el AAB firmado y lo sube a la pista **interna** solo desde `main` y con `ci-pr` en verde; `scripts/ci/publish_info.py` calcula `versionCode` y número de subida `n` a partir de las etiquetas `app-vX.Y.Z-nN`; `app/android/app/build.gradle.kts` firma con la llave de subida si llegan `KNOCK_KEYSTORE_*` y con la de depuración si no; `_governance.yml` corre ahora las pruebas de `scripts/ci/`. Pasos y secretos en `docs/PUBLICACION_ANDROID.md`.
- **Porqué:** la spec pide los checks por carpeta, el paquete firmado y la publicación por etapas; sin extraer la lógica no había nada que probar con CA-01 y CA-02, y `scripts/ci/test_*.py` no corría en ningún job. ACR Tasks no está permitido en la suscripción, así que nada del flujo usa `az acr build`.
- **Pendiente:** CA-03 solo se comprueba ejecutando el workflow con los secretos y la cuenta de Google Play (`ANDROID_KEYSTORE_*`, `PLAY_SERVICE_ACCOUNT_JSON`, `MAPS_API_KEY`; cuenta y ficha son de KNOCK-52 y KNOCK-230); la prueba cerrada y producción se promueven a mano en Play Console (R-06); sumar los puntos de los PR para subir `X.Y.Z` automáticamente (T-03 de la spec 011) sigue manual: hoy la versión sale de `app/pubspec.yaml`; `sdd_lint --trace 007` marca FALTA mientras `test_globs` de `.agents/knock.json` no incluya `scripts/ci/test_*.py`; el estado de la spec y las tareas de `task.md` los actualiza José; si la app sigue en borrador en Play Console, la subida puede pedir `status: draft`.
- **A evitar:** publicar con la llave de depuración, escribir un secreto dentro de un `run:`, repetir un `versionCode` y dar una acción de terceros sin fijar por SHA.

## 2026-11-05 — Arquitectura del panel web (KNOCK-217, spec 003)
- **Estado:** el panel ya compila en modo estricto, con rutas diferidas (un `chunk` por función), reglas de lint de frontera (sin `HttpClient` en componentes, sin `innerHTML` ni `bypassSecurityTrust*`), `noindex` y publicación en Railway con Dockerfile y Caddy (CSP y demás encabezados verificados con `curl` sobre la imagen). Documentado en `docs/arquitectura-panel.md`.
- **Decisión:** el build desactiva `inlineCritical` de los estilos porque el script en línea que genera Angular lo bloquearía la CSP (`script-src 'self'`) y la página quedaría sin estilos.
- **Pendiente:** el acceso del personal autenticado (R-03) y el doble factor dependen de un inicio de sesión del panel que la spec deja fuera; sin él no se debe agregar ninguna función con datos. La prueba de humo con Playwright (spec §7) no se hizo. Falta la publicación real en Railway (la hace quien aporta el espacio).
- **A evitar:** servir el panel sin los encabezados de `Caddyfile`; importar `HttpClient` fuera de un servicio.

## 2026-11-05 — Propuesta de textos legales de la landing (KNOCK-218)
- **Decisión:** `/privacidad/` y `/eliminar-cuenta/` pasan de 15 huecos a un texto propuesto con valores típicos de un proyecto escolar mexicano: derechos ARCO con respuesta en 20 días hábiles, registros técnicos de 30 días, edad mínima de 18 años, eliminación con 7 días de plazo y copias de seguridad de hasta 30 días; el nombre legal, el domicilio y el correo de contacto no se inventan y quedan como `[... POR CONFIRMAR]`. Siguen en borrador, versión 0.1 y `noindex`.
- **Porqué:** Google Play pide una URL de privacidad y una de eliminación de cuenta, y los datos legales los decide el responsable del proyecto; el texto sale del diseño del proyecto (descripción, decisión técnica, HU-006 y HU-055), no solo de specs aprobadas.
- **Pendiente:** José confirma cada decisión legal, el nombre legal, el domicilio y el correo, y que la aplicación haga lo que el texto dice (eliminación con SMS y 7 días, descarga de datos en 48 horas, borrado de fotos de verificación a los 7 días; la descripción de funciones habla de 30 días y la decisión técnica de 7); después pasa el estado a `vigente`, sube la versión y quita el aviso y el `noindex`. Un abogado debe revisar los textos antes de un lanzamiento real.
- **A evitar:** publicar la URL en Google Play mientras el estado siga en `borrador`, o poner un correo o una razón social que nadie haya confirmado.

## 2026-11-05 — Textos legales vigentes de la landing (KNOCK-218)
- **Decisión:** `/privacidad/` y `/eliminar-cuenta/` pasan de borrador 0.1 a vigente 1.0: responsable José Julián Hernández Hernández (Alonso de Borja 92, colonia Aviación, C.P. 42506, Actopan, Hidalgo) y correo de contacto `soporte@tdevs.com.mx`, en texto y no como `mailto:` porque las pruebas cuentan cualquier esquema como enlace externo; se quitan el aviso de borrador y el `noindex`, y `test_legal_y_enlaces.py` ahora exige el estado vigente.
- **Porqué:** José dio los datos que faltaban y pidió publicar y cerrar KNOCK-218 antes de la clase; la URL de privacidad es lo que pide Google Play (KNOCK-230).
- **Pendiente:** confirmar el domicilio (el estado «Hidalgo» se dedujo del C.P. 42506), la revisión legal antes de dar la URL a Google Play, que la aplicación cumpla lo que el texto promete (eliminar con «ELIMINAR» o SMS en 7 días, descarga de datos en 48 horas y fotos de verificación destruidas a los 7 días), publicar en Railway y la revisión de par de Erick.
- **A evitar:** dar por vigente un texto legal que describe funciones que la app todavía no tiene, o dejar un domicilio personal en un sitio público sin que su dueño lo haya confirmado.

## 2026-11-05 — Pruebas de arquitectura de la app móvil (KNOCK-215, spec 001)
- **Decisión:** `app/test/arquitectura/capas_test.dart` verifica en todas las funciones de `lib/features/` que `domain/` no importe Flutter, Riverpod, dio, http, `knock_api` ni `dart:ui`/`dart:io`, y que `presentation/` no importe `data/`; también prueba que la regla detecta un caso malo (CA_001_02). `navegacion_test.dart` cubre CA_001_03. Se corrigió la única violación real: `ubicacionRepositoryProvider` pasó de `inicio/data/` a `inicio/inicio_providers.dart` (raíz de composición, igual que `oficios_providers.dart`) y `mi_ubicacion_controller.dart` ya no importa `data/`.
- **Porqué:** R-03 y R-06 exigían pruebas de capas en todo el código y solo `oficios` las tenía; Inicio se saltaba la regla.
- **Pendiente:** el estado de pantalla de cuatro tipos (R-05) sigue sin un tipo común (oficios usa `AsyncValue`); falta `docs/arquitectura-app.md` (T-06); reiniciar controladores al cerrar sesión depende de la sesión real.
- **A evitar:** declarar el `Provider` de un repositorio dentro de `data/` y leerlo desde `presentation/`; los providers van en `<funcion>_providers.dart`.

## 2026-11-05 — Gitleaks en los PR de Erick: huella del token ficticio (EXC-004, KNOCK-223)
- **Decisión:** `.gitleaksignore` en la raíz con una sola huella, `8735cb22dc6095acc63cccea48ad253f6688f589:app/test/core/sesion/sesion_segura_test.dart:generic-api-key:20`, y una segunda, `1d73fc5454410e9de7ebf0faea441ea3a43d8d81:security/exceptions.yaml:generic-api-key:69`, porque el primer texto de EXC-004 copió el literal del token y Gitleaks lo detectó en ese commit ya publicado; el texto vigente no lo copia. Excepción EXC-004 en `security/exceptions.yaml` (vence 2027-02-03).
- **Porqué:** la constante ficticia de una prueba de sesión es ficticio, pero Gitleaks recorre el historial de todas las ramas (`fetch-depth: 0`), así que cambiarlo en un commit nuevo no quita el hallazgo del commit 8735cb2 y ese único check mantenía en rojo los PR #14 al #21. No se reescribe el historial ni se hace force-push. Comprobado con gitleaks v8.30.1 (imagen oficial) sobre un clon con esa rama: 1 hallazgo sin el archivo, 0 con él.
- **A evitar:** ampliar `.gitleaksignore` con comodines o con más huellas sin su propia excepción, o poner tokens con aspecto de llave en las pruebas; usar valores cortos o claramente no secretos.

## 2026-11-05 — Piezas comunes de la app: sesión, errores, tema y caché (spec 002, KNOCK-216)
- **Decisión:** ya existían el cliente generado (spec 006), el tema claro y oscuro, los ARB es/en y las preferencias; se agregó lo que faltaba: `core/sesion/` (`SesionNotifier`, `ClienteAutenticado`: pone el token, ante 401 renueva una sola vez para todas las peticiones simultáneas y repite; si la renovación falla cierra la sesión), `core/red/cache_respuestas.dart` (`CacheRespuestas` y `ClienteConCache`: GET con `If-None-Match`, 304 entrega lo guardado, vigencia de 5 minutos, solo en memoria, se vacía al cerrar e iniciar sesión) y `core/errores/mensaje_failure.dart` (`mensajeDeError` traduce cada `Failure` con 10 textos nuevos `error*` en los ARB; un error que no es `Failure` cae en el mensaje genérico). `transporteApiProvider` encadena caché, sesión y `transporteHttpProvider`, y es el que usa `clienteApiProvider`. Pruebas `CA-002-01` a `CA-002-04`; `sdd_lint --trace 002` en OK.
- **Porqué:** la spec pide token en cada petición, renovación, mensajes comprensibles, tokens del tema oscuro y caché vacía tras el cierre de sesión; nada de eso tenía código ni prueba (solo el mapeo de errores a `Failure`).
- **Pendiente:** el endpoint de renovación no existe en el contrato: `renovadorSesionProvider` usa `RenovadorNoDisponible` (toda renovación falla y cierra la sesión) y las pruebas usan un doble; hay que conectar el renovador real cuando el backend lo publique. Los tokens están en memoria (`AlmacenTokensEnMemoria`); el almacenamiento seguro del sistema es de la spec 009 y la caché en disco no se hizo. Falta quien llame a `SesionNotifier.iniciar` tras el canje de Firebase (pantalla de acceso, otra spec) y las pantallas que usen `mensajeDeError`. No se cubre el registro del detalle sin datos personales de la §6. `docs/architecture/*` se regeneró con `scripts/codemap.py` y puede chocar con otros PR: volver a correrlo tras fusionar.
- **A evitar:** guardar tokens en `shared_preferences`, reintentar un 401 más de una vez, conservar la caché al cambiar de cuenta y mostrar `toString()` o el cuerpo de una respuesta a la persona.

## 2026-11-05 — Calidad, pruebas y estándares de la app (spec 008, KNOCK-222)
- **Decisión:** `app/analysis_options.yaml` suma 14 reglas estrictas (`discarded_futures`, `avoid_slow_async_io`, `avoid_type_to_string`, `prefer_final_fields`, `use_super_parameters`, `use_key_in_widget_constructors`, `unnecessary_statements`, etc.) sin hallazgos nuevos. Se agrega `test/soporte/accesibilidad.dart` (`expectAccesible`: etiqueta semántica y 48 dp) y `test/calidad/` con pruebas `CA_008_01..03`: guardas de la configuración del analizador y del CI, el script `check_coverage.py` rechaza menos del 50 % y acepta el 50 %, y la prueba de accesibilidad falla ante un botón sin etiqueta o menor a 48 dp. Convención: archivos `*_test.dart`, y el nombre de una prueba de criterio empieza con `CA_NNN_KK`.
- **Porqué:** CA-01 y CA-03 los hace cumplir el CI (`flutter analyze --fatal-infos --fatal-warnings` y `check_coverage.py --min 50`); sin pruebas que vigilen esa configuración, bajar el umbral o quitar una regla pasaría sin que nada fallara (amenaza §6 de la spec). Los `unnecessary_await_in_return` y `avoid_returning_null_for_future` están obsoletos o eliminados en Dart 3.13, por eso no se activan.
- **Pendiente:** ESLint/Prettier y cobertura del 60 % del panel; `directives_ordering`, `require_trailing_commas` y `prefer_single_quotes` (tocan decenas de archivos); estados cargando/datos/vacío/error solo existen en oficios; cada pantalla nueva debe llamar a `expectAccesible`; la prueba de integración con un PR de prueba (spec §7); T-06 (definición de terminado en docs).
- **A evitar:** bajar el umbral del 50 % o apagar una regla para que pase el CI; dar por cubierto un criterio con una prueba que no falla cuando la lógica está mal.

## 2026-11-05 — Seguridad y configuración del cliente (spec 009, KNOCK-223)
- **Decisión:** `core/sesion/` gana `AlmacenSeguro` (interfaz + doble en memoria), `AlmacenSesion` (guarda y borra solo los tokens al cerrar sesión), `IdentificadorDispositivo` (UUID v4 con `Random.secure`, validado al leer, conservado al cerrar sesión) y `PrepararCanje` (lanza `AvisoNoAceptadoFailure` antes de generar nada o llamar). `core/red/espera_por_limite.dart` es un `http.BaseClient` que, ante un 429, guarda el `Retry-After` (segundos o fecha, tope 1 h, 30 s por omisión), lanza `DemasiadosIntentosFailure(espera)` y no deja salir peticiones mientras dure; `mapearErrorApi` conserva un `Failure` envuelto en `innerException`. El manifiesto principal declara ahora `INTERNET`. Pruebas `CA_009_01` a `CA_009_06` en `test/seguridad/`, `test/core/sesion/` y `test/core/red/`.
- **Porqué:** la spec exige token fuera de preferencias legibles, `deviceId` aleatorio estable, no llamar sin aviso aceptado y obedecer `Retry-After`; el cliente generado no expone cabeceras, así que la espera se aplica en el transporte. Sin `INTERNET` en `main` el AAB firmado no abre conexiones.
- **Pendiente:** el adaptador sobre `flutter_secure_storage` y su cableado en `main.dart` llegan con KNOCK-228 (hasta entonces `almacenSeguroProvider` es memoria); pantalla del aviso y textos ARB (aviso no aceptado, tiempo de espera); el job de secretos del CI sigue siendo la comprobación real de CA-01 (la prueba local solo busca patrones); decidir `allowBackup`.
- **A evitar:** guardar tokens o el `deviceId` en `shared_preferences`, usar IMEI/ANDROID_ID como `deviceId`, reintentar en bucle tras un 429, `print`/`debugPrint` en `app/lib`, `badCertificateCallback` o URL `http://` fijas.

## 2026-11-05 — Caché de oficios con ETag y aviso sin conexión (spec 010, KNOCK-224)
- **Decisión:** nuevo `core/cache/`: `AlmacenCache` (memoria o `AlmacenCacheShared` sobre shared_preferences, claves `knock.cache.*`), `RevalidadorEtag` (vigencia; al vencer pide con `If-None-Match`; 304 renueva sin descargar; sin red o 5xx usa lo guardado) y lista blanca de claves cacheables (`catalogo/`, `perfil/`, `reciente/`, `imagen/`) que rechaza las listas personales (R-04). `GET /api/v1/oficios` se consume con `OficiosRepositoryApi` (vigencia 10 min) cuando hay `KNOCK_API_URL`; sin ella siguen los datos de prueba. La pantalla muestra primero lo guardado, luego lo nuevo, y una franja «Sin conexión» con Reintentar.
- **Porqué:** el contrato vendorizado no trae `/oficios`, así que se usa `package:http` con el transporte de la app y `OficioMapper`. SQLite y la cola de envío exigen una dependencia nueva y un endpoint de envío que no existe; se dejaron fuera en vez de simularlos. Se usó shared_preferences (ya presente) como mínimo verificable; por eso la regla de arquitectura admite `core/cache/` además de `core/preferencias/`.
- **Pendiente:** cola de envío con identificador único (CA-02, CA-04, R-07, R-08) con SQLite; borradores (R-06); imágenes en caché; cablear `AlmacenCacheShared` en `main.dart`; llamar `borrarCacheLocalProvider` al cerrar sesión (CA-03) y borrar también la base local; comprobar que el gateway emite ETag/304; mover la llamada al cliente generado cuando el contrato incluya oficios. `sdd_lint --trace 010` da CA-04 FALTA y CA-02 como falso positivo.
- **A evitar:** guardar en caché listas personales o tokens; dejar `AlmacenCache` en memoria en producción creyendo que persiste; dar por probado el 304 contra la API real (solo se probó con servidor simulado).

## 2026-11-05 — Notificaciones push y permisos del teléfono (spec 012, KNOCK-226)
- **Decisión:** la parte verificable sin Firebase queda detrás de puertos. `core/notificaciones/` tiene `ServicioNotificaciones` (identificador, borrado y toques; por defecto `ServicioNotificacionesNoDisponible`), `RegistroDispositivosRepository` (SIMULADO en memoria: el endpoint no existe), `RegistroDispositivoController` (registra solo con el permiso concedido; al cerrar sesión desregistra y siempre invalida el identificador en el teléfono, aunque el servidor falle), `CargaNotificacion` (`tipo`, `destino` por nombre y `conversacion`; una ruta o un tipo inventados se ignoran y un destino ausente cae en la pantalla natural del tipo), `abrirPantallaDesdeNotificaciones` (una línea en `app_router.dart`; respeta el `redirect` por rol), `revisarTextoDeNotificacion` (R-03, heurística de códigos y direcciones) y los avisos elegidos (`avisosProvider`, `debeMostrarNotificacionProvider` con el modo chat en vivo). `core/permisos/` tiene `PermisoApp` (solo notificaciones y ubicación; sin contactos), `GestorPermisos` (por defecto nunca concede) y `explicarPermiso` (aviso previo con «Continuar» y «Ahora no»). Las preferencias de avisos viven en `core/preferencias/almacen_avisos.dart` (`AlmacenAvisos`, implementado por los dos almacenes existentes: `main.dart` no cambia y `shared_preferences` sigue solo en `core/preferencias/`). `SeccionAvisos` va en Configuración y `SelectorDeZona` (ubicación o código postal de 5 dígitos) en `features/inicio`.
- **Porqué:** `firebase_messaging` y el paquete de permisos exigen `google-services.json`, el plugin de Gradle y `POST_NOTIFICATIONS` en el manifiesto, que comparte archivo con el inicio de sesión (KNOCK-228). Detrás de interfaces, la lógica de la spec (CA-01 a CA-05) se prueba con dobles y el adaptador real es un cambio aislado. Configuración pasó de `ListView` a `SingleChildScrollView` con `Column` porque, con la sección nueva, un `ListView` perezoso no construía las opciones fuera de pantalla y rompía las pruebas de HU-052.
- **Pendiente:** adaptadores reales de FCM y de permisos (con `POST_NOTIFICATIONS`; actualizar la prueba de manifiesto de KNOCK-223, que solo admite `ACCESS_COARSE_LOCATION` e `INTERNET`); endpoint de registro de dispositivos y su cliente generado; que el inicio y el cierre de sesión llamen a `alIniciarSesion` y `alCerrarSesion` (KNOCK-228) y que el chat fije `conversacionAbiertaProvider`; enviar al backend los avisos apagados; montar `SelectorDeZona` cuando exista la búsqueda por zona; textos genéricos de respaldo cuando se rechaza un texto; reintento al renovarse el identificador; prueba con una notificación real en dispositivo.
- **A evitar:** poner texto, códigos, direcciones o rutas en la carga de la notificación (lleva nombres de destino, no rutas); dejar el identificador registrado al cambiar de cuenta; pedir un permiso sin la explicación previa; añadir un permiso de contactos; imprimir el identificador (el estado `Registrado` no lo muestra).

## 2026-11-05 — Pantallas posteriores al primer ingreso (KNOCK-229)
- **Decisión:** se arman completar perfil (`/completar-perfil`, fuera de la barra), Inicio (saludo, tarjeta «Tu zona» con la colonia y acceso a oficios), Explorar → Oficios y Mi cuenta (perfil con iniciales, Configuración, Cerrar sesión con confirmación). El perfil y el cierre de sesión son **simulados** en memoria (`PerfilRepositorySimulado`, `GET/PUT /me` y `logout` no existen); oficios y colonia llaman a la API real con `--dart-define=KNOCK_API_URL` (`core/red/obtener_json.dart`) y, sin URL, usan datos de prueba. Con el perfil sin nombre el router manda a completar perfil; cerrar sesión deja la cuenta como nueva y reinicia colonia, oficios y modo técnico.
- **Porqué:** el contrato vendorizado es solo Identity y `contracts/` y `knock_api` están protegidos, así que oficios y colonias no están en el cliente generado; se reutilizan el transporte y `mapearErrorApi`. Para la demo hacía falta recorrer el flujo sin esperar a la API ni al login de KNOCK-228.
- **Pendiente:** cambiar `perfilRepositoryProvider` cuando existan `GET/PUT /me` y `logout`; mandar el token (`colonias/en-punto` da 401 sin sesión); apuntar el redirect de perfil pendiente y Cerrar sesión a la pantalla de login de KNOCK-228; foto de perfil y zona por código postal; pasar a ARB los textos de completar perfil y oficios; definir la spec de estas pantallas.
- **A evitar:** dejar `PerfilRepositorySimulado` en una compilación de tienda sin sesión real; guardar o registrar las coordenadas de la consulta de colonia.

## 2026-11-09 — Specs del Sprint 4 en borrador (KNOCK-243)
- **Decisión:** se proponen las specs 015 a 025 (pedir y comparar cotizaciones, visita con código, zona por ubicación, verificación de identidad, pestaña Trabajo, mi actividad y conversaciones, búsqueda de expertos, avisar a alguien de confianza, panel web interno, notificaciones de la cadena de solicitudes y cancelar o ver el vencimiento). La 014 sigue reservada para alinear la UI con la maqueta. Todas quedan en Borrador hasta que una persona las apruebe. Decisiones de revisión por confirmar: el aviso a un contacto de confianza no incluye el código de la visita; las fotos de una solicitud son privadas y se envían como identificadores de archivo.
- **Porqué:** cada pantalla queda atada a endpoints de las specs de backend, con sus estados, mensajes, accesibilidad y pruebas previstas.
- **A evitar:** implementar una pantalla cuyo endpoint no tiene spec aprobada; copiar a la app reglas de negocio que deben vivir en el servidor.

## 2026-11-10 — Spec 021 de la app: 422 para el texto inválido y códigos en inglés (KNOCK-243)
- **Decisión:** la búsqueda trata el texto `q` inválido como 422 con `errors.q` (antes 400) y usa los códigos `invalid_cursor` (400), `colonia_not_found`, `trade_invalid` (422) y `search_unavailable` (503), según la convención de errores propuesta para la spec 002 (422 para validación de campos, 400 para lo ilegible, códigos en inglés).
- **Por qué:** backend 027 responde 422 para `q` y la app esperaba 400; con la convención nueva coinciden. Los códigos de backend 027 siguen en español en el borrador y deben renombrarse igual antes de aprobarse.
- **A evitar:** aprobar la 021 de la app mientras la 027 de backend use otros nombres de código.
## 2026-11-09 — Alinear la UI con la maqueta (spec 014, KNOCK-242)
- **Decisión:** el cambio es solo visual. Tipografía: se agregan `Nunito-ExtraBold.ttf` (800) y `Nunito-Black.ttf` (900); salen de la fuente variable oficial `Nunito[wght].ttf` de google/fonts (versión 3.602, la misma de los cuatro TTF que ya había) instanciada con `fonttools varLib.instancer`, no de la carpeta `static` de la descarga; la prueba `CA_014_01` lee el `usWeightClass` de cada TTF. Tokens en `core/tema/tokens.dart` (radios, alturas, espaciado, sombras de `knock.css`) y `ColoresKnock` (`ThemeExtension` con navy-soft, amber-soft, navybg y línea, cada fondo con su texto ya validado; `context.colores` cae a los valores por brillo si el tema no es el de Knock). Botones, campos, barras, hoja y tarjeta se configuran en `ThemeData`; widgets nuevos solo `TarjetaKnock`, `GrupoDeFilas`/`FilaKnock` (sobre `ListTile`) y `EstadoKnock`. Migradas: celular, código, completar perfil, Inicio, Explorar, Actividad (estado vacío), Oficios y Mi cuenta (Cerrar sesión pasa a hoja inferior con los mismos textos); la barra inferior solo cambia de estilo.
- **Porqué:** la maqueta usa 800 y 900 en casi todo y la app tenía hasta 700; `flutter` no carga `woff2`. Donde `knock.css` choca con las reglas de contraste gana la app: el contorno de los campos usa `outline` (≥ 3:1, no la línea de 1.2:1), los botones sin relleno siguen en `amber-ink` en claro (lo fija `contraste_test.dart`, la maqueta los pone azules), el botón relleno conserva su borde de tinta en claro y en oscuro sobre `navybg` va `ink`, no blanco. El logo `Knock.png` es RGB sin canal alfa y pesa 827 KB, así que se dejó el ícono provisional (spec §9, decisión 3). Los íconos siguen siendo Material.
- **Pendiente:** CA-09 (comparación con capturas P01, P06, P07, P11 y P20 en un teléfono físico, en claro y en oscuro) no tiene verificación automática y falta decidir cómo se comprueba; el logo real exige un PNG con transparencia o `flutter_svg`; la barra inferior no tiene la píldora exacta de 56 × 30 (Material 3 fija 64 × 32); `app_shell.dart` está en `core/router/` y CA-07 lo excluye por nombre porque la decisión 7 lo incluye. Dos pruebas de `seguridad_cliente_test.dart` fallan en esta máquina por un `android/app/google-services.json` local que no está en el repositorio; no se tocó.
- **A evitar:** poner `Color(0x…)` o `Colors.x` fuera de `core/tema/` (lo vigila `tema_oscuro_test.dart`), un fondo con color sobre un `ListTile` (oculta su tinta: por eso `TarjetaKnock` separa la sombra del fondo), alturas fijas en lugar de mínimas (rompen el texto al 200 %) y dar por cubierto un caso porque `sdd_lint --trace` dice OK: con la spec 014 sin código ya marcaba OK CA-01 a CA-04 porque busca `CA_01` como subcadena en cualquier prueba.

## 2026-11-10 — Conectar la app con la API real (spec 026, KNOCK-248)
- **Decisión:** perfil, cierre de sesión, colonias y sesiones por dispositivo usan la API real. Un solo almacén de tokens: el seguro (`AlmacenSesion`), leído en `main.dart` (`tokensInicialesProvider`) y registrado por `ServicioEntradaReal` al canjear (`SesionNotifier.iniciar`); `SesionNotifier.cerrar` borra tokens y caché y pone `sesionIniciadaProvider` en falso (el router lleva a `/entrar`). `ClienteAutenticado` pone el Bearer solo hacia la URL de la API y solo en `me`, `auth/logout` y `colonias/…` (sin sesión no sale la petición: `NoAutorizadoFailure`), renueva con `RenovadorSesionApi` (`POST /auth/refresh` por el transporte público) en un solo vuelo y repite una vez; solo 400 y 401 del refresh o un segundo 401 cierran la sesión, red, 429 y 5xx la conservan; el `logout` no se renueva ni se repite. `core/red/enviar_json.dart` (POST, PUT y DELETE) comparte el mapeo de errores con `obtenerJson` y deja pasar los `Failure` del transporte (429 con `Retry-After`). `PerfilRepositoryApi` usa `ClienteConCache` para el ETag y reenvía foto, colonia y código postal del último perfil en el `PUT`; `SesionesRepositoryApi` es solo capa de datos (404 = ya cerrada, 409 = `ConflictoFailure`). `usaApiReal` elige real o simulado: una compilación `release` sin `KNOCK_API_URL` válida falla en `arrancar()` con `ApiNoConfiguradaFailure`.
- **Porqué:** la demo debía consumir el backend ya desplegado; hasta aquí ninguna petición llevaba token (dos almacenes distintos), `colonias/en-punto` daba 401 y cerrar sesión no regresaba al login. El refresh rota el token y reusarlo cierra todas las sesiones de la cuenta, de ahí el vuelo único y guardar los tokens antes de reintentar.
- **Decisiones de implementación (a revisar):** `colonias/en-punto` no pasa por la caché (`ClienteConCache.sinCache`), así que sus coordenadas no quedan en ninguna llave (precisión de José). Riverpod conserva el valor anterior al reconstruir: el perfil solo se muestra con `perfilCargado` (nunca durante la carga ni tras un error) y `PerfilController.guardarNombre` devuelve el error sin tocar el estado. «Mi cuenta» y «Completar perfil» ahora muestran el mensaje (`mensajeDeError`) y Reintentar con textos que ya existían (`inicioReintentar`); antes ocultaban el error. `redireccionPorPerfil` no aplica sin sesión (si no, el perfil «nuevo» del simulado sacaba de `/entrar`). Los errores que no son `Exception` del renovador cuentan como fallo transitorio. Sin ARB, rutas, tema ni dependencias nuevas.
- **Pendiente:** CA-29 (humo manual con teléfono y backend desplegado, evidencia en el PR); pantalla de sesiones y dispositivos, foto, colonia y código postal (otra spec); registro de dispositivos y push (spec 037 del backend); vendorizar el contrato y mover `/me`, `refresh`, `logout`, `/me/sesiones` y `colonias` al cliente generado (D-01); verificar la falla en `release` también en el flujo de publicación de `.github/` (D-09); el rol `esTecnico` del perfil aún no alimenta `esTecnicoProvider`; la validación del nombre (2 a 60 letras) sigue distinta de la del backend (D-10).
- **A evitar:** un segundo almacén de tokens, reintentar un `PUT` por red o 5xx, renovar desde el cliente con sesión (bucle), `print` o `debugPrint` en `core/sesion`, `core/red` o las `data/` de cuenta e inicio, guardar `colonias/en-punto` en la caché, leer `perfilControllerProvider.value` directo en una pantalla (usa `perfilCargado`) y dejar un repositorio simulado en `release`.

## 2026-11-10 — Coordenadas de colonias/en-punto con seis decimales (KNOCK-248)
- **Decisión:** `ColoniasRepositoryHttp` envía `lat` y `lon` con seis decimales (`toStringAsFixed(6)`).
- **Porqué:** el backend responde 422 si una coordenada trae más de 10 decimales o 16 caracteres, y el GPS del teléfono devuelve 15 o más; la persona veía «intentar de nuevo» en Tu zona. Seis decimales (~1 m) bastan y no envían más precisión de la necesaria.
- **A evitar:** concatenar un `double` en una consulta sin acotar sus decimales.

## 2026-11-10 — Previa sin sesión como la maqueta (spec 027, KNOCK-248; actualizada con D-12)
- **Decisión:** sin sesión la app abre en `/previa` (fuera del shell, sin barra inferior). Arriba la barra de marca con «Entrar» y «Registrarme» (ambos a `/entrar`); debajo, un **mapa a pantalla completa dibujado por la app** (`lienzo_mapa.dart`: barrios, parques, río y avenidas de la maqueta, claro y oscuro; sin SDK de mapas) con pan, pellizco y botones acercar, alejar y volver a mi ubicación (`VistaMapa` pura y `ControladorMapa`), el punto «Tú estás aquí» y **pines de ejemplo con calificación y color por oficio** (`pin_experto.dart`). El buscador (solo invita a entrar) y los chips (oficios reales más «Todos» y «No sé cuál», filtran pines, tarjetas y catálogo) flotan encima. Un panel inferior plegable (`DraggableScrollableSheet`: asomado, mitad, completo; «Ver lista» / «Ver mapa») trae «N expertos cerca de ti», la colonia de ejemplo, «Explorar servicios y trabajos», las tarjetas y el catálogo con sus cuatro estados (mismo `OficiosController`, sin `Authorization`). Los expertos de ejemplo se muestran **siempre**, también en tienda, con el rótulo fijo «Datos de ejemplo». Cerrar sesión termina en la previa. El destino de regreso (`/entrar?volver=…`) se valida contra una lista, vive en memoria (`destinoDeRegresoProvider`) y sobrevive a «completar perfil».
- **Porqué:** la demo debía verse como la maqueta antes de entrar y el primer intento (lista con un recuadro 4:3 y «Muy pronto» en tienda) no se parecía. D-12, decisión del Tech Lead: ejemplos siempre visibles y rotulados; el endpoint de expertos cercanos no existe y el SDK de mapas pide facturación.
- **Decisiones de implementación (a revisar):** se eliminaron la bandera `KNOCK_DEMO_DATOS`, `core/config/modo_demostracion.dart`, el panel «Muy pronto» y `scripts/verificar_release_sin_demo.py`; los colores del mapa viven en `core/tema/colores_mapa.dart` (regla: ningún widget con colores sueltos) y `VistaMapa` usa `dart:math` (regla: `domain` sin Flutter); `oficios/oficios.dart` exporta solo `Oficio` para que la previa no importe `oficios/domain/`; las pruebas de HU-001 y de cerrar sesión esperan la previa y `montarApp` pasa a `/entrar` por defecto (`abrirEnEntrada`).
- **Pendiente:** humo en teléfono, claro y oscuro, con capturas (T-15); revisar la política de la tienda sobre contenido de ejemplo antes de publicar fuera de la prueba interna; búsqueda y expertos reales (spec 027 del backend); mapa real y facturación del SDK de mapas; confirmar con el backend si «Mi auto», «Agua y tuberías» y «Luz y contactos» deben existir.
- **A evitar:** reintroducir una bandera que apague los ejemplos sin quitar el rótulo, escribir colores sueltos en widgets, pedir ubicación o permisos en la previa, un destino de regreso sin validar, y hacer `context.push` a un destino con parámetros desde la previa.

## 2026-11-10 — Ícono de lanzador de la app con el logo de Knock (KNOCK-242)
- **Decisión:** el ícono de Android es el logo de la ficha de Play: adaptativo (fondo crema `#FEF9F0` y primer plano con el logo dentro de la zona segura, con capa monocromática para el ícono temático) más los PNG heredados cuadrado y redondo en las cinco densidades; el manifiesto declara `roundIcon`. iOS no se tocó.
- **Porqué:** la app instalada seguía mostrando el ícono de Flutter; en Play y en el teléfono debe verse la marca.
- **A evitar:** volver a generar los PNG a mano sin cuidar la zona segura del 66 %, agregar un paquete de íconos al `pubspec.yaml` solo para esto, o cambiar el `applicationId` o el nombre de la app al tocar los recursos.

## 2026-11-10 — Versión 1.0.1 y registro de las dos primeras subidas a Play (KNOCK-230)
- **Decisión:** `app/pubspec.yaml` sube a `1.0.1+1` (1.0.0 + 1 punto de #37 tras corregir su etiqueta a `puntos-app-1`) y `docs/VERSIONES_PUBLICADAS.md` registra las subidas `app-v1.0.0-n0` (versionCode 1000000) y `app-v1.0.0-n1` (1000001). La próxima subida será `1.0.1` con n=0, versionCode 1000100.
- **Porqué:** `publish_info.py` toma el nombre de versión de `app/pubspec.yaml` y solo calcula `n` y el `versionCode` desde las etiquetas de Git; no suma puntos ni lee el registro. La segunda subida salió como 1.0.0 porque nadie subió la versión a mano. El `versionCode` nunca se repitió.
- **A evitar:** publicar sin aplicar antes `python scripts/ci/version.py bump --current <versión> --points <N>` a `app/pubspec.yaml`, suponer que el registro de versiones cambia el nombre de versión, o etiquetar un cambio de estilo (ícono, color) con más de 1 punto.
## 2026-11-10 — Correcciones a las specs 015 a 025 tras la revisión del PR #27 (KNOCK-243)
- **Decisión:** la spec 015 sube las fotos por el flujo de archivos privados de la spec 013 (`POST /api/v1/archivos/subidas`, `PUT` al SAS y `POST /api/v1/archivos/{id}/confirmar`, `uso: solicitud`) y envía `archivoId`, no el flujo de backend 032; los valores de `motivo` son los de backend 021 (`solicitud_sin_cotizaciones`, `solicitud_vencida`, `solicitud_cancelada`, `solicitud_ya_elegida`); la spec 016 agrega a la vista del cliente `rol`, el contacto público del técnico (`telefono?`, `whatsapp?`) y `lugar.tipo`, con un criterio nuevo (CA-21), y la 018 anota el 422 `errors.nivel` y el 409 `ya_verificado`. También se alinearon 015, 016, 019 y 020 con las specs de backend 020, 021, 022, 030 y 036.
- **Porqué:** con el flujo de la 032 la capa `data` se armaría contra rutas que no son (las fotos de una solicitud son privadas, backend 020 R-04); con otros nombres de `motivo` dos de cuatro caerían en «desconocido»; sin el contacto en la visita el cliente lo pierde al cerrar la hoja de confirmación (HU-033).
- **Reparto de la 015:** un PR por tarjeta (KNOCK-244, luego KNOCK-81 y luego KNOCK-245), con los CA repartidos en la spec (D-17) y los puntos de Jira (3, 3 y 2); decisión tomada sin consulta, ajustable por quien estima.
- **Pendiente:** el `PUT` a un SAS de Azure Blob exige `x-ms-blob-type: BlockBlob` y backend 025 (y la spec 013) no devuelve encabezados: queda como dependencia abierta en las specs 015 y 018, sin inventar el contrato; los avisos «tu técnico llegó» (016) y «cambió tu verificación» (018) no tienen evento en la spec 024; backend 022 no trae `llegadaEn` en la vista del cliente; los umbrales de calidad de foto de la 018 y el reparto de puntos por tarjeta de la 015 siguen sin decidir; los comentarios de Alexis sobre las specs 017, 021, 022 y 023 no se atendieron en esta pasada.
- **A evitar:** copiar rutas, códigos o nombres de campo de una spec de backend sin abrirla; dar por válido un `PUT` a un SAS sin los encabezados que exige Azure; guardar en el teléfono el contacto del técnico; inventar eventos en la spec 024 sin una decisión.

## 2026-11-10 — Versión final de la landing: una pantalla y animaciones CSS (KNOCK-258)
- **Decisión:** la página principal de la landing se rediseña en una sola pantalla sin scroll, con una ilustración en SVG incrustado y animaciones solo de CSS que se apagan con `prefers-reduced-motion`. El logo oficial de la maqueta (icono y letras) va incrustado solo en el encabezado; la ilustración es una casa dibujada aparte (techo de tejas, chimenea de ladrillo, ventanas con repisa y puerta de tablones), con insignias de oficios y ondas de «toc». Se conservan los enlaces (aviso de privacidad y eliminar mi cuenta y mis datos), el texto de «Próximamente en Google Play», las notas de seguridad, la versión del pie y las páginas legales. No se usa Lottie: necesita JavaScript y la política de contenido no lo permite. La spec 004 agrega R-06, R-07, CA-04 y CA-05.
- **Por qué:** el profesor pidió una landing sin scroll y la versión de entonces hacía scroll en pantallas bajas (320×568, 360×520 y celular horizontal); además se quería un diseño más cuidado para la entrega final.
- **Selector de tema:** enlaces «Claro» y «Oscuro» con `:target` (R-08), sin JavaScript ni `<input>`, porque la spec prohíbe formularios. Contacto e idioma quedan pendientes de decisión.
- **jscpd:** la barra de las dos páginas legales era un clon de 18 líneas; se separó con `data-pagina` en cada página en vez de excluirlas en `.jscpd.json` (archivo protegido, no se baja ningún control).
- **Pendiente de firma:** la nueva aprobación de la spec 004 la edita una persona a mano.
- **A evitar:** `<script>`, `style=""`, fuentes o imágenes de otro origen y archivos nuevos que obliguen a ampliar la CSP o el Dockerfile; colores fuera de los tokens `--color-*`; animaciones que sigan activas con movimiento reducido.

## 2026-11-10 — Contraste de los rótulos del mapa de la previa (KNOCK-175)
- **Decisión:** los rótulos del mapa dibujado (`PaletaMapa`, spec 027) se ajustan para cumplir 4.5:1 contra el halo que llevan detrás: en claro colonia `#585349`, avenida `#726440`, parque `#496B37` y río `#305B68`; en oscuro el río pasa a `#9CCBDB`. Se conserva el matiz de la maqueta. `colores_mapa_test.dart` (CA_014_03) revisa cada rótulo contra su halo (la colonia con su opacidad de 0.85) y el texto blanco de los pines.
- **Porqué:** spec 014 R-04 y KNOCK-175: todo par de texto del tema cumple 4.5:1. Los colores de `worldSvg` de la maqueta daban entre 2.27:1 y 4.18:1 en claro, y el río en oscuro repetía el par prohibido navy/navybg (4.25:1).
- **A evitar:** copiar de nuevo los colores de rótulos de la maqueta sin pasar la prueba, o medir el contraste contra el fondo del mapa en lugar del halo con el que se pinta cada rótulo.

## 2026-11-10 — El aviso de privacidad abre la página de la landing; dependencia `url_launcher` (KNOCK-260)
- **Decisión:** el texto «aviso de privacidad» de «Entra con tu celular» abre `https://knock-frontend-production.up.railway.app/privacidad/` en el navegador externo (spec 028). La dirección vive en `core/config/aviso_de_privacidad.dart` (valor por defecto, sustituible con `KNOCK_PRIVACY_URL`; solo `https`, sin credenciales). `AbridorDeEnlaces` en `core/enlaces/` envuelve `url_launcher`, que solo importa esa carpeta. El manifiesto declara la consulta de `https` en `<queries>` (Android 11 o posterior) sin permisos nuevos. Si no se puede abrir, sale un mensaje breve y la pantalla no cambia.
- **Dependencia evaluada:** `url_launcher` 6.3.3 (paquete oficial de flutter.dev, licencia BSD de 3 cláusulas, repositorio `flutter/packages`), con `url_launcher_android` 6.3.33, `url_launcher_ios` 6.4.2, `url_launcher_platform_interface` 2.3.2 y las implementaciones de Linux, macOS, web y Windows, todas del mismo repositorio y licencia. Versión exacta en `pubspec.yaml`. Se descartó una vista web embebida (`webview_flutter`): da a la página un lugar dentro de la app y obliga a mantener otro paquete.
- **Porqué:** el aviso solo tenía aspecto de enlace («aún no abre nada», pendiente de KNOCK-169) y las personas que instalaron la app desde la tienda no podían leerlo antes de aceptarlo; la tienda espera la política de privacidad accesible desde la app.
- **Pendiente:** humo en teléfono con la app instalada (CA-10), que hace el Tech Lead; los permisos del teléfono siguen en KNOCK-169.
- **A evitar:** importar `url_launcher` fuera de `core/enlaces`, abrir el aviso dentro de la app, escribir la dirección en otro archivo, poner celular o identificadores en la dirección, o hacer que tocar el aviso marque la casilla.
## 2026-11-10 — Se retira Idempotency-Key de las specs del Sprint 4 de la app (KNOCK-243)
- **Decisión:** la app no envía `Idempotency-Key` en la creación de solicitud, la elección, la llegada, el descarte, la cancelación ni la marca de leído (specs 015, 016, 019, 020 y 025). Backend 020, 021, 022, 028, 029 y 030 la quitaron. Una segunda elección responde 409 `solicitud_ya_elegida` y una segunda llegada, 409 `codigo_usado`: la app consulta el estado antes de mostrar un error. Quedó anotado el riesgo en cada spec.
- **Porqué:** decisión de José del 2026-11-10: no hay tiempo de implementarla en el Sprint 4 y la spec 010 ya la dejaba fuera.
- **A evitar:** reintroducir la clave en un repositorio de la app sin una spec propia de backend y de la app; dar por duplicada una solicitud sin consultar su estado. HU-024 CA4 y HU-033 CA3, que la exigían, se relajaron en `docs/backlog/`.

## 2026-11-10 — Códigos de error de las specs 015 a 025 de la app en inglés y snake_case (KNOCK-253)
- **Decisión:** las specs 015, 016, 018, 019, 020, 022, 023 y 025 de la app usan los mismos códigos de error en inglés que backend 020 a 037 (por ejemplo `request_already_chosen`, `code_used`, `request_not_dismissable`, `invalid_credentials`), y los valores de `motivo` coinciden con los del backend (`request_expired`, `request_cancelled`, `other_quote_chosen`). En la 015, `address_not_applicable` se lista como 422 junto con el resto de la validación de campos.
- **Por qué:** convención de errores de la spec 002 (KNOCK-253): un solo nombre por error entre API y app. Alexis pidió el mismo renombrado en la app en la revisión del PR de backend.
- **No se tocó:** la spec 021 (ya renombrada en su propio PR) ni los tipos de aviso de la spec 024 (`solicitud_cancelada`, `solicitud_vencida`), que son eventos de notificación y no códigos de error.
- **A evitar:** aprobar una spec de la app mientras su código de error difiera del de backend.

## 2026-11-10 — Dependencias de las fotos de la solicitud (KNOCK-244, spec 015 D-10)
- **Decisión:** se agregan `image_picker` 1.2.4, `path_provider` 2.1.6 e `image` 4.12.0, con la versión exacta en el `pubspec.yaml`.
  - `image_picker` y `path_provider` son del equipo de Flutter (flutter.dev, BSD-3-Clause).
  - `image` es de Brendan Duncan (MIT), mantenida y en Dart puro.
  - En OSV (`api.osv.dev`, ecosistema Pub) no hay avisos para esas versiones (consulta del 2026-11-10).
  - Paquetes que entran como transitivos: `archive`, `cross_file`, `mime`, `posix`, las implementaciones de plataforma de `image_picker` y `file_selector_*`.
  - `image_picker` usa la cámara y el selector del sistema por intención: el manifiesto no declara `CAMERA` (D-12).
- **Porqué:** HU-024 pide de 1 a 5 fotos. La app reduce cada foto a 1600 px de lado mayor y le quita el EXIF, incluida la ubicación, antes de subirla (CA-18). El borrador guarda las copias en un directorio privado de la app (R-07).
- **A evitar:** pedir el permiso `CAMERA` o de almacenamiento, guardar fotos en la galería, decodificar una foto antes de revisar su tamaño y su tipo por contenido, o hacerlo en el isolate principal (`prepararFotoEnSegundoPlano` usa `Isolate.run`).

## 2026-11-10 — Formulario «Pedir cotización» sin contrato todavía (KNOCK-244, spec 015)
- **Decisión:** se construyeron el dominio, el borrador, la preparación de fotos, el controlador y las tres pantallas, más el detalle. Los datos vienen de `SolicitudRepositoryDePrueba`, en memoria, porque el contrato todavía no tiene `/solicitudes` ni `/archivos` (backend 020 en Borrador; PR #63 de backend sin fusionar). Acuerdo con Julián: un solo PR de KNOCK-244 en borrador, que pasa a «listo» cuando llegue el contrato y se conecte el cliente generado en `solicitudRepositoryProvider`.
  - «Pide tu primera cotización» solo aparece fuera de release (`pedirCotizacionDisponibleProvider`), para que una versión publicada no cree solicitudes falsas.
  - La zona (`coloniaId`) es de la spec 017, que aún no está en la app. En release es `null` y el formulario avisa «Elige tu zona» sin enviar. Fuera de release se usa una colonia ficticia para la demo.
  - Las fotos remotas solo se pintan desde `dominiosDeFotosProvider`, que está vacío hasta que backend 020 y la spec 013 fijen el dominio de los enlaces firmados (CA-21).
  - La app sale de la copia de seguridad de Android (`android:allowBackup="false"` y `fullBackupContent="false"`, R-16). Así se cierra la duda de `allowBackup` que la spec 009 tenía abierta.
  - Al cerrar sesión se borran el borrador y la carpeta `fotos_solicitud` (`borrarBorradorDeSolicitud`, desde `SesionNotifier.cerrar`).
- **Porqué:** Julián aprobó avanzar con dominio, pantallas, repositorio falso, borrador y pruebas mientras no haya contrato (2026-11-10). El reparto de la spec 015 deja en KNOCK-244 los CA-01 a CA-06, CA-13 a CA-15, CA-17 a CA-19 y CA-21 a CA-24.
- **Pendiente:** CA-06, CA-13 y CA-23 en `solicitud_repository_api_test.dart` (capa `data` con el cliente generado); el dominio real de las fotos (CA-21); la zona de la spec 017.
- **A evitar:** publicar una versión con `SolicitudRepositoryDePrueba` o guardar la dirección en el borrador.
- **Actualización (2026-11-11):** se alineó con el retiro de `Idempotency-Key` (PR #33, decisión de Julián del 2026-11-10) y con los códigos de error en inglés (PR #39). La app ya no genera ni envía la clave. El doble envío se evita con el botón deshabilitado mientras se envía (CA-06), y el reintento tras un fallo de red es manual y no vuelve a subir las fotos.

## 2026-11-11 — Comparar cotizaciones sin contrato todavía (KNOCK-81, spec 015)
- **Decisión:** «Ver y elegir» (`/actividad/solicitud/:id/cotizaciones`) muestra hasta 5 tarjetas en el orden que manda el servidor. Cada chip de orden vuelve a pedir la comparación con `orden` (R-08): la app no reordena ni filtra. Mientras no exista el contrato, `SolicitudRepositoryDePrueba` simula a backend 021: diez segundos después de crear la solicitud llegan cuatro cotizaciones ficticias, ordenadas y etiquetadas con sus reglas (R-04 a R-07).
  - Los `motivo` usan los códigos en inglés (`request_without_quotes`, `request_expired`, `request_cancelled`, `request_already_chosen`).
  - Montos y calificaciones salen con formato de México (`es_MX`: «$1,100», «4.5») aunque la app esté en inglés (spec 015 §7, pesos mexicanos).
  - «Ver mi visita» depende de `visitaDisponibleProvider`, falso hasta que KNOCK-83 registre la ruta de la visita, para no dejar un botón sin destino.
  - «Elegir» no aparece todavía: lo agrega KNOCK-245 con la hoja de confirmación.
- **Porqué:** Julián pidió seguir con repositorio falso, un PR por tarjeta (244 → 81 → 245). El PR de 81 se apila sobre el de 244 porque necesita su detalle.
- **A evitar:** ordenar o filtrar las cotizaciones en el teléfono, o agregar teléfono o dirección al modelo `TecnicoResumen` (CA-10).

## 2026-11-11 — Ícono de Instagram en la landing (KNOCK-258)
- **Decisión:** el pie de la página principal lleva un ícono de Instagram dibujado en SVG, enlazado a `https://www.instagram.com/knock.mx/` con `rel="noopener noreferrer"` y `aria-label="Instagram de Knock"`; las pruebas y `check_links.py` permiten esa URL además de la de Google Play (spec 004 R-09 y CA-06, sin red al revisar).
- **Por qué:** el profesor pidió los íconos de las redes del proyecto y la primera cuenta ya existe; las demás se agregan cuando tengan URL oficial, y Google Analytics queda fuera porque la spec y la CSP prohíben scripts de terceros.
- **A evitar:** inventar enlaces de otras redes o apuntar a portadas genéricas, descargar el logo oficial, bajar el objetivo táctil de 44 px y ampliar la lista de URL externas sin tocar la spec.
## 2026-11-11 — El SCA de licencias deja pasar 15 paquetes de pub más (EXC-002, KNOCK-262)
- **Decisión** (Tech Lead): se agregan a `allow-dependencies-licenses` de `ci-pr.yml` y al alcance de EXC-002 (sin cambiar `creada` ni `vence`, 2027-01-30) archive@4.6.0, cross_file@0.3.5+5, file_selector_linux@0.9.4+1, file_selector_macos@0.9.5+2, file_selector_windows@0.9.3+6, image@4.12.0, image_picker_ios@0.8.13+15, image_picker_platform_interface@2.11.2, mime@2.1.0, posix@6.5.4, url_launcher_android@6.3.33, url_launcher_ios@6.4.2, url_launcher_linux@3.2.3, url_launcher_macos@3.2.6 y url_launcher_windows@3.1.6. Se mantiene `deny-licenses` y el job de SCA. La lista queda en 57 paquetes.
- **Porqué:** el CI de los PR #45 (KNOCK-244) y #46 (KNOCK-260) falla solo porque `dependency-review-action` recibe de pub las licencias en minúsculas y no las reconoce como SPDX (a url_launcher_windows no le detecta ninguna); no hay vulnerabilidades. Se leyó el LICENSE de cada versión en pub.dev: MIT (archive, image, posix), BSD-3-Clause (los otros 11) y BSD-3-Clause con un aviso de Apache-2.0 de un tercero (image_picker_ios). Todas están en la lista permitida de CONTRIBUTING.md.
- **A evitar:** agregar paquetes a la lista sin leer su LICENSE; olvidar que el action ignora la versión (una versión nueva sigue exenta y su licencia se revisa a mano); bajar `deny-licenses`; renovar EXC-002 sin volver a evaluar si el action ya normaliza las licencias de pub. Tras fusionar este PR, #45 y #46 deben traer `sprint-04` para ver el SCA en verde.

## 2026-11-11 — Imagen con personas reales en la landing (KNOCK-258)
- **Decisión:** la casa animada se reemplaza por `landing/img/hero.webp` (foto de personas reales sonriendo, generada con IA por el Tech Lead, sin texto ni logotipos, 800×800, menos de 80 KB) con la leyenda «Tu técnico de confianza, a tu puerta» en HTML y `alt` útil; el Dockerfile copia `img/` y las pruebas permiten solo ese archivo (spec 004 R-09 y CA-06).
- **Por qué:** el profesor pidió una landing emocional con una imagen grande de gente sonriendo y una leyenda sencilla; la CSP ya permite `img-src 'self'`, así que no hay recursos de terceros.
- **A evitar:** subir una imagen de más de 80 KB, poner texto dentro de la imagen, quitar el `alt`, cargarla de otro origen o con `loading="lazy"`, y usar rostros reales de terceros o de famosos.

## 2026-11-11 — Moodboard de fotos y cuatro redes en la landing (KNOCK-258)
- **Decisión:** la foto única se reemplaza por un mosaico de 22 WebP propios en `landing/img/` (cada uno de 24 KB como máximo, 215 KB en conjunto; solo 4 con `alt` descriptivo y el resto `alt=""`) armado solo con CSS: recortes densos con tamaño, giro y capa distintos que sobresalen de los bordes del panel y una capa de respaldo con fotos veladas para que nunca quede un hueco, borde de impresión o papel rasgado (`clip-path`), cinta adhesiva y adornos SVG con `aria-hidden`, dentro de un panel que ocupa la mitad derecha de la pantalla de arriba a abajo (en celular, una franja inferior con 9 fotos), medido con `container-type: size` y `cqw`/`cqh` para que escale sin deformar y recorte lo que sobresale; el encabezado, el texto, el lema y el pie quedan a la izquierda. El interruptor de tema pasa a ser uno solo (pista y perilla con sol y luna en SVG) hecho con dos enlaces de ancla y `:target`, sin `<input>` ni JavaScript (spec 004 R-08). El tope de peso de la página sube de 150 KB a 300 KB. El pie lleva Instagram, TikTok, X y Facebook con íconos propios y las URL exactas, sin parámetros de seguimiento (`_r`, `_t`, `s`, `mibextid`); `test_landing.py` y `check_links.py` las permiten (spec 004 R-09 y CA-06).
- **Por qué:** el profesor pidió una landing emocional con varias fotos de gente y los íconos de las redes del proyecto; la CSP ya permite `img-src 'self'` y no hay recursos de terceros. Todo queda en una pantalla sin scroll y el movimiento sigue apagado con `prefers-reduced-motion`.
- **A evitar:** pasar de 24 KB por foto o de 215 KB en conjunto, poner dos fotos de la misma escena una junto a otra, poner texto dentro de las imágenes, `loading="lazy"`, `style=""`, colores fuera de los tokens `--color-*`, copiar logos oficiales de las redes, volver a agregar parámetros de seguimiento a los enlaces y sacar fotos del panel sin `overflow:hidden` (generaría scroll), usar `<input>`, `<button>` o `role="switch"` en el interruptor (un enlace no responde a la barra espaciadora) y mostrar el panel en pantallas de menos de 36rem de alto.

## 2026-11-12 — Elegir una cotización sin contrato todavía (KNOCK-245, spec 015)
- **Decisión:** «Elegir» abre una hoja modal (D-08) que solo se cierra con sus botones mientras se confirma (R-18). Al confirmar muestra la cita: técnico, día y hora, precio y máximo, modalidad, contacto público (teléfono o WhatsApp, o «no publicó un teléfono») y lugar.
  - La cita vive en `EleccionController` y se olvida al cerrar la hoja (D-16): no se guarda en disco.
  - Un 409 (`EleccionRechazadaFailure`, con los cinco motivos de backend 021) muestra su texto, no ofrece reintentar y vuelve a pedir la comparación.
  - Un 503 dice «No pudimos confirmar tu elección» y deja reintentar a mano.
  - El repositorio de prueba permite una sola elección por solicitud, como backend 021 R-10 y R-11. Los teléfonos de prueba son ficticios (`5500000001`).
- **Pendiente:**
  - CA-20 completo (tras un 409 `request_already_chosen` por reintento, consultar la visita y mostrar la cita) necesita `GET /visitas/{id}` (spec 016, KNOCK-83) y el contrato.
  - Llamar o abrir WhatsApp desde la cita espera `url_launcher` (spec 016, D-06). Por ahora el número se puede seleccionar y copiar.
- **A evitar:** guardar la cita o el contacto en disco, o reintentar una elección sin que la persona lo pida.

## 2026-11-12 — Ver mi visita con el código, sin contrato todavía (KNOCK-83, spec 016)
- **Decisión:** `/actividad/visita/:id` muestra la visita del cliente. Según la modalidad, aparece una de dos cosas:
  - **A domicilio:** el técnico, su insignia, el día y la hora, el código en cuatro recuadros con «Ocultar código» y la regla de seguridad.
  - **En taller:** la dirección y «Cómo llegar».
- **Cómo funciona:**
  - La copia mínima de la visita (sin dirección del domicilio ni contacto, R-03) se guarda en el almacén seguro con un índice (`core/sesion/datos_de_visita.dart`). `SesionNotifier.cerrar` la borra con `borrarDatosDeVisita`.
  - Sin conexión se muestra esa copia (CA-02).
  - Un `motivoCodigo` borra el código de la copia (R-07). Una visita terminada o cancelada borra la copia completa.
  - La pantalla se refresca al volver a la app, sin sondeo.
  - `visitaDisponibleProvider` queda en verdadero, así que «Ver mi visita» ya lleva aquí desde la comparación y la cita.
- **`url_launcher` 6.3.3, el mismo que ya trajo la spec 028 (KNOCK-260); se reutiliza su `AbridorDeEnlaces` de `core/enlaces/`:**
  - Se usa para «Cómo llegar» (`https://www.google.com/maps/search/?api=1&query=` con `Uri.encodeComponent`), llamar (`tel:`) y WhatsApp (`https://wa.me/52…`), siempre con enlaces armados en `core/enlaces/enlaces.dart`, nunca con uno que llegue del servidor.
  - El manifiesto declara en `<queries>` VIEW `https` y DIAL `tel` (Android 11+).
  - Sus paquetes de plataforma pueden necesitar entrar a EXC-002 para el SCA, como pasó con `image`.
- **R-18:** `MainActivity` expone el canal `knock/pantalla` con `capturaEnRecientes`. La visita lo apaga al entrar y lo prende al salir (`setRecentsScreenshotEnabled`, Android 13+). Se verifica a mano en el teléfono.
- **A evitar:**
  - Guardar el código en `shared_preferences` o en un archivo.
  - Guardar la dirección del domicilio o el contacto en la copia local.
  - Abrir un enlace que no salga de `Enlaces`, o crear un segundo abridor en lugar de usar `core/enlaces/abridor_de_enlaces.dart`.
  - Borrar el índice de visitas cuando no existe: la prueba de un solo cierre de sesión cuenta los borrados.

## 2026-11-12 — Avisar a alguien de confianza (KNOCK-84, spec 022)
- **Decisión:** «Avisar a alguien de confianza» (en la visita, `puedeAvisar`) abre una hoja que hace esto:
  - Pide el texto **una vez** con `POST /visitas/{id}/aviso`, con cuerpo vacío y sin `Idempotency-Key`.
  - Muestra la vista previa y la lista de contactos.
  - Ofrece «Enviar por SMS» (`sms:` con `body`), «Enviar por WhatsApp» (`https://wa.me/52…?text=`, o la hoja de compartir si no hay WhatsApp) y «Compartir sin guardar» (`share_plus`).
  - La app no envía nada por sí sola.
- **Respaldo y casos especiales:**
  - Un texto que dice traer código o dirección se descarta.
  - Sin conexión o con error, el texto se arma con `DatosAvisoLocal`: solo nombre, verificación, día y hora, copiados de la visita guardada en `knock.aviso.respaldo.{id}`, que vence 24 h después del día de la cita.
  - Con 409 `visit_not_notifiable` no se ofrece ningún canal.
- **Contactos:**
  - Máximo 10, nombre de 2 a 40 caracteres y celular de 10 dígitos, sin repetir.
  - Viven solo en el almacén seguro (`knock.contactos.confianza`) y se administran también desde Mi cuenta (`/cuenta/contactos`, D-01).
  - El cierre de sesión borra contactos y respaldos (`borrarDatosDeVisita`, solo lo que existe).
- **Manifiesto:**
  - Agrega la consulta SENDTO `sms` y `dataExtractionRules`, que excluye todo de la copia en la nube y de la transferencia entre teléfonos (Android 12+).
  - Sin `READ_CONTACTS`, `SEND_SMS` ni `CALL_PHONE`.
- **`share_plus` 13.3.1** (Flutter Community, BSD-3-Clause; sin avisos en OSV el 2026-11-12; no pide permisos). Puede necesitar EXC-002 para el SCA.
- **A evitar:** pasarle a la plantilla local el código o la dirección, enviar el canal o el contacto al servidor, o pedir permisos de contactos o SMS.

## 2026-11-11 — Los agentes implementan las tareas de las specs aprobadas (KNOCK-243)
- **Decisión:** `AGENTS.md` y `.opencode/agents/implementer.md` dejan de decir «esta primera etapa es solo de especificación: no ejecutes las tareas». Ahora dicen que, si la spec está **Aprobada**, el agente implementa solo las tareas de su `task.md`, de una en una y con sus pruebas escritas primero. Una persona decide qué spec o grupo de tareas se activa; el agente no aprueba, no firma y no fusiona.
- **Porqué:** las specs 020 a 037 de backend y 015 a 028 de la app quedaron aprobadas el 11 de noviembre y el plazo del proyecto exige implementarlas; la regla anterior hacía que los agentes se negaran a programar aunque la spec estuviera aprobada. La autorización del cambio es del Tech Lead.
- **A evitar:** implementar una spec en Borrador o lo que no esté en sus tareas, activar todas las specs a la vez (son más de 250 tareas y no caben en el plazo: se activan por grupos), o que un agente apruebe, firme o fusione.
## 2026-11-12 — Códigos de TOTP, Web Locks, activación, aviso sin límite y respaldo local seguro en las specs de la app (KNOCK-243)
- **Decisión:** la 023 del panel usa los códigos `invalid_code`, `challenge_expired` y `locked` (el bloqueo lo decide el servidor; el contador del panel es solo visual), serializa la renovación entre pestañas con Web Locks y agrega la pantalla `/activar` con el token en el fragmento `#`. La 022 deja el conteo de avisos como solo informativo (sin límite de 10 por hora) y arma el respaldo sin conexión con `DatosAvisoLocal` en el almacenamiento seguro, con caducidad, borrado al cerrar sesión y fuera de los respaldos del teléfono. La 017 reutiliza la consulta por código postal 10 minutos en memoria y revalida con `ETag` (backend 023 R-16, `private, no-cache`). Las specs 024 y 012 llevan solo una nota que remite a backend 037.
- **Por qué:** backend 033 y 037 cambiaron sus contratos; hoy el `<application>` de `AndroidManifest.xml` no declara `allowBackup`, `dataExtractionRules` ni `fullBackupContent`, y el registro de dispositivos sigue contra `RegistroDispositivosSimulado` porque backend aún no publica el endpoint.
- **Pendiente de firma:** las specs 017, 022 y 023 de la app cambiaron de fondo y las firma una persona a mano; este cambio no toca ninguna sección «Aprobación». Los renombres de #39 y #35 no piden firma nueva.
- **A evitar:** mostrar un contador de intentos del panel como si decidiera algo; guardar el token de activación o el secreto TOTP en el navegador; guardar datos de la visita fuera del almacenamiento seguro o dejarlos en los respaldos del teléfono.

## 2026-11-12 — Memoria.md se fusiona sin conflictos al agregar entradas (KNOCK-265)
- **Decisión:** `.gitattributes` marca `Memoria.md` con `merge=union`. Cuando dos ramas agregan entradas distintas al final, `git merge` en local conserva las dos y ya no marca conflicto.
- **Por qué:** casi todos los conflictos de los PR de las últimas semanas eran de `Memoria.md`, porque cada PR agrega su entrada en el mismo lugar. Se probó en un repositorio de prueba: dos ramas con entradas distintas se fusionaron sin conflicto y quedaron las dos.
- **Límite (sin verificar en GitHub):** `merge=union` lo aplica Git en la máquina de quien hace `git merge origin/sprint-04`. No se verificó si el botón «Merge» de GitHub también lo aplica; si no, la ficha del PR puede seguir mostrando conflicto hasta que se traiga `sprint-04` a la rama con `git merge`. Se mide con el primer PR que lo necesite.
- **A evitar:** editar una entrada ya existente de `Memoria.md` en dos ramas a la vez (el driver duplica o mezcla líneas); fusionar sin revisar que la entrada nueva quedó entera y separada de la anterior por una línea en blanco.

## 2026-11-13 — Rutas de las pruebas de la spec 015 distintas a las de la spec (KNOCK-244 y KNOCK-81)
- **Decisión:** algunas pruebas de la spec 015 viven en archivos que agrupan una pantalla, no en el archivo exacto que dice la columna «Verificación». `sdd_lint --trace 015` las encuentra igual, porque busca por el nombre del caso.

  | Casos | Archivo en la spec | Archivo real |
  |---|---|---|
  | CA_015_07 a CA_015_10 | `cotizaciones_screen_test.dart`, `cotizaciones_controller_test.dart`, `tarjeta_cotizacion_test.dart` | `test/features/actividad/presentation/cotizaciones_test.dart` |
  | CA_015_03, CA_015_05, CA_015_16 y CA_015_17 (pantalla) | `selector_fotos_test.dart`, `paso_cuando_donde_test.dart`, `accesibilidad_solicitud_test.dart` | `test/features/actividad/presentation/pantallas_solicitud_test.dart` |

- **CA_015_10:** ya no es una lista literal. Lee los campos de `TecnicoResumen` y `Cotizacion` en `domain/cotizacion.dart` y falla si alguno se llama `telefono`, `whatsapp`, `direccion` o `celular`.
- **A evitar:** pruebas de aceptación que no fallen aunque cambie el modelo, como contar los elementos de una lista escrita en la misma prueba.

## 2026-11-13 — Ajustes de la revisión de Julián a KNOCK-245 y KNOCK-83 (specs 015 y 016)
- **CA-20 cerrado (spec 015):** si al reintentar la elección el servidor responde 409 `request_already_chosen`, `EleccionController` pide la comparación, toma su `visitaId`, consulta la visita (`VisitaRepository`, spec 016) y muestra esa cita como hecha. Si no hay visita que consultar, queda el mensaje de CA-12. Prueba: `CA_015_20` en `cotizaciones_controller_test.dart`. La parte contra el contrato sigue esperando el OpenAPI de backend 021.
- **Índice de visitas:** `VisitaLocalRepositorySeguro.guardar` escribe **primero el índice** y después los datos; `borrar` hace lo contrario. Si la app se cierra entre las dos escrituras, queda un id sin datos (inofensivo) y nunca un código que el cierre de sesión no encuentre. Prueba: corte en la segunda escritura dentro de `visita_test.dart`.
- **Fuera de la lista de archivos de la spec 016 (§9):** `android/app/src/main/kotlin/app/knock/mobile/MainActivity.kt` (canal `knock/pantalla`) y `lib/core/plataforma/captura_en_recientes.dart`, que implementan R-18.
- **Pendiente:**
  - Comprobar a mano, en un teléfono con Android 13 o superior, que la miniatura de recientes no muestra el código.
  - Subir las capturas del emulador. Las dos cosas las hace Erick con un dispositivo.

## 2026-11-13 — Ajustes de la revisión de Julián a KNOCK-84 (spec 022)
- **CA_022_18:** prueba con ese nombre en `test/seguridad/seguridad_cliente_test.dart`. Revisa que los archivos del aviso y de la visita no escriban en consola, registros ni reportes (`print`, `log`, `FlutterError.report`, Crashlytics, Sentry). También revisa que `ContactoConfianza`, `MensajeAviso` y `ContactoNoGuardado` no muestren nombre, celular ni texto en su `toString()`. `sdd_lint --trace 022` ya no marca ningún caso faltante.
- **409:**
  - Solo `visit_not_notifiable` bloquea el aviso; tiene su propio error, `AvisoNoPermitidoFailure`.
  - Cualquier otro `ConflictoFailure` cae en el respaldo con la advertencia de CA-16.
  - El adaptador de la API debe mapear ese código a ese error.
- **Defensa extra (R-06):**
  - El texto del servidor se revisa contra el código de la copia local de la visita, junto o separado por espacios, puntos o guiones. Si lo trae, no se usa, aunque diga `incluyeCodigo: false`.
  - Los ids de contacto usan `relojSolicitudProvider` y no `DateTime.now()`.
  - El respaldo del aviso escribe primero el índice, igual que la copia de la visita.

## 2026-11-13 — Dos bugs de la revisión de Julián al #55 (KNOCK-84, spec 022)
- **Contactos de otra cuenta tras cerrar sesión (CA-13):**
  - `contactosProvider` no era `autoDispose` y nunca se volvía a leer, así que la lista de la cuenta anterior seguía en Mi cuenta y en la hoja.
  - Ahora es `autoDispose` y observa `cierresDeSesionProvider` (`core/sesion/sesion.dart`), un contador que `SesionNotifier.cerrar` sube **después** de borrar los datos locales.
  - Observar `sesionProvider` no bastaba: cambia antes del borrado, así que podía volver a leer contactos que aún existían.
  - Prueba: `borrado_visita_test.dart` revisa la lista que ve la persona.
- **Respaldo del aviso huérfano (CA-20):** `VisitaLocalRepositorySeguro.borrar` quitaba la visita del índice sin borrar `knock.aviso.respaldo.<id>`. Ahora lo borra con la visita. Prueba: abrir una visita guarda el respaldo solo; cuando la visita termina no queda nada en el almacén.
- **Ruta:** los contactos viven en `/cuenta/contactos-de-confianza`, como dice la T-06 de la spec 022.
- **A evitar:** que un proveedor que muestra datos locales de la cuenta dependa del cambio de sesión en vez del fin del borrado, o borrar una visita sin sus datos asociados.


## 2026-11-13 — Estado real de las tareas de la spec 007 (KNOCK-221)
- **Qué cambió:** `specs/007-integracion-continua-y-publicacion/task.md` marca T-01 a T-04 como hechas (`ci-pr.yml`, jobs de app y panel, jobs de secretos y dependencias, `publish-android.yml`) y T-05 como parcial. Antes decía «pendiente» en todas, aunque el cierre ya estaba en la entrada del 2026-11-05.
- **Pendiente:** la revisión de pares de la PR #11, que se fusionó sin revisión registrada; comprobar en Play Console que la versión aparece en la pista interna; la prueba cerrada con 12 testers (R-06) es manual. `plan.md` dice «Borrador» y la spec «Aprobada»: lo decide una persona.

## 2026-11-13 — El build de la landing en Railway fallaba por el .dockerignore (KNOCK-258)
- **Qué pasó:** desde el rediseño de la landing (KNOCK-258) el despliegue en Railway fallaba con `"/img": not found` y el sitio publicado seguía con el diseño anterior. `landing/.dockerignore` ignora todo salvo una lista de permitidos y no tenía `!img/`, aunque el `Dockerfile` copia esa carpeta.
- **Decisión:** se añade `!img/` y una prueba (`landing/tests/test_contexto_build.py`) que falla si el `Dockerfile` copia una ruta que el `.dockerignore` no permite o que no existe.
- **A evitar:** añadir carpetas a la landing sin revisar el `.dockerignore`; dar por bueno un cambio de landing solo porque pasa el CI de GitHub, que no construye la imagen.

## 2026-11-14 — Aviso a un contacto: prueba de la miniatura y `share_plus` sin excepción (KNOCK-84, KNOCK-83)
- **Prueba de la miniatura (spec 016 R-18 / CA-08):** según el reporte de Erick, en emulador Android 15 (API 35) la miniatura de recientes sale en blanco con la visita abierta y vuelve a verse normal al salir. Con las pestañas en `StatefulShellRoute.indexedStack`, si la visita queda abierta en Actividad y se cambia de pestaña, la miniatura sigue en blanco hasta salir de la visita: es más protección, no una fuga; el Tech Lead lo aceptó como riesgo.
- **`share_plus` 13.3.1:** el SCA del CI de esta PR pasó en verde (commit 277a14c), así que no necesita EXC-002; esto aclara la nota del 2026-11-12, que decía que «puede necesitarla».
- **Pendiente:** Erick sube las capturas del flujo, con nombre, teléfono, dirección y código tapados, a KNOCK-83 y KNOCK-84; todavía no hay adjuntos en Jira. T-09 de la 016 y T-08 de la 022 siguen pendientes por la integración con API simulada, el recorrido con semillas y esas capturas.
- **A evitar:** dar por hechas las tareas de recorrido y capturas sin adjuntar la evidencia, o subir capturas con datos personales o con el código de la visita visible.

## 2026-11-16 — Arreglos del flujo solicitud → cotizaciones → visita probado en teléfono (KNOCK-83, KNOCK-84)
- **Hecho:** el detalle de la solicitud se vuelve a pedir solo cada 3 s mientras espera cotizaciones (`intervaloRefrescoSolicitudProvider`; el temporizador se cancela al cerrar la pantalla) y entonces aparece «Ver y elegir (N)»; la pestaña Actividad lista las solicitudes que guarda el doble en memoria (`SolicitudRepository.listar`, spec 015 D-03), la más reciente primero; la pantalla de cotizaciones sin ellas tiene «Reintentar»; la visita muestra el avatar del técnico (inicial, o su `fotoUrl` solo si el dominio está permitido).
- **Pruebas:** `flujo_solicitud_test.dart` recorre el doble real (refresco del detalle, lista de Actividad, «Reintentar», cita en taller con «Cómo llegar», técnico C sin contacto). CA-02 de la 016 y CA-13 de la 022 ya tenían prueba (`visita_test.dart`, `borrado_visita_test.dart`).
- **Pendiente:** el doble no trae `fotoUrl` porque `dominiosDeFotosProvider` sigue vacío hasta que backend 020 y la spec 013 fijen el dominio; la lista de Actividad vive solo en memoria (se pierde al cerrar la app) hasta que la spec 020 consuma `GET /solicitudes`.
- **A evitar:** probar en teléfono con `esperaCotizaciones = Duration.zero` y dejarlo en el código: oculta el fallo de la espera de 10 s.

## 2026-11-16 — Maqueta base de la app: capa visual simulada (KNOCK-273)
- **Qué cambió:** se sube `app/lib/features/maqueta/`, la reconstrucción de las 52 pantallas de `maqueta-knock` con estado simulado (`maq`, `maq.pv`), rutas `/m/...`, mapa de Google, cobertura y animaciones. Lo real se queda real: login por SMS, oficios, colonias, ubicación, perfil y cierre de sesión. Spec 045.
- **Dependencias nuevas:** `flutter_svg` (logo de Knock) y `lottie` 3.8.2 fijo (animaciones propias generadas con `app/tool/lottie_gen/generar_lotties.py`). Pendiente anotar aquí el resultado de la evaluación de licencia y vulnerabilidades del CI.
- **Decisión:** los textos de esta capa usan `tr()` con un diccionario es->en, no claves ARB; cada spec de pantallas migra a ARB al conectar su pantalla.
- **Pendiente:** bandera `MODO_MAQUETA` y rótulo de datos de ejemplo, reescribir las pruebas del diseño anterior y decidir la cobertura de `features/maqueta`.
- **A evitar:** dejar la capa simulada como definitiva: cada spec de pantallas quita su dependencia de `maq` al conectar su API; mostrar datos de ejemplo como reales en un build de producción.

## 2026-11-16 — MODO_MAQUETA: bandera, aislamiento y cobertura sin tocar el CI (KNOCK-273)
- **Qué cambió:** `core/config/modo_maqueta.dart` (`MODO_MAQUETA`, apagada por defecto; `modoMaquetaProvider`). Con ella apagada el router, la barra y la raíz son los de `sprint-04`; con ella encendida el router registra `/m/...` y las pantallas de la maqueta, y un rótulo fijo «Datos de ejemplo» (`RotuloDeEjemplo`, spec 027) se ve en toda pantalla. `features/maqueta/fachada_maqueta.dart` es lo único que el router y `app.dart` importan; `app_shell.dart` solo recibe un gancho genérico `iconoDe`. `rutas.dart` acepta `/m/...` solo con `maqueta: true`.
- **Línea base:** `sprint-04` (0aab7a5) tiene 742 pruebas en verde y 88,2 % de cobertura. Las 95 pruebas en rojo tras subir la maqueta eran regresiones nuevas, no fallos previos.
- **Defecto corregido:** `maqueta/estado.dart` guardaba el celular en `shared_preferences` (sin cifrar; TC-HU-052-06). Ahora usa el almacén seguro y se borra al cerrar sesión.
- **Cobertura:** la maqueta pesa el 61 % de las líneas medidas. Una prueba por ruta con contenido y rótulo (`modo_maqueta_test.dart`) cubre el 52,9 % de ella y deja la suite en 67,3 %, sin excluir carpetas, sin bajar el umbral y sin tocar `.github/`.
- **Desbordamientos:** eran un artefacto de las pruebas: `flutter test` no carga Nunito del `pubspec.yaml` y usa una fuente de cuadrados. `test/soporte/fuente_nunito.dart` la carga; con ella no hay desbordamiento en ninguna de las 45 rutas a 412×892 dp.
- **Gobernanza (`codemap --check`, `jscpd`):** la maqueta importaba internos de `entrada` e `inicio` y repetía dos funciones. Ahora usa las fachadas públicas `features/entrada/entrada.dart` y `features/inicio/inicio.dart` (misma convención que `actividad.dart`) y un solo `chipRapido` en `ui.dart`; el mapa de `docs/architecture` está regenerado. Sin tocar umbrales ni `.github/`.
- **Pendiente:** el recorrido en emulador (CA-01) y las verificaciones de CA-06 (oscuro e inglés) y CA-07 («reducir movimiento»); gitleaks; la evaluación de licencias de `flutter_svg` y `lottie` según el CI. Las 2 pruebas de `seguridad_cliente` fallan en equipos con `google-services.json` local (ignorado por git) y pasan en un checkout limpio.
- **A evitar:** probar la maqueta con la fuente de pruebas por defecto y concluir que hay desbordamientos; importar `features/maqueta/` desde otro módulo que no sea la fachada; mostrar datos de ejemplo sin el rótulo.

## 2026-11-16 — Verificación de la maqueta base: qué se comprobó y qué no (KNOCK-273)
- **Comprobado:** `flutter analyze --fatal-infos --fatal-warnings` y `dart format --set-exit-if-changed` sin cambios; `sdd_lint`, `sdd_lint --trace 045`, `codemap --check`, `check_exceptions`, `sync_agents --check` y `pin_actions --check` en verde; `jscpd` 0,17 % (umbral 3 %); `gitleaks` 8.30.1 (binario oficial con suma verificada, configuración del repo) sin hallazgos en `sprint-04..HEAD`; `flutter build apk --debug` compila con y sin `--dart-define=MODO_MAQUETA=true`; 826 de 826 pruebas y 67,7 % de cobertura en un checkout limpio.
- **CA-06 y CA-07:** `maqueta_a11y_test.dart` prueba el tema oscuro y el inglés en 12 rutas (una por función, con contenido y rótulo) y «reducir movimiento» (espera en fotograma fijo, mensajes sin fundido). `sinMovimiento` daba siempre «sin movimiento» bajo `flutter test`; se añadió `ignorarEntornoDePruebas` (`@visibleForTesting`) para poder probar el ajuste del sistema, y se comprobó que 3 de las 4 pruebas de CA-07 fallan si el código lo ignora.
- **Bandera apagada:** con datos de ejemplo cargados en memoria, ninguna pantalla normal los muestra ni lleva el rótulo, y las rutas `/m/...` no abren pantallas de la maqueta. `Persona Demo` no es de la maqueta: viene del perfil simulado de `sprint-04`.
- **Rótulo fijo:** cubre texto o acciones en 11 de 45 rutas; propuesta en la spec (§12.6), sin aplicar.
- **Licencias:** los 7 paquetes nuevos (flutter_svg 2.4.0, lottie 3.8.2, path_parsing 1.1.0, cli_util 0.6.0, vector_graphics 1.3.1, vector_graphics_codec 1.2.0, vector_graphics_compiler 1.3.6) son MIT o BSD-3 según su LICENSE en la caché de pub. No están en la lista del CI: ver spec §12.7.
- **No comprobado:** recorrido en teléfono o emulador (CA-01), `osv-scanner` (necesita Docker, apagado), el CI real del PR, ni un APK release. En equipos con `google-services.json` local fallan 2 pruebas de `seguridad_cliente` (pasan en un checkout limpio).
- **Hallazgo ajeno a este PR:** `gitleaks` sobre toda la historia local marca 2 coincidencias de `knock-android-keystore-password` en el commit `ab7683b` de la rama local `feature/KNOCK-221-ci-and-android-publishing`, que no está en `sprint-04` ni en esta rama.
- **A evitar:** dar por probado en teléfono lo que solo se montó en pruebas; ampliar la lista de licencias del CI sin revisar cada LICENSE ni sin autorización.

## 2026-11-16 — El rótulo «Datos de ejemplo» pasa a franja fija (KNOCK-273)
- **Qué cambió:** el chip flotante arriba a la derecha tapaba texto o acciones de la esquina en 11 de 45 rutas. `RaizMaqueta.envolver` (`fachada_maqueta.dart`) ahora dibuja una franja fija con su propio alto, barra de estado incluida, y la app debajo con el margen superior ya quitado (`MediaQuery.removePadding`), así que no hay margen doble ni nada cubierto.
- **Prueba:** `rotulo_no_tapa_test.dart` recorre las 45 rutas en 5 escenarios (320×640, 360×740, 412×892 con y sin muesca, y 800×1280) y exige que ningún texto ni elemento tocable quede bajo la franja; falla si el rótulo vuelve a flotar. La lista de rutas se comparte en `test/soporte/rutas_maqueta.dart`.
- **Hallazgo sin corregir:** a 320 y 360 dp siete filas de la maqueta desbordan (con Nunito cargada); a 412 dp o más no. No son del rótulo. La prueba los registra en esos dos tamaños sin ocultar el resto y exige cero en los demás. Spec §12.8.
- **A evitar:** poner el rótulo encima de la pantalla; dar por bueno el diseño en teléfonos angostos solo porque funciona a 412 dp.

## 2026-11-16 — Primer CI del PR #66: jscpd y SCA (KNOCK-273)
- **`jscpd` (gobernanza) falló con solo 0,18 %:** con `.jscpd.json` cualquier clon da código de salida 1, no solo pasar del umbral del 3 %. Había 3 clones míos: el campo de búsqueda repetido en Inicio y Explorar (ahora `CampoBuscarK`, `features/maqueta/campo_buscar.dart`) y los ayudantes repetidos entre las tres pruebas del modo maqueta (ahora `test/soporte/preparar_maqueta.dart`). En Windows `jscpd` marca además un clon con `docs/templates/` porque el patrón `docs/**` no lo excluye; en el CI (Linux) no ocurre.
- **SCA (licencias) falló como se esperaba:** «could not detect the validity of all licenses» para cli_util 0.6.0, flutter_svg 2.4.0, lottie 3.8.2, vector_graphics 1.3.1, vector_graphics_codec 1.2.0 y vector_graphics_compiler 1.3.6 (pub las informa en minúsculas: mit, bsd-3-clause). `path_parsing` no se marcó. Sin vulnerabilidades altas. Pendiente de autorización: ampliar `allow-dependencies-licenses` y EXC-002 como en KNOCK-262.
- **A evitar:** dar por bueno `jscpd` mirando solo el porcentaje sin comprobar su código de salida.

## 2026-11-16 — Revisión integral del PR #66 para pasar a «Ready for review» (KNOCK-273)
- **CI en `aab92ac`:** pasan App (830 pruebas, cobertura 67,7 %, build), gobernanza (el `jscpd` ya sin clones), contrato, SAST, Semgrep, Gitleaks y landing. Fallan solo `pr-points` (falta la etiqueta `puntos-app-N`) y `sca` (licencias); `gate` falla por esos dos. `branch-name` está desactivado (`ENFORCE_BRANCH_RULES` sin definir): en local marcaría 5 encabezados de commit de 103 a 104 caracteres (máximo 100) y el tipo `style`; corregirlos exige reescribir el historial, así que no se tocan.
- **Licencias:** de los 7 paquetes nuevos el SCA marcó 6 (los 4 BSD-3 y flutter_svg y lottie, MIT); `path_parsing` no. Evidencia: `sha256` y origen `hosted https://pub.dev` de cada uno en `pubspec.lock` (el CI valida `pub get --enforce-lockfile`), LICENSE del paquete publicado, etiqueta `license:` de pub.dev y LICENSE del repositorio (xvrh/lottie-flutter MIT; flutter/packages y dart-lang/tools BSD-3-Clause). Todas están en la lista permitida de CONTRIBUTING.md. Parche mínimo preparado (ci-pr.yml y EXC-002, fechas sin cambio), sin aplicar.
- **Etiqueta de puntos:** cuenta el tipo de cambio (CONTRIBUTING §9), no los puntos de Jira; la recomendación y las alternativas están en el PR. La etiqueta `puntos-app-5` ya existe en el repositorio.
- **A evitar:** aplicar la ampliación de licencias sin que el Tech Lead revise el diff de `.github/` y de EXC-002; confundir los puntos de Jira con los de versionamiento.

## 2026-11-16 — El SCA de licencias deja pasar 6 paquetes de pub más (EXC-002, KNOCK-273)
- **Decisión** (Tech Lead, 2026-11-16): se agregan a `allow-dependencies-licenses` de `ci-pr.yml` y al alcance de EXC-002 (sin cambiar `creada` 2026-11-02 ni `vence` 2027-01-30) cli_util@0.6.0, flutter_svg@2.4.0, lottie@3.8.2, vector_graphics@1.3.1, vector_graphics_codec@1.2.0 y vector_graphics_compiler@1.3.6. La lista pasa de 57 a 63; `deny-licenses` no cambia y no se agrega ningún permiso general.
- **Porqué:** el job SCA del PR #66 solo falla porque `dependency-review-action` recibe de pub las licencias en minúsculas (`mit`, `bsd-3-clause`) y no las reconoce como SPDX; no hay vulnerabilidades altas. Es la misma causa que KNOCK-262.
- **Evidencia (leída el 2026-11-16):** `pubspec.lock` fija cada versión con `source: hosted` y su `sha256` (cli_util 89b8801b…, flutter_svg 455a2203…, lottie 3ce005da…, vector_graphics 06081e4f…, vector_graphics_codec 023f3afd…, vector_graphics_compiler 7d3d604c…) y el CI valida `pub get --enforce-lockfile`. El LICENSE de cada paquete publicado coincide con la etiqueta `license:` de pub.dev y con el LICENSE de su repositorio de origen: MIT (flutter_svg y lottie; `xvrh/lottie-flutter` es MIT en GitHub) y BSD-3-Clause (cli_util, vector_graphics, vector_graphics_codec y vector_graphics_compiler; `dart-lang/tools` y `flutter/packages`). Todas están en la lista permitida de CONTRIBUTING.md.
- **Matiz de lottie:** su archivo LICENSE conserva la plantilla `Copyright (c) [year] [fullname]` sin rellenar. El texto es el de la licencia MIT y así lo etiquetan pub.dev y GitHub, pero no nombra a un titular. Se acepta con esta constancia; si se prefiere evitar el matiz, la alternativa es reemplazar lottie y rehacer las animaciones de la maqueta.
- **Fuera del alcance:** `path_parsing` 1.1.0 también es nueva y el SCA no la marcó, así que no se agrega. Ningún otro paquete entra en la excepción.
- **A evitar:** agregar paquetes a la lista sin leer su LICENSE; olvidar que el action ignora la versión (una versión nueva sigue exenta y su licencia se revisa a mano); bajar `deny-licenses`; renovar EXC-002 sin volver a evaluar si el action ya normaliza las licencias de pub.

## 2026-11-16 — Dominio de zona (KNOCK-47, spec 017 T-02)
- **Hecho:** `Zona`, `ResultadoZona` y `RegistroListaEspera` son dominio Dart puro sin coordenadas; la lista de colonias se copia como inmutable y la cobertura se toma del servidor. Se movió el validador de CP existente al dominio y se reexporta para conservar sus consumidores; el municipio opcional sigue la spec, sin duplicar validadores. Las cuatro pruebas de dominio y la suite completa (835 pruebas) pasan, igual que `flutter analyze`.
- **T-01 pendiente:** el workflow `contract-publish` del backend espera un secreto que creará el Tech Lead. Dudas para él antes de integrar: `colonias/en-punto` documenta 422 para coordenadas inválidas frente al 400 de la spec; `municipio` figura obligatorio pero anulable en OpenAPI frente a opcional en la spec; `PUT /me` está en `openapi.identity.v1.json`, separado del contrato de Market. T-02 sigue la spec para el municipio sin decidir el contrato.
- **A evitar:** inferir cobertura por el prefijo del CP, registrar coordenadas o dar por integrado el contrato antes de la publicación y decisión del Tech Lead.

## 2026-11-16 — Contratos de zona e Identity (KNOCK-47, spec 017 T-01)
- **Decisión:** se vendorizan los contratos de Market e Identity desde `origin/sprint-04` de `knock-backend`, commit `34f2fb52be98ecc85f85124cca89fb31a0095eab`. `contracts/openapi.v1.json` conserva Identity y `contracts/openapi.market.v1.json` contiene Market; el generador combina ambos y rechaza colisiones incompatibles. `colonias/en-punto` responde 422 para coordenadas inválidas, según la resolución del Tech Lead.
- **Diferencia del generador:** `docs/endpoints.md` del backend define `municipio` como opcional en la lista de espera, pero OpenAPI `WaitlistRequest` lo marca obligatorio y anulable. No se cambia el dominio; la integración deberá contemplar esta diferencia con el Tech Lead.
- **Procedimiento:** la skill `api-client-contract` está desactualizada: cita `scripts/sync_contract.py` y `scripts/gen_clients.sh`, que no existen. Para Dart se usa `python3 app/tool/generar_cliente_api.py` y se verifica con `python3 app/tool/generar_cliente_api.py --check`; no se modificó la skill protegida.
- **Pendiente:** T-03 a T-08 y la conexión de zonas por CP y lista de espera con endpoints reales se coordinan con el Tech Lead.
- **A evitar:** sobrescribir Identity con Market, editar a mano los contratos o el cliente generado, asumir que `municipio` es obligatorio para la persona o conectar endpoints sin coordinar las tareas pendientes.

## 2026-11-16 — Actualización de contratos de zona desde la referencia remota (KNOCK-47)
- **Hecho:** `origin/sprint-04` de backend avanzó a `b5706244eeef66b1c2731152c99bbd1f49da6f7d`; se actualizó Market desde esa referencia y se regeneró el cliente. Identity coincide con la misma referencia y se conservó sin cambios.
- **A evitar:** suponer que una copia previa de Market sigue coincidiendo con la referencia remota; conectar T-03 a T-08 sin coordinación con el Tech Lead.
## 2026-11-16 — Vencimiento en horario de México (KNOCK-71, spec 025 T-01)
- **Decisión:** dominio nuevo `Vencimiento` y `PresentacionVencimiento`; no existía una regla equivalente. Recibe el instante actual para pruebas deterministas y no decide el estado del servidor. Aprobado por el Tech Lead: redondeo hacia abajo y UTC−6 en una sola constante para la hora de Ciudad de México.
- **Riesgo:** si cambia el horario de Ciudad de México, se actualiza esa constante; algunos municipios de la frontera norte sí conservan horario de verano, pero la app usa la hora de Ciudad de México. No se agregó biblioteca de zonas por la regla de sin dependencias nuevas. El refresco de CA-10 queda para T-04.
- **A evitar:** usar la zona del teléfono o interpretar «cerrando» como estado vencido confirmado por el servidor.
## 2026-11-17 — Enmienda 1 de la spec 045: la maqueta es la interfaz de la app
- **Decisión:** el Tech Lead decidió que la maqueta es la base y la interfaz de la app, y que cada pantalla se conecta poco a poco a los endpoints reales, sin mantener dos aplicaciones. La enmienda queda escrita en la spec 045 (§13) y espera su aprobación.
- **Porqué:** la versión original de la spec reemplazaba cada pantalla de la maqueta por otra «real»; eso duplica pantallas y trabajo. Reutilizar los repositorios y el cliente generado en la propia pantalla de la maqueta es más corto.
- **Cómo:** E-01 a E-06 en §13: conexión por fases, lo sin backend sigue rotulado como ejemplo, el envío de solicitudes sigue simulado mientras el backend no tenga archivos ni moderación, y la bandera `MODO_MAQUETA` no cambia de valor por defecto en esta enmienda.
- **A evitar:** crear pantallas paralelas para lo que la maqueta ya cubre; importar el estado simulado desde una pantalla conectada; cambiar el valor por defecto de la bandera sin decidirlo.

## 2026-11-17 — Fase 1: los oficios de la maqueta salen del backend
- **Decisión:** la lista de oficios (`mec`, `plo`, `ele`) deja de estar escrita en cinco pantallas de la maqueta y se lee de `GET /oficios` por el controlador que ya tiene la app (con caché y ETag). Primera conexión de la enmienda 1 de la spec 045.
- **Porqué:** el backend ya devuelve los mismos tres oficios, con la misma modalidad que usa la maqueta; así el catálogo manda y los datos visuales (icono, color, textos) se quedan locales, por clave.
- **Cómo:** `RaizMaqueta` escucha el controlador y guarda las claves en `maq.oficios`; un oficio que la maqueta no sabe dibujar se omite. Si falla, no se inventan oficios: sale un aviso con Reintentar. Pruebas `CA_045_10` y `CA_045_12`; `ESTADO.md` lleva la tabla de conexión (CA-11).
- **A evitar:** volver a escribir la lista a mano en una pantalla; mostrar oficios de ejemplo cuando falla la red.


## 2026-11-17 — Fase 1b: zona por código postal, por punto y lista de espera
- **Decisión:** el paso de zona de la entrada de la maqueta pide la zona al servidor (`GET /zonas/cp/{cp}`, `GET /colonias/en-punto`) en lugar de decidirla en el teléfono, y la hoja de fuera de cobertura puede registrar la lista de espera (`POST /zonas/lista-espera`). El mapa de Inicio también usa la colonia del servidor.
- **Porqué:** la spec 017 (R-05) prohíbe deducir la cobertura del prefijo del código postal; antes la maqueta aceptaba cualquier código que empezara con 428 y tenía cuatro colonias fijas.
- **Cómo:** repositorios `ZonasRepository` y `ListaEsperaRepository` (HTTP real, simulado sin `KNOCK_API_URL`), mapeador del contrato y proveedores en `inicio_providers.dart`. El teléfono solo valida los 5 dígitos (R-04); la lista de espera lleva solo el código postal escrito y nunca coordenadas (R-08); el botón se deshabilita mientras guarda (R-15); los errores salen sin códigos HTTP (R-11).
- **Pendiente:** guardar la colonia y el código postal en el perfil con `PUT /me` (R-06), la caché de `catalogo/zonas` (R-09) y la zona local (R-10); «Explorar de todos modos» sigue usando las cuatro zonas de la maqueta.
- **A evitar:** decidir la cobertura en el teléfono; enviar coordenadas a la lista de espera.

## 2026-11-17 — Fase 1c: las sesiones abiertas de la maqueta son las reales
- **Decisión:** «Dónde está abierta tu cuenta» (Privacidad y datos) lee `GET /me/sesiones` y cierra con `DELETE /me/sesiones/{id}` por un controlador de la feature cuenta; se borró el estado simulado `maq.sessions`.
- **Porqué:** la maqueta mostraba un «Samsung Galaxy A54» y un «Navegador en computadora» fijos; el repositorio real ya existía desde la spec 026 sin pantalla.
- **Cómo:** `SesionesController` (sin reintento automático, con Reintentar), widget `SesionesAbiertas` con carga, error y vacío; la sesión de este teléfono no se cierra desde aquí (el servidor responde 409); los errores salen sin códigos HTTP. Pruebas `CA_045_10` y `CA_045_12`.
- **A evitar:** mostrar sesiones de ejemplo cuando falla la red.

## 2026-11-17 — Fase 2: Actividad de la maqueta muestra las solicitudes reales (KNOCK-277)
- **Decisión:** con sesión iniciada y `KNOCK_API_URL` válida, Actividad lee `GET /solicitudes` y, al abrir una, `GET /solicitudes/{id}`. Cada solicitud se convierte en un `Job` marcado como real y se mezcla con las simuladas de la sesión. El envío (`POST /solicitudes`) sigue simulado (E-05).
- **Porqué:** segunda conexión de la enmienda 1 (E-06); el repositorio y los mapeadores del contrato ya estaban hechos y probados.
- **Cómo:** controlador `SolicitudesRealesController` (sin reintento automático, con Reintentar) y puente en `_PuenteDeDatos`; la lista no trae la clave del oficio, así que se reconoce por el nombre con el catálogo de oficios (una solicitud de un oficio que la maqueta no dibuja se omite); la descripción sale del detalle. Carga, error sin datos de ejemplo y vacío (CA-12). Cita, terminada y cancelada se dibujan sin técnico: su visita se conecta en la fase de visita.
- **A evitar:** mostrar solicitudes de ejemplo cuando falla la red; pedir las solicitudes sin sesión o sin API.

## 2026-11-17 — Fase 3: cotizaciones, elección, visita y aviso de la maqueta son los reales
- **Decisión:** comparar y elegir cotizaciones (`GET .../cotizaciones`, `POST .../elegir`), la visita o cita del cliente (`GET /visitas/{id}`) y el aviso de confianza (`POST /visitas/{id}/aviso`) usan la API en las solicitudes reales. «Ya llegué» (`POST /visitas/{id}/llegada`) no se conecta.
- **Porqué:** el técnico no tiene cómo encontrar sus visitas (no existe `GET /tecnicos/me/trabajo`, backend 036), así que esa pantalla no puede llegar con datos reales; hacerlo antes obligaría a inventar un ejemplo.
- **Cómo:** `VisitaRealGate` pide la visita, la pasa a la `Job` (técnico como `Prov` sintético con prefijo `api:`) y la pantalla de la maqueta dibuja lo del servidor. Sin código real no se muestra «0000» sino el motivo (usado, vencido, bloqueada, no aplica). El aviso usa el texto del servidor, que nunca lleva el código ni la dirección; antes la maqueta lo incluía en el mensaje. En una visita real se ocultan reprogramar y cancelar (sin endpoint). Las cajas del código ya no desbordan a 320 dp.
- **A evitar:** mostrar un código inventado; poner el código o la dirección en el aviso; ofrecer acciones sin endpoint en una visita real.
## 2026-11-17 — Enmienda 2 de la spec 045: maqueta encendida por defecto y sin franja de ejemplo
- **Decisión:** `MODO_MAQUETA` va encendida por defecto (se apaga con `--dart-define=MODO_MAQUETA=false`) y se retira la franja fija «Datos de ejemplo» de la maqueta. También se arregla el mapa, que se quedaba oscuro en modo claro. La enmienda queda escrita en la spec 045 (§14) y espera su aprobación.
- **Porqué:** la maqueta es la interfaz de la app (enmienda 1); mantener dos modos y un rótulo fijo no tiene sentido cuando lo ya conectado usa la API real. Con la bandera encendida por defecto el flujo de Play no necesita pasarla.
- **Cómo:** `modoMaquetaDeCompilacion` con `defaultValue: true`; las pruebas de la app normal apagan la bandera en `montarApp` (parámetro `maqueta`, por defecto falso) y las de la maqueta piden `maqueta: true`. El mapa recibe una `ValueKey` por tema para recrearse al cambiarlo.
- **A evitar:** dos overrides del mismo proveedor en `montarApp` (Riverpod no los admite); volver a poner un rótulo fijo sin decidirlo.

## 2026-11-17 — El mapa sigue el ajuste «Apariencia» de la app
- **Decisión:** la app le dice a Android su propio modo de noche (0 sistema, 1 claro, 2 oscuro) según «Apariencia», por el canal `knock/pantalla` (`modoNoche`, Android 12 o superior), y el mapa se crea con el `colorScheme` del tema.
- **Porqué:** el mapa nativo se oscurecía con el modo de noche de Android y no con el tema de Flutter: con el teléfono en oscuro y la app en «Claro» el mapa seguía oscuro. Probado en un Huawei (el motor de mapas de Huawei ignora el estilo JSON y el `colorScheme`).
- **Cómo:** `ModoNocheDeLaApp` y `modoNocheSincronizadoProvider` (se observa desde `KnockApp`), `MainActivity` usa `UiModeManager.setApplicationNightMode`. No cambia el modo del teléfono. Antes de Android 12 no hace nada.
- **A evitar:** tocar solo el estilo JSON o el `colorScheme` del mapa; en este teléfono no bastan.

## 2026-11-17 — Índice de specs y planes alineados con el estado real (KNOCK-181)
- **Decisión:** `specs/README.md` y los `plan.md` y `task.md` de las specs aprobadas dejan de decir «Borrador». El índice sigue los encabezados de cada `spec.md`: las specs 015 a 025 y la 028 pasan a Aprobada. Las tablas de dependencias de algunos planes todavía nombran «Borrador» en otras specs y se corrigen aparte.
- **Porqué:** el índice y las notas de los planes contradecían a las specs aprobadas; quien lea primero el índice entiende que la app tiene specs sin aprobar.
- **A evitar:** actualizar el encabezado de una spec sin actualizar el índice, su `plan.md` y su `task.md` en el mismo cambio.

## 2026-11-17 — Respuestas verificadas para la evaluación de la app (KNOCK-181)
- **Decisión:** `docs/EVALUACION.md` reúne las respuestas a las preguntas de evaluación de la app, el panel y la landing con el archivo donde se comprueba cada una: herramientas de CI y CD, rutas que consume la app, logout contra la API, permisos, eliminar cuenta, validaciones y pruebas.
- **Porqué:** las respuestas salían contradictorias según el archivo que se leyera primero (por ejemplo, el logout parecía simulado porque la maqueta usa un repositorio de ejemplo).
- **A evitar:** afirmar que algo se valida en la app cuando lo valida el backend; dar cifras de pruebas sin decir que son declaraciones y no una corrida.

## 2026-11-17 — El aviso de privacidad de la maqueta nombra al responsable real (KNOCK-289)
- **Decisión:** el aviso completo de la maqueta ya no muestra `[RAZÓN SOCIAL]`, `[DOMICILIO]` ni `[CORREO DE PRIVACIDAD]`; el responsable y su domicilio son los mismos que publica la landing en `landing/privacidad/index.html` (sección «Responsable»). Una prueba falla si aparece cualquier marcador entre corchetes con mayúsculas.
- **Porqué:** el texto legal se veía con marcadores sin llenar mientras la landing ya publicaba los datos reales.
- **Cómo:** prueba `app/test/features/maqueta/aviso_privacidad_test.dart`; el texto del responsable se copió tal cual de la landing. La sección 7 ya no lleva un correo inventado: remite al responsable indicado al inicio, hasta que José decida si se publica el correo de la landing.
- **A evitar:** inventar o cambiar datos del responsable; dejar marcadores entre corchetes en textos legales; corregir aquí diferencias de fondo con la landing sin decisión de José.
## 2026-11-17 — Permisos con aviso previo en los flujos reales (spec 012, T-05, KNOCK-169)
- **Decisión:** la ubicación ya no se pide sin explicar para qué. `ubicarConAviso` (en `features/inicio/domain`, exportada por el barrel de inicio) pregunta primero si el permiso ya está concedido (`UbicacionRepository.permisoConcedido`, solo consulta) y, si falta, muestra `explicarPermiso`; con «Ahora no» no llega la petición del sistema y se devuelve `Denegada`. La usan el botón «Mi ubicación» del mapa, la tarjeta de colonia de Inicio y el paso de zona de la entrada de la maqueta (donde «Ahora no» deja el campo del código postal). `avisoPrevioDe` (core/permisos) arma el aviso con la comprobación de que la pantalla sigue montada. El mapa de la maqueta, al crearse, centra solo si el permiso ya estaba concedido (`ubicarSiHayPermiso`); antes lanzaba la petición del sistema sin aviso.
- **Porqué:** R-06, R-07 y CA-04; los avisos y `SelectorDeZona` existían, pero los flujos reales llamaban a `obtenerUnaVez` directo. No se agregó ningún paquete ni permiso de manifiesto: se reutiliza `geolocator`.
- **Pendiente:** notificaciones: el aviso previo ya existe en Configuración, pero `GestorPermisosNoDisponible` sigue por defecto (el adaptador real exige FCM, `POST_NOTIFICATIONS` y `google-services.json`, T-01). Cámara: `image_picker` abre la cámara del sistema sin permiso `CAMERA` (spec 015, D-12), así que no hay petición que explicar. La tarjeta de Inicio no ofrece código postal tras negar (el Inicio real no se usa con la maqueta encendida).
- **A evitar:** llamar a `obtenerUnaVez` sin pasar por `ubicarConAviso`; pedir un permiso en `initState` o al crear un mapa; agregar `permission_handler` solo para esto.
## 2026-11-17 — Revocar el token de renovación nuevo si no se puede guardar (KNOCK-252)
- **Decisión:** si `SesionNotifier._renovar` no guarda los tokens nuevos tras dos intentos, además de cerrar la sesión local intenta `POST /auth/logout` con el acceso nuevo: una sola vez, sin esperar la respuesta, sin reintento y sin registrar nada.
- **Porqué:** el token de renovación nuevo (el que la API acababa de emitir) quedaba vivo hasta vencer sin que la app lo tuviera guardado.
- **Cómo:** `_revocarSinEsperar` usa el transporte público (la sesión vigente aún es la vieja, así que el cliente autenticado pondría el acceso viejo) y `enviarJson` ganó el parámetro opcional `cabeceras`. Pruebas en `cliente_autenticado_test.dart`. La spec 026 §13 lleva la redacción propuesta; su estado no cambió.
- **A evitar:** esperar el logout o reintentarlo; mandarlo por `transporteApiProvider` (llevaría el acceso viejo); poner tokens en errores o registros (R-11).

## 2026-11-19 · KNOCK-293 · Pruebas interactivas en teléfono con el arranque actual
- **Qué cambió:** `app/integration_test/soporte/entrada_ficticia.dart` deja de sobrescribir `sesionInicialProvider` y agrega `sinSesionGuardada()` (borra el almacén seguro); las pruebas de tabs y configuración la llaman antes de `arrancar`. `entrar.dart` toca «Entrar» desde la previa antes de escribir el celular.
- **Por qué:** en teléfono las dos pruebas fallaban: `arrancar()` ya fija `sesionInicialProvider` y Riverpod no admite sobrescribirlo dos veces; y sin sesión la app abre en la previa (spec 027), no en la pantalla del celular.
- **Decisiones (con porqué):** (1) Limpiar la sesión guardada en lugar de sobrescribir el proveedor: así no se cambia `arrancar` de producción. (2) Se corren con `--dart-define=MODO_MAQUETA=false`, porque se escribieron para el shell real y no para la maqueta.
- **Pendiente:** recorridos sobre la maqueta y un workflow `nightly` en emulador (no existe ninguno).
- **A evitar:** que el soporte de las pruebas repita overrides que `arrancar` ya fija; borrar la sesión del dispositivo sin avisar a quien use el teléfono para demostraciones.

## 2026-11-19 · KNOCK-293 · Recorrido E2E de la maqueta en teléfono
- **Qué cambió:** `app/integration_test/maqueta_recorrido_test.dart` recorre la maqueta (bandera por defecto) en teléfono físico: previa sin sesión, entrada con celular y código, las cuatro pestañas del cliente (sin Trabajo), Mi cuenta, Configuración y el aviso de privacidad.
- **Por qué:** las pruebas de tabs y configuración se escribieron para el shell real (`MODO_MAQUETA=false`) y no cubren lo que se muestra hoy con la maqueta.
- **Verificación:** dos corridas seguidas en un LMU-LX9 (Android 12) con «All tests passed» (~9 s cada una, sin contar la compilación). Los textos del recorrido se comprobaron contra el código de la maqueta.
- **A evitar:** correr varias instalaciones seguidas en el teléfono para depurar una prueba (cada `flutter test` reinstala la app); asumir que un texto de la maqueta existe sin buscarlo en `lib/`.
- **No cubre:** el mapa, el detalle de cada historia ni una corrida en CI (no hay workflow `nightly`).

## 2026-11-21 — Crear solicitud conectada al servidor (KNOCK-288)
- **Qué cambió:** «Enviar solicitud» de la app llama a `POST /solicitudes` cuando hay sesión y `KNOCK_API_URL` (`crearSolicitudReal` en `solicitudes_reales.dart`, botón en `SolicitarScreen`). Tras crear se agrega la solicitud real y se vuelve a pedir la lista. Sin API sigue el flujo de datos de ejemplo.
- **Por qué:** la pantalla solo agregaba una solicitud local y nunca llamaba al repositorio real que ya existía.
- **Decisiones (con porqué):** (1) Sin `Idempotency-Key`: el contrato (`contracts/openapi.v1.json`) no la define; el botón se deshabilita mientras envía y un error nunca se reintenta solo. (2) La app solo guarda el nombre y el código postal de la colonia, así que el `coloniaId` se busca en `GET /zonas/cp/{cp}` por nombre. (3) Las fotos no se suben (no hay endpoints de archivos desplegados): `fotos` va vacío.
- **A evitar:** el contrato pide de 1 a 5 `fotos` en `POST /solicitudes`; mientras no haya subida de archivos, el servidor puede rechazar la solicitud y la persona verá el mensaje de error. No darlo por funcionando de punta a punta hasta probarlo contra el servidor. Tras un corte de red a media petición, reintentar a mano puede duplicar la solicitud (no hay clave de idempotencia).
## 2026-11-21 — Conectar la app a la API real: base común (KNOCK-288)
- **Qué cambió:** ayudantes para leer el JSON del contrato (`core/red/contrato_json.dart`) y el contrato de la API en `contracts/openapi.v1.json` con el cliente generado (71 operaciones, KNOCK-277). Es la base de las ramas de repositorios de KNOCK-288 (la app usa datos de ejemplo donde todavía no hay endpoint conectado) (direcciones, casa y auto, técnicos de confianza, mis datos, zona, búsqueda y trabajo), que van en PR aparte y dependen de esta.
- **Por qué:** cada repositorio lee las respuestas con los mismos ayudantes, sin copiarlos (jscpd).
- **A evitar:** no editar el cliente generado a mano; no abrir los PR de repositorios antes de que esta base esté en `sprint-05`.

## 2026-11-25 — La solicitud se crea con sus fotos, detrás de un interruptor (KNOCK-288)
- **Qué cambió:** «Enviar solicitud» sube de 1 a 5 fotos por el flujo privado del backend (`POST /imagenes/subidas` con `proposito = solicitud`, `PUT` al enlace temporal y `POST …/confirmar`) y crea la solicitud con sus `archivoId`. Antes de salir del teléfono cada foto pasa por `prepararFoto` (reducción y sin metadatos, incluida la ubicación). El `PUT` va por un transporte aparte, sin la sesión, y solo a un enlace `https`. Todo queda detrás del interruptor de compilación `SUBIDA_DE_FOTOS`, **apagado por omisión**: apagado, el botón no llama a la API y sigue el flujo de datos de ejemplo. Se corrigió que la quinta foto no se pudiera agregar (el selector múltiple exige un límite de 2 o más).
- **Por qué:** el backend exige de 1 a 5 fotos para crear la solicitud; confirmar una foto depende del almacenamiento y la moderación reales de Azure, que no se han probado desde la app.
- **Pendiente:** probar en teléfono contra dev con `--dart-define=SUBIDA_DE_FOTOS=true`; la spec 015 (T-04) describe la ruta anterior de archivos y no la de la spec 062 del backend.
- **A evitar:** subir el archivo que entrega el selector sin prepararlo; mandar el token al enlace temporal; registrar el enlace; encender el interruptor en la publicación sin haber probado la confirmación en dev.
## 2026-11-25 — Las rutas protegidas envían el token de la sesión (KNOCK-288)
- **Qué cambió:** el cliente envía el `Authorization: Bearer` en las rutas de la API salvo las públicas: `auth/firebase`, `auth/refresh`, `oficios`, `recuperacion-acceso`, `tecnicos/autocompletar` y `tecnicos/{id}` (un solo segmento de 24 hexadecimales). La lista sale de los `[AllowAnonymous]` del backend y de las rutas `anonymous` del gateway. `/busqueda` tampoco se guarda en la caché de respuestas.
- **Por qué:** el gateway y el backend piden sesión en el resto de las rutas; con la regla por omisión, una ruta nueva del contrato queda protegida sin tocar el cliente.
- **Pruebas:** `rutas_protegidas_test.dart` (lista pública y protegida) y `sesion_en_flujos_reales_test.dart` (las llamadas de los repositorios reales de solicitudes, visitas y zonas, contra una API falsa que exige la sesión).
- **A evitar:** volver a una lista de rutas protegidas; agregar una ruta pública sin comprobar su `[AllowAnonymous]` y su política en el gateway; hacer que `tecnicos/{id}` coincida por prefijo.

## 2026-11-25 — Cliente HTTP falso compartido por las pruebas de repositorios (KNOCK-90)
- **Qué cambió:** `test/soporte/cliente_que_responde.dart` reemplaza el bloque que repetían las pruebas de los repositorios de Explorar y de «Mi casa y mi auto».
- **Por qué:** al juntarse las dos ramas en `sprint-05`, `jscpd` marcó el bloque como duplicado.
- **A evitar:** copiar el cliente falso en otra prueba de repositorio; bajar el umbral o excluir las pruebas de `jscpd`.

## 2026-11-25 — Recuperar la cita cuando la cotización ya estaba elegida (KNOCK-245)
- **Qué cambió:** ante un 409 `request_already_chosen`, el controlador pide la comparación de esa solicitud, toma su `visitaId`, lee la visita y la muestra como «cita existente», sin atribuirla a la cotización que se reintentó; si algo no coincide deja el estado de error. También recarga la lista, el detalle y la comparación. Es la segunda de las dos partes en que se dividió el PR #99.
- **Por qué:** la persona ya tiene una cita y debe verla; el contrato no dice con qué cotización se creó.
- **Pendiente:** sin probar contra el backend desplegado.
- **A evitar:** inventar el `cotizacionId` de la visita recuperada; reintentar la elección de forma automática.

## 2026-11-25 — Montaje común en las pruebas de la cita recuperada (KNOCK-245)
- **Qué cambió:** las pruebas del controlador que simulan `request_already_chosen` comparten una función de montaje y otra para la comparación con visita.
- **Por qué:** `jscpd` marcaba el montaje repetido.
- **A evitar:** copiar el montaje en un caso nuevo; excluir las pruebas del control de duplicados.
## 2026-11-25 — Elegir cotización con el cliente generado (KNOCK-245)
- **Qué cambió:** la elección usa `ChooseQuoteApi` del cliente generado y rechaza una confirmación que sea de otra solicitud o de otra cotización. Es la primera de las dos partes en que se dividió el PR #99.
- **Por qué:** una ruta escrita a mano no falla al compilar cuando cambia el contrato, y una confirmación ajena no se debe mostrar como la cita de la persona.
- **Pendiente:** recuperar la cita tras un 409 `request_already_chosen` (segunda parte); sin probar contra el backend desplegado.
- **A evitar:** armar la ruta de elegir a mano; aceptar una confirmación sin comparar sus identificadores.

## 2026-11-25 — Estado de las tareas tras el lote de conexión (KNOCK-288)
- **Qué cambió:** `task.md` de las specs 015, 031 y 036 reflejan solo lo fusionado en `sprint-05` con CI en verde (#97, #98, #103, #104, #106 y #107). «Hecha contra el contrato» significa implementada según el OpenAPI y las specs, con pruebas; no que se haya probado contra el backend desplegado.
- **Por qué:** las filas decían «en revisión» o «bloqueada» para cosas ya fusionadas.
- **Pendiente:** textos en ARB de las pantallas de la maqueta (specs 031 y 036), subida de fotos con Azure y el cliente regenerado.
- **A evitar:** marcar como hecha una tarea con criterios sin cumplir (por ejemplo, ARB) o cuyo flujo está apagado.

## 2026-11-26 — Avisos y preferencias contra la API (KNOCK-105)
- **Qué cambió:** con sesión y API, «Avisos» lista por páginas y marca leídos (uno y todos) y «Qué avisos recibir» muestra los interruptores que manda el servidor, incluido cuáles se pueden apagar; un interruptor solo cambia cuando el servidor lo confirma. Feature `bandeja_avisos`.
- **Por qué:** las dos pantallas usaban listas de ejemplo en memoria.
- **Pendiente:** abrir el destino de un aviso (el contrato no publica la forma de `destino`), el contador de la campana (CA-15), textos en ARB (CA-18) y los avisos `sistema` y sin rol (backend sin fusionar). Sin probar contra el backend desplegado.
- **A evitar:** adivinar la forma de `destino`; fijar en la app qué avisos se pueden apagar; descartar un tipo que la app no conoce.
## 2026-11-26 — Técnicos de confianza contra la API (KNOCK-91)
- **Qué cambió:** con sesión y API, «Mis técnicos de confianza» lista por páginas y quita (`GET` y `DELETE /me/tecnicos-confianza`), el botón «Guardar» del perfil de un técnico real usa `PUT` y `DELETE`, y el contador de Mi cuenta sale de esa lista. El repositorio viene de la rama local de KNOCK-288.
- **Por qué:** las tres pantallas usaban una lista de ejemplo en memoria.
- **Pendiente:** textos en ARB (CA-13) y «Volver a contratar» desde la lista real (el contrato no trae el oficio). El atajo desde «Calificar» llega con las opiniones. Sin probar contra el backend desplegado.
- **A evitar:** guardar en el servidor un id de ejemplo o el de una visita (`api:visita:…`).
## 2026-11-26 — Alta de técnico contra la API y rol de técnico desde el perfil (KNOCK-57)
- **Qué cambió:** con sesión y API, «Registrarse como técnico» crea el perfil con `POST /tecnicos` (`features/tecnico`): sin segundo código SMS, sin pedir el celular ni la lista de servicios (la ruta no los recibe), con al menos un oficio del catálogo, el radio solo a domicilio y la dirección solo con taller. Al cargar `GET /me`, `esTecnico` decide el indicador de técnico.
- **Por qué:** el registro solo vivía en memoria y pedía un código simulado; y como la app no usaba `esTecnico`, la pestaña Trabajo se perdía al volver a abrirla.
- **Pendiente:** textos en ARB (CA-58) y los estados de la pantalla (CA-46); sin probar contra el backend desplegado. La pestaña Trabajo y sus pantallas siguen con datos de ejemplo.
- **A evitar:** permitir el alta solo con «otro oficio» (el servidor exige uno del catálogo); decidir el rol de técnico con datos locales cuando hay API.

## 2026-11-26 — KNOCK-288: enmiendas de las specs de la app alineadas con el backend
- app 029: GET /me/exportaciones/ultima y aviso sin enlace
- app 034: tipo «sistema» y avisos sin rol
- app 037: 404 not_a_technician
- app 040: 404 para ajenos y 400 con datos mal formados
- El panel web queda fuera de alcance por decisión de José; sus specs no se tocan.

## 2026-11-26 — Una sola versión de «Ver más» y del cambio entre datos reales y de ejemplo (KNOCK-105)
- **Qué cambió:** `core/red/paginas_por_cursor.dart` y `PantallaSegunSesion` reemplazan el código repetido entre avisos y técnicos de confianza.
- **Por qué:** al juntarse las dos ramas, el mapa de código marcó el duplicado.
- **A evitar:** pasar la comprobación del mapa por `| tail` (oculta el código de salida).

## 2026-11-26 — Opiniones y reputación contra la API (KNOCK-266, spec 041)
- **Qué cambió:** `features/opiniones/` conecta `GET /tecnicos/{id}/opiniones`, `POST /visitas/{id}/opinion` y `POST /opiniones/{id}/respuesta`. En la maqueta, el perfil y «Opiniones» de un técnico real muestran lo del servidor (con la última copia en memoria sin conexión) y una solicitud terminada se califica desde Actividad. El perfil de un técnico real ya no usa datos de ejemplo (fallaba por no tener servicios).
- **Por qué:** las pantallas usaban opiniones inventadas.
- **Pendiente:** «Mi reputación (Responder)» sigue de ejemplo: ninguna lectura del contrato le da a la app el id de técnico de la cuenta para pedir sus opiniones (el repositorio de la respuesta ya está). Las fotos de opiniones esperan la entrega de imágenes (spec 032). Sin probar contra el backend desplegado.
- **A evitar:** usar `PUT /tecnicos/me` solo para averiguar el id propio.
## 2026-11-26 — Consentimientos y descarga de datos contra la API (KNOCK-127)
- **Qué cambió:** con sesión y API, «Privacidad y datos» lee y cambia `me/consentimientos` y, con `--dart-define=EXPORTACION_DE_DATOS=true`, pide y consulta la descarga (`me/exportaciones` y `me/exportaciones/ultima`), con textos en ARB.
- **Por qué:** los interruptores y «Pedir» solo vivían en memoria.
- **Pendiente:** la descarga va apagada porque su almacenamiento en Azure no existe; abrir el aviso `exportacion_lista` aún no lleva a esta pantalla; «Corregir mis datos» sigue de ejemplo. Sin probar contra el backend desplegado.
- **A evitar:** guardar o registrar el enlace de descarga.

## 2026-11-26 — Eliminar la cuenta desde la app (KNOCK-104)
- **Qué cambió:** pendientes, solicitud y cancelación de la eliminación contra la API (spec 029).
- **Por qué:** conectar la pantalla de cuenta al contrato.
- **A evitar:** probarlo contra una cuenta real sin avisar; no se probó con el backend desplegado.

## 2026-11-26 — Acciones del cliente en la visita (KNOCK-266)
- **Qué cambió:** cancelar, proponer otra fecha y reportar «no se terminó» contra la API (spec 040, VIS-04, VIS-06 y VIS-10).
- **Pendiente:** responder una propuesta (el contrato no entrega la fecha propuesta ni quién la hizo), permiso de fotos (falta el texto de consentimiento que cita D-03), agenda y acciones del técnico. Sin probar contra el backend desplegado.
- **A evitar:** aceptar una propuesta sin ver la fecha.

## 2026-11-26 — Perfil público del técnico contra la API (KNOCK-90)
- **Qué cambió:** el perfil de un técnico real muestra el resumen del servidor y, con sesión, el detalle, sus servicios, si llega a la colonia y las fotos de trabajos (specs 036 y 037). `tecnicos/{id}` lleva el token solo si hay sesión.
- **Pendiente:** sin probar contra el backend desplegado.
- **A evitar:** abrir el perfil desde la búsqueda, que según la spec 021 lleva a pedir cotización.

## 2026-11-26 — CI: E2E en emulador, ofuscación al publicar y DAST (KNOCK-221, KNOCK-293)
- **Qué cambió:** job `e2e-android` (`integration_test` en emulador API 34); la publicación ofusca el Dart y guarda los símbolos cifrados con el certificado de la llave de subida; job `dast` (ZAP baseline) contra la landing y el panel en el runner. Los dos jobs nuevos entran en `gate`. Cambio en `.github/` autorizado. Dependencias de CI nuevas: `reactivecircus/android-emulator-runner` v2.38.0 (fijada por SHA) e imagen `ghcr.io/zaproxy/zaproxy` 2.17.0 (fijada por digest).
- **Por qué:** esos controles no existían en el CI.
- **SonarCloud:** hoy corre como análisis automático (check en los PR); el proyecto no tiene archivos Dart analizados ni cobertura. El análisis por CI de KNOCK-297 exige antes desactivar el análisis automático en SonarCloud; no se cambió nada.
- **A evitar:** subir los símbolos sin cifrar (los artefactos de un repositorio público los descarga cualquier cuenta); dar por probado el emulador o la publicación sin una corrida real.
## 2026-11-26 — Evaluación de la parte móvil actualizada (KNOCK-181)
- **Qué cambió:** `docs/EVALUACION.md` responde la parte móvil y la suite en dispositivo físico en tablas con evidencia y estado, sobre `sprint-05` en `73a0f7a`: 78 operaciones de la API con llamada en el código.
- **Por qué:** la versión del 17-nov ya no correspondía al código (modo maqueta, endpoints, agentes, skills, CodeQL, eliminar cuenta y cifras de pruebas).
- **Pendiente:** corrida en teléfono físico y pruebas contra el backend real; `docs/QA_DEVSECOPS.md` no se revisó en este cambio.
- **A evitar:** contar como consumida una operación sin decir si está tras un interruptor apagado o sin pantalla que la llame.

## 2026-11-26 — Propuesta de excepción temporal al cliente generado (KNOCK-266)
- **Qué cambió:** se agrega ADR-007, sin firma.
- **Por qué:** hay repositorios escritos a mano, contra la constitución y la spec 006.
- **A evitar:** darla por aprobada sin las dos firmas.

## 2026-11-26 — El técnico ve una solicitud y envía su cotización (KNOCK-74, spec 046)
- **Qué cambió:** con sesión y API, «Trabajo» muestra solicitudes nuevas y cotizaciones enviadas; «Cotizar» lee el detalle y envía la cotización, sin campo de nota (046 §13).
- **Pendiente:** descartar y el resumen de «Trabajo» (#101, #102), teléfono y backend desplegado.
## 2026-11-26 — «El técnico no se presentó» (KNOCK-266, spec 040)
- **Qué cambió:** el cliente puede registrarlo en una visita confirmada (`POST /visitas/{id}/tecnico-ausente`); la ventana la decide el servidor y un 409 o 404 vuelve a leer la visita.
- **Pendiente:** teléfono y backend desplegado.
## 2026-11-26 — Apelación de una cuenta suspendida (KNOCK-266, spec 033)
- **Qué cambió:** tras `account_suspended` al entrar se puede apelar en `/entrar/apelacion`: SMS nuevo, `idToken` de Firebase solo en memoria y sin sesión de Knock (`GET` y `POST /suspension/apelacion`).
- **Pendiente:** SMS real, teléfono y backend desplegado.
- **A evitar:** poner red en `features/entrada/`; su prueba de arquitectura lo prohíbe.
## 2026-11-26 — Lecturas de la cotización final y los ajustes (KNOCK-266, spec 039)
- **Qué cambió:** al revisar la enmienda, un 404 de la cotización final y una lista vacía de ajustes ahora se dicen en pantalla en vez de ocultar la sección.
- **Pendiente:** teléfono y backend desplegado.
## 2026-11-26 — Registro real del dispositivo para notificaciones (spec 012, T-01, KNOCK-60)
- **Qué cambió:** `RegistroDispositivosApi` (`POST /dispositivos` 201/200 y `DELETE /dispositivos/{id}`) reemplaza al simulado cuando hay `KNOCK_API_URL` (el simulado queda solo fuera de `release` sin URL). `registrar` devuelve el id del servidor y `desregistrar` lo usa; el id se guarda en el almacén seguro para dar de baja el dispositivo aunque la app se reinicie. Se registra al terminar la entrada (si ya hay permiso) y al aceptar el permiso; se da de baja al cerrar sesión, antes de revocar, sin romper el cierre si falla. Con 503 la sección Avisos dice que no están disponibles por ahora y no se reintenta.
- **Por qué:** el contrato borra por id, no por token; con 503 (push apagado en el servidor) un reintento solo repetiría el error. El 503 es una excepción propia porque `Failure` es sellada y el texto vive en el ARB.
- **Pendiente:** resuelto en la entrada siguiente (FCM tras el interruptor `NOTIFICACIONES_PUSH`). Sin eso en un teléfono real no se registra nada.
- **A evitar:** no imprimir ni guardar en errores el identificador (es una credencial); no reintentar escrituras de registro en bucle.

## 2026-11-26 — Notificaciones push con FCM tras un interruptor apagado (spec 012, KNOCK-60)
- **Qué cambió:** `firebase_messaging` entrega el identificador, el permiso y los toques (`features/notificaciones/data/servicio_notificaciones_fcm.dart`); el registro escrito a mano se movió a `features/notificaciones/data` (ADR-007) y `main.dart` los conecta con `overridesDeNotificaciones`. El permiso con su explicación previa pasó a `core/notificaciones/permiso_notificaciones.dart` (lo usan Configuración y, con el interruptor encendido, «Qué avisos recibir» de la maqueta). Todo queda tras `NOTIFICACIONES_PUSH`, **apagado por omisión**: apagado, la app se comporta como antes (sin permiso, sin identificador, sin registro).
- **Evaluación de `firebase_messaging` 17.1.0** (consultado el 2026-11-26): BSD-3-Clause (`LICENSE` del paquete), publicador verificado `firebase.google.com`, Flutter Favorite, mantenimiento activo (publicado 2026-11-16); acepta el `firebase_core` 5.1.0 ya fijado, así que no sube ninguna otra versión. Transitivas nuevas: `firebase_messaging_platform_interface` 4.12.0 y `firebase_messaging_web` 4.4.0 (BSD-3). OSV (ecosistema Pub): sin avisos para las tres. Su manifiesto de Android declara `POST_NOTIFICATIONS`, `WAKE_LOCK` y `ACCESS_NETWORK_STATE` (se fusionan al compilar; el manifiesto de la app no cambia). No se agregó un paquete de permisos: FCM ya pide el de notificaciones; para abrir Ajustes se usa `geolocator`, que ya estaba.
- **Por qué:** el envío desde la nube aún no está encendido; con el interruptor se puede probar sin afectar a nadie.
- **Pendiente:** encender `NOTIFICACIONES_PUSH` cuando la nube envíe; iOS necesita `GoogleService-Info.plist` y APNs (no probado); la renovación del identificador de FCM (`onTokenRefresh`) no se vuelve a registrar sola: se registra de nuevo al iniciar sesión o al conceder el permiso. El CI (dependency-review, EXC-002) exime por nombre los paquetes de pub; los tres nuevos no están en la lista y no se tocó el CI: hay que agregarlos ahí si el paso los marca. No probado en teléfono.
- **Pendiente de autorización:** `getToken` y `deleteToken` están obsoletos en `firebase_messaging` 17 (proponen el FID de `register()`), pero el backend envía con FCM HTTP v1 `message.token` y necesita el token de registro. La excepción de análisis y la exención de licencias de los tres paquetes **no están registradas**: hasta que las autorice el Tech Lead, el CI de este cambio falla.
- **A evitar:** pedir el permiso sin la explicación previa; imprimir el identificador de FCM; encender el interruptor sin `google-services.json`.
## 2026-11-26 — Globo en todas las pestañas y contador en vivo (KNOCK-73, spec 020)
- **Qué cambió:** con sesión y API el globo está en las cinco pestañas y se oculta con el teclado o fuera de ellas; el contador llega por `/hubs/chat` (evento `noLeidos`); canal caído = «Sin conexión», contador congelado, reintentos a 2, 10 y 30 s y «Reintentar». La lista vuelve a pedirse cuando cambia el contador.
- **Corrige la nota anterior:** `origin/develop` del backend (89d9be32) sí tiene `UnirseAConversacion`, el grupo de la persona y `noLeidos`. La consulta previa era de una versión vieja.
- **Dependencia (D-04):** `signalr_netcore` 1.4.4. MIT; arrastra `sse_channel`, `sse`, `tuple` y `message_pack_dart` (MIT o BSD); OSV sin avisos hoy. Contras: editor sin verificar y última versión de septiembre de 2025. Se descartó `signalr_core` (2024, `web_socket_channel` 2) y escribir el protocolo a mano.
- **A evitar:** pasarle un `logger` al canal: la URL del WebSocket lleva el token en `access_token`.
- **Pendiente:** abrir y leer conversaciones (`UnirseAConversacion`, `mensajeConversacion`, marca de lectura) espera la enmienda del #131; CA-13 «conversación abierta no sube» depende de eso. Sin probar contra el backend desplegado ni en teléfono.

## 2026-11-27 — Llegada del técnico con código contra la API (KNOCK-85)
- **Qué cambió:** «Confirmar llegada» en la agenda del técnico abre la pantalla real: lee `GET /visitas/{id}` (vista del técnico) y envía `POST /visitas/{id}/llegada` sin clave de idempotencia; con `code_used` consulta la visita y, si ya está en curso, es éxito (spec 016, CA-10 a CA-13, CA-15, CA-17 y CA-20). HTTP a mano por ADR-007.
- **Desviación:** la pantalla vive en la maqueta (`/m/tecnico/iniciar/:vid`), como las demás pantallas reales, y no en `/trabajo/visita/:id`; con `MODO_MAQUETA=false` no hay ruta.
- **Pendiente:** sin probar contra el backend desplegado ni en teléfono; sin prueba de texto al 200 % (CA-14).
- **A evitar:** reintentar la llegada sola: un reintento con código incorrecto vuelve a contar como intento.
## 2026-11-27 — Cotización final y ajuste de precio del técnico (KNOCK-266, spec 039)
- **Qué cambió:** en «Terminar servicio» de una visita en curso, el técnico envía la cotización final y propone otro precio (`POST /visitas/{id}/cotizacion-final` y `POST /cotizaciones/{id}/ajuste-precio`). La cotización aceptada y su tope salen de `GET /tecnicos/me/trabajo`. Parte del repositorio de Alexis. HTTP a mano por ADR-007.
- **Pendiente:** cuenta regresiva de la vigencia (D-03), error 422 por campo (hoy hay límites en el teléfono y un mensaje general), referencia de mercado (spec 038, espera la pantalla de cotizar). Sin probar contra el backend desplegado ni en teléfono.
- **A evitar:** ofrecer la cotización final como si aplicara a toda visita: el backend solo la acepta en visitas de diagnóstico en curso.
## 2026-11-27 — Permiso de fotos del trabajo (KNOCK-266, spec 040)
- **Qué cambió:** en una visita terminada, el cliente abre «Fotos del trabajo» y enciende o apaga el permiso (`PUT /visitas/{id}/permiso-fotos`). El valor actual sale de `GET /visitas/{id}` (`permisoFotos`). Textos de la enmienda del 2026-11-27, firmada en el PR #148 (todavía sin fusionar). HTTP a mano por ADR-007.
- **Pendiente:** sin probar contra el backend desplegado ni en teléfono; el backend aún no tiene quién publique o retire las fotos.
- **A evitar:** prometer plazos o retiro de fotos ya publicadas.
## 2026-11-27 — Interruptor «Disponible hoy» en Trabajo (KNOCK-266, specs 019 y 036)
- **Qué cambió:** la cabecera de Trabajo tiene el interruptor. El valor inicial sale de `GET /tecnicos/me/trabajo` y el cambio usa `PUT /tecnicos/me/disponibilidad` (repositorio que ya existía sin pantalla). Enmienda del 2026-11-27 firmada en el PR #148, todavía sin fusionar.
- **Pendiente:** resumen, solicitudes nuevas y descartar de Trabajo; sin probar contra el backend desplegado ni en teléfono.
- **A evitar:** calcular en el teléfono cuándo se apaga: lo decide el servidor.

## 2026-11-27 — KNOCK-266: licencias de los paquetes del chat en EXC-002
- Se agregan 9 paquetes de pub a la lista de exención de `dependency-review` (MIT y BSD, revisadas en su LICENSE), autorizado por José. El control sigue activo para el resto.
- A evitar: fusionar dependencias nuevas hacia `sprint-05` sin revisar su licencia; el fallo aparece recién al promover a `develop`.
## 2026-11-27 — Enviar mensajes en una conversación (KNOCK-72, spec 020 enmienda 2026-11-26)
- **Qué cambió:** `ConversacionesRepositoryApi.enviar` (`POST /api/v1/conversaciones/{id}/mensajes`, puerto `EnvioDeMensajes`, `envioDeMensajesProvider`); regla del texto en dominio (`TextoDeMensaje`: 1 a 1000 unidades UTF-16, 4096 bytes, sin control salvo `\n`) que se revisa antes de salir a la red; `EnvioMensajesController` optimista (pendiente, fallido, enviado; un envío a la vez; reintento solo manual; 409 cierra) y `CampoEnvioMensaje` con textos en ARB.
- **Por qué:** el envío no es idempotente (CA-E02); el hub solo recibe.
- **Decisión:** 409 en esta ruta se lee como `conversation_closed` (es el único 409 del contrato) con `ConflictoFailure`, para no tocar la clase sellada `Failure`.
- **Pendiente:** el campo no está montado en ninguna ruta: la pantalla del chat es la spec 047 (#148, sin firmar) y la maqueta `ChatScreen` no tiene id real de conversación. Sin probar contra el backend desplegado.
- **A evitar:** registrar el texto de un mensaje o reintentar el POST sin acción de la persona.
## 2026-11-27 — Integración de lo pendiente de la app (KNOCK-266)
- **Qué entra:** envío de mensajes (KNOCK-72), cancelación y estados cancelada y vencida (KNOCK-70) y las rutas de Trabajo y de solicitudes fuera de la caché de respuestas (KNOCK-67).
- **Qué no entra:** la actualización del contrato y del cliente generado (el control de cambios incompatibles la detiene) y el dominio de Trabajo que dependía de ella: no tiene pantalla que lo use y `sprint-05` ya lee la bandeja y la disponibilidad.
- La pantalla del chat (spec 047) quedó aprobada el 2026-11-27 y sigue sin implementar; el campo de envío no está montado.

## 2026-11-27 — Correcciones al integrar las notificaciones push (KNOCK-60)
- El id del dispositivo en el servidor se guarda en `knock.dispositivo.servidor`; antes compartía la clave del identificador de la instalación (spec 009) y uno pisaba al otro.
- Spec 012, CA-B01: el id se borra aunque la baja falle, y también cuando la sesión termina por otra vía.
- **A evitar:** reutilizar una clave del almacén seguro para dos datos.
## 2026-11-27 — KNOCK-67 · Descartar desde la bandeja de Trabajo
- La bandeja real reutiliza el repositorio de cotizaciones y la regla de transporte del PR #102. Pide confirmación antes de enviar; 204, 404 y `request_not_dismissable` retiran la tarjeta. La bandeja se lee sin caché. Otros errores conservan la tarjeta. La acción se oculta si el técnico ya cotizó.
- El POST usa el contrato publicado por backend 028 bajo ADR-007. Quedan pendientes la migración al cliente generado, las secciones restantes del resumen (spec 019) y el recorrido E2E con un técnico de semilla.

## 2026-11-27 — KNOCK-297 · SonarQube Cloud desde GitHub Actions, fuera del gate
- **Qué cambió:** `sonarcloud.yml` (workflow aparte e informativo, por `workflow_run` de `ci-pr` solo en push a `main`) y `sonar-project.properties` (app, panel y landing). Reutiliza `app-coverage` y `panel-reports`; en `ci-pr` solo se suma el reportero `lcovonly` a las pruebas del panel (el umbral no cambia). Con autorización de José para tocar `.github/`.
- **Por qué:** el «Automatic Analysis» quedó apagado: según la documentación de Sonar no analiza Dart ni importa cobertura.
- **Acción nueva en CI:** `SonarSource/sonarqube-scan-action` v8.5.1, fijada a SHA. Sin dependencias nuevas en la app ni en el panel.
- **Pendiente:** no habrá análisis hasta que el workflow y el cambio de `ci-pr` lleguen a `main` con la promoción; sin ejecutar todavía contra SonarQube Cloud; falta ver `panel/coverage/panel/lcov.info` en una corrida real. Los scripts de `scripts/` y `app/tool/`, y el código nativo de `app/android/`, quedan fuera del alcance.
- **A evitar:** volver a encender el «Automatic Analysis» (choca con el análisis por CI) o agregar el análisis a `gate` o a un disparo por PR.

## 2026-11-28 — KNOCK-297 · Hallazgos de SonarCloud, SBOM y procedencia del AAB
- **Corregido:** en el CI, jscpd 4.3.0 con lockfile en `.github/tools/jscpd` e instalado sin scripts; actionlint 1.7.12 descargado con suma SHA-256 (reemplaza `actionlint-py`, que solo publica código fuente); `semgrep==1.187.0` solo con wheels; los binarios del panel se llaman desde `node_modules/.bin` (ya no `npx`); `curl` exige HTTPS. En el panel, `npm ci --ignore-scripts` y Caddy sin root; en Android, `usesCleartextTraffic="false"` explícito.
- **Herramientas del CI nuevas o fijadas:** Syft 1.57.2 (Apache-2.0, con suma SHA-256) para los SBOM; `actions/attest` v4.2.2 fijada a SHA; jscpd ya se usaba y sus 118 paquetes (MIT, ISC, Apache-2.0, BlueOak-1.0.0 y WTFPL u MIT) no tenían avisos en OSV el 2026-11-28. Sin dependencias nuevas en la app ni en el panel. Sin Dependabot configurado, estas versiones se suben a mano.
- **SBOM y procedencia:** el job `sbom` de `ci-pr` (fuera de `gate`) sube `sbom-cyclonedx`; el job `attest` de `publish-android` firma la procedencia del AAB aparte de la compilación y nada depende de él.
- **Sin cambio, falsos positivos:** R8 ya está activo en release porque el plugin de Gradle de Flutter 3.47.9 pone `isMinifyEnabled = true` salvo `shrink=false`; los dos avisos de `publish-android` sobre forks no aplican porque solo corre con un `push` a `main` o a mano desde `main`.
- **Pendiente del responsable:** `semgrep` sin lockfile con sumas (la 1.187.0 exige `mcp==1.29.0`, con un aviso alto en OSV: un lockfile pondría en rojo el job `sca`); `scripts/` y `docs/architecture/graph.html` son archivos protegidos y no se tocaron (carpeta temporal predecible en `knock_guard.py` cuando `.git` es un archivo; SRI y etiqueta del buscador en la plantilla de `scripts/codemap.py`).
- **Sin verificar:** Syft no se ejecutó en local; la imagen del panel no se construyó en local (Docker apagado); `attest` solo corre desde `main`. Checkov 3.4.6 omite entero un workflow que declare el permiso `attestations`; sin esa línea, `publish-android.yml` pasa.
- **A evitar:** que el nuevo `sonar-project.properties` (solo `app/lib`, `panel/src` y `landing`) haga pensar que lo de fuera quedó corregido: deja de analizarse.
## 2026-11-28 — KNOCK-119 · Responder una reprogramación (spec 040, VIS-05)
- **Qué entra:** `AccionesVisitaRepository.responderReprogramacion` → `POST /api/v1/visitas/{id}/reprogramar/respuesta` con `{ acepta }`; lee `{ visitaId, aceptada, fechaHora, reprogramaciones }` de `contract/api-89d9be3` (ADR-007) y valida que `visitaId` sea el pedido. 404 (ajena o inexistente), 409 `no_pending_proposal`, 400/422 y 429 son `Failure` y no se reintentan.
- **Qué no entra (bloqueado):** la fecha propuesta. En `contract/api-89d9be3` `VisitResponse` solo trae `reprogramacionPendiente`; `propuestaReprogramacion { fechaHora, propuestaPor, venceEn }` aparece hasta `contract/api-b44f272` (PR #175, sin fusionar). Según la enmienda firmada (CA-R01) la app no ofrece «Aceptar» ni «Rechazar» sin ese campo: se conserva el aviso y no hay botones.
- **Pendiente:** cuando el contrato con `propuestaReprogramacion` esté en la fuente de ADR-007, leerlo en el mapper, mostrar la propuesta con las claves `visitaPropuesta*` y cubrir CA-R02 (cliente y técnico).
- **A evitar:** leer `propuestaReprogramacion` antes de que esté en el contrato permitido, o responder a ciegas.
## 2026-11-29 — KNOCK-297 · Pruebas de la entrada de la maqueta (spec 045, plan de cobertura)
- **Qué cambió:** `test/features/maqueta/entrada_maqueta_test.dart`: 14 pruebas de celular, código, reenvío, nombre, zona por código postal y por ubicación, lista de espera, foto y errores, con repositorios sustituidos (`CA_045_05`, `CA_045_10`, `CA_045_12`). `entrada_maqueta.dart` pasa de 17 % a 85 % de líneas ejecutadas con este archivo solo.
- **Observación:** con `maq.ubicacionSimulada` puesta antes de abrir la entrada, `InicioMaqueta` (detrás de la hoja) pide redibujarse durante la construcción; además `resetAll` no borra ese campo. No se cambió código de la app.
- **A evitar:** dejar `ubicacionSimulada` puesta entre pruebas.
## 2026-11-29 — KNOCK-297 · Sin expresiones regulares lentas en el generador del cliente (plan de Sonar, fiabilidad)
- **Qué cambió:** `app/tool/generar_cliente_api.py` quita los comentarios `// ignore:` y `// ignore_for_file:` con `str.find` en lugar de dos expresiones regulares con `\s*` sin ancla y `.*` (regla S8786: tiempo cuadrático con una línea larga de espacios). El resultado es el mismo; el cliente generado no cambia.
- **Pruebas:** `app/tool/test_generar_cliente_api.py` suma directivas pegadas, comentarios que no son directiva y una línea de 200 000 espacios.
- **Pendiente:** el plan habla de 10 hallazgos S8786 en este archivo, pero solo tenía 2 expresiones; si Sonar sigue marcando otros en `scripts/`, hay que verlos en SonarQube Cloud tras el próximo análisis desde `main` (no hay acceso desde aquí).
- **A evitar:** volver a escribir estas expresiones con `\s*` al inicio sin ancla.
## 2026-11-29 — KNOCK-297 · Ofuscación declarada en el release de Android (sin fusionar, decide José)
- **Qué cambió:** `build.gradle.kts` declara `isMinifyEnabled` e `isShrinkResources` en release y suma `app/android/app/proguard-rules.pro`.
- **Por qué:** SonarCloud (kotlin:S7204) no ve que el plugin de Gradle de Flutter ya los activa; escritos, la configuración es explícita.
- **Verificado:** `flutter build appbundle --release` local (firma de depuración) terminó y generó `app-release.aab` (69,1 MB) y `mapping.txt`.
- **Pendiente:** instalar ese release en un teléfono y recorrer entrada, mapa, notificaciones, cámara y chat antes de fusionar; el CI no prueba el release.
- **A evitar:** fusionar sin esa prueba o publicar sin guardar el `mapping.txt` de la versión.
## 2026-11-29 — KNOCK-297 · Argumentos seguros en los scripts de CI (plan de Sonar, fase 1)
- **Qué cambió:** `scripts/ci/branch_rules.py` gana `ruta_segura()` (la ruta resuelta debe quedar dentro del repositorio o de las raíces permitidas) y `rango_seguro()` (el rango o referencia de git no puede empezar con `-` ni llevar caracteres de shell); `git log` y `git diff` llevan `--`. Se aplican a `branch_rules.py` (`--file`, `--body-file`, `--range`), `detect_changes.py` (`--base`) y `export_backlog_md.py` (`--docx-dir`, `--jira-csv`, que aceptan lo que cuelgue de la carpeta que contiene los repositorios). `knock_guard.py` ya no cae a `/tmp/knock-guard`: usa la carpeta de git del worktree y, sin git, `tempfile.mkdtemp()`.
- **Decisión:** el patrón del plan (`[\w./-]+`) deja pasar `--output=x`; aquí el primer carácter debe ser alfanumérico o `_`. Para `msg --file` se aceptan la raíz y la carpeta de git (`--absolute-git-dir`), porque en un worktree `COMMIT_EDITMSG` vive fuera de la raíz. Los scripts son archivos protegidos: cambio con autorización de José.
- **Pruebas:** `scripts/ci/test_branch_rules.py` (5 casos nuevos de rutas y rangos) y `test_detect_changes.py`.
- **Pendiente:** confirmar en SonarQube Cloud que S8707, S8705 y S5443 se cierran (el análisis solo corre desde `main`); el backend tiene los mismos scripts y debe usar la misma implementación.
- **A evitar:** pasar a estos scripts rutas fuera del repositorio sin ampliar las raíces a propósito.
## 2026-11-29 — KNOCK-297 · Alcance del análisis de SonarQube Cloud (plan para llegar a A)
- **Qué cambió:** `sonar-project.properties`: `scripts`, `app/tool`, `.github`, `panel/Dockerfile` y `app/android/app` entran como código analizado (antes solo `app/lib`, `panel/src` y `landing`: lo de fuera dejaba de revisarse); las pruebas de Python (`scripts/**/test_*.py`, `app/tool/test_*.py`) pasan a `sonar.tests`; `scripts/**`, `app/tool/**` y lo generado (`*.g.dart`, `*.freezed.dart`) salen del cálculo de cobertura pero siguen analizándose para issues. `app/test` y `app/integration_test` ya estaban en `sonar.tests`.
- **Decisión:** `app/lib/features/maqueta` NO se excluye de la cobertura: es parte de la app (se activa con `MODO_MAQUETA`) y José no ha decidido excluirla.
- **Por qué:** los scripts y generadores no producen lcov de Dart y contaban como líneas sin cubrir; el plan de Sonar del 2026-11-29 lo señala como la causa del 47,5 % reportado.
- **Pendiente:** el análisis solo corre desde `main` (`workflow_run` de `ci-pr` por push); las cifras nuevas se confirman tras la promoción. Sin ejecutar contra SonarQube Cloud.
- **A evitar:** excluir `scripts/` o `.github/` con `sonar.exclusions` (esconde los issues), o excluir `maqueta` sin decisión de José.
## 2026-11-29 — KNOCK-297 · Regex y retorno constante en los scripts compartidos (plan de Sonar, fiabilidad)
- **Qué cambió:** mismas correcciones que el PR 451 de knock-backend en `check_coverage.py`, `ci/check_exceptions.py`, `ci/pin_actions.py`, `codemap.py` (S8786) y `ci/ai_review.py` (S3516: `main()` ya no devuelve siempre 0). La lista de issues se leyó de la API pública de SonarCloud (análisis de `main`).
- **Verificado:** `codemap --check` (mapa sin cambios), `check_exceptions`, `pin_actions --check` y `test_ai_review.py`.
- **A evitar:** divergir de knock-backend en estos archivos.
## 2026-11-29 — KNOCK-297 · Permisos de ZAP y guarda de origen en la publicación (plan de Sonar, fase 3)
- **Qué cambió:** el job DAST ya no hace `chmod 777 zap`: la carpeta pasa a ser del usuario 1000 (el de la imagen de ZAP) con 755. `publish-android` exige además que la corrida de `ci-pr` venga de este repositorio (`head_repository.full_name`), igual que `sonarcloud.yml`; se suma la comprobación en `test_publish_workflow.py`. El resto de la fase 3 (npx, pip, curl con HTTPS, Dockerfile del panel, manifiesto) ya estaba en `sprint-05` desde el PR 174; el análisis del plan es de `main`, que no lo tiene.
- **Por qué:** reglas S2612 y S7631.
- **Pendiente:** `publish-android` solo corre desde `main`: la condición nueva no se ha ejecutado. Si Sonar sigue marcando S7631, marcar como Accepted.
- **A evitar:** volver a dar escritura a todos en una carpeta montada en un contenedor, o quitar `branches: [main]` y `event == 'push'` del disparador de publicación.
## 2026-11-29 — KNOCK-297 · La misma validación de argumentos que knock-backend
- **Qué cambió:** `ruta_segura()` y `rango_seguro()` pasan a `scripts/ci/rutas_seguras.py` (copia literal del de knock-backend, con sus pruebas); `branch_rules.py` y `detect_changes.py` la importan. `export_backlog_md.py` y `knock_guard.py` quedan como en el backend (archivo `.csv` y carpeta reales; estado en la carpeta de git o en `~/.cache/knock-guard`, con 0700).
- **Por qué:** los dos repositorios duplican estos scripts; con dos implementaciones distintas la deuda vuelve a divergir. Sustituye lo descrito en la entrada anterior de la fase 1.
- **A evitar:** cambiar `rutas_seguras.py` en un solo repositorio.
## 2026-11-29 — KNOCK-297 · Pruebas de «reducir movimiento» en las animaciones de la maqueta (spec 045, CA-07)
- **Qué cambió:** `test/features/maqueta/anim_k_test.dart`: 9 pruebas `CA_045_07` de pulsación, aparición escalonada, esqueleto de primera carga, pulso de insignias y esqueleto de reputación, con y sin el ajuste del sistema. `anim_k.dart` pasa de 51 % a 87 % de líneas con este archivo solo.
- **A evitar:** probar animaciones sin `ignorarEntornoDePruebas = true` (bajo `flutter test` se dan por apagadas).
## 2026-11-29 — KNOCK-297 · Pruebas de cuenta, cliente y técnico de la maqueta (spec 045, CA-01 y CA-02)
- **Qué cambió:** `cuenta_pantallas_test.dart` (avisos, ayuda, sin conexión), `tecnico_estado_test.dart` (cotizar, visitas, ajustes, cierre y verificación) y `cliente_estado_test.dart` (chat, elegir, precio, cancelar, calificar, filtros y eliminación). Solo pruebas.
- **Observación:** `maq.resetAll()` no cancela los temporizadores de la simulación; una prueba que los arranque debe dejarlos correr.
- **A evitar:** dejar temporizadores pendientes al terminar una prueba de la maqueta.

## 2026-11-29 — Enviar la verificación de identidad y reintentar (KNOCK-79, KNOCK-80, spec 018)
- **Avance:** la app llama a `POST /me/verificacion`, `.../fotos/{tipo}/confirmar` y `.../enviar` (a mano, ADR-007), con consentimiento, CURP solo en memoria, cámara del sistema, revisión de calidad en el teléfono, copia sin metadatos, mensajes de §7 y reintento o subida a completa según `puedeReintentar`.
- **Decisión:** el envío queda apagado (`--dart-define=ENVIO_DE_VERIFICACION=true`) y además exige una implementación de `SubidaDeVerificacion`, que no existe: spec 018 §13 no deja implementar la subida mientras backend 025 no devuelva los encabezados del `PUT`. Con cualquiera de las dos faltas la pantalla de estado lo dice y no pide la CURP ni abre la cámara. El código vive en `features/verificacion/` (la función ya existía ahí), no en `features/trabajo/` (D-01).
- **Pendiente:** la subida real (CA-04 y CA-06 solo prueban contra dobles), la ventana segura (enmienda 2026-11-28, CA-E01; se trabaja con la spec 048), el aviso push de la verificación (CA-12), los umbrales de calidad sin calibrar y el recorrido real con imágenes sintéticas.
- **A evitar:** encender el interruptor sin la subida; inventar los encabezados del almacenamiento; cambiar `versionDelAvisoBiometrico` sin cambiar `Verificacion:AvisoVersion` en el backend.

## 2026-11-29 — Aviso de privacidad: sugerencia de oficio con foto (KNOCK-266, spec 067)
- **Avance:** `landing/privacidad/` describe el análisis opcional de la foto con Azure AI Vision y lo suma en proveedores.
- **Pendiente:** subir a la versión 1.1. El número y la fecha no cambian todavía porque el backend registra los consentimientos con `Consentimientos:AvisoPrivacidad` y `Consentimientos:Opcionales` en 1.0, la verificación compara `Verificacion:AvisoVersion` (backend) con `versionDelAvisoBiometrico` (app), y `test_legal_y_enlaces.py` y `landing/README.md` fijan 1.0.
- **A evitar:** publicar el texto nuevo bajo la versión 1.0; cambiar `Verificacion:AvisoVersion` sin cambiar la app (la creación respondería 422).

## 2026-11-29 — Aviso de privacidad 1.1 (KNOCK-266, specs 004, 018 y 050)
- **Avance:** `landing/privacidad/` pasa a 1.1 y suma CURP, mensajes del chat, asistente de IA y la comprobación de integridad (inactiva); `versionDelAvisoBiometrico` pasa a `1.1`. El backend sube `Consentimientos:*` y `Verificacion:AvisoVersion` en su propio PR.
- **Decisión:** solo se afirma lo comprobado en código y specs. Se quitaron dos promesas sin código: avisar del cambio dentro de la app y retirar el consentimiento de la selfie desde la cuenta. `/eliminar-cuenta/` no cambia y sigue en 1.0.
- **Pendiente:** `/eliminar-cuenta/` dice que al eliminar la cuenta se borran los mensajes y que de la verificación solo queda el resultado; hoy Mensajería no recibe `CuentaEliminada` y la huella de la CURP no se borra. Falta decidir si se corrige el código o el texto, y la revisión legal.
- **A evitar:** fusionar o publicar sin el PR del backend; encender una función descrita como inactiva sin revisar su frase.
## 2026-11-29 — La colonia confirmada se guarda en el perfil (KNOCK-266, spec 017)
- **Avance:** la entrada manda en `PUT /me` la colonia y el código postal confirmados junto al nombre y la foto vigentes (R-06, CA-07); antes solo quedaban en memoria. Un 422 vuelve a pedir la colonia (CA-E01); con el servicio caído se puede reintentar o entrar sin guardarla. La tarjeta de Inicio muestra la zona del perfil. Las consultas y el guardado de zona fallan a los 15 s, el 429 dice cuánto esperar y la lista de espera usa los textos de §7.
- **Decisión:** una zona de «Explorar de todos modos» es de ejemplo y no se guarda como la colonia de la persona.
- **Pendiente:** caché de 10 minutos bajo `catalogo/zonas/` (CA-09; hoy se revalida con `ETag` en cada consulta), `knock.zona` y `borrarZonaLocal()` (R-10, R-16, CA-13), tarjeta «Elige tu zona» (CA-06), cambiar la zona desde Inicio con el selector real (D-09: la hoja usa colonias fijas y no guarda), textos distintos para sin conexión y 5xx, y el paso de zona en `completar_perfil_screen`.
- **A evitar:** mandar `maq.user.col` en el `PUT`: arranca con una colonia de ejemplo.
## 2026-11-29 — Enmiendas 029 CA-08 y 036 CA-10: 401 en rutas sin token (KNOCK-266)
- **Avance:** notas sin firma que limitan el cierre de sesión por 401 a las peticiones enviadas con token.
- **Porqué:** `recuperacion-acceso` y `tecnicos/autocompletar` son públicas y la app no les manda `Authorization`.
- **Pendiente:** firma y, después, las pruebas `CA_029_08` y `CA_036_10`.
- **A evitar:** cerrar la sesión por una respuesta a una petición que no la usó.

## 2026-11-30 — Enmienda propuesta 034: estados del contador (KNOCK-105)
- **Avance:** nota de enmienda sin firma en la spec 034 que reemplaza CA-14, CA-15 y CA-16 por un criterio por pantalla (el contador sin datos, cargando o con falla no muestra número ni error); carga, vacío, falla, sin conexión y «Reintentar» quedan solo en «Avisos» (CA-13). No cambia código ni contrato.
- **Porqué:** «Mi cuenta», «Inicio» y «Configuración» solo alojan el contador de la campana y no tienen contenido que reintentar.
- **Pendiente:** revisión y firma de José; después, las pruebas de widget por estado del contador. La línea no está en el manifiesto de pendientes hasta que se apruebe.
- **A evitar:** implementar la enmienda o cambiar CA-14/15/16 antes de la firma.
## 2026-11-29 — Subida real de las fotos de verificación (KNOCK-79, spec 018)
- **Qué cambió:** `SubidaDeVerificacionApi` hace el `PUT` al enlace firmado, sin sesión ni redirecciones, con los `encabezados` del servidor y `Content-Type: image/jpeg`; la creación exige `encabezados`.
- **Decisión:** se envían tal cual los encabezados de backend 025 (enmiendas del 2026-11-29 en los dos repositorios, sin firmar). El interruptor `ENVIO_DE_VERIFICACION` sigue apagado.
- **Pendiente:** probar contra el almacenamiento real; fusionar primero el backend.
- **A evitar:** fusionar la app antes que el backend (sin `encabezados` la creación se rechaza); usar el transporte con sesión para el `PUT`.

## 2026-11-30 — Caché de la zona, zona guardada y textos de error (KNOCK-266, spec 017)
- **Avance:** el código postal se guarda 10 minutos bajo `catalogo/zonas/<cp>` y después se revalida con `If-None-Match` (CA-09; un 200 con `no-store` no se guarda y la ubicación sigue sin caché). `knock.zona` vive en `core/preferencias/almacen_zona.dart` y el cierre de sesión llama a `borrarZonaYCatalogo`, que también vacía `catalogo/zonas/*` sin tocar otras cachés (R-10, CA-13). La tarjeta «Tu zona» de Inicio dice «Elige tu zona para ver expertos cerca» sin zona y muestra la guardada sin consultar la red (CA-06). Sin conexión y fallo 5xx tienen texto propio (CA-10) gracias a `ServicioNoDisponibleFailure.sinConexion`.
- **Decisión:** `ZonaRepositoryApi` va en un archivo nuevo y no en `zonas_repository_http.dart` para no chocar con el PR de la colonia confirmada; la caché usa `AlmacenCache` (spec 010) y no el revalidador porque este convierte el 422 y los 5xx en «sin conexión».
- **Pendiente:** el paso de zona en `completar_perfil_screen` y cambiar la zona desde la tarjeta de la maqueta (D-09) dependen del guardado de la colonia en el perfil (PR de KNOCK-266); la maqueta aún no escribe `knock.zona`; `ZonasRepositoryHttp` queda solo para pruebas hasta que se unifique con `ZonaRepositoryApi`.
- **A evitar:** poner `lat` o `lon` en una clave de caché; mandar `If-None-Match` por encima de la caché de respuestas del transporte sin aceptar el 304.

## 2026-11-30 — Paso de zona, cambio desde Inicio y un solo repositorio (KNOCK-266, spec 017)
- **Avance:** «Completar perfil» tiene un segundo paso de zona (selector, lista de colonias, confirmar o cambiar, «Ahora no» y lista de espera); Inicio y, con datos reales, la maqueta cambian la zona con el mismo selector (D-09). Todo guardado confirmado pasa por `guardarZonaElegida`: perfil y después `knock.zona`. La maqueta lee `knock.zona` si el perfil no trae colonia. `ZonasRepositoryHttp` se retiró y `ZonaRepositoryApi` tiene la espera de 15 s.
- **Porqué:** el contrato y backend 023 mandan `ciudadPiloto` como texto y la app lo exigía booleano, así que toda consulta real por código postal fallaba como datos inválidos.
- **Decisión:** sin cobertura por ubicación se dice «Todavía no llegamos a tu zona» y se pide el código postal, porque `colonias/en-punto` no devuelve la ciudad. La lista de ejemplo de la maqueta (sin cuenta o sin datos reales) no se guarda. La colonia que la maqueta detecta sola con la ubicación se muestra pero no se escribe en `knock.zona`, para no pisar la confirmada.
- **Pendiente:** recorrido real en teléfono, revisión con lector de pantalla y prueba de datos del 422 de la lista de espera.
- **A evitar:** escribir `knock.zona` antes de que el servidor acepte la colonia; deducir el tipo de un campo del contrato por el nombre.

## 2026-11-30 — Chat, contacto y «Cómo llegar» de la visita real (KNOCK-288, specs 016 y 047)
- **Fallo corregido:** con sesión y API, la visita y la cita reales abrían el chat de ejemplo (que contestaba solo a nombre del técnico) y WhatsApp y «Cómo llegar» solo mostraban un aviso.
- **Decisión:** la vista del cliente de `GET /visitas/{id}` no trae el id del técnico, así que se toma de la cotización con estado `aceptada` de `GET /solicitudes/{id}/cotizaciones`; si no aparece (por ejemplo, por un bloqueo) se dice que la conversación no está disponible.
- **Pendiente:** probar en teléfono contra dev. Con `SUBIDA_DE_FOTOS` apagado, «Enviar solicitud» sigue el flujo de ejemplo (spec 045, E-05) y el técnico no puede terminar el servicio.
- **A evitar:** dejar en una pantalla conectada botones que sigan leyendo el estado simulado.

## 2026-11-30 — Avisos de la cadena de solicitudes: carga, destino y aviso dentro de la app (spec 024, KNOCK-105 y KNOCK-60)
- **Qué cambió:** lectura estricta de la carga v1, destino por evento, aviso dentro de la app con «Ver», refresco de lo afectado, filtro por sesión, preferencia, repetidos y conversación abierta (que antes nadie marcaba). Todo llega solo con `NOTIFICACIONES_PUSH`, que sigue apagado. Sin dependencias nuevas.
- **Conflicto:** la spec 024 llama `request_cancelled` y `request_expired` a lo que backend 037 envía como `solicitud_cancelada` y `solicitud_vencida`. Falta la enmienda; mientras, esos dos avisos caen en la pestaña de su tipo.
- **Pendiente:** CA-01, 02, 04, 05, 07, 09, 10 y 11; la notificación del sistema (T-09 y T-10, dependencia sin aprobar), por lo que la mitad «sin notificación del sistema» de CA-13 y CA-14 habrá que probarla de nuevo; `integration_test` (T-11), mutación y prueba en teléfono.
- **A evitar:** adivinar nombres de evento o rutas que no existen; mostrar texto que venga en la carga.
## 2026-11-30 — «Mis datos» guarda en el servidor y «Responder» una opinión (specs 017 y 041, KNOCK-288)
- **Corregido:** con sesión y API, «Guardar cambios» mostraba «Datos actualizados» sin llamar a `PUT /me`. Ahora guarda en el servidor (nombre y colonia de `zonas/cp/{cp}`) y solo avisa si el servidor acepta. Sin sesión sigue el ejemplo (spec 045).
- **Nuevo:** «Mi reputación» lista las opiniones propias (id de `GET /tecnicos/me`) con «Responder» (`POST /opiniones/{id}/respuesta`, 1 a 500 caracteres).
- **A evitar:** liberar controladores en el `whenComplete` de `hoja`: la hoja se reconstruye mientras se cierra (usar `AlDesmontar`).
- **Pendiente:** la foto de «Mis datos» sigue solo en el teléfono (no hay subida de foto de perfil); falta el recorrido en un teléfono contra el backend.

## 2026-11-30 — Evaluación de la app, el panel y la landing (KNOCK-298)
- **Avance:** `docs/EVALUACION.md` actualizado sobre `sprint-05` (`317f4c32`) con la sección «Pendiente de `main`», 11 de 14 controles móviles, resultados del CI y de SonarCloud y la suite en teléfono.
- **Porqué:** el documento era del 26-nov y decía que no había push, ML, IA ni ofuscación publicada.
- **Pendiente:** repetir las cifras tras llegar a `main`; medir otra vez las operaciones que consume la app y repetir `integration_test` en teléfono.
- **A evitar:** presentar como publicado lo que está en `sprint-05` o detrás de un interruptor apagado.

## 2026-11-30 · KNOCK-47 · Cobertura nacional: sin zonas fijas ni expertos inventados
- **Qué cambió:** la app dejó de traer zonas, textos, colonia y centro de mapa de una ciudad; sin permiso el mapa muestra todo México; sin sesión y con servidor no hay expertos de ejemplo («Aún no hay técnicos en tu zona»); se acredita a GeoNames en el paso de zona y en la landing. Enmiendas 2026-11-30 de las specs 017, 027 y 045, sin firma.
- **Por qué:** el Tech Lead pidió cobertura de todo México (backend 023) y ver el entorno real.
- **Decidido:** los ejemplos de la maqueta quedan solo en la compilación sin `KNOCK_API_URL` (`maq.conEjemplos`); la prueba de concepto `main_spike_mapa.dart` y los repositorios simulados no se tocan.
- **A evitar:** volver a poner zonas o coordenadas fijas en la app (la cobertura la decide el servidor) o mostrar ejemplos cuando hay servidor.
## 2026-11-30 — Panel: entrada con permisos y doble factor (KNOCK-75, spec 023)
- **Qué cambió:** acceso en tres pasos (celular, SMS y TOTP), activación del TOTP, sesión solo en memoria con renovación e inactividad, guarda y menú por permisos, páginas «Sin permiso» y «Sin acceso», textos es/en, encabezados en `Caddyfile` y configuración en `/config.json`. Cliente TypeScript generado (spec 006, T-03) con `panel/tool/generar_cliente_api.py`, que reutiliza el generador fijado por SHA-256 de la app (`typescript-angular`); quita `text/plain` y `text/json` de las respuestas (si no, Angular lee el cuerpo como texto) y los comentarios de supresión que agrega el generador.
- **Dependencias nuevas (versión fija; `npm audit` sin hallazgos el 2026-11-30):** `@firebase/app` 0.16.7 y `@firebase/auth` 1.13.11 (Google, Apache-2.0; spec 023 D-05). Se descartó el paquete `firebase` porque arrastra Firestore con 4 avisos altos. De desarrollo: `@playwright/test` 1.65.1 (Apache-2.0), `@axe-core/playwright` y `axe-core` 4.14.1 (MPL-2.0, solo en pruebas).
- **Cambios en pruebas anteriores:** el menú estático de TT-PRU-03 se reemplaza por el menú por permisos del shell (spec 023, §7 y §9); TC-TT-PRU-03-04 ahora lo comprueba ahí.
- **Efecto en CI:** al existir `panel/playwright.config.ts`, el paso de E2E de humo del job del panel deja de omitirse.
- **Pendiente:** E2E con Firebase y la API reales; mutación con StrykerJS (spec 023, §8; no se agregó la dependencia); `test:architecture` no corre en `ci-pr` (el job llama a `ng test`), así que CA-10 y CA-11 solo se comprueban en local hasta que el líder lo agregue; `--check` del cliente TypeScript en el CI; la inactividad se mide por pestaña (una pestaña olvidada cierra la sesión compartida).
- **Diferencia con el backend:** la herramienta de alta (backend 033) imprime `{origen}/activacion#token=` y la spec 023 dice `/activar`; el panel acepta las dos. Falta que una persona decida cuál queda.
- **A evitar:** guardar la sesión de Firebase en IndexedDB (es su valor por omisión); importar el barril `src/app/api` (mete todos los servicios en el paquete inicial); poner el panel sin `KNOCK_API_URL` esperando que llame a la API.

## 2026-11-30 — Panel: revisión de verificaciones y reportes (KNOCK-266, spec 043)
- **Qué cambió:** colas de verificaciones y de reportes con filtros y cursor, detalle y decisión de una verificación, decisión de un reporte con gravedad, confirmación antes de enviar y estados de carga, vacío, error, sin conexión y espera. Piezas comunes nuevas en `panel/src/app/shared/` (ver `docs/arquitectura-panel.md`). Sin dependencias nuevas.
- **Limitación del backend:** `GET /admin/verificaciones/{id}` entrega enlaces que devuelven el archivo **cifrado** (`ReadDecryptedAsync` no se usa), así que el panel no puede mostrar las fotos: lista el tipo y el vencimiento, lo dice en pantalla y descarta los enlaces. Verificar identidades sin ver las fotos no es posible en la práctica; falta la ruta que descifre en el servidor.
- **Pendiente:** esa ruta de fotos, humo manual en el panel desplegado y E2E contra la API real.
- **A evitar:** pintar o guardar `fotos[].url` mientras entregue el cifrado; reintentar solo una decisión.

## 2026-11-30 — Panel: catálogo de oficios, oficios pedidos y lista de espera (KNOCK-266, spec 044)
- **Qué cambió:** lista, alta y edición de oficios con confirmación, oficios pedidos y lista de espera por cursor (solo conteos). Reutiliza las piezas de `shared/` de la spec 043. Sin dependencias nuevas.
- **Reglas tomadas del backend 045:** clave `[a-z0-9_-]{1,16}`, nombre hasta 40, hasta 10 frases de 60, porcentajes de 0 a 100 y montos enteros mayores que 0. El `PUT` es parcial: el panel manda `clave: null` y un parámetro vacío no se cambia.
- **Pendiente:** humo manual en el panel desplegado y E2E contra la API real.

## 2026-11-30 — Notificaciones locales de los avisos (spec 024, T-09 y T-10, KNOCK-60)
- **Qué cambió:** con `NOTIFICACIONES_PUSH` encendido, un mensaje de datos de Firebase con la app en segundo plano o cerrada muestra una notificación del sistema (`core/notificaciones/notificaciones_locales.dart`, `aviso_en_segundo_plano.dart`; adaptador en `features/notificaciones/data/`). Texto de los ARB del idioma del teléfono, canal por tipo, etiqueta `evento:recurso` (reemplaza a la anterior), visibilidad privada y toque con la carga que vuelve a validarse. Con la app abierta sigue el aviso dentro de la app (spec 024, D-05). Al cerrar sesión se quitan las notificaciones mostradas. Apagado el interruptor no se registra el manejador ni se inicia el plugin.
- **Evaluación de `flutter_local_notifications` 22.3.3** (consultado el 2026-11-30): BSD-3-Clause (`LICENSE` leído en el paquete publicado; pub.dev también la etiqueta así), publicador verificado `dexterx.dev`, Flutter Favorite, 150 de 160 puntos, unos 4,3 millones de descargas en 30 días, mantenido por una sola persona (MaikuB) y publicado hasta el 2026-11-23 (la vigente es la 23.0.4). Se fijó la 22.3.3 y no la 23.x porque la 23 exige `compileSdk` 37 y AGP 9.1.1 y el proyecto usa el `compileSdk` 36 de Flutter y AGP 9.1.0; subir es un cambio aparte. Transitivas nuevas: `flutter_local_notifications_platform_interface` 12.2.0, `_linux` 8.0.2, `_web` 1.0.0 y `_windows` 3.1.1 (BSD-3) y `timezone` 0.11.2 (BSD-2). OSV (ecosistema Pub, consultado el 2026-11-30): sin avisos para `flutter_local_notifications` 22.3.3 ni `timezone` 0.11.2; el job SCA del CI lo vuelve a comprobar. La autorizó José Julián Hernández Hernández.
- **Permisos y manifiesto:** el manifiesto de la app no cambia (`POST_NOTIFICATIONS` ya estaba). El del plugin suma `VIBRATE` al fusionado, sin receptores (no hay acciones ni notificaciones programadas) ni `intent-filter`: CA-18 se sigue cumpliendo. El `PendingIntent` del toque lo crea el plugin con `FLAG_IMMUTABLE`. El permiso se sigue pidiendo en Android 13 o más con la explicación previa de la spec 012, desde Configuración o «Qué avisos recibir», no al abrir la app.
- **Android:** `isCoreLibraryDesugaringEnabled` y `desugar_jdk_libs` 2.1.4 en `app/android/app/build.gradle.kts` (el plugin los exige), ícono monocromo provisional `ic_stat_knock` y `res/raw/keep.xml` para que R8 no lo recorte.
- **Excepciones:** EXC-002 se amplió con los seis paquetes (licencia leída). Falta, y no se tocó `.github/workflows/ci-pr.yml`, agregar esos seis a `allow-dependencies-licenses` (ver el PR).
- **Pendiente:** versión pública para la pantalla de bloqueo (el plugin no la ofrece; enmienda de la 024 sin firmar); probar en un teléfono con `google-services.json`, Android 13 o más y un envío real (entrega con la app cerrada, fabricantes con ahorro de batería); ícono definitivo; `integration_test/avisos_test.dart` (T-11); deduplicar por `aviso` entre procesos si el backend lo necesita.
- **A evitar:** mostrar texto que venga en la carga o en el bloque `notification`; registrar `recurso`, `aviso` o `conversacion`; subir a la 23.x sin subir antes `compileSdk` y AGP.
## 2026-11-30 — App Check en la app: proveedores y dependencia (KNOCK-266, spec 050)
- **Qué cambió:** `firebase_app_check` 0.5.2 (BSD-3-Clause, plugin oficial de Firebase; trae Play Integrity, sin cambios a mano en el manifiesto ni en Gradle) con `ProveedorDeAppCheckFirebase` e `iniciarAppCheck` en `core/red/app_check_firebase.dart`. Con `APP_CHECK=true`, en un teléfono y con Firebase listo, `arrancar` activa App Check (Play Integrity en publicación; proveedor de depuración solo con `kDebugMode`, sin token en el repositorio) y el transporte común manda `X-Firebase-AppCheck` solo a `/api/` de la URL base. Apagado o sin Firebase, no se activa ni se pide nada.
- **Dependencias nuevas (versión fija):** `firebase_app_check` 0.5.2, `firebase_app_check_platform_interface` 0.5.2+4 y `firebase_app_check_web` 0.3.2+4, las tres BSD-3-Clause (LICENSE leído en la versión de `pubspec.lock`). Entran a EXC-002 (autorizado por José Julián Hernández Hernández); `ci-pr.yml` necesita sus tres `pkg:pub/...` en `allow-dependencies-licenses` (archivo protegido, lo agrega quien tiene permiso).
- **Pendiente:** registrar la app en App Check en la consola de Firebase y vincular Play Integrity (sin «Aplicar»), registrar el token de depuración, CA-09 en el teléfono con microG y D-02 (aviso de privacidad). No probado en teléfono.
- **A evitar:** poner un `debugToken` en el código o el CI; encender `APP_CHECK` en la publicada antes de CA-09 y del aviso; activar «Aplicar» en cualquier producto.
## 2026-11-30 — Panel: ver las fotos de verificación descifradas (KNOCK-86, spec 043, enmienda sin firma)
- **Qué cambió:** el detalle de una verificación tiene «Ver foto» por cada foto: pide `GET /api/v1/admin/verificaciones/{id}/fotos/{tipo}` con el pase (`vence` y `firma`) que sale de la ruta firmada de VER-04, la muestra en memoria como dirección `data:` y la oculta al pulsar «Ocultar foto», al vencer el enlace, al decidir y al salir. Un error de la foto llega como `Blob` (la respuesta se pide como imagen): el servicio lo lee para conservar el `code`.
- **Por qué:** el backend ahora descifra en el servidor (backend 053, VER-06) y audita quién ve cada foto; antes el panel solo podía listar el tipo y el vencimiento.
- **Contrato:** solo se vendorizó la ruta nueva y el texto de `VerificationPhotoLink`; el resto de las rutas nuevas del backend las trae el PR automático del contrato.
- **A evitar:** guardar la imagen o la firma en almacenamiento, consola o reportes de errores; pedir las tres fotos al abrir (cada una es una auditoría y cuenta contra el límite de 30 por minuto); cambiar la política de contenido (`img-src`) sin decisión de José.
## 2026-12-01 — Landing: términos, aviso del sitio web y Google Analytics 4 (spec 004, enmiendas firmadas, KNOCK-288)
- **Qué cambió:** `/terminos/` (v1.0) y `/privacidad/sitio/` (aviso del sitio web, v1.0 propia) con el texto de los borradores de José; ambas quedan `data-estado="pendiente-de-aprobacion"` (noindex, recuadro de borrador). `js/analitica.js` (único script propio) pone el consentimiento v2 en denegado, muestra Aceptar/Rechazar del mismo peso, carga `gtag.js` solo tras aceptar y envía `descarga_play`, `clic_red_social`, `ver_privacidad`, `ver_terminos` y `ver_eliminar_cuenta` con `page_location` limpio y sin señales de Google. El `Dockerfile` recibe `ARG GA_MEASUREMENT_ID` y genera `/js/config.js` (vacío si falta o no tiene formato `G-…`). CSP ampliada solo con GA-02, sin `unsafe-inline`. El pie de todas las páginas enlaza a términos, aviso del sitio y «Preferencias de medición» (oculto sin ID). En `/privacidad/` (1.1) solo se cambió la frase del sitio, que ahora remite al aviso del sitio web.
- **Por qué:** decisión de José del 2026-12-01 (enmiendas «página de términos» y «Google Analytics 4» firmadas).
- **A evitar:** escribir un ID de medición en el repositorio; poner `GA_MEASUREMENT_ID` en Railway antes de que `/privacidad/sitio/` esté vigente; agregar código en línea o un segundo script (la CSP no tiene `unsafe-inline` y las pruebas lo rechazan).
- **Pendiente:** aprobación de José y revisión legal de los dos textos (se pasan a `vigente` como dice `landing/README.md`); variable en Railway; retención de GA4 en 2 meses en la consola; pruebas con navegador real y DAST con la URL publicada.
## 2026-12-01 — App: la compilación de tienda no alcanza nada simulado (KNOCK-288, specs 045, 028, 029 y 034)
- **Qué cambió:** con `KNOCK_API_URL` válida (toda compilación de tienda) la app ya no alcanza datos ni pantallas de ejemplo. El alta de técnico se registra con `POST /tecnicos` sin sesión previa y no siembra solicitudes ni arranca el reloj de la verificación simulada (REAL-02 y REAL-03). Las insignias salen del servidor: Trabajo cuenta las solicitudes sin cotizar de `GET /tecnicos/me/solicitudes` (solo la pide el técnico) y Actividad los no leídos de `GET /conversaciones/no-leidas`. Los oficios dejan de ser tres: `cats` es un catálogo (`CatalogoDeOficios`) al que se suman los de `GET /oficios` y los de las solicitudes, con su nombre, el icono `wrench` y colores neutros (REAL-04). La foto de perfil del cliente se sube con el propósito `perfil` y se guarda con `PUT /me` (`fotoUrl`, o se omite al quitarla) en el alta y en «Mis datos»; Mi cuenta pinta `GET /me.fotoUrl` solo si es `https`; la etiqueta de verificación sale de `GET /me/verificacion`; los contactos de «Avisar a alguien» usan `ContactosConfianzaSeguros` y no se envían (REAL-05). Sin sesión y con API, `/m/asistente` lleva a entrar y regresa; con sesión y el asistente apagado lleva a pedir la cotización a mano; las notificaciones abren pantallas de la maqueta (`/m/comparar/:id`, `/m/enviada/:id`) y el evento `opinion_nueva` (categoría `visitas`) abre `/m/tecnico/reputacion` también desde la bandeja, con el icono de opiniones; un tipo desconocido se muestra sin destino (REAL-06, AVI-A1 y AVI-A2). Se quitó el paso de comparar con una selfie del cambio de número y la recuperación (SEL-A1). Los términos usan `KNOCK_TERMS_URL` (por omisión `https://knock-frontend-production.up.railway.app/terminos/`, mismas reglas que el aviso de privacidad) y con API abren esa página en el navegador; `/m/terminos` y las dos rutas de chat simuladas redirigen cuando hay API (TER-A1 y TER-A2). La prueba `modo_tienda_test.dart` recorre el router en modo tienda con sesión de cliente y de técnico y falla si se monta `ChatScreen`, `TecChatScreen`, `TrabajoMaqueta` u otra rama de ejemplo, si se siembra, o si queda un temporizador del estado de ejemplo (REAL-07).
- **Por qué:** decisión de José del 2026-12-01 y las enmiendas firmadas ese día: conservar la interfaz de la maqueta y quitar la simulación del flujo normal.
- **Contrato:** sin cambios; `PerfilRepository.guardarNombre` acepta `fotoUrl` y `quitarFoto` y el cliente ya enviaba `fotoUrl` en `PUT /me`.
- **Dependencias:** ninguna. La versión de Mi cuenta sale de `KNOCK_APP_VERSION` (`core/config/version_de_la_app.dart`); `package_info_plus` solo es transitiva y no se importó. Una prueba compara el valor por omisión con la `version` del pubspec.
- **Pendiente:** el flujo de publicación (`.github/workflows/publish-android.yml`, protegido) debe pasar `--dart-define=KNOCK_APP_VERSION="$BUILD_NAME"` junto a `--build-name`; sin eso Mi cuenta muestra la versión del pubspec. TER-A3 (`versionAviso` 1.2) no se implementó: se publica después del backend 015. La foto de «Mis datos» se sube al guardar y solo si `SUBIDA_DE_FOTOS` está encendido. No se probó en teléfono.
- **A evitar:** volver a sembrar solicitudes o arrancar el reloj de la verificación con API; filtrar los oficios a `mec`, `plo` y `ele`; guardar los contactos de aviso en memoria o mandarlos al servidor; abrir pantallas de la interfaz anterior desde una notificación con la maqueta encendida; poner de nuevo el paso de la selfie al cambiar de número.
## 2026-12-01 — App: pines de la agenda, reportar respuestas del asistente, aviso de recuperación y aviso 1.2 (KNOCK-288, specs 040, 042, 029 y 028)
- **Qué cambió:** contrato público vendorizado (con `zona`, `referencia`, `rechazo` de recuperación) y clientes regenerados; «Mi agenda» dibuja pines con `zona` (hora naranja, «Nueva» blanca) y la cámara los encuadra; «Reportar respuesta» en las respuestas del asistente envía `referencia {tipo: respuesta_asistente, texto, funcion}` sin `reportadoId`; el aviso `recuperacion_solicitada` tiene «No fui yo» en la bandeja y su evento en la carga del push; `versionDelAvisoBiometrico` es `1.2`; la landing `/privacidad/` pasa a 1.2.
- **Decisión:** la `zona` inservible (fuera de rango o no numérica) se trata como ausente. El id del caso sale de `destino.id` del aviso (el contrato no publica la forma de `destino`; la forma `{pantalla, id}` es la del backend en `AvisosEnAppStore`). El texto reportado se recorta a 4000 caracteres y el comentario a 500.
- **Contrato:** se vendorizó `docs/openapi.publico.v1.json` de la rama del PR #513 del backend; quita las rutas `/interno/*`, `/health` y `solicitudes/{id}/conversacion`, que la app no usaba (la prueba de cliente generado usa ahora `GET /oficios`).
- **Pendiente:** el botón «No fui yo» dentro de la notificación del sistema (necesita acción en el plugin y abrir la app con sesión); «Nueva» en el mapa solo si el servidor manda un elemento de agenda con estado `nueva` (hoy la agenda solo trae visitas); probar en teléfono.
- **A evitar:** mostrar o calcular una dirección a partir de la `zona`; llamar el rechazo sin sesión; escribir el texto reportado en registros.
## 2026-12-02 — Landing de producción: tema, posicionamiento y datos estructurados (spec 004, enmienda PRO-01..07, KNOCK-288)
- **Qué cambió:** el selector de tema son tres botones (Sistema, Claro, Oscuro; `radiogroup`) que maneja `landing/js/tema.js`, cargado en el `<head>` antes de la hoja de estilos (sin parpadeo; guarda `knock-tema` en `localStorage`, con Sistema no guarda nada); el CSS trae `:root[data-tema="claro"|"oscuro"]` y el modo oscuro del sistema no pisa un `data-tema="claro"`. Todas las páginas llevan canonical absoluto en `https://knock.tdevs.com.mx/`, Open Graph, Twitter Card, título y descripción propios (solo el 404 lleva `noindex`); `/robots.txt`, `/sitemap.xml`, favicon, iconos y `img/og-knock.png` (hechos con el ícono real de la app y el logotipo de la página); JSON-LD de `Organization`, `WebSite` y `SoftwareApplication` en `/`, sin calificaciones.
- **Decisión:** GA4 directo, sin Tag Manager (una prueba lo vigila). `nginx.conf` fija el tipo de `robots.txt` y `sitemap.xml` con `types` y `default_type` en su `location`, sin `add_header` (si no, nginx pierde las cabeceras de seguridad). El tope de 300 KB mide la página de inicio y no cuenta los iconos ni la imagen de vista previa (100 KB cada uno como máximo). La frase de la preferencia de tema entró en `/privacidad/sitio/` sin cambiar su versión 1.0 (PRO-06).
- **Pendiente:** con el sitio publicado, `curl -sI` a `/robots.txt`, `/sitemap.xml`, `/favicon.ico` y `/img/og-knock.png`; en GA4 apagar la medición mejorada y poner retención de 2 meses; propiedad de dominio en Search Console con el TXT de Hostinger y envío del sitemap; `lastmod` del sitemap se actualiza a mano.
- **A evitar:** `add_header` dentro de un `location`; poner `defer` o `async` a `tema.js` o moverlo después de la hoja de estilos; código en línea o `style=` (la CSP lo bloquea); ID `G-…` en el repositorio.
## 2026-12-02 — App: el aviso y los términos se abren en el dominio oficial (spec 028, DOM-A1, KNOCK-288)
- **Qué cambió:** `avisoDePrivacidadPorDefecto` y `terminosPorDefecto` apuntan a `https://knock.tdevs.com.mx/privacidad/` y `https://knock.tdevs.com.mx/terminos/`; `KNOCK_PRIVACY_URL` y `KNOCK_TERMS_URL` siguen sustituyéndolas con las mismas reglas (solo `https`, con servidor y sin credenciales). Prueba `CA_028_E01` de la enmienda y las dos que esperaban el dominio de Railway.
- **Decisión:** el dominio de Railway sigue sirviendo esas páginas (spec 004, PRO-04 y DOM-A2), así que las versiones de la app ya publicadas siguen abriéndolas.
- **A evitar:** cambiar las constantes sin que el dominio oficial sirva las dos páginas.
## 2026-12-02 — SonarCloud: hallazgos, cobertura real y bloqueo de dependencias de Android (KNOCK-297)
- **Qué cambió:** las pantallas del panel cargan en `ngOnInit`; los scripts del CI entregan las revisiones a `git` por la entrada estándar; `android/gradle.lockfile` fija las dependencias de la app (cómo actualizarlo en `app/README.md`); `sonar-project.properties` saca del cálculo de cobertura las pruebas, `panel/tool` y dos configuraciones; prueba que toca cada control de las pantallas de la demostración; la landing sirve el archivo de verificación de Search Console.
- **Dependencias:** al fijar las versiones, OSV-Scanner vio `guava` 28.1 y `junit` 4.12 en `debug` y `profile` (las arrastra `integration_test`); se subieron con restricciones a 33.7.2-android y 4.13.2. `release` no cambia.
- **Por qué:** SonarCloud dejó de atender `sonar.tests` y contaba las pruebas como código sin cobertura (51.2 %). Autorizado el 2026-12-02.
- **Defecto corregido:** una fila de servicio vacía en «Tu perfil público» se guardaba y rompía la vista previa.
- **Pendiente:** agregar `test_branch_rules.py`, `test_rutas_seguras.py` y `test_expresiones.py` a `_governance.yml` (archivo protegido, lo aplica una persona). Las cifras de SonarCloud se confirman al llegar a `main`.
- **A evitar:** cambiar `pubspec.lock` o la versión de Flutter sin actualizar `android/gradle.lockfile`; excluir de la cobertura código de la app o del panel.
## 2026-12-03 — App: correcciones de la revisión en demo (hotfix, specs 036, 040 y 045, KNOCK-288)
- **Qué cambió:** sin sesión se ven la lista y el mapa de técnicos; las tarjetas y los pines siguen la maqueta; el mapa pide siempre zoom 20 para que los pines no se muevan y ofrece «Ver dónde están los expertos»; la solicitud nueva viene marcada para hoy; la hora de la cotización admite solo cifras; Trabajo explica por qué aún no se puede validar el código; los chats con una cuenta eliminada y los mensajes rechazados por moderación lo dicen.
- **Decisión:** el cambio del zoom se hace en la app porque el servidor devuelve el centro de una celda que depende del zoom (spec 036, CA-13: la prueba se actualizó).
- **Pendiente:** las citas de taller no tienen en el servidor un paso a «en curso»; reprogramar sigue pidiendo 2 horas de anticipación; la lista pública no trae distancia ni número de opiniones; Trabajo no es igual a la maqueta.
- **A evitar:** pedir el mapa con el zoom de la cámara; dibujar datos que el servidor no envía.

## 2026-12-03 — App: paridad de las pantallas reales con la maqueta (KNOCK-288)
- **Qué cambió:** Trabajo real con el encabezado azul (saludo, oficios y modalidad de `GET /tecnicos/me`) y el interruptor dentro, visitas con la hora grande, solicitudes nuevas con «Nueva» y «Hace N min» (`recibidaEn`), contadores y tarjeta de nivel; perfil real del técnico con encabezado y secciones plegables; la cotización real abre el perfil del técnico; mensajes, encabezado del chat, tarjeta de cotizar y vacío de avisos como en la maqueta; con la app abierta también sale la notificación del sistema.
- **Decisión:** solo se muestra lo que manda el servidor: sin distancia, título de la solicitud, nombre del cliente ni «te faltan N trabajos». Las cotizaciones del resumen son las 20 más recientes, así que con 20 el contador dice «20+». La notificación del sistema con la app abierta se aparta de la spec 024 (R-07) a pedido del equipo.
- **A evitar:** un SnackBar flotante o con colores fijos (rompe CA-024-17 y R-05 del tema); botones de menos de 48 dp en tarjetas.
## 2026-12-03 — App: mapa y animaciones como en la maqueta (KNOCK-288)
- **Qué cambió:** en Inicio el globo de mensajes va sobre los controles del mapa y sube con el panel (abajo tapaba «Ver lista» y «Ver dónde están los expertos»); el mapa marca «Tú estás aquí» con una zona del radio de precisión que da el sistema, solo con permiso; abre a nivel de calles (zoom 14.5) y muestra nombres de parques; pantallas, pestañas, hojas, desplegables y la barra de pasos se animan con los tiempos de la maqueta.
- **Decisión:** solo ubicación aproximada (COARSE); sin precisión del sistema el radio es 2 km y nunca menos de 100 m. Con «reducir movimiento» nada se anima.
- **A evitar:** cambiar la forma del árbol de widgets al terminar una animación (el hijo pierde su estado); dibujar un punto sin lectura con permiso.
## 2026-12-03 — App: moderación al guardar, acciones del técnico y aviso de visita bloqueada (KNOCK-288)
- **Qué cambió:** al guardar el nombre, el perfil de técnico o un servicio, 422 `content_rejected`, 429 `moderation_limit` y 503 `moderation_unavailable` tienen mensaje propio; el técnico puede reprogramar o cancelar desde Trabajo; «Cerrar sesión» queda ocupado hasta que responde el servidor; el aviso con la app abierta lleva campana y título en negritas; el aviso `visita_bloqueada` sale en la bandeja y en notificaciones y abre la visita.
- **Decisión:** los textos de moderación de la solicitud (spec 015 §7) no cambian; el texto de la notificación de visita bloqueada evita la palabra «código» (R-03); la pantalla de la visita solo muestra `motivoCodigo: bloqueada`, que es lo único que manda el servidor.
- **A evitar:** inventar fecha o intentos del bloqueo; dar al técnico los motivos de cancelación del cliente.
