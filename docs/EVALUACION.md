# Evaluación de la app, el panel y la landing: respuestas verificadas

Fecha: 2026-12-02 (noche). La rama `main` está en `071c1d80` (#293) y de ella salió la versión **1.3.0** publicada en la pista interna de Google Play (etiqueta `app-v1.3.0-n1`). `sprint-05` (`f4a346e1`, #296) añade el rediseño del panel (#295), los textos legales y de la app actualizados (#296) y correcciones del recorrido real (#294), todavía sin publicar. Las cifras de pruebas y trazabilidad se midieron sobre `7093a8cd` (#287). Cubre la parte móvil de la rúbrica y la sección 3 (suite en dispositivo físico). La parte de backend corresponde al repositorio `knock-backend`.

Estados: **Cumple**, **Parcial**, **No cumple** y **No verificado**. «No verificado» marca lo que no se puede comprobar con el código y las corridas de este repositorio. Lo que todavía no se comprueba va marcado como `[PENDIENTE main: …]`.

Corrida citada: `ci-pr` `46923147027` (push de `sprint-05` en `7093a8cd`, en verde).

## Índice para auditar (M01–M26)

Punto de entrada de las auditorías de la app, el panel y la landing. Los números siguen el orden de las preguntas del cuestionario del profesor (M26 es la suite en dispositivo físico); las preguntas de backend (B01–B34) están en la hoja de evaluación de `knock-backend` (`docs/EVALUACION.md`, anclas `#b01` a `#b34`). Esta tabla solo dice **dónde está la evidencia**: hay que abrir el código, correr la prueba y, cuando se pueda, comprobarlo en el teléfono. Las respuestas con su estado están en las secciones de abajo.

Cifras que cambian (pruebas declaradas, agentes, skills, permisos, operaciones del contrato): `python scripts/audit_inventory.py` imprime cada una con el commit y la fecha de la medición. No copies un número sin esos dos datos.

| ID | Pregunta | Spec | Código | Pruebas | Cómo comprobar |
|---|---|---|---|---|---|
| <a id="m01"></a>M01 | % de seguridad DevSecOps | 007, 009 | `.github/workflows/ci-pr.yml`<br>`security/exceptions.yaml` | `scripts/ci` | Contar la tabla «Seguridad» de abajo |
| <a id="m02"></a>M02 | OWASP Top 10 / Mobile Top 10 | 009 | `app/lib/core/sesion/almacen_seguro.dart`<br>`app/android/app/src/main/AndroidManifest.xml` | `app/test/seguridad` | `cd app && flutter test test/seguridad` |
| <a id="m03"></a>M03 | Vulnerabilidades críticas | 007 | `.github/workflows/ci-pr.yml`<br>`sonar-project.properties` | (análisis de CI) | `gh run list --workflow ci-pr --branch main` y el trabajo de dependencias |
| <a id="m04"></a>M04 | Nivel bancario o fintech | 048, 049, 050 | `app/lib/core/config/seguridad_movil.dart`<br>`app/lib/core/red/fijacion_tls.dart`<br>`app/lib/core/config/app_check.dart` | `app/test/core/red/fijacion_tls_test.dart`<br>`app/test/arquitectura/seguridad_movil_aislada_test.dart` | Interruptores en `app/lib/core/config/` |
| <a id="m05"></a>M05 | Herramientas DevSecOps en CI | 007 | `.github/workflows/ci-pr.yml`<br>`.github/workflows/_governance.yml` | (el propio CI) | `gh run view <id>` de la última corrida de main |
| <a id="m06"></a>M06 | Herramientas DevSecOps en CD | 007, 011 | `.github/workflows/publish-android.yml`<br>`scripts/ci/version.py` | (el propio flujo) | `gh run list --workflow publish-android` |
| <a id="m07"></a>M07 | Endpoints consumidos | 006, 026 | `app/lib/features/*/data/`<br>`app/lib/core/sesion/`<br>`app/packages/knock_api/` | `app/test/api/cliente_generado_test.dart` | `python scripts/audit_inventory.py`; contrato en `contracts/` |
| <a id="m08"></a>M08 | Agentes de IA | 013 | `.agents/agents/`<br>`.opencode/agents/` | — | `python scripts/audit_inventory.py` |
| <a id="m09"></a>M09 | Skills | 013 | `.agents/skills/`<br>`.opencode/skills/` | — | `python scripts/audit_inventory.py` |
| <a id="m10"></a>M10 | Memoria del proyecto | 005 | `Memoria.md` | — | Abrir `Memoria.md` |
| <a id="m11"></a>M11 | Pruebas unitarias | 008 | `app/test/`<br>`panel/src/`<br>`landing/` | `app/test/` | `cd app && flutter test`; conteo con `python scripts/audit_inventory.py` |
| <a id="m12"></a>M12 | Pruebas de seguridad | 008, 009 | `app/test/seguridad/` | `app/test/seguridad/` | `cd app && flutter test test/seguridad` |
| <a id="m13"></a>M13 | Pruebas de integración | 008 | `app/test/integracion_api/`<br>`app/integration_test/` | `app/test/integracion_api/flujo_api_servidor_falso_test.dart` | `cd app && flutter test test/integracion_api` |
| <a id="m14"></a>M14 | Pantallas con endpoints sin pruebas | 008 | `app/lib/features/maqueta/*_real.dart` | `app/test/features/maqueta/` | Cruzar cada `*_real.dart` con su prueba |
| <a id="m15"></a>M15 | Otras pruebas | 008 | `app/test/calidad/`<br>`app/test/arquitectura/`<br>`app/test/l10n/`<br>`app/test/android/` | las mismas carpetas | `cd app && flutter test test/calidad test/arquitectura` |
| <a id="m16"></a>M16 | MCP | 013 | `.mcp.json`<br>`docs/mcp.md` | — | Abrir `.mcp.json` |
| <a id="m17"></a>M17 | Imágenes inapropiadas | 032 del backend; 045 | `app/lib/core/errores/`<br>`app/lib/features/maqueta/permiso_fotos_real.dart` | `app/test/core/errores/moderacion_al_guardar_test.dart`<br>`app/test/features/maqueta/permiso_fotos_real_test.dart` | Decide el backend: knock-backend, hoja de evaluación, B-moderación |
| <a id="m18"></a>M18 | Texto inapropiado | 031 del backend; 045 | `app/lib/core/errores/mensajes_failure.dart` | `app/test/core/errores/moderacion_al_guardar_test.dart` | Guardar un servicio con texto indebido: mensaje de rechazo |
| <a id="m19"></a>M19 | Eliminar la cuenta | 029 | `app/lib/features/maqueta/eliminar_real.dart`<br>`landing/` | `app/test/features/maqueta/eliminar_real_test.dart`<br>`app/test/features/maqueta/cierre_de_cuenta_test.dart` | Recorrido real, pasos de eliminación |
| <a id="m20"></a>M20 | Permisos de la app | 012, 009 | `app/android/app/src/main/AndroidManifest.xml`<br>`app/lib/core/permisos/gestor_permisos.dart` | `app/test/android/manifiesto_aviso_test.dart`<br>`app/test/core/permisos/permisos_test.dart` | Ajustes del teléfono > Knock > Permisos |
| <a id="m21"></a>M21 | Persistencia de sesión | 026 | `app/lib/core/sesion/almacen_seguro.dart`<br>`app/lib/core/sesion/sesion.dart` | `app/test/core/sesion/sesion_segura_test.dart` | Cerrar y abrir la app con sesión |
| <a id="m22"></a>M22 | Machine learning | 051 | `app/lib/core/config/sugerencia_oficio.dart` | `app/test/seguridad/sugerencia_oficio_privacidad_test.dart` | Pedir un servicio con foto (`SUGERENCIA_OFICIO=true`) |
| <a id="m23"></a>M23 | IA generativa | 042 | `app/lib/features/asistente/`<br>`app/lib/core/config/asistente_ia.dart` | `app/test/features/asistente/` | Abrir el asistente (`ASISTENTE_IA=true`) |
| <a id="m24"></a>M24 | Logout con endpoint | 026 | `app/lib/core/sesion/sesion.dart`<br>`app/lib/features/cuenta/data/perfil_repository_api.dart` | `app/test/core/sesion/sesion_test.dart` | Cerrar sesión: `POST /api/v1/auth/logout` |
| <a id="m25"></a>M25 | Notificaciones push | 012, 024, 034 | `app/lib/core/notificaciones/`<br>`app/lib/core/config/notificaciones_push.dart` | `app/test/core/notificaciones/` | Ver «Comprobación en el teléfono» abajo (`NOTIFICACIONES_PUSH=true`) |
| <a id="m26"></a>M26 | Suite en dispositivo físico | 008 | `app/integration_test/recorrido_real_test.dart` | `app/integration_test/` | Ver «Comprobación en el teléfono» abajo |

### Funciones añadidas el 3-dic

| Función | Código | Pruebas |
|---|---|---|
| Fotos de trabajos: el cliente las ve, autoriza o revoca; perfil y Explorar | `app/lib/features/maqueta/permiso_fotos_real.dart` (`PermisoFotosReal`), `perfil_publico_real.dart`, `explorar_real.dart`, `foto_de_trabajo.dart` | `app/test/features/maqueta/permiso_fotos_real_test.dart`, `explorar_real_test.dart` |
| Chat por WebSocket (necesario con dos réplicas de mensajería) | `app/lib/features/mensajes/data/canal_mensajes_signalr.dart` | `app/test/features/mensajes/` |
| Aviso de visita bloqueada (HU-038 CA3) | `app/lib/core/notificaciones/evento_aviso.dart`, `texto_aviso.dart` | `app/test/core/notificaciones/catalogo_avisos_test.dart` |
| Ubicación aproximada en el mapa | `app/lib/features/maqueta/mapa_google.dart` | `app/test/features/maqueta/ubicacion_en_mapa_test.dart` |

### Comprobación en el teléfono

Con un teléfono conectado (`flutter devices`), desde `app/`, la compilación de la tienda se reproduce con los interruptores de `.github/workflows/publish-android.yml`:

```bash
flutter run --release -d <id> --dart-define=KNOCK_API_URL=<url de la API> --dart-define=SUBIDA_DE_FOTOS=true --dart-define=ASISTENTE_IA=true --dart-define=SUGERENCIA_OFICIO=true --dart-define=BLOQUEO_EN_CHAT=true --dart-define=ENVIO_DE_VERIFICACION=true --dart-define=EXPORTACION_DE_DATOS=true --dart-define=NOTIFICACIONES_PUSH=true
```

La suite automática en el dispositivo está en `app/integration_test/`; el recorrido contra el backend real (`recorrido_real_test.dart`) usa cuentas de prueba y su configuración no se versiona. Recursos relacionados: Firebase (autenticación, Cloud Messaging, App Check) y Google Maps; las llaves llegan al compilar y no están en el repositorio.

Limitaciones vigentes: sin CDN (la suscripción de estudiante lo prohíbe; `docs/` de knock-backend, ADR-007); fijación de certificado y detección de teléfono modificado apagadas por omisión; App Check en observación. Excepciones: `security/exceptions.yaml`.

## Publicado y pendiente

La publicación de `main` compila con `SUBIDA_DE_FOTOS`, `ASISTENTE_IA`, `SUGERENCIA_OFICIO`, `BLOQUEO_EN_CHAT`, `ENVIO_DE_VERIFICACION`, `EXPORTACION_DE_DATOS` y `NOTIFICACIONES_PUSH` encendidos. Que un interruptor esté encendido en la app no implica que cada flujo se haya probado contra la nube.

| Qué | Estado |
|---|---|
| Panel: moderación de reportes, opiniones y apelaciones (#283) | En `main`. Acceso desplegado con SMS y TOTP y rol administrador comprobado; no cada acción contra el servidor |
| Rediseño visual del panel (#295) | En `sprint-05`; sin llegar a `main` ni desplegarse |
| Seguridad móvil: bloqueo local opcional con biometría o PIN, fijación de certificado y detección de teléfono modificado (#287) | En la versión de la pista interna; fijación y detección **apagadas por omisión**; sin recorrido en teléfono |
| Textos legales y de la app actualizados (#296) | En `sprint-05`; se publican después de validar App Check y activarlo |
| Recorrido de 28 pasos en teléfono | Corrida de la tarde del 2-dic: 15 correctos, 6 con fallo y 8 omitidos; eliminación de cuenta y dejar de ser técnico correctos. Causas corregidas: reparto de solicitudes (backend, desplegado), guion de prueba y sinónimos de búsqueda en dev; un fallo de la edición del perfil quedó sin causa determinada. `[PENDIENTE main: recorrido en teléfono]` |
| Paquete definitivo de la app | `[PENDIENTE main: AAB definitivo]`. Solicitud de producción en Google Play enviada: `[PENDIENTE main: producción en Google Play]` |

## 1. Móvil

### Seguridad

**Controles de seguridad móvil: 86 % (12 de 14) con código en la versión de la pista interna; 79 % (11 de 14) activos.** Es una lista interna, no una certificación. En la matriz común de 52 controles (backend y móvil) el resultado comprobado es 76 % (39.5 de 52).

| # | Control | ¿Presente? | Evidencia |
|---|---|---|---|
| 1 | SAST | Sí | Semgrep en `.github/workflows/ci-pr.yml` |
| 2 | Análisis de dependencias (SCA) | Sí | OSV-Scanner y dependency-review en `ci-pr.yml` |
| 3 | Búsqueda de secretos en CI | Sí | Gitleaks en `ci-pr.yml` |
| 4 | Tokens en almacén seguro | Sí | `app/lib/core/sesion/almacen_seguro.dart` |
| 5 | Solo HTTPS hacia la API | Sí | `app/lib/core/red/configuracion_api.dart` |
| 6 | Permisos mínimos | Sí | `app/android/app/src/main/AndroidManifest.xml` |
| 7 | `allowBackup=false` | Sí | Mismo manifiesto |
| 8 | Pruebas de seguridad en CI | Sí | `flutter test` incluye `app/test/seguridad/` |
| 9 | Umbral de cobertura | Sí | `scripts/check_coverage.py`, mínimo 50 % en la app |
| 10 | Secret scanning de GitHub | Sí | Activo, con push protection |
| 11 | Análisis del binario o DAST móvil | No | No hay un paso en los workflows |
| 12 | Ofuscación en la publicación | Sí | `publish-android.yml` compila con `--obfuscate` |
| 13 | Fijación de certificado | Parcial | `app/lib/core/red/fijacion_tls.dart`, publicada y apagada por omisión |
| 14 | Detección de teléfono modificado | Parcial | Publicada y apagada por omisión |

Los controles 13 y 14 cuentan como presentes en código (12 de 14) pero no protegen a nadie hasta encenderse.

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| ¿Nivel bancario? | No. Falta análisis del binario, prueba de penetración y encender los controles nuevos. La app publicada bloquea las capturas en pantallas sensibles; el bloqueo local es opcional, y la fijación y la detección están apagadas; App Check está registrado con Play Integrity sin «Aplicar» y el gateway ya registra «ausente» en observación. `[PENDIENTE main: App Check activo]` `[PENDIENTE main: CA-09 App Check]` | Tabla anterior | No cumple |
| ¿Vulnerabilidades críticas? | No conocemos ninguna. En la corrida citada Semgrep dio 0 hallazgos (140 reglas, 1665 archivos) y el trabajo de dependencias quedó en verde. SonarCloud, análisis de `main` (`071c1d80`, 2-dic; API pública): seguridad **A**, fiabilidad **A**, mantenibilidad **A**, cobertura 90.2 %, duplicación 1.1 % (no alcanza la meta de menos de 1 % por décimas), 0 hallazgos, hotspots 100 % revisados y Quality Gate superado. Esto no equivale a un pentest | Corrida citada; SonarCloud | Cumple |
| Excepciones de seguridad | Registradas con vencimiento y revisadas en CI. EXC-005 (dependencia del panel) vence el 17-dic | `security/exceptions.yaml`, `scripts/ci/check_exceptions.py` | Cumple |
| Herramientas en CI | Gitleaks, Semgrep, OSV-Scanner, dependency-review, formato, `flutter analyze`, pruebas con cobertura (83.7 % de líneas, mínimo 50 %), `integration_test` en emulador, contrato y clientes generados, SBOM CycloneDX, compilación, ZAP pasivo del panel y la landing, pruebas de la landing, lint, pruebas y compilación del panel y gobierno SDD | `.github/workflows/ci-pr.yml`, `_governance.yml` | Cumple |
| Herramientas en CD | Compila el AAB firmado y ofuscado, lo atesta, lo sube a la pista interna de Google Play y etiqueta la versión. Última publicación: 1.3.0 desde `071c1d80` | `.github/workflows/publish-android.yml` | Cumple |

### OWASP Mobile Top 10 (2024)

| Riesgo | Situación | Estado |
|---|---|---|
| M1 Credenciales | Gitleaks en CI; la URL de la API y la clave de Maps llegan por variables al compilar | Cumple |
| M2 Cadena de suministro | OSV-Scanner, dependency-review, `flutter pub get --enforce-lockfile` y acciones fijadas por SHA | Cumple |
| M3 Autenticación y autorización | Celular verificado con Firebase, sesión de la API con renovación y cierre; la autorización la decide el backend | Cumple |
| M4 Validación de entrada y salida | Errores tipados y validación de las respuestas contra el contrato; no se identificó una prueba transversal de inyección | Parcial |
| M5 Comunicación | Solo HTTPS; la fijación de certificado está publicada y apagada | Parcial |
| M6 Privacidad | Ubicación aproximada, familias de caché limitadas, consentimientos y avisos por consentimiento. La descarga de datos está en la app publicada, sin prueba con sesión | Parcial |
| M7 Protecciones del binario | Publicación ofuscada; la detección de teléfono modificado está publicada y apagada | Parcial |
| M8 Configuración | `allowBackup=false`; la revisión de la configuración no fue exhaustiva | Parcial |
| M9 Almacenamiento | Tokens en almacén seguro | Cumple |
| M10 Criptografía | No se identificó criptografía propia para el transporte o los tokens; la revisión no fue exhaustiva | No verificado |

ZAP pasivo en la corrida citada: landing, 45 URL, 0 fallos y 3 avisos; panel, 22 URL, 0 fallos y 5 avisos. No es una prueba de penetración. El OWASP Top 10 web no se evaluó por separado: **No verificado**.

### Endpoints que consume la app

El contrato que une los servicios en este repositorio tiene **170 operaciones**; el contrato público del backend en `sprint-05`, 153. No repetimos la medición de cuántas llama la app operación por operación (**sin medir** sobre `7093a8cd`). Una llamada en el código no acredita que funcione contra el backend desplegado. Las llamadas están en `app/lib/features/*/data/` y `app/lib/core/sesion/`. Estado: **Parcial**.

### Funciones de la app

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| Modo maqueta | `MODO_MAQUETA` está encendido y define la interfaz de la app. Desde la 1.3.0 (enmienda de modo real), la compilación de tienda **no ejecuta acciones simuladas**: con sesión usa la API. Falta un recorrido completo en teléfono que lo confirme | `app/lib/core/config/modo_maqueta.dart`, `specs/045` | Parcial |
| ¿Logout consumiendo el endpoint? | Sí, `POST auth/logout` | `app/lib/core/sesion/sesion.dart`, `perfil_repository_api.dart` | Cumple |
| Persistencia de sesión | Tokens en almacén seguro, renovación y cierre si la renovación se rechaza | `app/lib/core/sesion/`, `app/test/integracion_api/` | Cumple |
| Eliminar la cuenta | La app permite programar la eliminación, cancelarla o eliminar ahora (con verificación), y dejar de ser técnico; la landing tiene `/eliminar-cuenta/`. Con el backend desplegado y el cambio de Firebase aplicado, programar, cancelar y eliminar ahora, y dejar de ser técnico, funcionaron en teléfono el 2-dic | `app/lib/features/maqueta/eliminar_real.dart`, `landing/eliminar-cuenta/` | Cumple |
| Permisos de la app | `INTERNET`, `ACCESS_COARSE_LOCATION`, `POST_NOTIFICATIONS` y, desde #287, `USE_BIOMETRIC`. Sin tráfico en claro y con `allowBackup=false` | `AndroidManifest.xml` | Cumple |
| ¿Se mantiene viva al cerrar? | El manifiesto principal no declara ningún `<service>` | `AndroidManifest.xml` | Cumple |
| Moderación de imágenes | La app no modera: la decide el backend con Content Safety, habilitado en dev. No se ha probado en vivo el rechazo de una foto indebida | `app/lib/core/errores/failure.dart` | No verificado |
| Moderación de texto | La app maneja `content_rejected` y `moderation_unavailable`; la moderación del chat está en el backend desplegado. Sin prueba en vivo | `app/lib/core/errores/` | No verificado |
| Notificaciones push | `firebase_messaging`, encendido en la publicación, con temas por consentimiento y bandeja de avisos. Un aviso llegó al teléfono con una versión anterior; falta repetirlo con la final | `app/pubspec.yaml`, `app/lib/core/config/notificaciones_push.dart` | Parcial |
| Machine learning | Sugerencia del oficio a partir de una foto con Azure AI Vision; respondió en el teléfono el 1-dic. No hay modelo propio | `app/lib/core/config/sugerencia_oficio.dart` | Cumple |
| IA generativa | Asistente sobre Azure OpenAI con el rótulo «Generado por IA», respuestas reportables y uso del texto en los campos; respondió en el teléfono el 1-dic con la versión anterior | `app/lib/features/asistente/` | Cumple |
| Caché | Caché local con revalidación por `ETag` y familias de clave limitadas (spec 010) | `app/lib/core/cache/` | Cumple |
| Límite de peticiones | Lo aplica el backend; la app respeta `Retry-After` ante un 429 | `app/lib/core/red/espera_por_limite.dart` | Cumple |
| Paginación | Por cursor (`cursor`, `nextCursor`) | `app/lib/core/red/paginas_por_cursor.dart` | Cumple |
| Serialización JSON | Cliente Dart generado desde el contrato OpenAPI (usado, entre otros, en el canje de sesión y las cotizaciones) y lectura validada en los demás repositorios | `app/packages/knock_api/`, `app/lib/core/red/contrato_json.dart` | Cumple |
| Versionamiento | Por puntos: `scripts/ci/version.py` calcula la versión y el `versionCode`; la última etiqueta es `app-v1.3.0-n1` | `docs/VERSIONAMIENTO.md` | Cumple |

### Agentes, skills, MCP y memoria

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| Agentes de IA (desarrollo) | 6 definiciones en `.agents/agents/` y 10 en `.opencode/agents/` | Esas carpetas | Cumple |
| Skills | 10 en `.agents/skills/` y 16 en `.opencode/skills/` | Esas carpetas | Cumple |
| Memoria del proyecto | `Memoria.md`, con las decisiones, su porqué y qué evitar | `Memoria.md` | Cumple |
| MCP | `.mcp.json` declara solo Atlassian (Jira en lectura, OAuth por persona). GitHub se usa por línea de comandos | `.mcp.json`, `docs/mcp.md` | Cumple |

### Pruebas

La corrida citada ejecutó **2667 pruebas de la app, todas correctas**, con 83.7 % de cobertura de líneas. Las demás cifras de la app son declaraciones `test` y `testWidgets` contadas en el código, distintas de las ejecuciones.

| Tipo | Respuesta | Evidencia | Estado |
|---|---|---|---|
| Total ejecutado | 2667 correctas | Corrida citada | Cumple |
| Declaradas en `app/test` | 2160 | `app/test/` | Cumple |
| Seguridad | 26 declaraciones en `app/test/seguridad`, más pruebas de sesión y red en `app/test/core/` | `app/test/` | Parcial |
| Integración | 7 declaraciones contra un **servidor falso** y las de `integration_test`, que el CI ejecuta en un emulador (7 pasan y 2 se omiten: el recorrido real y la fluidez del mapa) | `app/test/integracion_api/`, `app/integration_test/` | Parcial |
| Panel (Angular) | 212 pruebas correctas; cobertura 91.3 % de líneas y 80.4 % de ramas; extremo a extremo de humo en verde | Corrida citada | Cumple |
| Landing | 62 pruebas ejecutadas, sin fallos (algunas omitidas) | Corrida citada | Cumple |

**Trazabilidad** (`python scripts/sdd_lint.py --trace` sobre `7093a8cd`): 926 criterios, 845 con prueba que los nombra, 4 verificados por comando y 77 sin prueba nominal. Entre estos hay 13 de la landing, cuyas pruebas la traza no lee, y los casos 049 CA-11 y 050 CA-09. `[PENDIENTE main: CA-09 App Check]`

### Flujos de pantalla y pruebas

Los flujos de la app tienen pruebas unitarias o de widget en `app/test`; **ningún flujo tiene una ejecución automatizada contra el backend real con la versión final**. El recorrido de 28 pasos corrió en teléfono el 2-dic con resultado parcial.

## 3. Suite en dispositivo físico

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| ¿Qué hay en la base? | `integration_test`: recorrido de la maqueta, pestañas, configuración, rendimiento del mapa, recorridos con datos de ejemplo o servidor falso y el recorrido real de 28 pasos | `app/integration_test/` | Cumple |
| ¿Corre en CI? | Sí, en un emulador Android: 7 pasan y 2 se omiten | Corrida citada | Cumple |
| ¿Corrida en teléfono físico con evidencia? | Sí, el 27-nov en un Huawei LMU-L29 con Android 12: 7 pasan, 1 omitida y 0 fallas, sobre una versión anterior. Sin repetir con la final. `[PENDIENTE main: integration_test en teléfono]` | Registro guardado en la documentación del equipo | Parcial |
| ¿Suite contra el backend real? | Sí, parcial. El 2-dic por la tarde corrió el recorrido de 28 pasos: 15 correctos, 6 con fallo y 8 omitidos (el 30-nov, de 18: 8, 4 y 6). Falta repetirlo tras las correcciones. `[PENDIENTE main: recorrido en teléfono]` | `app/integration_test/recorrido_real_test.dart` | Parcial |

## Decisiones, alcance, riesgos y pendientes

### Decisiones de arquitectura

- Inteligencia artificial con servicios de la nube: la sugerencia de oficio usa Azure AI Vision y el asistente usa Azure OpenAI. El requisito escrito (punto 19) permite usar las funciones de la nube elegida y pide crear las propias solo si la nube no las ofrece; por eso no entrenamos un modelo propio.
- Redis dentro del entorno de contenedores, sin TLS interno: no tiene ingreso externo, exige contraseña guardada en Key Vault y no persiste datos. El tráfico entre los servicios y Redis viaja sin cifrar dentro del entorno.
- Base de datos con acceso de red público filtrado: el plan gratuito no incluye red privada. Toda conexión exige credenciales y TLS, cada servicio tiene su propia cadena en Key Vault con permisos por secreto y el cortafuegos del clúster solo admite los servicios de Azure y las direcciones de administración.
- Firma de tokens con llave compartida (HS256): la llave vive en Key Vault y el panel usa una llave distinta de la de la aplicación. No usamos llaves asimétricas.

### Alcance de la evaluación

- Requisito escrito que no cumplimos: publicar las imágenes en la CDN de la nube (punto 15). La suscripción de estudiante y el costo cero no incluyen CDN; las imágenes se sirven desde el almacenamiento de Azure con caché larga.
- Controles de nuestra matriz que no encontramos en los requisitos escritos ni en las preguntas de evaluación: cortafuegos de aplicaciones web y prueba de penetración independiente. Siguen como no cumplidos en la matriz. Sí hacemos análisis estático, de dependencias, de secretos y de contenedores, un escaneo dinámico básico, límites de peticiones y validación de entradas, que no equivalen a una prueba de penetración.
- Textos legales: son parte del alcance académico, están publicados y no tienen revisión de un profesional del derecho.

### Riesgos residuales

- Un componente comprometido dentro del entorno de contenedores podría observar el tráfico a Redis.
- La base depende de las credenciales y de las reglas del cortafuegos: una credencial filtrada podría usarse desde una dirección permitida.
- Quien obtenga la llave compartida podría firmar tokens; la mitigación es su custodia y rotación.
- Si Redis se reinicia, una sesión cerrada puede seguir válida hasta 15 minutos.
- Sin cortafuegos de aplicaciones ni prueba de penetración puede haber fallos que los análisis automáticos no detecten.

### Pendientes de validación y cierre (temporales)

- Repetir en teléfono el recorrido de 28 pasos con el backend desplegado, y la suite de integración.
- Activar y validar App Check y los demás controles del teléfono.
- Publicar los textos legales y de la app actualizados, el rediseño del panel y el paquete definitivo de la aplicación.
- Reglas de protección obligatoria de las ramas.
- Copias de seguridad automáticas y restauración probada sobre un respaldo del entorno.
- Dos instancias por servicio, el paso de eliminación del despliegue como ejecución registrada y la tabla de versionamiento por escrito.
- Publicación en producción en Google Play (solicitud enviada).

## Avance del proyecto

| Dato | Cifra | Cómo se comprobó |
|---|---|---|
| PR fusionados desde el 10-nov | 251 (165 hacia `sprint-05`, 43 a `sprint-04`, 23 a `develop`, 10 a `release`, 9 a `main` y 1 a otra rama) | `gh pr list --state merged`, 2-dic (noche) |
| PR fusionados desde el inicio (4-nov) | 276 | Misma consulta |
| Specs | 67 archivos `spec.md`: 52 numeradas y 15 históricas en `_legacy` | `specs/` |
| Jira, Sprint 5 (proyecto completo) | 70 tarjetas, todas terminadas al 1-dic | Registro de planeación del equipo |
