# landing/ — sitio estático de Knock

> Spec vigente: [`specs/004-landing-page-estructura-y-publicacion/spec.md`](../specs/004-landing-page-estructura-y-publicacion/spec.md) (KNOCK-218, Aprobada). La estructura base viene de TT-WEB-01 (KNOCK-148, ahora en `specs/_legacy/`). El texto legal de `/privacidad/` y `/eliminar-cuenta/` está **vigente** desde el 5 de noviembre de 2026 (aviso de privacidad en la versión 1.1 desde el 29 de noviembre; eliminación de cuenta en la 1.0), con la revisión legal pendiente (ver «Textos legales»).

HTML y CSS sin build y sin más JavaScript que tres archivos propios: el tema (`js/tema.js`, ver «Tema») y los dos de la medición (`js/config.js` y `js/analitica.js`, ver «Google Analytics 4»), servidos por nginx sin root (`nginxinc/nginx-unprivileged`, fijada por versión y digest) en el puerto 8080. Railway construye la imagen con el `Dockerfile` de esta carpeta. El `Dockerfile` aplica con `apk upgrade` los parches de Alpine que la imagen base aún no trae (lista en su comentario); al subir el digest base, revisa con Trivy si esa línea sigue haciendo falta.

## Rutas
| Ruta | Archivo | Nota |
|---|---|---|
| `/` | `index.html` | Inicio, bloque de Google Play y pie con la versión |
| `/privacidad/` | `privacidad/index.html` | Aviso de privacidad **vigente** (`data-estado="vigente"`, versión 1.1, indexable) |
| `/eliminar-cuenta/` | `eliminar-cuenta/index.html` | Eliminación de cuenta y datos **vigente** (`data-estado="vigente"`, versión 1.0, indexable); sin formularios |
| `/terminos/` | `terminos/index.html` | Términos y condiciones **vigentes** (`data-estado="vigente"`, versión 1.0, la que registra Identidad; aprobados por José el 1 de diciembre de 2026) |
| `/privacidad/sitio/` | `privacidad/sitio/index.html` | Aviso de privacidad del sitio web **vigente**, versión propia 1.0 (aprobado el 1 de diciembre de 2026; no cambia el aviso de la app) |
| `/js/tema.js`, `/js/config.js`, `/js/analitica.js` | `js/` | Único JavaScript del sitio: tema claro, oscuro o del sistema; ID de medición (lo genera el `Dockerfile`) y consentimiento y eventos de GA4 |
| cualquier otra | `404.html` | 404 propio (también para carpetas sin `index.html`) |
| `/robots.txt`, `/sitemap.xml` | `robots.txt`, `sitemap.xml` | Rastreo (ver «Posicionamiento»); tipos de contenido fijados en `nginx.conf` |
| `/favicon.ico`, `/favicon.svg`, `/apple-touch-icon.png`, `/icon-192.png`, `/icon-512.png` | raíz de `landing/` | Iconos hechos con el ícono real de la app y el logotipo de la página |
| `/img/og-knock.png` | `img/og-knock.png` | Imagen de vista previa (1200×630) para Open Graph y Twitter Card; la página no la carga |

## Correr en local
```bash
python -m unittest discover -s landing/tests -v      # desde la raíz del repositorio, sin red
docker build -t knock-landing landing
docker run -d --rm -p 8080:8080 --name kl knock-landing
curl -sI http://localhost:8080/            # cabeceras de seguridad
docker exec kl id -u                       # 101 (sin root)
docker stop kl
```
Si el puerto 8080 de tu máquina está ocupado, publica otro: `-p 18080:8080` y usa `http://localhost:18080/`.

Validar el HTML con el Nu HTML Checker fijado por digest (en Git Bash, antepón `MSYS_NO_PATHCONV=1`). La imagen trae el validador como `/vnu.jar`, no como `/vnu-runtime-image/bin/vnu`:
```bash
docker run --rm ghcr.io/validator/validator@sha256:8f21030474e68e06905cfa801b37376e99c0e37867c653c5b6cd7e2dcaf3f503 java -jar /vnu.jar --version
docker run --rm -v "$PWD/landing":/w ghcr.io/validator/validator@sha256:8f21030474e68e06905cfa801b37376e99c0e37867c653c5b6cd7e2dcaf3f503 java -jar /vnu.jar --skip-non-html /w
```

