# Spec 012 — Notificaciones push y permisos del teléfono

> **Estado:** Aprobada · **Repositorio:** knock-frontend · **Rector:** `constitution.md`

## 1. Objetivo
Definir la infraestructura común de las notificaciones y de los permisos del teléfono, sin implementar los avisos concretos de negocio.

## 2. Alcance
**Dentro**
- Registro del identificador del teléfono para notificaciones.
- Apertura de la pantalla destino al tocar una notificación.
- Reglas de contenido de las notificaciones.
- Solicitud de permisos al usarlos y comportamiento si se niegan.

**Fuera**
- Los avisos concretos de cotizaciones, mensajes y visitas.
- El envío desde el backend.

## 3. Requisitos
- **R-01:** La app registra el identificador de notificaciones del teléfono al iniciar sesión y lo desregistra al cerrar sesión.
- **R-02:** Cada notificación abre la pantalla que le corresponde.
- **R-03:** Los textos de las notificaciones no incluyen información sensible, como códigos de visita o direcciones.
- **R-04:** Si la persona está dentro del chat, el mensaje llega en vivo y no se muestra la notificación.
- **R-05:** Cada persona elige qué avisos recibir en la configuración.
- **R-06:** Cada permiso se pide cuando se necesita, con una explicación previa de para qué sirve.
- **R-07:** La app funciona sin los permisos opcionales y ofrece una alternativa (por ejemplo, el código postal si se niega la ubicación).
- **R-08:** No se pide el permiso de contactos.

## 4. Criterios de aceptación
- **CA-01:** Dada una persona que inicia sesión, cuando acepta las notificaciones, entonces el identificador queda registrado.
- **CA-02:** Dado un cierre de sesión, cuando termina, entonces el identificador se desregistra.
- **CA-03:** Dada una notificación tocada, cuando se abre la app, entonces va a la pantalla destino.
- **CA-04:** Dado el permiso de ubicación negado, cuando se usa la función, entonces la app pide el código postal.
- **CA-05:** Dado un texto de notificación, cuando se revisa, entonces no contiene datos sensibles.

## 5. Contrato
Consume el endpoint de registro de dispositivos del backend y fija el formato de la carga de las notificaciones (tipo y destino).

## 6. Amenazas y controles
| Amenaza | Control |
|---|---|
| Información sensible en la pantalla de bloqueo | Los textos no incluyen códigos ni direcciones |
| Notificaciones de otra persona tras cambiar de cuenta | Desregistro del identificador al cerrar sesión |
| Pedir permisos de más | Solo los necesarios, pedidos al usarlos y sin permiso de contactos |

## 7. Plan de pruebas
| Tipo | ¿Aplica? | Motivo |
|---|---|---|
| Unitarias | Sí | Registro y desregistro del identificador |
| Widget / componente | Sí | Aviso previo y alternativa al negar un permiso |
| Integración | Sí | Apertura de la pantalla destino desde una notificación de prueba |
| Seguridad negativa | Sí | Cierre de sesión y datos sensibles en textos |
| Accesibilidad | Sí | Texto de los avisos de permisos |
| Arquitectura | No | Se cubre en la spec 001 |

## 8. Decisiones
- **Pedir permisos al usarlos:** la persona entiende para qué sirve cada uno y la app no se rompe si lo niega.
- **Sin permiso de contactos:** se usa el selector del sistema, que no lo necesita.

## 9. Riesgos y dudas abiertas
- **Nota (2026-11-12, spec 037):** el registro del dispositivo sigue contra `RegistroDispositivosSimulado` hasta que backend publique `POST /api/v1/dispositivos`. Backend 037 liga el registro al `sid` de la sesión, el último registro gana y se borra al cerrar sesión y al terminar la sesión por cualquier vía; esta spec ya desregistra al cerrar sesión (R-01) y no cambia su contrato.
- Las notificaciones dependen de un servicio de terceros (Firebase Cloud Messaging).
- **Estado real al 2026-11-29 (revisión editorial):** las pruebas `CA_012_01` a `CA_012_05` pasan contra `RegistroDispositivosSimulado` (`app/lib/core/notificaciones/registro_dispositivos.dart`), que guarda en memoria y no llama a la red. El adaptador real (`firebase_messaging`, `POST` y `DELETE /api/v1/dispositivos`, permiso `POST_NOTIFICATIONS`) **no está implementado**; los criterios `CA-E01`, `CA-B01` y `CA-B02` de las enmiendas no tienen prueba nombrada. Esta spec **no** debe leerse como implementada de punta a punta.
- Ninguna duda abierta por ahora; se agregan aquí las que surjan al revisar la spec.

## Nota de enmienda (2026-11-26, baja del dispositivo)

- **Estado de esta enmienda:** FIRMADA (2026-11-26) en la línea «Enmienda 2026-11-26 (rutas publicadas)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Momento de redacción:** se redacta el 2026-11-26, **después** de que la ruta existe en el backend (contrato `docs/openapi.*.json` de `origin/develop` de knock-backend). La app registra hoy contra `RegistroDispositivosSimulado` (§9).
- **Contrato (backend 037, R-01 y R-02):** al cerrar sesión la app llama a `DELETE /api/v1/dispositivos/{id}` con el `id` que devolvió `POST /api/v1/dispositivos` (`201` la primera vez, `200` al repetir).

