# Spec 048 — Bloqueo de capturas en pantallas sensibles y bloqueo local opcional

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`
> **Claves de trabajo:** KNOCK-266 · **Sprint:** 5 · **Responsable:** por asignar
> **Otra parte en:** — (no cambia el servidor)
> **Fuentes:** specs 009, 012, 014, 016 (R-18, D-05 y D-13), 018 (D-06), 026 (R-03) y 028 (R-07 y CA-09) · [`local_auth`](https://pub.dev/packages/local_auth) y [`local_auth_android`](https://pub.dev/packages/local_auth_android) (consultados el 2026-11-28)
> **Enmiendas que acompañan a esta spec (firmadas el 2026-11-28):** 016 y 018 (reemplazan «sin `FLAG_SECURE`» en las pantallas de §7) y 028 (la lista de permisos de su CA-09). Con ellas firmadas, esta spec no deja contradicción con las pantallas de §7.
> **Skills:** `flutter-clean-architecture`, `testing-strategy-frontend`, `security-core`

## 1. Objetivo
Reducir que datos sensibles queden en capturas, grabaciones o en la vista de apps recientes, y permitir que quien lo quiera pida huella, rostro o el PIN del teléfono para abrir Knock.

## 2. Historia y casos de prueba
**Historia:** Como persona usuaria, quiero que mis datos sensibles no queden en capturas y poder cerrar Knock con el desbloqueo de mi teléfono, para protegerme si alguien más lo toma.

**Parte A — capturas** (encendida por omisión, apagable solo al compilar)
- **CA-01:** Dada una pantalla de la lista de §7, cuando se muestra en Android, entonces la ventana queda marcada como segura (`FLAG_SECURE`). · Verificación: prueba de widget con el canal simulado y comprobación manual en teléfono.
- **CA-02:** Dada una pantalla que no está en la lista de §7 (el chat, la búsqueda, las cotizaciones, el perfil público) sin ninguna sensible debajo ni encima, entonces la ventana no está marcada. · Verificación: prueba de widget.
- **CA-03:** Dadas dos pantallas sensibles apiladas, un diálogo o una hoja sobre una de ellas, cuando se cierra lo de arriba, entonces la marca sigue; y se quita solo al salir de la última, también con el gesto de regresar o al cerrar sesión. · Verificación: prueba unitaria del contador y de widget.
- **CA-04:** Dado `--dart-define=BLOQUEO_CAPTURAS=false`, cuando se compila, entonces ninguna pantalla se marca; sin definirlo, el bloqueo está encendido. Los flujos de publicación no definen ese valor. · Verificación: prueba unitaria y prueba de archivo sobre `.github/workflows/publish-android.yml`.
- **CA-05:** Dado iOS, web, una prueba o un fallo del canal, cuando se entra a una pantalla sensible, entonces funciona sin error. · Verificación: prueba unitaria.
- **CA-06:** Dada la pantalla de la visita (spec 016), cuando está abierta, entonces la ventana segura y la protección de la vista de recientes de la spec 016 (R-18) conviven: salir de la pantalla quita las dos y ninguna deja la otra activa. · Verificación: prueba unitaria con los dos canales simulados.

**Parte B — bloqueo local** (opcional y apagado por omisión)
- **CA-07:** Dada la app recién instalada, entonces el bloqueo local está apagado y la app no pide autenticación. · Verificación: prueba unitaria.
- **CA-08:** Dado un teléfono con huella, rostro, PIN, patrón o contraseña, cuando la persona enciende «Bloquear Knock» y se autentica, entonces queda encendido; si cancela o falla, sigue apagado. Apagarlo también pide autenticarse. · Verificación: prueba de widget con autenticador falso.
- **CA-09:** Dado el bloqueo encendido y una sesión abierta, cuando la app arranca o vuelve tras el tiempo de D-02 en segundo plano, entonces muestra la pantalla de bloqueo antes de pintar contenido y pide autenticación; hasta lograrla no se ve ninguna pantalla, ni al abrir un enlace o un aviso, y no se llama a `leido` de ninguna conversación. Al lograrla se llega al destino que se había pedido (spec 012, R-02). · Verificación: pruebas de widget y de rutas.
- **CA-10:** Dado un fallo o una cancelación, entonces se queda en la pantalla de bloqueo con «Desbloquear» y «Cerrar sesión», sin pedir en bucle. · Verificación: prueba de widget.
- **CA-11:** Dado «Cerrar sesión» desde el bloqueo, entonces hace el cierre de sesión normal de la spec 026 (R-03: se borra todo en el teléfono aunque el servidor no responda y se desregistra el dispositivo, spec 012), se apaga el bloqueo y se vuelve a la entrada. · Verificación: prueba de seguridad del cliente.
- **CA-12:** Dado un teléfono sin ningún desbloqueo configurado, cuando se abre el ajuste, entonces está deshabilitado con su explicación; y si la persona lo quita después de encender el bloqueo, la app no deja ver el contenido sin sesión nueva: ofrece «Cerrar sesión». · Verificación: prueba de widget.
- **CA-13:** Dado el bloqueo, cuando se revisan almacenamiento, registros y peticiones, entonces solo se guarda la preferencia en el almacén seguro; la app no recibe, guarda ni envía datos biométricos. · Verificación: prueba de seguridad del cliente.
- **CA-14:** Dados español e inglés, lector de pantalla y texto al 200 %, entonces la pantalla de bloqueo y el ajuste cumplen: textos del ARB y controles de 48 dp como mínimo. · Verificación: prueba de accesibilidad.
- **CA-15:** Dado el manifiesto de Android, cuando se revisa, entonces el único permiso nuevo es `USE_BIOMETRIC` y no aparece ninguno de cámara, contactos ni almacenamiento. · Verificación: prueba de archivo (la que hoy fija la lista de permisos se actualiza, ver §10).

## 3. Alcance / No-alcance
**Dentro:** Android; marca segura en las pantallas de §7 y bloqueo local opcional.

**Fuera**
- Impedir que alguien fotografíe la pantalla con otro aparato.
- iOS, panel y landing.
- PIN propio de Knock, bloqueo obligatorio, cifrado adicional de datos y cualquier regla del servidor. El bloqueo local no sustituye la sesión.
- Proteger la cámara del sistema, que es otra aplicación: la foto de la INE se toma allí (spec 018, D-05) y solo se protege la pantalla de Knock que la revisa.

## 4. Contrato API y eventos
No aplica: no hay rutas ni campos nuevos.

## 5. Modelo de datos local
Una preferencia `knock.bloqueo.activo` en el almacén seguro (spec 009). Se borra al cerrar sesión. El tiempo en segundo plano se calcula en memoria; si el sistema cerró la app, cuenta como arranque.

## 6. Seguridad, privacidad y amenazas
| Amenaza | Control | Caso |
|---|---|---|
| Datos sensibles en capturas, grabaciones o recientes | Ventana segura | CA-01 a CA-03 |
| Alguien toma el teléfono desbloqueado | Bloqueo local opcional | CA-08, CA-09 |
| Ver contenido por un enlace o un aviso saltando el bloqueo | El bloqueo está por encima de las rutas | CA-09 |
| La persona queda encerrada fuera de su cuenta | «Cerrar sesión» siempre disponible y entrada por SMS | CA-10 a CA-12 |
| Tratar datos biométricos | Los maneja el sistema; la app solo recibe sí o no | CA-13 |
| Un teléfono modificado salta estos controles | Riesgo aceptado: son controles del lado del cliente (las señales de la spec 049 solo observan) | — |

## 7. Pantallas, textos y accesibilidad
**Pantallas sensibles** (marcan la ventana; D-01 las propone y la enmienda de las specs 016 y 018 las respalda):

| Pantalla | Spec | Por qué entra |
|---|---|---|
| Código de SMS de la entrada con celular | 026 (entrada y sesión) | Es el segundo factor de la cuenta; vale mientras se escribe y se ve en pantalla |
| Visita del cliente con el código de 4 dígitos y captura del código por el técnico | 016 | Es un secreto de un solo uso que prueba que el técnico está en la puerta |
| Consentimiento, captura y revisión de la verificación de identidad | 018 | Muestra la INE, la selfie y la CURP |
| Datos de la cuenta, exportación y eliminación | 029 | Nombre, número y datos exportados |
| Direcciones del cliente | 030 | Domicilio exacto |

**No entran** (decisión explícita): el **chat** (047), porque la persona puede necesitar capturar mensajes para un reporte o para soporte y el servidor ya oculta los números; cotizaciones, búsqueda, perfil público y avisos, porque no muestran datos que no sean ya públicos o de la propia persona en bajo riesgo; «Mi casa y mi auto» (031) queda como candidata si quien aprueba lo pide (D-01).

| Situación | Español | Inglés |
|---|---|---|
| Ajuste | Bloquear Knock con el desbloqueo de tu teléfono | Lock Knock with your phone’s screen lock |
| Explicación del ajuste | Knock pedirá tu huella, rostro o PIN al abrirla. Tu biometría la guarda y la verifica tu teléfono; Knock no la recibe. | Knock will ask for your fingerprint, face or PIN when it opens. Your phone stores and checks your biometrics; Knock never receives them. |
| Sin desbloqueo en el teléfono | Primero configura un PIN, patrón o huella en tu teléfono. | First set up a PIN, pattern or fingerprint on your phone. |
| Pantalla de bloqueo | Knock está bloqueado · Desbloquear · Cerrar sesión | Knock is locked · Unlock · Sign out |
| Motivo del diálogo | Confirma que eres tú para abrir Knock. | Confirm it’s you to open Knock. |

## 8. Pruebas, gates y límites
Unitarias, widget, seguridad del cliente, accesibilidad y recorrido manual en un teléfono físico (huella y PIN, regresar de segundo plano, captura rechazada y vista de recientes). Puertas: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 048` (que no basta como evidencia: se revisa que cada CA tenga su prueba por nombre), `codemap.py --check`.