## Cabeceras de seguridad (spec 004, R-03)
Las fija `nginx.conf` con `add_header ... always` en el bloque `server`; la prueba `test_TC_TT_WEB_01_04_cabeceras` exige exactamente este conjunto.

| Cabecera | Valor | Para qué |
|---|---|---|
| `Content-Security-Policy` | `default-src 'none'; script-src 'self' https://www.googletagmanager.com; style-src 'self'; font-src 'self'; img-src 'self' https://*.google-analytics.com https://*.analytics.google.com https://*.googletagmanager.com; connect-src https://*.google-analytics.com https://*.analytics.google.com https://*.googletagmanager.com; base-uri 'none'; form-action 'none'; frame-ancestors 'none'; upgrade-insecure-requests` | Recursos del mismo origen; scripts solo propios y `gtag.js` (que solo se pide tras aceptar la medición, GA-02); sin `unsafe-inline`; nadie puede enmarcar la página |
| `X-Frame-Options` | `DENY` | Equivalente de `frame-ancestors` para navegadores viejos |
| `X-Content-Type-Options` | `nosniff` | Evita que el navegador adivine el tipo de archivo |
| `Referrer-Policy` | `no-referrer` | No envía la URL de origen a otros sitios |
| `Strict-Transport-Security` | `max-age=31536000` | HSTS: el navegador pide HTTPS durante un año. Railway termina el HTTPS y redirige HTTP a HTTPS en su dominio; nginx solo ve HTTP en el 8080 y por eso declara también la cabecera |
| `Cross-Origin-Opener-Policy` / `Cross-Origin-Resource-Policy` | `same-origin` | Aislamiento entre sitios |
| `Permissions-Policy` | cámara, micrófono, geolocalización, pagos, USB y `browsing-topics` desactivados | Menos superficie |

## Reglas que rompen la CSP si se ignoran
- Nada de código en línea: `<script>` solo con `src` y solo los tres de `js/` (`comprobar_scripts` en las pruebas lo exige; los bloques `application/ld+json` de `/` son datos y no se ejecutan), sin `style=""`, `<style>`, atributos `on*`, formularios ni recursos de otro origen. Los únicos orígenes externos permitidos son los de Google de GA-02, y solo los usa `js/analitica.js` después de que la persona acepta.
- No declares `add_header` dentro de un `location` de `nginx.conf`: nginx deja de heredar las cabeceras del `server`. La caché usa `expires`.
- Los colores salen solo de los tokens `--color-*` de `css/landing.css`, con los pares permitidos de TT-MOB-02. La prueba TC-06 rechaza otro par.

