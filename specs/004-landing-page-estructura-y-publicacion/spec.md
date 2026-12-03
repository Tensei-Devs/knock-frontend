# Spec 004 — Landing page: estructura y publicación

> **Estado:** Aprobada · **Jira:** KNOCK-218, KNOCK-258 · **Repositorio:** knock-frontend · **Rector:** `constitution.md`

## 1. Objetivo
Definir cómo está hecha y dónde se publica la landing page, sin escribir su contenido.

## 2. Alcance
**Dentro**
- Sitio estático con HTML y CSS.
- Hosting con HTTPS y publicación automática desde la rama principal.
- Cabeceras de seguridad y política de contenido.
- Rutas reservadas para el aviso de privacidad y la eliminación de cuenta.
- Diseño visual de la página principal: una sola pantalla y animaciones solo con CSS (KNOCK-258).

**Fuera**
- Texto del aviso de privacidad.
- Analítica.

## 3. Requisitos
- **R-01:** La landing es un sitio estático sin servidor propio ni JavaScript innecesario.
- **R-02:** Se publica con HTTPS obligatorio y cada cambio aprobado en la rama principal se publica solo.
- **R-03:** El servidor envía una política de seguridad de contenido y las cabeceras de seguridad habituales.
- **R-04:** El proceso de publicación revisa enlaces rotos y busca claves olvidadas.
- **R-05:** La landing lleva su propia versión.
- **R-06:** La página principal (`/`) cabe en una sola pantalla, sin scroll, en escritorio y en celular (vertical y horizontal) con el tamaño de texto normal; lo decorativo se reduce o se oculta antes que el contenido o los enlaces.
- **R-08:** Cada página tiene un único interruptor de tema (pista y perilla con un sol y una luna dibujados en SVG, de al menos 44 px de alto) hecho solo con dos enlaces de ancla y CSS (`:target`), sin JavaScript, `<input>`, `<button>` ni formularios: solo se ve el enlace que cambia al otro tema («Cambiar a modo oscuro» o «Cambiar a modo claro», con `aria-label`); sin elegir, se sigue el tema del sistema. La elección no se recuerda entre páginas.
- **R-07:** Las animaciones son solo de CSS, no hacen falta para entender la página y se apagan cuando la persona pide movimiento reducido (`prefers-reduced-motion`).
- **R-09:** La página principal muestra un mosaico de 22 fotos de personas reales recibiendo a un técnico (22 archivos WebP propios en `landing/img/`, cada foto de 24 KB como máximo y todas juntas de 215 KB como máximo, con el atributo `alt` —descriptivo en unas pocas y vacío en las decorativas—, `width` y `height` y sin texto dentro de las imágenes), compuesto solo con CSS en un panel que ocupa la mitad derecha de la pantalla de arriba a abajo y lo cubre por completo, con fotos que sobresalen de los bordes y se ven parciales, sobre una capa de respaldo con las mismas fotos veladas (en celular, una franja inferior a todo lo ancho con una versión reducida de nueve fotos; el texto, el encabezado y el pie quedan en la mitad izquierda) y escala con el panel sin deformar las fotos (recortes con tamaños, giros y capas distintos, cinta y adornos decorativos con `aria-hidden`), con la leyenda «Tu técnico de confianza, a tu puerta» escrita en HTML. El pie enlaza a las redes del proyecto con un ícono SVG propio de al menos 44 px cada una: Instagram (`https://www.instagram.com/knock.mx/`), TikTok (`https://www.tiktok.com/@knockmx`), X (`https://x.com/knock_mx`) y Facebook (`https://www.facebook.com/share/1C3PA8XoUb/`), todas con `rel="noopener noreferrer"`. El peso total de la página (HTML, CSS, fuentes e imágenes) es de 300 KB como máximo. Google Analytics queda fuera por ahora: la spec y la política de contenido (`default-src 'none'`) prohíben scripts y recursos de terceros, y su adopción se decide aparte.