**Límite para la demostración y el soporte:** una pantalla marcada se ve en negro en grabaciones, en capturas y al duplicar el teléfono en una computadora (por ejemplo con `scrcpy` o «Smart View»), y no admite capturas para evidencia en los PR (spec 016, §11, y 018). Para eso se usa una **compilación de demostración** con `--dart-define=BLOQUEO_CAPTURAS=false`, que nunca se publica ni se sube a una tienda. Quien demuestre con el teléfono duplicado debe instalar esa compilación, no la publicada. Las capturas del PR con datos de prueba se toman con ella.

## 9. Arquitectura y componentes
- **Capturas:** un método `ventanaSegura` nuevo en el canal `knock/pantalla` de `MainActivity` (el mismo canal donde la spec 016 ya tiene `capturaEnRecientes`), un puerto en `core/plataforma/` junto a `captura_en_recientes.dart` y un contador compartido por las pantallas de §7. Sin dependencia nueva ni cambio de manifiesto. El interruptor es `BLOQUEO_CAPTURAS` (encendido por omisión; `false` solo en compilaciones de demostración).
- **Bloqueo:** `local_auth` (BSD-3-Clause, editor flutter.dev; versión consultada 3.0.2, que se fija exacta como el resto de las dependencias) detrás de un puerto, con `biometricOnly` en falso para admitir el PIN del teléfono. Según su documentación, `MainActivity` pasa a `FlutterFragmentActivity` (conservando los canales), se declara el permiso `USE_BIOMETRIC` y el tema de arranque debe ser compatible con AppCompat para no fallar en Android 8 y anteriores. `USE_BIOMETRIC` es un permiso normal que se concede al instalar: no hay diálogo de permiso y la explicación vive en el ajuste.
- **Dependencia nueva y su licencia:** antes de agregarla se revisan licencias transitivas, vulnerabilidades (OSV) y mantenimiento y se registra en `Memoria.md`. Si el análisis de licencias del CI no reconoce `bsd-3-clause` en `pubspec.lock` (como pasó con otros paquetes de pub), entra por el proceso de la excepción EXC-002: la lista `allow-dependencies-licenses` de `ci-pr.yml` y `security/exceptions.yaml` son archivos protegidos y **esta spec no los edita**; requieren autorización expresa de quien aprueba, con el nombre y la versión del paquete.
- **Propiedad de cambios nativos** (para que no se pisen con las specs 049 y 050): esta spec es dueña de `MainActivity` como `FlutterFragmentActivity`, del tema de arranque, del permiso `USE_BIOMETRIC` y de `local_auth`; la 049 usa un canal propio y no cambia el manifiesto; la 050 no toca el manifiesto. Quien se fusione segundo rebasa sobre `MainActivity.kt`.