## Diseño de la página principal (KNOCK-258)
`/` ocupa una sola pantalla sin scroll (spec 004, R-06) y se anima solo con CSS (R-07):
- El logo es el oficial de la maqueta (`knock-icono.svg` y `knock-letras.svg`), incrustado como SVG. Las fotos con personas reales son 22 WebP propios en `img/` (`h6-*` casi cuadradas y `h7-*` a `h9-*` horizontales, por escena: llegada, plomería, electricidad, mecánica, manos, teléfono, herramientas y familia; cada uno de 24 KB como máximo y en conjunto 215 KB como máximo); el Dockerfile copia `img/`. Solo 4 llevan `alt` descriptivo y el resto `alt=""` (decorativas). El moodboard (`.moodboard`, hijo directo de `body` tras el pie) es un panel: en escritorio (≥52rem) `position:absolute` de `top:0` a `bottom:0` en la mitad derecha (50 % del ancho) y el encabezado, el texto con el lema y el pie quedan a la izquierda (`padding-right: calc(50% + 1.5rem)`); en celular es la última fila de la rejilla, a todo lo ancho y con el alto que sobra, y solo muestra 9 fotos (el foco y 8 más; el resto lleva la clase `solo-escritorio`). Es un contenedor `container-type: size` con `overflow:hidden`; cada foto (`.recorte`) y adorno (`.adorno`) se coloca con variables `--w`, `--f`, `--x`, `--y` y `--r` en unidades `--u = (1cqw + 1cqh) / 2`, así escala con el panel sin deformarse y ocupa más si es alto o angosto. Los centros llegan un poco más allá de los bordes (las fotos de la orilla se ven parciales) y debajo hay una capa de respaldo (dos de las mismas fotos como `background-image` del panel, veladas con `--color-tarjeta`) que tapa cualquier hueco. `.impresion` pone borde de papel, `.rasgado-a` y `.rasgado-b` un borde irregular con `clip-path` y `.cinta` una cinta adhesiva; los adornos son SVG incrustados con `aria-hidden`. Con menos de 36rem de alto el panel se oculta (el pie y el texto no le dejan sitio) y antes se van las etiquetas. La leyenda va en HTML. El tope de peso de la página (HTML, CSS, fuentes e imágenes) es de 300 KB (`test_TC_TT_WEB_01_09_peso`).
- El selector de tema son tres botones (Sistema, Claro y Oscuro) con rol `radio` dentro de un `radiogroup`, de 44×44 px cada uno; los maneja `js/tema.js` (ver «Tema»). Nace con `hidden` y solo se muestra con JavaScript; sin JavaScript rige `prefers-color-scheme`.
- Redes sociales (R-09): el pie lleva cuatro íconos (SVG propios y sencillos, no los logos oficiales, de 48×44 px cada uno y con `aria-label`): Instagram `https://www.instagram.com/knock.mx/`, TikTok `https://www.tiktok.com/@knockmx`, X `https://x.com/knock_mx` y Facebook `https://www.facebook.com/share/1C3PA8XoUb/`, sin parámetros de seguimiento. Cuando haya más redes se agregan igual, una por una y con su URL oficial; `test_landing.py` y `check_links.py` solo permiten las URL externas de esa lista. La medición con Google Analytics 4 es opcional y solo con consentimiento (ver «Google Analytics 4»).
- Todo el diseño cuelga de `body.inicio`; el aviso de privacidad, eliminar cuenta y el 404 no cambian.
- Si la pantalla es baja, primero se oculta lo decorativo y después las etiquetas; el contenido y los enlaces no se recortan.
- `prefers-reduced-motion: reduce` apaga todas las animaciones y transiciones.
- Para comprobar CA-04 sin scroll: abre `/` en 1920×1080, 1366×768, 390×844, 360×640, 320×568 y 844×390 y verifica que `documentElement.scrollHeight` no pase de `clientHeight`.

## Tema (spec 004, PRO-01)
- Tres opciones: **Sistema** (predeterminada), **Claro** y **Oscuro**, en todas las páginas (`index.html`, `privacidad/`, `privacidad/sitio/`, `terminos/`, `eliminar-cuenta/` y `404.html`). El selector es un `div role="radiogroup"` con tres `button role="radio"` y `aria-checked`; Tab entra en la opción marcada y las flechas (más Inicio y Fin) cambian y mueven el foco.
- `/js/tema.js` va en el `<head>` **antes** de la hoja de estilos, sin `defer`, `async` ni código en línea. Lee `localStorage["knock-tema"]` (`claro` u `oscuro`), pone `data-tema` en `<html>` antes del primer pintado y guarda la elección; con Sistema borra la clave y quita `data-tema`. Tolera `localStorage` bloqueado. Reacciona a `prefers-color-scheme` y a cambios hechos en otra pestaña.
- CSS: `:root` trae el tema claro; `@media (prefers-color-scheme: dark)` aplica los tokens oscuros a `:root:not([data-tema="claro"])` (no pisa una elección Claro); `:root[data-tema="claro"]` y `:root[data-tema="oscuro"]` fijan cada tema con los mismos tokens y pares de contraste. No hay enlaces `:target`.
- `/privacidad/sitio/` dice que el sitio guarda la preferencia de tema (PRO-06); la versión del aviso no cambia.