## 4. Criterios de aceptación
- **CA-01:** Dado un cambio fusionado en la rama principal, cuando termina el proceso, entonces la landing se publica.
- **CA-02:** Dada la landing publicada, cuando se pide por HTTP, entonces redirige a HTTPS.
- **CA-03:** Dado un enlace roto, cuando corre el proceso, entonces falla.
- **CA-04:** Dada la página principal, cuando se abre en 1920×1080, 1366×768, 390×844, 360×640, 320×568 y 844×390, entonces no hace scroll. (comando)
- **CA-05:** Dado un navegador con movimiento reducido, cuando se abre la página, entonces ningún elemento se anima.
- **CA-06:** Dada la página principal, cuando se revisa su HTML, entonces tiene exactamente las 22 `<img>` del mosaico (`/img/h6-*.webp` a `/img/h9-*.webp`, una por archivo de `landing/img/`), cada una con el atributo `alt` (al menos cuatro con texto descriptivo y las demás vacías), `width`, `height` y `decoding="async"` y sin `loading="lazy"`, dentro de un panel (`.moodboard`) que en escritorio ocupa la mitad derecha de borde a borde y en celular la parte inferior, y el mosaico cubre el panel sin huecos; los archivos son WebP reales de 24 KB como máximo cada uno (215 KB como máximo en conjunto), los adornos son SVG con `aria-hidden="true"` y sin texto, la leyenda está como texto HTML, no hay `<script>`, `<input>`, `<form>`, `<iframe>` ni `style=""`, el peso total no pasa de 300 KB, y los únicos enlaces a redes sociales son los de Instagram, TikTok, X y Facebook con la URL exacta, `rel` con `noopener` y `noreferrer`, nombre accesible («Instagram de Knock», «TikTok de Knock», «X de Knock», «Facebook de Knock») e ícono SVG `aria-hidden`. (comando)

## 5. Contrato
No consume la API. Interfaces que fija: las rutas reservadas `/privacidad/` y `/eliminar-cuenta/`, y la URL de redirección a Google Play.

## 6. Amenazas y controles
| Amenaza | Control |
|---|---|
| Un clon de la página engaña a las personas | HTTPS con HSTS y un único enlace oficial desde la ficha de Google Play y la app |
| Inyección de contenido o terceros | Sitio estático, sin JavaScript innecesario y política de seguridad de contenido restrictiva |
| Un enlace de la página apunta a otra aplicación | El enlace a Google Play es una constante revisada en el PR |

## 7. Plan de pruebas
| Tipo | ¿Aplica? | Motivo |
|---|---|---|
| Unitarias | Sí | Revisión de enlaces y de cabeceras con scripts |
| Integración | Sí | Contenedor local con las cabeceras |
| Seguridad negativa | Sí | Cabeceras de seguridad y ausencia de recursos de terceros |
| Humo / extremo a extremo | Sí | Publicación en Railway y redirección HTTP a HTTPS |
| Accesibilidad | Sí | Contraste, títulos y enlaces con nombre, y movimiento reducido |
| Arquitectura | No | No aplica |

## 8. Decisiones
- **Railway:** el líder ya tiene un espacio contratado, no genera costo adicional y usa HTTPS; se descartó Azure Static Web Apps porque sus regiones no coinciden con las que permite la suscripción.
- **Estática:** menos superficie de ataque y costo cero.
- **Una sola pantalla y animaciones con CSS (KNOCK-258):** es la versión final de la página principal; la ilustración va como SVG incrustado para no agregar archivos ni pasar el límite de peso, y sin JavaScript para respetar la política de contenido.

## 9. Riesgos y dudas abiertas
- «Sin scroll» se mide con las seis pantallas de CA-04; en una pantalla más baja o con el texto ampliado, la página puede hacer scroll antes que recortar contenido.
- Ninguna otra duda abierta por ahora; se agregan aquí las que surjan al revisar la spec.

## Nota de enmienda (2026-12-01, página de términos)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (página de términos)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-01: los términos tienen una página propia en la landing y la app abre esa versión publicada (spec 028, enmienda del mismo día). Hoy la landing no tiene `/terminos/` (el README lo dice) y la app muestra un texto fijo de la maqueta.
- **TER-01:** ruta nueva `/terminos/` (archivo `landing/terminos/index.html`) con los términos y condiciones vigentes, versión 1.0, la misma que Identidad registra en el consentimiento de términos (spec 015 del backend). Usa la estructura y el estilo de `/privacidad/`, con `data-estado` y `data-version`.
- **TER-02:** el texto lo entrega y aprueba José. El texto de términos que hoy tiene la app es solo el punto de partida y no se publica sin su aprobación. Mientras no esté aprobado, la página no se publica (sin borradores en producción) y queda marcado «pendiente de revisión legal», como el aviso.
- **TER-03:** el pie de todas las páginas enlaza a `/terminos/`. El `Dockerfile` copia la carpeta. Las pruebas de enlaces y de contenido legal cubren la ruta nueva. La CSP y las cabeceras no cambian.
- **CA-E01:** Dada la landing publicada, cuando se abre `/terminos/`, entonces responde 200 con la versión 1.0 y el estado vigente, y el pie de `/`, `/privacidad/` y `/eliminar-cuenta/` la enlaza.
- **CA-E02:** Dada la prueba de contenido legal, cuando corre, entonces falla si `/terminos/` contiene marcadores de borrador.
- **No cambia:** las demás rutas, el diseño ni las cabeceras.

