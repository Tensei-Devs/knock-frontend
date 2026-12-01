# Evaluación de la app, el panel y la landing: respuestas verificadas

Fecha: 2026-12-01. Base: rama `sprint-05`, commit `9b916e28` (PR #249). La rama `main` está en `79aac66c` (29-nov) y `sprint-05` lleva 252 commits que `main` no tiene (`git rev-list --count origin/main..origin/sprint-05`). De `main` salió la última publicación en la pista interna de Google Play (29-nov, corrida `46299964109`, etiqueta `app-v1.2.1-n2`). Todo lo marcado como **pendiente de `main`** está en `sprint-05` y todavía no está publicado. Cubre la parte móvil de la rúbrica y la sección 3 (suite en dispositivo físico). La parte de backend corresponde al repositorio `knock-backend`.

Estados: **Cumple**, **Parcial**, **No cumple** y **No verificado**. «No verificado» marca lo que no se puede comprobar con el código y las corridas de este repositorio. **Pendiente** marca trabajo sin resultado que citar.

Corrida citada: `ci-pr` `46586345767` (sobre `9b916e28`, en verde, con el trabajo del panel y la landing incluido). Lo que no se pudo medir dice «sin medir».

## Pendiente de `main`

Desde el 30-nov, `publish-android.yml` de `sprint-05` compila con los interruptores `SUBIDA_DE_FOTOS`, `ASISTENTE_IA`, `SUGERENCIA_OFICIO`, `BLOQUEO_EN_CHAT`, `ENVIO_DE_VERIFICACION`, `EXPORTACION_DE_DATOS` y `NOTIFICACIONES_PUSH` en `true`. La publicación del 29-nov (`79aac66c`) solo define la URL de la API: todos esos interruptores van apagados en la app publicada. Que un interruptor esté encendido en la app no implica que el backend desplegado tenga la función encendida.

| Qué | Estado en `sprint-05` |
|---|---|
| Avisos push (`firebase_messaging`) | Integrado; la publicación de `sprint-05` lo enciende. El envío está apagado en el backend |
| Sugerencia de oficio con una foto | Integrada; la publicación de `sprint-05` la enciende. En el backend está apagada |
| Bloquear desde el chat | Integrado; la publicación de `sprint-05` lo enciende |
| Envío y subida de fotos de la verificación de identidad | Integrado; la publicación de `sprint-05` lo enciende |
| Asistente y descarga de datos | Integrados; la publicación de `sprint-05` los enciende |
| Bloqueo de capturas en pantallas sensibles | Integrado, encendido por omisión (`BLOQUEO_CAPTURAS`) |
| Respuesta a una reprogramación, aviso de privacidad 1.1, zona y colonia, actividad, trabajo, visita, avisos y cuenta | Integrado; sin recorrido contra el backend real |
| Chat, llamada, WhatsApp y «Cómo llegar» reales en la visita (PR #222) | Integrado; sin probar en teléfono contra dev |
| Subida de fotos en la publicación | Surte efecto al llegar a `main` |
| SBOM, atestación del AAB y correcciones de SonarCloud | Integrado; sin llegar a `main` |

## 1. Móvil

### Seguridad

**Controles de seguridad móvil: 79 % (11 de 14).** Es una lista interna, no una certificación. Fórmula: controles presentes / 14.

| # | Control | ¿Presente? | Evidencia |
|---|---|---|---|
| 1 | SAST | Sí | Semgrep en `.github/workflows/ci-pr.yml` |
| 2 | Análisis de dependencias (SCA) | Sí | OSV-Scanner y dependency-review en `ci-pr.yml` |
| 3 | Búsqueda de secretos en CI | Sí | Gitleaks en `ci-pr.yml` |
| 4 | Tokens en almacén seguro | Sí | `app/lib/core/sesion/almacen_seguro.dart` (`flutter_secure_storage`) |
| 5 | Solo HTTPS hacia la API | Sí | `app/lib/core/red/configuracion_api.dart` (`http` solo hacia la propia máquina o el emulador) |
| 6 | Permisos mínimos | Sí | `app/android/app/src/main/AndroidManifest.xml` |
| 7 | `allowBackup=false` | Sí | Mismo manifiesto |
| 8 | Pruebas de seguridad en CI | Sí | `flutter test` incluye `app/test/seguridad/` |
| 9 | Umbral de cobertura | Sí | `scripts/check_coverage.py`, mínimo 50 % en la app |
| 10 | Secret scanning de GitHub | Sí | Activo, con push protection (ajustes del repositorio, consultados el 30-nov) |
| 11 | Análisis del binario o DAST móvil | No | No hay un paso en los workflows |
| 12 | Ofuscación en la publicación | Sí | `publish-android.yml` compila con `--obfuscate`, también en `main` |
| 13 | Fijación de certificado | No | No se encontró en `app/lib` ni en `app/android` |
| 14 | Detección de root o manipulación | No | No se encontró en `app/lib` ni en `app/android` |

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| ¿Nivel bancario? | No. Faltan los controles 11, 13 y 14; tampoco hay bloqueo local con biometría o PIN, comprobación de app legítima en la app ni pentest. En `sprint-05` la app bloquea las capturas en pantallas sensibles (pendiente de `main`) | Tabla anterior; `app/lib/core/plataforma/` | No cumple |
| ¿Vulnerabilidades críticas? | En la corrida citada, OSV-Scanner no encontró problemas y Semgrep dio 0 hallazgos (140 reglas, 1561 archivos). SonarCloud, último análisis de `main` (`79aac66c`, 29-nov 19:17 UTC; consulta de lectura a la API pública el 1-dic): seguridad **D** (31 vulnerabilidades), fiabilidad A (0 errores), mantenibilidad A, cobertura 47.5 %, duplicación 1.2 % y puerta de calidad en rojo; las correcciones están en `sprint-05` y no se han analizado. No se analizó el binario | Corrida `46586345767`; SonarCloud, consulta del 30-nov | Parcial |
| Excepciones de seguridad | Registradas con vencimiento (EXC-001 a EXC-006) y revisadas en CI. EXC-005 (dependencia del panel) vence el 17-dic | `security/exceptions.yaml`, `scripts/ci/check_exceptions.py` | Cumple |
| Herramientas en CI | Gitleaks, Semgrep, OSV-Scanner, dependency-review, formato, `flutter analyze`, pruebas con cobertura (82.8 % de líneas, mínimo 50 %), `integration_test` en emulador, contrato y clientes generados, SBOM CycloneDX, compilación, ZAP pasivo del panel y la landing, pruebas de la landing, lint, pruebas y compilación del panel y gobierno SDD. No hay análisis de CodeQL (solo su acción para subir el informe de Semgrep) | `.github/workflows/ci-pr.yml`, `_governance.yml` | Cumple |
| Herramientas en CD | Compila el AAB firmado y ofuscado, lo sube a la pista interna de Google Play y etiqueta la versión. La última corrida exitosa es del 29-nov (`46299964109`, commit `79aac66c`): no incluye lo que está pendiente de `main` | `.github/workflows/publish-android.yml` | Parcial |

### OWASP Mobile Top 10 (2024)

| Riesgo | Situación | Estado |
|---|---|---|
| M1 Credenciales | Gitleaks en CI; la URL de la API y la clave de Maps llegan por variables al compilar | Cumple |
| M2 Cadena de suministro | OSV-Scanner, dependency-review, `flutter pub get --enforce-lockfile` y acciones fijadas por SHA | Cumple |
| M3 Autenticación y autorización | Celular verificado con Firebase, sesión de la API con renovación y cierre; la autorización la decide el backend | Cumple |
| M4 Validación de entrada y salida | Errores tipados y validación de las respuestas contra el contrato; no se identificó una prueba transversal de inyección | Parcial |
| M5 Comunicación | Solo HTTPS; sin fijación de certificado | Parcial |
| M6 Privacidad | Ubicación aproximada, familias de caché limitadas y consentimientos. La descarga de datos va apagada (`EXPORTACION_DE_DATOS`) | Parcial |
| M7 Protecciones del binario | Publicación ofuscada; sin detección de manipulación | Parcial |
| M8 Configuración | `allowBackup=false`; la revisión de la configuración no fue exhaustiva | Parcial |
| M9 Almacenamiento | Tokens en almacén seguro | Cumple |
| M10 Criptografía | No se identificó criptografía propia para el transporte o los tokens; la revisión no fue exhaustiva | No verificado |

ZAP pasivo en la corrida citada: landing, 33 URL, 0 fallos y 2 avisos; panel, 22 URL, 0 fallos y 5 avisos. El OWASP Top 10 web no se evaluó por separado: **No verificado**.

### Endpoints que consume la app

El contrato público del backend en `sprint-05` tiene **147 operaciones**. La última medición de cuántas llama la app es del 27-nov, sobre `73aadfa`: 110 de las 143 de entonces (18 de las restantes eran del panel o de administración). **No se repitió** después de las integraciones posteriores. Una llamada en el código no acredita que funcione contra el backend desplegado, y varias dependen de interruptores apagados por omisión. Estado: **Parcial**. Las llamadas están en `app/lib/features/*/data/` y `app/lib/core/sesion/`.

### Funciones de la app

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| Modo maqueta | `MODO_MAQUETA` está **encendido por omisión** y `publish-android.yml` no lo apaga, tampoco en `sprint-05`: las publicaciones usan la interfaz de la maqueta. Lo conectado usa la API; lo que no, datos de ejemplo. La publicación del 29-nov solo define la URL de la API; la de `sprint-05` enciende además siete interruptores de funciones (ver «Pendiente de `main`») | `app/lib/core/config/modo_maqueta.dart`, `publish-android.yml` | Parcial |
| ¿Logout consumiendo el endpoint? | Sí, `POST auth/logout` | `app/lib/core/sesion/sesion.dart`, `perfil_repository_api.dart` | Cumple |
| Persistencia de sesión | Tokens en almacén seguro, renovación y cierre si la renovación se rechaza | `app/lib/core/sesion/`, `app/test/integracion_api/` | Cumple |
| Eliminar la cuenta | La app consulta los pendientes, programa la eliminación y la cancela contra la API (spec 029); la landing tiene la página `/eliminar-cuenta/`. Sin prueba contra el backend desplegado; la versión publicada el 29-nov no se comprobó en un teléfono | `eliminacion_repository_api.dart`, `app/lib/features/maqueta/eliminar_real.dart`, `landing/eliminar-cuenta/` | Parcial |
| Permisos de la app | En el manifiesto principal de `sprint-05`: `INTERNET`, `ACCESS_COARSE_LOCATION` y `POST_NOTIFICATIONS` (el último, por los avisos push, pendiente de `main`). Sin tráfico en claro y con `allowBackup=false` | `AndroidManifest.xml` | Cumple |
| ¿Se mantiene viva al cerrar? | El manifiesto principal no declara ningún `<service>` | `AndroidManifest.xml` | Cumple |
| Moderación de imágenes | La app no modera. La decide el backend con Content Safety, habilitado en dev desde el 30-nov; no se ha probado en vivo desde la app | `app/lib/core/errores/failure.dart` | No verificado |
| Moderación de texto | La app maneja `content_rejected` y `moderation_unavailable` como errores tipados. La moderación del chat en el backend está pendiente de `main` | `app/lib/core/errores/` | No verificado |
| Notificaciones push | Integración con `firebase_messaging` en `sprint-05`, apagada por omisión; no hay prueba en un teléfono. La app tiene bandeja de avisos propia | `app/pubspec.yaml`, `app/lib/core/config/notificaciones_push.dart` | Parcial |
| Machine learning | Pantalla para sugerir el oficio con una foto (Azure AI Vision en el backend), apagada por omisión y pendiente de `main` | `app/lib/core/config/sugerencia_oficio.dart` | Parcial |
| IA generativa | Pantallas y llamadas del asistente, apagadas por omisión (`ASISTENTE_IA`; la publicación de `sprint-05` las enciende). El recurso de Azure OpenAI existe desde el 30-nov, sin encender en el backend | `app/lib/core/config/asistente_ia.dart`, `app/lib/features/asistente/` | Parcial |
| Caché | Caché local con revalidación por `ETag` y familias de clave limitadas (spec 010) | `app/lib/core/cache/` | Cumple |
| Límite de peticiones | Lo aplica el backend; la app respeta `Retry-After` ante un 429 | `app/lib/core/red/espera_por_limite.dart` | Cumple |
| Paginación | Por cursor (`cursor`, `nextCursor`) | `app/lib/core/red/paginas_por_cursor.dart` | Cumple |
| Serialización JSON | Cliente Dart generado desde el contrato OpenAPI (usado, entre otros, en el canje de sesión y las cotizaciones) y lectura validada en los demás repositorios | `app/packages/knock_api/`, `app/lib/core/red/contrato_json.dart` | Cumple |
| Versionamiento | Por puntos: `scripts/ci/version.py` calcula la versión y el `versionCode`; la última etiqueta es `app-v1.2.1-n2` | `docs/VERSIONAMIENTO.md` | Cumple |

### Agentes, skills, MCP y memoria

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| Agentes de IA (desarrollo) | 10 definiciones en `.opencode/agents/` y 6 en `.agents/agents/` | Esas carpetas | Cumple |
| Skills | 16 en `.opencode/skills/` y 10 en `.agents/skills/` | Esas carpetas | Cumple |
| Memoria del proyecto | `Memoria.md`, con las decisiones, su porqué y qué evitar | `Memoria.md` | Cumple |
| MCP | `.mcp.json` declara solo Atlassian (Jira en lectura, OAuth por persona). GitHub se usa por línea de comandos | `.mcp.json`, `docs/mcp.md` | Cumple |

### Pruebas

La corrida citada ejecutó **2418 pruebas de la app, todas correctas**, con 82.8 % de cobertura de líneas; no las separa por tipo. El mismo `flutter test` se corrió en local el 1-dic sobre `9b916e28` con el mismo resultado (2418 correctas). Las demás cifras de la app son declaraciones `test` y `testWidgets` contadas en el código, distintas de las ejecuciones.

| Tipo | Respuesta | Evidencia | Estado |
|---|---|---|---|
| Total ejecutado | 2418 correctas | Corrida `46586345767` | Cumple |
| Unitarias, de widget y demás de `app/test` | 1933 declaraciones en 262 archivos: `core` 326, `features` 1540 y el resto 67 (seguridad, servidor falso y las de la fila «Otras») | `app/test/` | Cumple |
| Seguridad | 26 declaraciones en 5 archivos, más pruebas de sesión y red en `app/test/core/` | `app/test/seguridad/` | Parcial |
| Integración | 7 declaraciones contra un **servidor falso** y 8 en `integration_test`, que el CI ejecuta en un emulador (7 pasan y 1 se omite). Ninguna contra el backend real | `app/test/integracion_api/`, `app/integration_test/`, `ci-pr.yml` | Parcial |
| Otras | Arquitectura 8, calidad 12, API y contrato 6, localización 4 y Android 4 | `app/test/` | Cumple |
| Panel (Angular) | 155 pruebas unitarias correctas en 20 archivos y 7 de extremo a extremo (humo); cobertura 89.7 % de líneas y 78.0 % de ramas (mínimos 60 % y 50 %) | Corrida `46586345767` | Cumple |
| Landing | 33 pruebas correctas | Corrida `46586345767` | Cumple |

### Flujos de pantalla y pruebas

Los flujos de la app tienen pruebas unitarias o de widget en `app/test`; **ningún flujo tiene una prueba automatizada contra el backend real** ni hay un recorrido con sesión contra dev. La matriz por flujo del 26-nov se retiró porque no se volvió a medir.

## 3. Suite en dispositivo físico

| Pregunta | Respuesta | Evidencia | Estado |
|---|---|---|---|
| ¿Qué hay en la base? | 8 pruebas en 6 archivos de `integration_test`: recorrido de la maqueta, pestañas, configuración, rendimiento del mapa (pensada para un Android físico en modo `profile`) y recorridos con datos de ejemplo y servidor falso | `app/integration_test/` | Cumple |
| ¿Corre en CI? | Sí, en un emulador Android: 7 pasan y 1 se omite | Corrida `46586345767` | Cumple |
| ¿Corrida en teléfono físico con evidencia? | Sí, el 27-nov en un Huawei LMU-L29 con Android 12: 7 pasan, 1 omitida y 0 fallas, sobre `d7ff6ba`, anterior a las integraciones posteriores. **Pendiente** repetirla sobre la versión final | Registro guardado en la documentación del equipo | Parcial |
| ¿Suite contra el backend real? | No | `app/integration_test/` | No cumple |

## Avance del proyecto

| Dato | Cifra | Cómo se comprobó |
|---|---|---|
| PR fusionados desde el 10-nov | 199 (130 hacia `sprint-05`, 43 a `sprint-04`, 16 a `develop`, 5 a `main`, 4 a `release` y 1 a otra rama) | `gh pr list --state merged`, 1-dic |
| PR fusionados desde el inicio (4-nov) | 224 | Misma consulta |
| Specs | 67 archivos `spec.md`: 52 numeradas y 15 históricas en `_legacy` | `specs/` |
| Jira, Sprint 5 (proyecto completo, no solo la app) | 70 tarjetas: 56 terminadas y 14 abiertas | Consulta de lectura, 1-dic |
| Jira, cerradas desde el 10-nov (proyecto completo) | 127 | Consulta de lectura, 1-dic |
| Operaciones de la API que usa la app | Matriz de 162 operaciones (158 del contrato de la app y 4 solo del backend); 109 son alcanzables desde una pantalla de la compilación publicada | `Matriz_endpoints_app` del equipo, 30-nov sobre `317f4c32`; **sin medir** sobre `9b916e28` |