## Posicionamiento (spec 004, PRO-02)
- Dominio canónico: `https://knock.tdevs.com.mx/`. Cada página pública lleva `<link rel="canonical">` con su URL absoluta, `og:url`, título y descripción propios, `robots` en `index, follow, max-image-preview:large`, Open Graph y Twitter Card `summary_large_image`. Solo `404.html` lleva `noindex`. El dominio de Railway sigue sirviendo las páginas (PRO-04) y declara como canónica la URL oficial.
- `/robots.txt` (`User-agent: *`, `Allow: /` y la línea `Sitemap`) y `/sitemap.xml` (las cinco páginas con `lastmod` `2026-12-02`; al cambiar una página, actualiza su fecha). `nginx.conf` les fija el tipo de contenido con `types` y `default_type` dentro de su `location`, sin `add_header` (si no, nginx dejaría de heredar las cabeceras de seguridad). No hay `X-Robots-Tag`.
- Datos estructurados (`application/ld+json` en `index.html`): `Organization` (nombre, URL, logotipo, `soporte@tdevs.com.mx` y las cuatro redes del pie en `sameAs`), `WebSite` (`inLanguage: es-MX`) y `SoftwareApplication` (Android, precio 0 MXN y la ficha de Google Play). Sin calificaciones ni reseñas: solo datos reales.
- Texto visible de `/`: la descripción dice que Knock conecta con plomeros, electricistas y mecánicos de confianza en México. `/` sigue ocupando una pantalla (R-06).
- Peso: el tope de 300 KB mide lo que carga `/` (HTML, CSS, JavaScript, fuentes y las 22 fotos). Los iconos y `img/og-knock.png` no cuentan y cada uno pesa 100 KB como máximo.
- Iconos y vista previa (hechos con Pillow una sola vez; no entran al CI): `icon-192.png` es el ícono de la app (`app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`); `favicon.ico` (16, 32 y 48 px) y `apple-touch-icon.png` (180 px, sobre el fondo crema de la app) salen de ese ícono; `favicon.svg` es el SVG `marca-icono` de la página; `icon-512.png` dibuja ese mismo SVG sobre el fondo del ícono de la app; `img/og-knock.png` (1200×630) pone el logotipo de la página y el lema «Tu técnico de confianza, a tu puerta» (Nunito Bold de `app/assets/fonts/nunito/`) sobre `--color-fondo`.

| Archivo | Bytes |
|---|---|
| `favicon.ico` | 4 483 |
| `favicon.svg` | 1 479 |
| `apple-touch-icon.png` | 9 353 |
| `icon-192.png` | 10 669 |
| `icon-512.png` | 22 144 |
| `img/og-knock.png` | 14 860 |

- Verificación con el sitio publicado (CA-E05): `curl -sI https://knock.tdevs.com.mx/robots.txt` (y `/sitemap.xml`, `/favicon.ico`, `/img/og-knock.png`) responde 200 con su tipo de contenido, las cabeceras de seguridad y sin `X-Robots-Tag`.

## Google Play: variante «beta»
Hoy `index.html` usa `data-play="beta"`: dos enlaces con el ícono de Play, «Únete en Android» (`https://play.google.com/store/apps/details?id=app.knock.mobile`) y «Únete desde la web» (`https://play.google.com/apps/testing/app.knock.mobile`). La prueba `test_TC_TT_WEB_01_02_enlaces` exige esas dos URL exactas, en ese orden, y `check_links.py` las permite. Al salir de la beta se pasa a «disponible» como se explica abajo.

## Google Play: de «próximamente» a «disponible»
Al nacer, `index.html` tiene la variante «próximamente». Cuando la ficha de Play sea pública, cambia en un PR esa línea por la variante «disponible» y sube la versión del pie:
```html
<!-- Antes -->
<p class="play" data-play="proximamente">Próximamente en Google Play</p>
<!-- Después -->
<p class="play" data-play="disponible"><a class="play-boton" href="https://play.google.com/store/apps/details?id=app.knock.mobile&amp;referrer=utm_source%3Dlanding%26utm_medium%3Dweb%26utm_campaign%3Dlanding">Descargar en Google Play</a></p>
```
Solo una variante puede estar presente. No uses `target="_blank"` (si algún día hace falta, con `rel="noopener noreferrer"`). La prueba `test_TC_TT_WEB_01_02_enlaces` exige la URL exacta.

## Términos y aviso del sitio web: cómo pasan a vigente
`/terminos/` (TER-01..03) y `/privacidad/sitio/` (GA-06) se publican con el texto de los borradores de José pasado a HTML con la estructura de `/privacidad/`, sin cambiar su sentido. Mientras José no los apruebe (y no haya revisión legal) están así: `data-estado="pendiente-de-aprobacion"`, `<meta name="robots" content="noindex">`, un comentario HTML al inicio, el recuadro `aviso-borrador` y la fecha como marcador `[fecha de publicación]` / `[fecha]`. Las pruebas de `test_terminos_y_ga4.py` dejan pasar ese estado (el CI sigue en verde) pero exigen que se vea como borrador; `test_CA_E02_publicable_como_vigente` queda **omitida** (aparece como `skipped`) hasta que pasen a `vigente`.