## Nota de enmienda (2026-12-01, Google Analytics 4)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (Google Analytics 4)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** José fijó la integración de Google Analytics 4 en la landing como requisito de publicación. Hoy está prohibida por R-01 (sin JavaScript innecesario), por R-03 (CSP `default-src 'none'`, sin scripts), por la prueba de cabeceras exactas y por el aviso («no usa cookies ni analítica»).
- **GA-01 (precisa R-01):** se permite **un** script propio del mismo origen (`/js/analitica.js`), sin código en línea, solo para el consentimiento y la medición.
- **GA-02 (precisa R-03):** la CSP agrega solo `script-src 'self' https://www.googletagmanager.com`, `connect-src https://*.google-analytics.com https://*.analytics.google.com https://*.googletagmanager.com` e `img-src` con esos dominios. Sin `unsafe-inline`. La prueba de cabeceras se actualiza a la política nueva.
- **GA-03 · Consentimiento previo:** por omisión todo va denegado (modo de consentimiento v2: `analytics_storage`, `ad_storage`, `ad_user_data` y `ad_personalization` en `denied`). `gtag.js` se carga solo después de que la persona acepta en un aviso con «Aceptar» y «Rechazar» del mismo peso. Sin elección no se envía nada. La elección se guarda en el navegador.
- **GA-04 · Identificador por configuración:** el ID de medición llega por la variable `GA_MEASUREMENT_ID` del servicio de Railway en la construcción. Vacía, no se carga el script ni el aviso. El ID nunca se escribe en el repositorio.
- **GA-05 · Datos:** se mide `page_view` y los eventos `descarga_play` (parámetro `boton`: `tienda` o `beta_web`), `clic_red_social` (`red`), `ver_privacidad`, `ver_terminos` y `ver_eliminar_cuenta`. `page_location` va sin consulta ni fragmento; sin User-ID, sin señales de Google y sin personalización de anuncios. Nunca se envía teléfono, nombre, correo, token ni dato personal. La landing no tiene registro, inicio de sesión ni contacto; si se agregan, cada uno trae su evento en su propia enmienda.
- **GA-06 · Aviso:** se publica un «Aviso de privacidad del sitio web» (sección o página propia con versión propia) que describe la analítica (proveedor, datos, finalidad, consentimiento, cómo retirarlo y plazo de retención). El aviso de la app (versión 1.1) no cambia, para no obligar a cambiar la versión en Identidad ni en la app. La frase «no usa cookies ni analítica» se corrige antes de activar el ID.
- **CA-E01:** Dado un ID vacío, cuando se abre cualquier página, entonces no hay aviso de consentimiento ni peticiones a dominios de Google.
- **CA-E02:** Dado un ID configurado y sin elección, cuando se navega, entonces no hay peticiones a `googletagmanager.com` ni a `google-analytics.com` ni cookies de Google.
- **CA-E03:** Dado que la persona acepta, cuando toca un botón de Google Play, entonces se envía `descarga_play` con su `boton` y ningún dato personal; tras rechazar o retirar, no se envía nada.
- **CA-E04:** Dada la CSP nueva, cuando corren las pruebas de la landing y el DAST, entonces pasan sin `unsafe-inline` y el peso de la página sigue dentro del tope.
- **Decisiones tomadas sin consulta:** (1) aviso del sitio web separado del aviso de la app (alternativa: versión 1.2 única en landing, Identidad y app); (2) consentimiento previo para cualquier medición (alternativa: medición sin cookies antes de aceptar). Lo que exige la ley para la analítica debe confirmarlo la revisión legal pendiente.
- **No cambia:** el diseño, las rutas existentes ni el resto de cabeceras.

