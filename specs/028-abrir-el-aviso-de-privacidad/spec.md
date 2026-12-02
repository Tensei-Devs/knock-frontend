# Spec 028 — Abrir el aviso de privacidad desde la entrada con celular

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Jira:** KNOCK-260 (parte del aviso de KNOCK-169) · **Capas:** Mobile · **Otra parte en:** landing (spec 004, ruta `/privacidad/`, ya publicada)
> **Relacionada con:** specs 004, 009 y 012 de este repositorio; KNOCK-169 (permisos del teléfono, que queda fuera).

## 1. Objetivo
En la pantalla «Entra con tu celular», la casilla dice «Acepto el aviso de privacidad» y el aviso tiene aspecto de enlace, pero al tocarlo no pasa nada. La persona no puede leer el aviso antes de aceptarlo, y la tienda de aplicaciones espera que la política de privacidad sea accesible desde dentro de la app. Esta spec hace que el aviso abra la página `/privacidad/` de la landing en el navegador del teléfono, sin cambiar el resto del flujo de entrada.

## 2. Alcance
**Dentro**
- Abrir la página de privacidad de la landing en el navegador externo al tocar el texto del aviso en la pantalla de entrada.
- Una única constante con la dirección del aviso, con valor por defecto (la página publicada) y sustituible al compilar.
- Aviso a la persona, sin cerrar la pantalla ni perder lo escrito, si el teléfono no puede abrir la página.
- Declarar en la app lo necesario para que Android permita abrir enlaces `https`.
- Una dependencia nueva de Flutter para abrir enlaces, evaluada y registrada en `Memoria.md`.

**Fuera**
- El texto legal del aviso y la página de la landing (spec 004).
- Los permisos del teléfono (ubicación, cámara, notificaciones) y sus avisos previos: siguen en KNOCK-169 y en la spec 012.
- Mostrar el aviso dentro de la app (vista web embebida o pantalla propia) y el enlace «Eliminar mi cuenta».
- Cambios de diseño, de rutas y de textos distintos de los que pide esta spec.

## 3. Requisitos
- **R-01:** Tocar el texto «aviso de privacidad» de la casilla abre en el navegador la dirección del aviso. Tocar el resto de la fila sigue marcando o desmarcando la casilla, y tocar el aviso **no** cambia el estado de la casilla.
- **R-02:** La dirección del aviso es `https://knock-frontend-production.up.railway.app/privacidad/` y vive en una sola constante. Puede sustituirse al compilar con una variable (`KNOCK_PRIVACY_URL`). Solo se aceptan direcciones `https`; cualquier otra se ignora y se usa la de por defecto.
- **R-03:** Si no se puede abrir la página (sin navegador, o el sistema rechaza la apertura), la pantalla muestra un mensaje breve que dice que no se pudo abrir el aviso y no cierra la pantalla, no borra el celular escrito ni cambia la casilla.
- **R-04:** El enlace se abre fuera de la app, en el navegador externo, y la app no envía datos de la persona en la dirección (sin celular, sin identificadores).
- **R-05:** El aviso tiene área táctil de al menos 48 dp, descripción semántica de enlace para lectores de pantalla y funciona con el texto al 200 %.
- **R-06:** El comportamiento es el mismo en español y en inglés; los textos nuevos están en los archivos ARB de ambos idiomas.
- **R-07:** El AndroidManifest declara la consulta de `https` para que Android 11 o posterior permita abrir enlaces. No se piden permisos nuevos al teléfono.
- **R-08:** Se agrega una sola dependencia (`url_launcher`) con licencia permitida y sin vulnerabilidades conocidas, y queda registrada con su motivo en `Memoria.md`.

## 4. Criterios de aceptación