Para activar cada página, en un PR (el aviso de privacidad de la app, versión 1.1, no se toca):
1. Cambiar `data-estado="pendiente-de-aprobacion"` por `data-estado="vigente"` en la etiqueta `<html>`.
2. Borrar el comentario HTML del inicio, el `<meta name="robots" content="noindex">` y el párrafo `aviso-borrador`.
3. Cambiar el marcador de fecha por `Versión 1.0 · Vigentes desde: <time datetime="AAAA-MM-DD">…</time>` (términos) o `Versión 1.0 · Última actualización: <time datetime="AAAA-MM-DD">…</time>` (aviso del sitio), y quitar la frase «(Pendiente de revisión legal.)» del apartado 12 de los términos y de la transferencia internacional del aviso del sitio cuando la revisión legal esté hecha.
4. Correr las pruebas: `test_CA_E02_solo_se_publica_como_vigente_...` y `test_CA_E02_publicable_como_vigente` fallan si queda cualquier marcador.

La app abre `/terminos/` (spec 028) y el consentimiento de términos sigue siendo la versión 1.0 de Identidad; si el texto cambia de versión, se sube `data-version` y la versión en Identidad y la app a la vez. `/privacidad/sitio/` debe estar vigente **antes** de poner el ID de medición.

## Google Analytics 4 (spec 004, enmienda GA-01..GA-06)
- **Un solo script propio:** `js/analitica.js` (más `js/config.js`, que solo define `window.KNOCK_GA_ID`). Sin código en línea. Se carga con `defer` desde todas las páginas.
- **ID por construcción (GA-04):** el servicio de Railway define la variable `GA_MEASUREMENT_ID` (formato `G-XXXXXXXX`); el `Dockerfile` la recibe como `ARG GA_MEASUREMENT_ID` y genera `/js/config.js`. Vacía o con otro formato, escribe `window.KNOCK_GA_ID = "";` y el sitio no muestra aviso ni pide nada a Google. El ID nunca se escribe en el repositorio (`js/config.js` versionado trae el valor vacío y una prueba busca IDs). Local: `docker build --build-arg GA_MEASUREMENT_ID=G-XXXXXXXX -t knock-landing landing` con un ID de prueba.
- **Consentimiento (GA-03):** `consent default` con `analytics_storage`, `ad_storage`, `ad_user_data` y `ad_personalization` en `denied`. El aviso (Aceptar y Rechazar, dos `<button>` con la misma clase y el mismo peso, accesibles por teclado) se muestra al entrar sin elección; `gtag.js` se pide solo después de aceptar. La elección se guarda en `localStorage` (`knock-medicion`). El enlace «Preferencias de medición» del pie (oculto si no hay ID) reabre el aviso: rechazar apaga `ga-disable-<ID>`, vuelve a denegar el consentimiento y borra las cookies `_ga*`.
- **Eventos (GA-05):** `page_view` (con `page_location` sin consulta ni fragmento), `descarga_play` (`boton`: `tienda` o `beta_web`), `clic_red_social` (`red`), `ver_privacidad`, `ver_terminos` y `ver_eliminar_cuenta` (clic en esos enlaces). `allow_google_signals: false` y `allow_ad_personalization_signals: false`; sin User-ID ni datos personales. Si la landing agrega registro o contacto, cada uno trae su evento en su propia enmienda.
- **Para encenderlo:** (1) los textos vigentes (sección anterior), (2) crear la propiedad GA4 y poner **retención de datos de eventos y de usuarios en 2 meses** en la consola (Administrar → Recopilación y modificación de datos → Retención de datos; es lo que dice el aviso), (3) definir `GA_MEASUREMENT_ID` en las variables del servicio de Railway y volver a desplegar. Para apagarlo, vaciar la variable y volver a desplegar.
- **GA4 directo, sin Google Tag Manager (PRO-03):** un contenedor de Tag Manager obligaría a cargar su script, un fragmento en línea y un `iframe` de respaldo que debilitan la CSP, cargaría etiquetas antes del consentimiento y duplicaría eventos. Una prueba (`test_CA_004_E07_...`) verifica que `landing/` no tiene ninguno de ellos y que `analitica.js` carga `gtag.js` y manda cada evento en un solo lugar.
- **Dónde sale el ID:** el `G-…` es el «ID de medición» de la corriente web de GA4 (Administrar → Flujos de datos → Web) y entra por `GA_MEASUREMENT_ID` en Railway.
- **Corriente web de GA4:** apagar la **medición mejorada** (clics salientes, desplazamiento, búsqueda interna, descargas de archivos, video y cambios de historial), porque los eventos acordados ya se miden a mano y se duplicarían; retención de eventos y de usuarios en **2 meses**.
- **Search Console (PRO-07, sin código):** crear la propiedad de **dominio** `tdevs.com.mx` (o la de prefijo de URL `https://knock.tdevs.com.mx/`), verificarla con el registro DNS TXT que da Google (en Hostinger, en la zona DNS de `tdevs.com.mx`) y enviar `https://knock.tdevs.com.mx/sitemap.xml`.
- **Pruebas:** `test_terminos_y_ga4.py` (CA-E01..E04 sin navegador; `arnes_analitica.js` corre el script contra un navegador simulado si `node` está instalado y si no, se omite). Las pruebas con navegador real (peticiones y cookies de CA-E01/E02 y el DAST) se corren con la URL publicada.