## Nota de enmienda (2026-12-01, landing de producción)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (landing de producción)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** José configuró el dominio oficial `https://knock.tdevs.com.mx/` (2026-12-02) y pidió dejar la landing como página de producción: tema claro, oscuro o del sistema, posicionamiento orgánico, analítica con consentimiento y seguridad. Esta enmienda precisa R-01 y R-08 y no cambia R-06 (`/` sigue cabiendo en una pantalla sin scroll).
- **PRO-01 · Tema (sustituye R-08):** cada página ofrece tres opciones, **Sistema** (predeterminada), **Claro** y **Oscuro**, como un grupo de tres botones accesible (rol `radiogroup`, `aria-checked`, al menos 44 px de alto, operable con teclado). Un script propio del mismo origen, `/js/tema.js`, sin código en línea y sin `defer` ni `async`, va en el `<head>` **antes** de la hoja de estilos para aplicar el tema guardado antes del primer pintado (sin parpadeo). Guarda la elección en `localStorage` (clave `knock-tema`; valores `claro` u `oscuro`; con Sistema no se guarda nada) y la refleja en el atributo `data-tema` de `<html>`. Con Sistema, la página sigue `prefers-color-scheme` y cambia al vuelo si cambia el sistema. Sin JavaScript o sin almacenamiento, rige `prefers-color-scheme` y el selector no se muestra. Se retira el mecanismo de enlaces `:target`. Los colores y los pares de contraste de TT-MOB-02 no cambian y se prueban en los dos temas en todas las páginas.
- **PRO-02 · Posicionamiento:**
  - **Dominio canónico:** `https://knock.tdevs.com.mx/`. Cada página lleva `<link rel="canonical">` con su URL absoluta y `og:url`.
  - **Títulos y descripciones:** únicos por página. El título de `/` incluye «técnicos de confianza» y «México» y no pasa de 60 caracteres; la descripción no pasa de 160.
  - **Rastreo:** `/robots.txt` (permite todo y declara el sitemap) y `/sitemap.xml` (`/`, `/privacidad/`, `/privacidad/sitio/`, `/terminos/` y `/eliminar-cuenta/`, con `lastmod`), servidos con su tipo de contenido. Ninguna cabecera ni etiqueta `noindex` en las páginas públicas; solo el 404 lleva `noindex`.
  - **Vista previa:** Open Graph y Twitter Card (`summary_large_image`) con la imagen `/img/og-knock.png` de 1200×630 hecha con el logotipo oficial.
  - **Iconos:** `/favicon.svg`, `/favicon.ico`, `/apple-touch-icon.png` (180 px) y los de 192 y 512 px, hechos con el ícono real de la app. Sustituyen al 204 actual de `/favicon.ico`.
  - **Datos estructurados (JSON-LD, bloques `application/ld+json`, que no se ejecutan y no cambian la CSP):** `Organization` (nombre, URL, logotipo, correo `soporte@tdevs.com.mx` y las cuatro redes de `sameAs`), `WebSite` (nombre, URL, `inLanguage: es-MX`) y `SoftwareApplication` (nombre, `operatingSystem: Android`, categoría, precio 0 MXN y la ficha de Google Play). Solo datos reales: sin calificaciones, reseñas ni cifras inventadas.
  - **Contenido:** el texto visible de `/` menciona, sin repetirse de más ni ocultarse, que Knock conecta con plomeros, electricistas y mecánicos de confianza en México. No se agregan páginas nuevas.
  - **Peso:** el tope de 300 KB (TC-TT-WEB-01-09) mide lo que carga la página de inicio. La imagen de vista previa y los iconos grandes no la cargan y cada uno pesa 100 KB como máximo.