| Método y ruta | Respuesta | Errores que la app distingue |
|---|---|---|
| `DELETE /api/v1/dispositivos/{id}` | `204`, también si ya no existe | `401`, `429`, `503 devices_unavailable` |

- **CA-E01:** Dada una sesión con un dispositivo registrado, cuando la persona cierra sesión, entonces la app pide el borrado con ese `id` antes de descartar la sesión local. · Verificación: prueba unitaria del controlador de registro.
- El backend también borra el dispositivo cuando la sesión termina por cualquier vía (backend 037, R-02).
- **Decisión pendiente:** si el borrado falla (`401`, `429`, `503` o sin red), ¿se cierra la sesión local de todos modos? Propuesta: sí, sin reintento, por el borrado del servidor.
- **Decisión pendiente:** dónde se guarda el `id` entre arranques (esta spec no lo fija).

## Nota de enmienda (2026-11-27, baja del dispositivo: fallas y dónde vive el identificador)

- **Estado de esta enmienda:** FIRMADA (2026-11-27) en la línea «Enmienda 2026-11-27 (baja del dispositivo)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Resuelve** las dos decisiones pendientes de la nota «baja del dispositivo».
- Si `DELETE /api/v1/dispositivos/{id}` falla (`401`, `429`, `503`, sin red o tiempo agotado), la sesión local se cierra de todos modos, sin reintento y sin mostrar error: el backend borra el dispositivo cuando termina la sesión (backend 037, R-02).
- El `id` que devuelve `POST /api/v1/dispositivos` se guarda en el almacén seguro, junto a la sesión, y se borra al cerrarla. Nunca en `shared_preferences` ni en registros.
- **CA-B01:** Dado un borrado que falla, cuando la persona cierra sesión, entonces la sesión local se cierra y no queda el `id` guardado. · Verificación: prueba unitaria del controlador.
- **CA-B02:** Dado un registro exitoso, cuando la app se reinicia con la sesión, entonces el `id` sigue disponible desde el almacén seguro. · Verificación: prueba unitaria.

## Nota de enmienda (2026-12-01, temas por consentimiento)

- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-12-01 (temas por consentimiento)» de la sección Aprobación. La aprobación original y las enmiendas ya firmadas se conservan.
- **Motivo:** decisión de José del 2026-12-02: promociones, novedades y recomendaciones se envían como campañas desde la consola de Firebase, respetando el consentimiento de cada persona (backend 037, PRE-04).
- **TEM-01:** con el permiso de notificaciones concedido y la sesión iniciada, la app suscribe el dispositivo a los temas de FCM `promociones`, `encuestas` y `recomendaciones` **solo** de los consentimientos opcionales vigentes de `GET /api/v1/me/consentimientos`, y desuscribe de los demás. Un valor `KNOCK_TEMAS_PREFIJO` de compilación (vacío por omisión) antepone un prefijo para no mezclar entornos.
- **TEM-02:** se reconcilia al abrir la app, al iniciar sesión y tras cada `PUT /api/v1/me/consentimientos`. Al retirar un consentimiento, cerrar sesión, eliminar la cuenta o dejar de conceder el permiso, se desuscribe de los temas.
- **TEM-03:** sin red al retirar un consentimiento, la app reintenta la desuscripción en la siguiente apertura y mientras tanto no considera la suscripción vigente.
- **TEM-04:** el aviso de privacidad de la app (1.2) agrega: «Si aceptas recibir promociones, encuestas o recomendaciones, el identificador de tu dispositivo se suscribe a un tema de Firebase Cloud Messaging (Google) para enviarte esos avisos; se cancela al retirar tu consentimiento, cerrar sesión o eliminar tu cuenta.»
- **CA-E01:** Dado un consentimiento `promociones` vigente, cuando se abre la app con permiso, entonces el dispositivo queda suscrito a `promociones` y no a `encuestas`.
- **CA-E02:** Dado el retiro del consentimiento, cuando se guarda, entonces se desuscribe del tema.
- **CA-E03:** Dado el cierre de sesión o la eliminación de la cuenta, cuando termina, entonces el dispositivo no queda suscrito a ningún tema.
- **No cambia:** los avisos transaccionales ni el registro del dispositivo.

## Aprobación
- [x] Revisor 1 — nombre: José Julián Hernández Hernández fecha: 2026-11-04
- [x] Sin conflicto con la constitución
- [x] Enmienda 2026-11-26 (rutas publicadas) — nombre: Julián Hernández fecha: 2026-11-26
- [x] Enmienda 2026-11-27 (baja del dispositivo) — nombre: Julián Hernández fecha: 2026-11-27
- [x] Enmienda 2026-12-01 (temas por consentimiento) — nombre: Julián Hernández fecha: 2026-12-01
- **Estados:** Borrador → Aprobada (una persona; habilita el código) → Implementada (tras el merge)