## Fuentes
`fonts/nunito-400-latin.woff2` y `fonts/nunito-700-latin.woff2` son subconjuntos de `app/assets/fonts/nunito/Nunito-Regular.ttf` y `Nunito-Bold.ttf` (TT-MOB-02). `fonts/OFL.txt` es copia sin cambios de `app/assets/fonts/nunito/OFL.txt` (OFL 1.1, sin Reserved Font Name). Se generaron una vez con fontTools 4.68.0 y brotli 1.2.1 en un entorno virtual fuera del repositorio; no entran al contenedor ni al CI:
```bash
pyftsubset app/assets/fonts/nunito/Nunito-Regular.ttf --unicodes="U+0020-007E,U+00A0-00FF,U+2013-2014,U+2018-2019,U+201C-201D,U+2026" --flavor=woff2 --output-file=landing/fonts/nunito-400-latin.woff2
pyftsubset app/assets/fonts/nunito/Nunito-Bold.ttf --unicodes="U+0020-007E,U+00A0-00FF,U+2013-2014,U+2018-2019,U+201C-201D,U+2026" --flavor=woff2 --output-file=landing/fonts/nunito-700-latin.woff2
```
| Archivo | Bytes | SHA-256 |
|---|---|---|
| `nunito-400-latin.woff2` | 13 200 | `117502c8a30d28bec3fdebf04a6375e2cc6f1f43410bbaba55a5ac5af355dc2c` |
| `nunito-700-latin.woff2` | 13 144 | `af6534af220df798e5d1bef74283cfc989d5d516de268e61cd550ed1665f1710` |

## Textos legales: vigentes
- `/privacidad/` (versión `1.1`, 29 de noviembre de 2026) y `/eliminar-cuenta/` (versión `1.0`, 5 de noviembre de 2026) están en `data-estado="vigente"`, sin aviso de borrador y sin `noindex`.
- La versión del aviso de privacidad es la misma en `data-version`, en `versionDelAvisoBiometrico` (app) y en `Consentimientos:AvisoPrivacidad`, `Consentimientos:Opcionales` y `Verificacion:AvisoVersion` (backend). Se despliega primero el backend, enseguida este sitio y después la app: una app con la versión anterior no puede iniciar una verificación (422 `consent_required`).
- La versión 1.1 describe CURP, chat, asistente de IA, sugerencia de oficio con foto y la comprobación de integridad (inactiva) según el código; las funciones que pueden estar apagadas se anuncian así y hay que revisar su frase al encenderlas. Ya se puede dar la URL de `/privacidad/` a Google Play cuando el sitio esté publicado y la revisión legal esté hecha.
- Solo afirman lo que dicen las specs aprobadas: celular cifrado con huella para buscarlo (backend 009 R-07 y 015), consentimientos de aviso y términos con versión, fecha y dispositivo (015 R-04), sesiones (015), perfil (017), ubicación como permiso opcional con código postal como alternativa (frontend 012), fotos con moderación, enlaces de 5 minutos y sin metadatos de ubicación (013), región West US de Azure (backend 003 R-09), notificaciones (012) y el aviso del sitio web (medición opcional con consentimiento).
- Los demás datos salen del diseño del proyecto (`docs/descripcion-del-proyecto.md`, `docs/DECISION_TECNICA.md`, HU-006 y HU-055) y de valores típicos de un proyecto escolar mexicano (plazo de respuesta de 20 días hábiles, registros de 30 días, edad mínima de 18 años). El responsable y su contacto son los que dio José el 5 de noviembre de 2026: José Julián Hernández Hernández, Alonso de Borja 92, colonia Aviación, C.P. 42506, Actopan, Hidalgo, y `soporte@tdevs.com.mx`. El correo va como texto: un `mailto:` contaría como enlace externo en las pruebas.
- Pendiente fuera de este cambio: confirmar el domicilio, que una persona con criterio legal revise los textos, y que la aplicación cumpla lo que prometen (eliminar con «ELIMINAR» o código SMS en 7 días, descarga de datos y fotos de verificación destruidas a los 7 días). Si cambia algo, se sube `data-version`, la versión visible y el `<time>` en el mismo PR.
- `test_legal_y_enlaces.py` exige el estado vigente: sin marcadores `POR CONFIRMAR`, sin aviso de borrador, sin `noindex`, la versión de cada página, el responsable y el único correo de contacto.