- **PRO-03 · Analítica (precisa GA-01 a GA-05):** se conserva **GA4 directo** (`gtag.js` cargado por `/js/analitica.js` solo tras el consentimiento). **No se instala Google Tag Manager** (contenedor `GTM-MFTWZ9BX`): obligaría a cargar `gtm.js`, a un fragmento en línea y a un `iframe` de respaldo que debilitan la CSP, cargaría etiquetas antes del consentimiento y duplicaría eventos. El ID de medición es el `G-…` de la corriente web de GA4 (Administrar → Flujos de datos → Web → «ID de medición») y entra por `GA_MEASUREMENT_ID` en Railway. En la corriente web se **desactiva la medición mejorada** (clics salientes, desplazamiento, búsqueda interna, descargas de archivos, video y cambios de historial), porque los eventos acordados ya se miden a mano y se duplicarían. Retención de datos de eventos y de usuarios en 2 meses. Una prueba verifica que el repositorio no contiene `gtm.js`, `GTM-` ni el `iframe` de Tag Manager.
- **PRO-04 · Dominio anterior:** `https://knock-frontend-production.up.railway.app/` sigue sirviendo el sitio para no romper las referencias de las versiones ya publicadas de la app. Sus páginas declaran como canónica la URL del dominio oficial. No se redirige todavía.
- **PRO-05 · Seguridad:** la CSP y las cabeceras de R-03 y GA-02 no cambian (el único script nuevo es del mismo origen). HSTS se queda en `max-age=31536000` sin `includeSubDomains` ni `preload`, porque `tdevs.com.mx` tiene otros subdominios. Las pruebas comprueban que `/robots.txt`, `/sitemap.xml` y los iconos se sirven con las mismas cabeceras.
- **PRO-06 · Aviso del sitio web:** el aviso `/privacidad/sitio/` (versión 1.0) agrega que el sitio guarda en el navegador la preferencia de tema, sin datos personales y sin enviarla a nadie. José firma esta frase al firmar esta enmienda; no cambia la versión del aviso.
- **PRO-07 · Search Console:** sin código. La propiedad se verifica con un registro DNS TXT y se envía `https://knock.tdevs.com.mx/sitemap.xml`.
- **CA-E01:** Dado un sistema en modo claro u oscuro, cuando se abre cualquier página con Sistema, entonces se ve en ese tema; al elegir Claro u Oscuro se conserva al recargar y en las demás páginas.
- **CA-E02:** Dada la carga de cualquier página, cuando se inspecciona el `<head>`, entonces `/js/tema.js` va antes de la hoja de estilos, sin `defer`, `async` ni código en línea.
- **CA-E03:** Dados los dos temas, cuando se evalúan todas las páginas, entonces los pares de color cumplen contraste AA y el selector se opera con teclado con foco visible.
- **CA-E04:** Dada cada página pública, cuando se lee su `<head>`, entonces tiene un `canonical` con su URL absoluta del dominio oficial, título y descripción propios, Open Graph, Twitter Card y ningún `noindex`.
- **CA-E05:** Dado `https://knock.tdevs.com.mx/`, cuando se piden `/robots.txt`, `/sitemap.xml`, `/favicon.ico` y `/img/og-knock.png`, entonces responden 200 con su tipo de contenido y sin `X-Robots-Tag` bloqueante.
- **CA-E06:** Dada la página de inicio, cuando se leen sus JSON-LD, entonces son válidos, contienen solo datos reales de este repositorio y no incluyen calificaciones.
- **CA-E07:** Dado el repositorio, cuando se busca, entonces no hay `gtm.js`, `GTM-` ni el `iframe` de Tag Manager, y no hay eventos duplicados.
- **No cambia:** R-06, el diseño de `/`, las cabeceras de seguridad, el consentimiento previo ni los eventos de GA-05.

## Nota de enmienda (2026-12-02, textos de eliminación y Firebase)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-02 (textos de eliminación y Firebase)» de la sección Aprobación.
- **Motivo:** completar ELI-A3 (spec 029) y TEM-04 (spec 012) y la frase del UID de Firebase por la eliminación inmediata (backend 039).
- **LEG-E1:** `/eliminar-cuenta/` (versión 1.2) describe «Eliminar en 7 días» y «Eliminar ahora», el borrado confirmado en cada servicio, el borrado de la cuenta en Firebase Authentication y la baja solo del perfil de técnico.
- **LEG-E2:** el aviso de la app (`/privacidad/`, sigue en 1.2) agrega la frase de temas de Firebase Cloud Messaging (TEM-04), la eliminación inmediata verificada por servicio y que Knock guarda cifrado el UID de Firebase para borrar esa cuenta, y lo borra con los demás datos.
- **CA-E01:** Dadas las dos páginas, cuando se leen, entonces contienen esas frases y sus versiones coinciden con `data-version`.

## Nota de enmienda (2026-12-02, comprobación de integridad y trazabilidad)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-02 (comprobación de integridad y trazabilidad)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** la versión publicada de la app pasa a encender App Check con Play Integrity (spec 050) y el aviso de privacidad decía «Hoy no está activa». Además, `sdd_lint --trace 004` informa criterios de publicación y de pantalla sin una prueba que los nombre.
- **INT-01:** el aviso de la app (`/privacidad/`) dice que la versión publicada para Android activa la comprobación (puede no estar activa en la versión instalada), que pide a Google la prueba con Firebase App Check y Play Integrity y la envía a los servidores de Knock, que hoy los servidores no la exigen y solo cuentan cuántas peticiones traen una prueba válida, que si no se consigue la petición se envía igual y que los servidores no la guardan. Google figura como proveedor de la comprobación.
- **INT-02 · Versión:** el aviso **sigue en 1.2** y cambia su fecha al 2026-12-02: el tratamiento, el proveedor y la finalidad ya estaban descritos como posibles; cambia que pasa a estar activo. La versión está atada a la configuración de Identidad y a la app; subirla a 1.3 exigiría cambiar y publicar las tres.
- **No cambia:** las condiciones de la spec 050 para encender el interruptor (D-02: recorrido de CA-09 y aviso publicado), el servidor (backend 065, solo observa) ni el resto del aviso.
- **CA-E08:** Dado el aviso de la app, cuando se lee, entonces contiene las frases de INT-01, no dice que la comprobación esté inactiva y su versión es 1.2.
- **Trazabilidad:** los criterios CA-01, CA-02, CA-04 y CA-06 no cambian; solo se declara cómo se verifica cada uno. La marca «(comando)» significa que se comprueba fuera de la traza, con la evidencia en un PR: mientras no exista, el criterio sigue sin cumplirse.