## 10. Dependencias con otras specs
- 009 (almacén seguro y cierre de sesión; R-04 se interpreta así: `USE_BIOMETRIC` no se pide en ejecución), 012 (permisos; los avisos abren su destino tras desbloquear), 014 (diseño), 026 (cierre de sesión) y 049 (señales que no activan este bloqueo).
- **Enmienda de la 016** (firmada el 2026-11-28): su D-05, D-13 (en lo que dicen «sin `FLAG_SECURE`»), R-18, la fila «Captura de pantalla» de §6 y el riesgo de §13 se reemplazan para la visita. Línea de firma: «Enmienda 2026-11-28 (ventana segura)».
- **Enmienda de la 018** (firmada el 2026-11-28): su D-06, la fila «Captura de pantalla» de §6 y el riesgo de §13 se reemplazan para la verificación. Línea de firma: «Enmienda 2026-11-28 (ventana segura)».
- **Enmienda de la 028** (firmada el 2026-11-28): la prueba de su CA-09 fija los permisos del manifiesto en dos; con la parte B pasa a tres. Línea de firma: «Enmienda 2026-11-28 (permiso de huella)». La spec 028 no cambia: solo abre el aviso.
- **Aviso de privacidad:** debe decir que la biometría la maneja el teléfono y no sale de él (spec 004, landing). Esta spec no cambia el texto del aviso ni la spec 028.
- Permiso nuevo: según la spec 011 vale 10 puntos de la app.