## Versión de la landing (spec 004, R-05)
La versión vive en el pie de `index.html` como `landing-vX.Y.Z` (hoy `landing-v1.0.0`, valor inicial). La regla de puntos y la etiqueta de Git `landing-vX.Y.Z` las rige la spec 011 y `docs/VERSIONAMIENTO.md`; aquí no se define otra regla.

## CI (spec 004, R-04 y CA-03)
El job `landing` de `.github/workflows/ci-pr.yml` corre en cada PR: pruebas de `landing/tests`, `python landing/tests/check_links.py landing` (falla con un enlace roto, un ancla inexistente o un enlace externo fuera de la lista permitida: Google Play y redes sociales; las URL del dominio canónico se revisan como rutas locales) y Gitleaks sobre `landing/` (CLI fijada por versión y suma de verificación). Local: `python landing/tests/check_links.py landing`.

## Railway (lo configura el líder)
- Servicio en el proyecto del líder conectado a `knock-frontend` con la app de GitHub de Railway limitada a ese repositorio y de solo lectura; sin tokens, deploy keys ni secretos.
- Root Directory `landing`, builder Dockerfile, rutas vigiladas `landing/**`. `railway.json` lleva esa configuración, la ruta de salud `/` y una réplica; Railway no aplica el Root Directory al archivo de configuración, así que puede hacer falta indicarlo como `/landing/railway.json`.
- Dominio `*.up.railway.app` con puerto destino 8080, límite de memoria bajo (p. ej. 128 MB), ninguna variable de entorno salvo `GA_MEASUREMENT_ID` (opcional, la de la medición; no es un secreto), «Wait for CI» y el límite de uso de la cuenta.
- Pasos manuales de José (no los hace ningún agente ni el repositorio): 1) en Railway, con su cuenta personal, crear un proyecto y un servicio desde el repositorio `Tensei-Devs/knock-frontend` (app de GitHub de Railway limitada a ese repositorio, solo lectura); 2) Root Directory `landing`, builder Dockerfile; 3) Settings → Networking → generar el dominio `*.up.railway.app` con puerto destino 8080; 4) rama de despliegue (ver abajo) y activar «Wait for CI»; 5) límite de memoria bajo y límite de uso de la cuenta; 6) sin variables de entorno ni tokens; 7) con la URL publicada, comprobar CA-01 (fusionar un cambio y ver que se despliega) y CA-02 (`curl -sSI http://<dominio>/` devuelve 301 o 308 con `Location: https://...`) y anotar la fila en `docs/VERSIONES_DESPLEGADAS.md`; 8) pegar `https://<dominio>/privacidad/` en Play Console solo cuando el texto esté vigente.
- Rama: `develop` de forma temporal (excepción a la constitución §9, en `Memoria.md`); pasa a `main` en la primera promoción.
- Con la URL publicada se corren TC-04, 06, 07, 08 y 09 de la spec y se anota la fila en `docs/VERSIONES_DESPLEGADAS.md`.

## Plan B
La imagen es portátil: corre igual en cualquier hosting de contenedores. También sirven los mismos archivos en un hosting estático que permita cabeceras propias (p. ej. Azure Static Web Apps con `staticwebapp.config.json`; confirmar). GitHub Pages solo como último recurso, porque no permite cabeceras. Cambiar de URL obliga a actualizarla en Play Console y en la app.

## Revisión jurídica
Los términos (1.0), el aviso del sitio web (1.0) y el aviso de la app los aprobó José el 1 de diciembre de 2026 para la entrega académica, sin revisión jurídica profesional. Antes de una explotación comercial conviene hacerla. Esa limitación no exime de las obligaciones legales aplicables.