| Caso | Verificación |
|---|---|
| CA-01 | Verificación (comando): corrida de publicación de Railway tras una fusión a `main`, con su enlace en el PR. Evidencia: pendiente. |
| CA-02 | Verificación (comando): `curl -sI http://knock.tdevs.com.mx/` debe responder una redirección a HTTPS, con la salida en el PR. Evidencia: pendiente. |
| CA-04 | Verificación manual (comando): abrir la página principal en los seis tamaños del criterio y anotar en el PR que no hace scroll. |
| CA-06 | Verificación (comando): `python -m unittest discover -s landing/tests -v`, que corre en `ci-pr`. |
| CA-E08 | Verificación (comando): `python -m unittest discover -s landing/tests -v` (`test_el_aviso_declara_curp_chat_asistente_foto_y_comprobacion_de_integridad`). |

## Nota de enmienda (2026-12-02, retención y eliminación)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-02 (retención y eliminación)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** el backend con la eliminación inmediata, el borrado en Firebase y la baja del perfil de técnico ya está desplegado; los índices de plazo existen en la base (consulta de solo lectura de José) y varias frases publicadas dejaron de ser ciertas o prometían algo que no existe.
- **RET-01:** `/eliminar-cuenta/` pasa a la versión 1.3. Se retira la sección «Plazos que dependen de una actualización» y su contenido comprobado pasa a «Qué se borra» y «Qué se conserva» como vigente.
- **RET-02:** se declara que lo borrado del almacenamiento puede recuperarse 7 días (incluida la copia temporal de la INE y la selfie), que las fotos de evidencia de un reporte se borran al eliminar la cuenta de quien las subió, que el registro de la cuenta eliminada no tiene plazo y que hoy no hay copias de seguridad automáticas (sustituye la frase de «un máximo de 30 días»). Las copias que pide el ADR-002 siguen pendientes; el ADR no cambia.
- **RET-03:** el aviso de la app **sigue en 1.2**: declara los plazos de mensajes (180 días), reportes (730 días), registro de uso del asistente (180 días) y huella de verificación (365 días) como vigentes y quita los enlaces a la sección retirada. Los registros técnicos siguen en 30 días (aplicado en Application Insights el 2026-12-02).
- **CA-E09:** Dadas las dos páginas, cuando se leen, entonces contienen las frases de RET-02 y RET-03, no enlazan ni mencionan plazos pendientes, `/eliminar-cuenta/` es la versión 1.3 y el aviso la 1.2.

| Caso | Verificación |
|---|---|
| CA-E09 | Verificación (comando): `python -m unittest discover -s landing/tests -v` (`test_CA_E09_la_retencion_y_la_eliminacion_describen_el_servicio_de_hoy`). |

## Aprobación
- [x] Revisor 1 — nombre: José Julián Hernández Hernández fecha: 2026-11-11
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-12-01 (página de términos) — nombre: Julián Hernández fecha: 2026-12-01
- [x] Enmienda 2026-12-01 (Google Analytics 4) — nombre: Julián Hernández fecha: 2026-12-01
- [x] Enmienda 2026-12-01 (landing de producción) — nombre: Julián Hernández fecha: 2026-12-01
- [x] Enmienda 2026-12-02 (textos de eliminación y Firebase) — nombre: Julián Hernández fecha: 2026-12-02
- [x] Enmienda 2026-12-02 (comprobación de integridad y trazabilidad) — nombre: Julián Hernández fecha: 2026-12-02
- [x] Enmienda 2026-12-02 (retención y eliminación) — nombre: Julián Hernández fecha: 2026-12-02
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