- **CA-01:** Dada la pantalla de entrada, cuando toco el texto «aviso de privacidad», entonces se solicita abrir la dirección del aviso en el navegador externo. *Verificación: Prueba de widget con un abridor de enlaces falso.*
- **CA-02:** Dada la casilla sin marcar, cuando toco el aviso, entonces la casilla sigue sin marcar; y cuando toco otra parte de la fila, entonces se marca. *Verificación: Prueba de widget.*
- **CA-03:** Dada la constante por defecto, cuando se lee, entonces es la dirección `https` de la landing; y si se sustituye por una dirección que no es `https`, entonces se usa la de por defecto. *Verificación: Prueba unitaria.*
- **CA-04:** Dado que el sistema no puede abrir la página, cuando toco el aviso, entonces aparece un mensaje y la pantalla conserva el celular escrito y el estado de la casilla. *Verificación: Prueba de widget con un abridor que falla.*
- **CA-05:** Dada la dirección que se abre, cuando se inspecciona, entonces no contiene celular, token ni identificador de la persona. *Verificación: Prueba unitaria.*
- **CA-06:** Dado el aviso, cuando se mide su área táctil y su semántica, entonces mide al menos 48 dp y se anuncia como enlace. *Verificación: Prueba de widget (guía de accesibilidad y semántica).*
- **CA-07:** Dado el texto al 200 %, cuando se muestra la pantalla de entrada, entonces el aviso no se corta ni se desborda. *Verificación: Prueba de widget.*
- **CA-08:** Dados los idiomas español e inglés, cuando se muestra el mensaje de error, entonces aparece en el idioma activo. *Verificación: Prueba de widget.*
- **CA-09:** Dado el AndroidManifest, cuando se revisa, entonces declara la consulta de `https` y no agrega permisos nuevos. *Verificación: Prueba de archivo (comando).*
- **CA-10:** Dado el teléfono con la app instalada, cuando toco el aviso, entonces se abre la página de privacidad publicada. *Verificación: Humo manual en teléfono, con evidencia.*

## 5. Contrato consumido
No consume la API. Abre una página estática de la landing:

| Elemento | Valor |
|---|---|
| Ruta | `/privacidad/` de la landing (spec 004), publicada y disponible |
| Dirección por defecto | `https://knock-frontend-production.up.railway.app/privacidad/` |
| Cómo se abre | Navegador externo del teléfono, con la dirección tal cual, sin parámetros |

## 6. Modelo de datos local
No aplica: no se guarda nada en el teléfono.

## 7. Arquitectura
- La constante de la dirección y su validación (`https`) van en `core/config`, junto a las demás configuraciones de compilación.
- Un abridor de enlaces pequeño (`AbridorDeEnlaces`) en `core/` envuelve `url_launcher`, para poder sustituirlo por uno falso en las pruebas; el resto de la app no importa el paquete directamente.
- La pantalla de entrada (`features/entrada`) recibe el abridor por su proveedor de Riverpod y lo llama desde el texto del aviso, con un reconocedor de toques en el fragmento de texto.
- Sin rutas nuevas, sin cambios de estado de sesión y sin cambios en `contracts/` ni en `app/packages/knock_api`.

## 8. Amenazas y controles
| Amenaza | Control | Caso que lo prueba |
|---|---|---|
| Abrir una dirección distinta de la prevista (sustituida al compilar) | Solo `https`; cualquier otra se ignora y se usa la de por defecto | CA-03 |
| Fuga de datos de la persona en la dirección | La dirección no lleva celular, token ni identificadores | CA-05 |
| Pantalla que se queda bloqueada o pierde lo escrito si falla la apertura | Error breve, sin cerrar ni borrar | CA-04 |
| Aceptación involuntaria del aviso por tocar el enlace | Tocar el aviso no cambia la casilla | CA-02 |
| Dependencia vulnerable o con licencia no permitida | Evaluación previa, registro en `Memoria.md` y análisis de dependencias del CI | CA-09 y CI |
| Apertura dentro de la app con acceso a su almacenamiento | Se abre en el navegador externo, no en una vista embebida | CA-01, CA-10 |

## 9. Plan de pruebas
Las pruebas citan el caso como `CA-028-NN` en el nombre (para `python scripts/sdd_lint.py --trace 028`).