| Interruptor o preferencia | Valor por omisión | Dueño | Efecto |
|---|---|---|---|
| `BLOQUEO_CAPTURAS` (al compilar) | encendido | esta spec, parte A | marca la ventana de las pantallas de §7 |
| `knock.bloqueo.activo` (preferencia de la persona) | apagado | esta spec, parte B | pide el desbloqueo del teléfono al abrir |

## 11. Definición de terminado
CA-01 a CA-15 con pruebas en verde, CI en verde, recorrido en teléfono con la compilación publicada (captura rechazada) y con la de demostración (captura permitida), revisión de una persona, enmiendas firmadas y `Memoria.md` al día.

## 12. Decisiones pendientes de quien aprueba
- **D-01:** ¿Cambias lo decidido en las specs 016 (D-05 y D-13) y 018 (D-06) para las pantallas de §7, firmando sus enmiendas? ¿Entra «Mi casa y mi auto»? *Propuesta: sí al cambio, con la lista de §7 y sin el chat.*
- **D-02:** Tiempo en segundo plano para volver a pedir el desbloqueo. *Propuesta: 60 segundos, para no pedirlo al volver de la cámara o de compartir.*
- **D-03:** ¿Se hacen las dos partes? La A no agrega dependencia ni permiso. *Propuesta: A primero y B en otro PR.* Si solo se hace la A, la enmienda de la 028 no hace falta.
- **D-04:** ¿Cómo se demuestra el proyecto con el teléfono duplicado? *Propuesta: con la compilación de demostración de §8, que ya está prevista.*

