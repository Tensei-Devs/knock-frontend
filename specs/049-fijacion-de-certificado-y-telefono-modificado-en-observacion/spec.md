# Spec 049 — Fijación de certificado y señales de teléfono o app modificados, solo en observación

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Claves de trabajo:** KNOCK-266 · **Sprint:** 5 · **Responsable:** por asignar
> **Otra parte en:** — (no cambia el servidor)
> **Fuentes (consultadas el 2026-11-28):** [autoridades certificadoras de Azure](https://learn.microsoft.com/en-us/azure/security/fundamentals/azure-certificate-authority-details) · [cambios del TLS administrado de Azure](https://learn.microsoft.com/en-us/azure/security/fundamentals/managed-tls-changes) · [`SecurityContext` de Dart](https://api.dart.dev/dart-io/SecurityContext/SecurityContext.html) · specs 009, 026, 028, 047, 048 y 050
> **Skills:** `flutter-clean-architecture`, `testing-strategy-frontend`, `security-core`

## 1. Objetivo
Aprender, **sin cortar la conexión ni bloquear a nadie**, dos cosas: si una futura fijación de certificado dejaría sin conexión a la app, y qué señales de teléfono o app modificados aparecen en los teléfonos de prueba.

### Riesgos que mandan en el diseño
- **La conexión puede romperse.** El certificado del servidor lo administra Azure y puede cambiar de certificado, de autoridad intermedia o de raíz sin que Knock lo decida. Azure está migrando raíces de su TLS administrado y su documentación advierte que la fijación estática se desaconseja por el riesgo operativo. Una app ya instalada con un juego de raíces viejo quedaría sin conexión **hasta que la persona actualice**, y no se podría corregir enviándole una orden por esa misma conexión.
- **El teléfono de pruebas usa microG** y puede tener un sistema o arranque no certificados. Es esperable que alguna señal salga positiva ahí. Bloquear por esas señales podría dejar sin app al teléfono con el que se demuestra el proyecto.

## 2. Historia y casos de prueba
**Historia:** Como equipo de Knock, queremos medir antes de exigir, para no dejar sin servicio a personas legítimas.

**Parte A — certificado**
- **CA-01:** Dado el interruptor `OBSERVAR_TLS` sin definir, entonces no hay comprobación, conexiones extra ni datos guardados. · Verificación: prueba unitaria.
- **CA-02:** Dado el interruptor encendido y una dirección `https` de la API, cuando arranca la app, entonces como máximo una vez cada 24 horas abre **una conexión aparte** al puerto de la API que solo confía en las raíces del juego, la cierra sin enviar datos y guarda `coincide`, `no_coincide` o `sin_dato`. · Verificación: prueba unitaria con un conector falso.
- **CA-03:** Dado un servidor de prueba cuya cadena no llega a ninguna raíz del juego, pero que el teléfono acepta, entonces el resultado es `no_coincide`; dado un fallo de red, de DNS, de tiempo (5 segundos) o un certificado que tampoco la comprobación normal acepta, es `sin_dato`. · Verificación: pruebas unitarias.
- **CA-04:** Dado cualquier resultado o excepción de la comprobación, entonces las peticiones, el canal en vivo y las imágenes se comportan igual que sin ella, y el arranque no la espera. · Verificación: prueba de seguridad del cliente.
- **CA-05:** Dado el código, cuando se revisa, entonces ningún camino usa el resultado para rechazar una conexión ni acepta certificados inválidos (spec 009, R-03). · Verificación: prueba de arquitectura.
- **CA-06:** Dado el juego de raíces, cuando se prueba, entonces cada certificado coincide con la huella registrada con su fuente, hay raíces de al menos dos autoridades distintas, ninguna es hoja ni intermedia y ninguna está vencida. · Verificación: prueba unitaria.

**Parte B — teléfono o app modificados**
- **CA-07:** Dado el interruptor `OBSERVAR_DISPOSITIVO` sin definir, entonces no se recoge nada. · Verificación: prueba unitaria.
- **CA-08:** Dado el interruptor encendido en Android, entonces calcula las señales `claves_de_prueba`, `binario_su`, `app_depurable`, `firma_distinta` e `instalador`; cada una vale `si`, `no` o `sin_dato` (`instalador` informa una categoría: tienda, otro o sin dato). · Verificación: pruebas unitarias con el canal simulado y recorrido en teléfono.
- **CA-09:** Dada cualquier combinación de señales o un fallo del canal, entonces ninguna función cambia, no se cierra la sesión y no se muestra un bloqueo ni una advertencia. · Verificación: prueba de widget.

**Comunes**
- **CA-10:** Dados los datos guardados y los registros, cuando se inspeccionan, entonces solo contienen resultados, fecha y versión de la app; ningún identificador del teléfono, certificado completo, lista de apps, ruta de archivos, dirección IP ni token. Nada se envía fuera del teléfono ni se agrega a ninguna petición: no hay encabezado, parámetro ni campo nuevo (las señales no llegan al servidor, ni a la puerta de entrada de App Check de la spec 050). · Verificación: prueba de seguridad del cliente.
- **CA-11:** Dada una compilación de diagnóstico (`DIAGNOSTICO_SEGURIDAD=true`), entonces una pantalla muestra los últimos resultados de esta spec y, si existe, el de la spec 050 (token de App Check obtenido o no) para anotarlos; sin ella no existe la ruta. La pantalla no marca la ventana como segura, para poder fotografiarla con datos de prueba, y no se publica. · Verificación: prueba de widget y de rutas.
- **CA-12:** Dada cualquier combinación de los interruptores de esta spec, de `BLOQUEO_CAPTURAS` (048) y de `APP_CHECK` (050), entonces la conexión de la comprobación de certificado no lleva `X-Firebase-AppCheck`, el bloqueo local no se activa ni la ventana cambia por sus resultados y las peticiones de la app son las mismas. · Verificación: prueba de seguridad del cliente.

## 3. Alcance / No-alcance
**Dentro:** Android; la dirección de la API de Knock; observación local en teléfonos de prueba.

**Fuera**
- **Exigir** la fijación o bloquear por señales. Requieren otra spec o una enmienda firmada.
- Fijar Firebase, mapas, imágenes u otros servicios de terceros.
- Enviar resultados a un servidor, paneles y alertas.
- Servicios o bibliotecas de terceros que envíen datos del teléfono a su proveedor.

## 4. Contrato API y eventos
No aplica. La comprobación no llama a ninguna ruta: solo establece y cierra la conexión TLS.

## 5. Modelo de datos local
`knock.observacion` en preferencias: último resultado de cada parte, fecha y versión de la app. No es sensible y no se usa para decidir nada. Esta spec es dueña de esa clave; la spec 050 solo agrega a ella un campo (`app_check`: `token_obtenido`, `sin_token` o `error`) cuando `APP_CHECK` y `DIAGNOSTICO_SEGURIDAD` están encendidos. Se borra al cerrar sesión.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso |
|---|---|---|
| La observación corta la conexión | Conexión aparte; el resultado no se usa para decidir | CA-04, CA-05 |
| Dar por bueno un certificado inválido | No se usa ninguna excepción de certificados | CA-05 |
| Juego de raíces mal armado | Huellas, fuente y dos autoridades | CA-06 |
| Un teléfono legítimo queda bloqueado | Las señales no cambian nada | CA-09 |
| Recoger datos del teléfono | Solo resultados y todo local | CA-10 |
| Creer que las señales protegen | Son heurísticas que una persona con control del teléfono puede evadir; se escribe como límite | — |

## 7. Pantallas, textos y accesibilidad
Solo la pantalla de diagnóstico, que no existe en la app publicada.

## 8. Pruebas, gates y límites
Unitarias, seguridad del cliente, arquitectura y recorrido en teléfono. Las pruebas usan certificados de prueba propios, nunca el servidor real. Puertas: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 049`, `codemap.py --check`.

## 9. Arquitectura y componentes
- **Certificado:** en `core/red/`, una comprobación con `SecureSocket` y un `SecurityContext` sin raíces del sistema, cargado con el juego de la app. Sin dependencia nueva. Se parte de que las conexiones de Dart no aplican la configuración de seguridad de red de Android, así que fijar solo ahí no bastaría; T-01 lo confirma.
- **Juego candidato**, tomado de la lista oficial de Azure y por confirmar en T-01: DigiCert Global Root G2 y G3, DigiCert TLS RSA 4096 y ECC P384 Root G5, Microsoft RSA y ECC Root Certificate Authority 2017, y Microsoft TLS RSA y ECC Root G2. **No** se fijan hojas ni intermedias. DigiCert Global Root CA no entra: la fuente indica que los certificados administrados migran fuera de ella.
- T-01 anota la cadena que el entorno entrega ese día y comprueba que el juego la cubre. Esa observación puntual no garantiza cadenas futuras.
- **Señales:** un método en el canal nativo de `MainActivity`, sin dependencia nueva. La firma esperada llega por `--dart-define=FIRMA_ESPERADA=<huella SHA-256 pública>` (una huella de certificado no es un secreto, pero tampoco se escribe en el repositorio); con la firma de aplicaciones de Google Play es la del certificado de Play, no la de la llave de subida. Sin ese valor, `firma_distinta` es `sin_dato`.
- **Canal propio `knock/integridad`** con un archivo Kotlin nuevo registrado en `MainActivity`, para no mezclarse con `knock/pantalla` (spec 048). Todas las señales se leen con `PackageManager` y `ApplicationInfo`, sin permisos nuevos: **esta spec no cambia el manifiesto ni los archivos de Gradle**; T-01 lo confirma.

### Condiciones mínimas para proponer exigir la fijación (no se implementan aquí)
1. Resultados `coincide` durante el periodo acordado, en varias redes y con al menos una renovación del certificado observada o una revisión fechada de los anuncios de Azure.
2. Interruptor de compilación apagado por omisión y reversión probada.
3. **Fecha de caducidad** dentro de la app: pasada esa fecha vuelve a la validación normal del sistema.
4. Cubrir el canal en vivo, o escribir que queda fuera.
5. Prueba negativa en teléfono y revisión de la lista oficial antes de cada publicación, con una persona responsable.

## 10. Dependencias con otras specs
- 009 (solo HTTPS y certificados válidos, que no cambia: la comprobación nunca acepta uno inválido) y 047 (canal en vivo, que queda fuera).
- 026: el transporte, la renovación de la sesión y el cierre de sesión no cambian; la comprobación de certificado no pasa por ellos.
- **048:** es dueña de `MainActivity` como `FlutterFragmentActivity`, del permiso `USE_BIOMETRIC` y del canal `knock/pantalla`; esta spec usa otro canal y no toca el manifiesto. Las señales de la parte B **no** activan el bloqueo local ni la ventana segura.
- **050:** el token de App Check lo mide el servidor; las señales de esta spec son locales y no se mandan. La señal `instalador` ayuda a explicar un token ausente en observación (una app fuera de Google Play puede no conseguirlo), sin enviarse.
- **012 y 028:** no se piden permisos ni se cambia el aviso de privacidad, porque nada sale del teléfono. Si algún día se enviaran resultados, hace falta otra spec, el aviso actualizado (spec 004, landing) y una enmienda de la 028.

| Interruptor al compilar | Valor por omisión | Dueño | Efecto |
|---|---|---|---|
| `OBSERVAR_TLS` | apagado | esta spec, parte A | una conexión aparte, como máximo cada 24 horas |
| `OBSERVAR_DISPOSITIVO` | apagado | esta spec, parte B | cinco señales locales en Android |
| `FIRMA_ESPERADA` | sin valor | esta spec, parte B | huella contra la que se compara la firma |
| `DIAGNOSTICO_SEGURIDAD` | apagado | esta spec | pantalla local de resultados; nunca en la publicada |

Registros del servidor: esta spec no agrega ninguno. Los campos `resultado` y la plantilla de ruta de la métrica `knock.appcheck.requests` son de la spec 065 del backend.

## 11. Definición de terminado
CA-01 a CA-12 con pruebas en verde, CI en verde, revisión de una persona, recorrido en un teléfono con microG y, si hay, en uno con servicios de Google, resultados anotados con fecha y `Memoria.md` al día. Esto **no** cuenta como fijación de certificado activa ni como detección que proteja.

## 12. Decisiones pendientes de quien aprueba
- **D-01:** ¿Se acepta que el entregable sea solo observación? *Propuesta: sí.* Si el profesor exige fijación activa, hace falta otra spec y aceptar por escrito el riesgo de conexión.
- **D-02:** ¿Se hacen las dos partes? *Propuesta: sí, en dos PR; primero la A.*
- **D-03:** ¿Se muestra alguna advertencia a la persona por señales positivas? *Propuesta: no mientras no se conozcan los falsos positivos.*
- **D-04:** ¿La compilación publicada lleva encendidos los interruptores? Sin envío al servidor, en un teléfono ajeno el equipo no vería nada. *Propuesta: apagados al publicar; encendidos solo en compilaciones de prueba.*
- **D-05:** ¿Quién puede compilar con `DIAGNOSTICO_SEGURIDAD`? *Propuesta: solo compilaciones de prueba del equipo, que no se publican en ninguna tienda.*

## 13. Decisiones tomadas sin consulta, riesgos y dudas
- **Conexión aparte** en vez de observar la conexión real: así un error de la comprobación no toca el servicio. Límite: puede no pasar por el mismo servidor que la petición real.
- **Sin dependencia de detección.** Alternativa: una biblioteca de terceros, que exige revisar licencia y qué datos envía.
- **Sin probar:** que la comprobación se comporte igual en todas las versiones de Android y en el teléfono con microG.
- **Estimación sin medir:** parte A, 3 a 4 horas; parte B, 3 a 4 horas; recorrido y anotación, 1 hora. Exigir la fijación no está estimado como parte de esta spec.

## Nota de enmienda (2026-11-29, decisiones pendientes)

- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (decisiones pendientes)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** la spec está Aprobada y §12 sigue con cinco preguntas sin registro de respuesta. Ninguna enmienda firmada las resuelve.
- **E-01:** D-01 (solo observación), D-02 (dos partes en dos PR, primero la A), D-03 (sin advertencias a la persona), D-04 (interruptores apagados al publicar) y D-05 (quién compila con `DIAGNOSTICO_SEGURIDAD`) quedan **pendientes**, con la propuesta de §12. · Responsable: José Julián Hernández Hernández (quien aprueba).
- **E-02:** Mientras no se decidan, vale lo que ya fijan los criterios: `OBSERVAR_TLS` y `OBSERVAR_DISPOSITIVO` sin definir no hacen nada (CA-01 y CA-07).
- **Estado verificado el 2026-11-29:** sin implementar en `sprint-05`.

## Nota de enmienda (2026-11-29, decisiones aceptadas)
- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (decisiones aceptadas)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **E-01:** quedan decididas con la propuesta de §12: **D-01** (solo observación), **D-02** (dos partes en dos PR, primero la A), **D-03** (sin advertencias a la persona), **D-04** (interruptores apagados al publicar; encendidos solo en compilaciones de prueba) y **D-05** (`DIAGNOSTICO_SEGURIDAD` solo en compilaciones de prueba del equipo, que no se publican). Reemplaza la enmienda «decisiones pendientes».

## Nota de enmienda (2026-12-02, fijación activable y política de teléfono modificado)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-02 (fijación activable y política de teléfono modificado)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan. Sin esa firma el código de esta nota no debe fusionarse.
- **Motivo:** el criterio del profesor (80 a 90 % de la matriz de seguridad, `Nivel_de_seguridad.md`) pide controles reales de fijación de certificado (46) y de teléfono modificado (51). La spec los deja en «solo observación» (D-01, §3 y CA-09). Esta enmienda abre una vía **opcional y apagada por omisión**; no cambia la observación de las partes A y B.
- **E-01 (fijación activable):** además de la observación, un interruptor de compilación `FIJACION_TLS=exigir` hace que las peticiones al origen de la API confíen **solo** en el juego de raíces de `core/red/raices_de_confianza.dart`. Sin definir (o con cualquier otro valor) la compilación valida como siempre con el sistema. Sustituye, para ese interruptor, «Fuera: exigir la fijación» de §3 y la respuesta de D-01. La reversión es compilar sin el define: ningún dato guardado interviene.
- **E-02 (rotación segura):** (a) se fijan **raíces**, nunca la hoja ni una intermedia; (b) el juego trae respaldos de al menos dos autoridades (DigiCert y Microsoft) y las raíces que Azure migra; (c) caduca sola en la fecha `FIJACION_TLS_VENCE` (`AAAA-MM-DD`, por omisión 2027-03-31) y vuelve la validación normal del sistema; una fecha mal escrita la apaga; (d) si el juego tiene menos de dos autoridades vigentes o ninguna raíz se carga, se usa la validación normal: una configuración mala nunca deja sin conexión; (e) nunca se acepta un certificado inválido ni se usa una excepción de certificados (spec 009, R-03). **Queda fuera de la fijación** (condición 4 de §9): el canal en vivo del chat (`/hubs/chat`), Firebase, mapas, imágenes y cualquier otro anfitrión; solo cubre las peticiones del transporte común hacia el origen de la API.
- **E-03 (condiciones para encenderla en la publicada):** el código queda en la app, pero encender `FIJACION_TLS` en una compilación publicada exige las cinco condiciones de §9 («Condiciones mínimas para proponer exigir la fijación»), en particular una revisión fechada de la lista oficial de Azure antes de cada publicación y una persona responsable, y que `.github/workflows/publish-android.yml` (archivo protegido) lo pase con autorización de quien aprueba.
- **E-04 (política de teléfono modificado):** un interruptor `POLITICA_DISPOSITIVO` con tres valores. `observar` (por omisión) es lo de hoy: nada cambia y se conserva CA-09. `aviso`: con **riesgo alto** muestra un aviso informativo en Mi cuenta. `limitar`: además deshabilita solo las acciones con datos personales delicados (enviar la verificación de identidad y descargar los datos) y lo dice. **Nunca** bloquea la app, cierra la sesión ni limita otra función. Sustituye D-03 («sin advertencia») solo cuando la política no es `observar`.
- **E-05 (riesgo):** `alto` = binario `su`, `firma_distinta` o app depurable (esta última no cuenta en compilaciones de depuración); `medio` = claves de prueba o instalación fuera de la tienda; `bajo` = el resto. `sin_dato` nunca suma riesgo. El teléfono de pruebas con microG sale como mucho `medio`, así que no recibe aviso ni límites. Las señales siguen siendo heurísticas que se pueden evadir y no se envían al servidor.
- **E-06 (diagnóstico):** `DIAGNOSTICO_SEGURIDAD=true` (solo compilaciones de prueba) anota en `knock.observacion` si App Check consiguió token (`token_obtenido`, `sin_token` o `error`; spec 050, §5). La pantalla de diagnóstico de CA-11 **no** se implementa en esta rama y sigue pendiente.
- **Textos nuevos (es/en, ARB):** `dispositivoAvisoTitulo`, `dispositivoAvisoCuerpo` y `dispositivoAccionNoDisponible`.
- **CA-E01:** Dado `FIJACION_TLS` sin definir o distinto de `exigir`, entonces la salida a la red es el cliente de siempre. · Verificación: prueba unitaria.
- **CA-E02:** Dada una fecha de vencimiento mal escrita, una URL de la API sin `https` o vacía, entonces no hay fijación. · Verificación: prueba unitaria.
- **CA-E03:** Dada la fijación encendida, entonces el origen de la API usa el cliente fijado y cualquier otro anfitrión o puerto usa el normal. · Verificación: prueba unitaria con clientes falsos.
- **CA-E04:** Dada la fecha de caducidad alcanzada, entonces las peticiones vuelven a la validación normal sin reiniciar la app. · Verificación: prueba unitaria con reloj falso.
- **CA-E05:** Dado un juego con una sola autoridad vigente o sin raíces cargables, entonces se usa la validación normal. · Verificación: prueba unitaria.
- **CA-E06:** Dado el cierre del transporte, entonces se cierran el cliente fijado y el normal. · Verificación: prueba unitaria.
- **CA-E07:** Dado el código, entonces el modo se decide solo al compilar y el vencimiento por omisión es una fecha válida. · Verificación: prueba unitaria.
- **CA-E08:** Dado un servidor TLS con un certificado ajeno al juego, entonces el contexto fijado lo rechaza (sin excepción de certificados). · Verificación: prueba con un servidor local.
- **CA-E09:** Dada la política `observar`, entonces no hay aviso ni límites aunque haya señales positivas; con el teléfono de pruebas con microG (riesgo medio) tampoco con `limitar`. · Verificación: pruebas unitarias.
- **CA-E10:** Dada la política `aviso` o `limitar` y riesgo alto, entonces Mi cuenta muestra el aviso y la sesión y las funciones siguen igual. · Verificación: prueba de widget.
- **CA-E11:** Dada la política `limitar` y riesgo alto, entonces enviar la verificación y descargar los datos no están disponibles y lo dicen; ninguna otra función cambia. · Verificación: prueba unitaria y de widget.

## Aprobación
- [x] Revisor 1 — nombre: Julián Hernández fecha: 2026-11-28
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-29 (decisiones pendientes) — nombre: Julián Hernández fecha: 2026-11-29
- [x] Enmienda 2026-11-29 (decisiones aceptadas) — nombre: Julián Hernández fecha: 2026-11-29
- [x] Enmienda 2026-12-02 (fijación activable y política de teléfono modificado) — nombre: Julián Hernández fecha: 2026-12-02
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