| Tipo | ¿Aplica? | Qué se prueba / herramienta |
|---|---|---|
| Unitarias | Sí | Validación de la dirección y su valor por defecto (CA-03), dirección sin datos de la persona (CA-05) |
| Widget / componente | Sí | Toque en el aviso, casilla, error de apertura, accesibilidad, texto al 200 % e idiomas (CA-01, CA-02, CA-04, CA-06 a CA-08) |
| Seguridad negativa | Sí | Direcciones no `https` y datos en la dirección (CA-03, CA-05) |
| Archivo / comando | Sí | AndroidManifest con la consulta `https` y sin permisos nuevos (CA-09) |
| Integración / extremo a extremo | No aplica | No hay flujo de red propio; se cubre con el humo manual de CA-10 |
| Contrato | No aplica | No consume la API |
| Humo manual | Sí | Teléfono con la app instalada desde la tienda (CA-10), con captura en el PR |
| Puertas de CI | Sí | `flutter analyze` sin advertencias, `dart format`, `flutter test`, `sdd_lint --trace 028`, mapa de arquitectura, análisis de dependencias y Semgrep |

## 10. Definición de terminado
- Los criterios de aceptación están cubiertos por pruebas en verde (CA-10 con evidencia manual).
- El CI está en verde, un par revisó el cambio y `Memoria.md` está al día, con la dependencia nueva registrada.
- No se tocaron `contracts/`, `app/packages/knock_api/` ni `.github/`.
- Sale en una versión nueva de la app (la 1.0.1 ya preparada).

## 11. Decisiones tomadas sin consulta
- **D-01:** Se abre en el navegador externo y no en una vista embebida: es lo más simple y no da a la página acceso a la app. Alternativa descartada: pantalla propia con el texto del aviso (obliga a duplicar el texto legal).
- **D-02:** La dirección por defecto es la de la landing publicada hoy; si cambia el dominio, basta sustituirla al compilar sin tocar el código.
- **D-03:** Solo el texto del aviso es tocable; el resto de la fila sigue marcando la casilla.

## 12. Riesgos y dudas abiertas
- La página de la landing debe seguir disponible; si cambia de dirección hay que publicar una versión nueva o compilar con la variable.
- Algunos teléfonos sin navegador instalado no podrán abrirla; por eso existe el mensaje de R-03.

## Nota de enmienda (2026-11-28, lista de permisos del manifiesto)

- **Estado de esta enmienda:** FIRMADA (2026-11-28) en la línea «Enmienda 2026-11-28 (permiso de huella)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Origen:** spec 048 (Aprobada), parte B (bloqueo local con `local_auth`).
- **Qué cambia:** R-07 y CA-09 dicen que esta spec no pide permisos nuevos; eso sigue siendo cierto para el cambio de esta spec. La prueba `CA_028_09` fija además la lista **completa** de permisos del manifiesto (`ACCESS_COARSE_LOCATION` e `INTERNET`). Con la spec 048 la lista pasa a incluir `android.permission.USE_BIOMETRIC`, un permiso normal que se concede al instalar y no genera diálogo.
- **Efecto:** la prueba se actualiza en la tarea de la spec 048 que agrega el permiso (sin ese cambio fallaría). No se agrega ningún otro permiso.
- **No cambia:** la consulta de `https`, el comportamiento del aviso ni el texto del aviso de privacidad.
- **CA-E01:** Dado el manifiesto con el bloqueo local de la spec 048, cuando se revisa, entonces la consulta de `https` sigue declarada y los permisos son exactamente `ACCESS_COARSE_LOCATION`, `INTERNET` y `USE_BIOMETRIC`. · Verificación: prueba de archivo (`CA_028_09` actualizada).

## Nota de enmienda (2026-11-29, permiso de avisos)

- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (permiso de avisos)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** CA-E01 (enmienda del 2026-11-28) fija **exactamente** tres permisos, pero la spec 012 (R-06) y la 024 requieren `android.permission.POST_NOTIFICATIONS` cuando llegue el adaptador real de avisos. Al implementarlo, `CA_028_09` fallaría.
- **CA-E02** (sustituye la lista de CA-E01): Dado `app/android/app/src/main/AndroidManifest.xml`, cuando se revisa, entonces la consulta de `https` sigue declarada y los permisos declarados son únicamente de esta lista: `ACCESS_COARSE_LOCATION`, `INTERNET`, `USE_BIOMETRIC` (lo agrega la spec 048, parte B) y `POST_NOTIFICATIONS` (lo agrega el adaptador real de la spec 012). · Verificación: prueba de archivo (`CA_028_09`), que se actualiza en la misma tarea que agregue cada permiso y fija en cada momento los ya agregados.
- **No cambia:** R-07, el comportamiento del aviso de privacidad ni la consulta de `https`. Cualquier otro permiso sigue necesitando su propia enmienda.

## Nota de enmienda (2026-12-01, términos publicados)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (términos publicados)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-01: la app abre los términos publicados en la landing (spec 004, enmienda del mismo día) en lugar del texto fijo de la maqueta, igual que ya hace con el aviso.
- **TER-A1:** la dirección de los términos es `https://knock-frontend-production.up.railway.app/terminos/` en una sola constante, sustituible al compilar con `KNOCK_TERMS_URL`, con las mismas reglas de R-02 a R-07 (solo `https`, navegador externo, mensaje si no abre, sin datos de la persona en la dirección).
- **TER-A2:** con API configurada, todo enlace a los términos (entrada y Configuración) abre esa dirección. La pantalla de términos con texto de la maqueta solo queda en la compilación sin servidor (desarrollo y pruebas).
- **TER-A3 · Versión 1.2 del aviso:** la app envía `versionAviso` `1.2` en la verificación de identidad (`versionDelAvisoBiometrico`) y se publica después del backend (backend 015, enmienda del 2026-12-01).
- **CA-E01:** Dada la compilación con API, cuando se toca «términos», entonces se abre la dirección de TER-A1 en el navegador externo y no se muestra texto de la maqueta.
- **CA-E02:** Dado que no se puede abrir el navegador, cuando se toca «términos», entonces aparece el mismo mensaje breve que en R-03 y la pantalla no se cierra.
- **No cambia:** el aviso de privacidad ni los permisos.

## Nota de enmienda (2026-12-01, dominio oficial)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (dominio oficial)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** José configuró el dominio oficial `https://knock.tdevs.com.mx/` (2026-12-02). R-02 y TER-A1 fijan la dirección del aviso y de los términos en el dominio de Railway.
- **DOM-A1 (precisa R-02 y TER-A1):** la dirección por omisión del aviso es `https://knock.tdevs.com.mx/privacidad/` y la de los términos `https://knock.tdevs.com.mx/terminos/`, cada una en su constante. `KNOCK_PRIVACY_URL` y `KNOCK_TERMS_URL` siguen pudiendo sustituirlas con las mismas reglas de validación.
- **DOM-A2:** el dominio de Railway sigue sirviendo esas páginas (spec 004, PRO-04), de modo que las versiones de la app ya publicadas siguen abriéndolas.
- **CA-E01:** Dadas las constantes de la app, cuando se leen, entonces el aviso y los términos apuntan al dominio oficial con `https`, y una variable de compilación válida las sustituye.
- **No cambia:** el comportamiento de apertura, los mensajes de error ni los permisos.

## Aprobación
- [x] Revisor 1 — nombre: José Julián Hernández Hernández fecha: 2026-11-11
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-28 (permiso de huella) — nombre: Julián Hernández fecha: 2026-11-28
- [x] Enmienda 2026-11-29 (permiso de avisos) — nombre: Julián Hernández fecha: 2026-11-29
- [x] Enmienda 2026-12-01 (términos publicados) — nombre: Julián Hernández fecha: 2026-12-01
- [x] Enmienda 2026-12-01 (dominio oficial) — nombre: Julián Hernández fecha: 2026-12-01
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