## 13. Decisiones tomadas sin consulta, riesgos y dudas
- **Bloqueo local opcional y apagado por omisión.** Alternativa: obligatorio.
- **Capturas bloqueadas por omisión en la publicada**, porque lo contrario deja el valor seguro en manos de quien compila. Alternativa: apagado por omisión.
- **Sin PIN propio:** usa el del teléfono, así Knock no guarda ningún PIN.
- **Riesgo:** el diálogo del sistema, la cámara y el selector pueden mandar la app a segundo plano; el recorrido en teléfono debe confirmar que no hay bucles.
- **Riesgo:** quien pida una captura de soporte de una pantalla marcada no podrá tomarla en la publicada; el soporte debe pedir una descripción o usar la de demostración.
- **Sin probar:** el comportamiento en el teléfono de pruebas con microG. `local_auth` se apoya en el desbloqueo de Android, pero hay que verlo ahí.
- **Estimación sin medir:** parte A, 2 a 3 horas; parte B, 4 a 6 horas. Sin contar CI ni revisión.

## Nota de enmienda (2026-11-29, permiso de avisos y decisiones)

- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (permiso de avisos y decisiones)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **CA-E01** (sustituye a CA-15): Dado el manifiesto de Android, cuando se revisa, entonces el único permiso que agrega **esta spec** es `USE_BIOMETRIC`; `POST_NOTIFICATIONS` (specs 012 y 024) puede estar presente; no aparece ninguno de cámara, contactos ni almacenamiento. · Verificación: prueba de archivo.
- **Estado de las decisiones de §12:**
  - **D-01:** decidida con las enmiendas firmadas de las specs 016 y 018 (2026-11-28, ventana segura), con la lista de pantallas de §7: el chat no entra y «Mi casa y mi auto» no está en la lista.
  - **D-02** (tiempo en segundo plano; propuesta: 60 segundos): **pendiente**. · Responsable: José Julián Hernández Hernández (quien aprueba).
  - **D-03:** la enmienda firmada de la 028 (permiso de huella) contempla la parte B. El orden «A primero y B en otro PR» sigue **pendiente**. · Responsable: José Julián Hernández Hernández (quien aprueba).
  - **D-04** (demostración con la compilación de §8): **pendiente**. · Responsable: José Julián Hernández Hernández (quien aprueba).
- **Estado verificado el 2026-11-29:** ninguna de las dos partes está implementada en `sprint-05` (sin `ventanaSegura` ni `local_auth` en `app/lib` y `pubspec.yaml`).

## Nota de enmienda (2026-11-29, bloqueo local, decisiones)
- **Estado de esta enmienda:** vale desde que se firma la línea «Enmienda 2026-11-29 (bloqueo local, decisiones)» de la sección Aprobación; mientras esa línea esté sin marcar es solo una propuesta. La aprobación original y las enmiendas ya firmadas se conservan.
- **E-01:** quedan decididas con la propuesta de §12: **D-02** (60 segundos en segundo plano para volver a pedir el desbloqueo), **D-03** (se hacen las dos partes; la A primero y la B en otro PR) y **D-04** (la demostración usa la compilación de §8). Reemplaza el «pendiente» de la enmienda «permiso de avisos y decisiones».

## Aprobación
- [x] Revisor 1 — nombre: Julián Hernández fecha: 2026-11-28
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-29 (permiso de avisos y decisiones) — nombre: Julián Hernández fecha: 2026-11-29
- [x] Enmienda 2026-11-29 (bloqueo local, decisiones) — nombre: Julián Hernández fecha: 2026-11-29
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
