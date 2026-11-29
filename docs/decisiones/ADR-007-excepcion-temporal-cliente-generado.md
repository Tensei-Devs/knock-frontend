# ADR-007 — Excepción temporal al cliente generado de la API

- **Estado:** Aprobada
- **Fecha de redacción:** 2026-11-26
- **Vence:** 2026-12-15
- **Afecta a:** constitución §3 y §4 (el cliente se genera desde OpenAPI) y spec 006 (nadie escribe llamadas HTTP a mano)

## Contexto
El contrato vendorizado en `sprint-05` no incluye todas las operaciones que la app necesita. El contrato nuevo (PR #110) está detenido por el control de cambios incompatibles. Parte de las integraciones ya fusionadas se escribió a mano, **antes** de redactar esta excepción: hay llamadas de ese tipo en `core/` y en las funciones `actividad`, `bandeja_avisos`, `busqueda`, `cuenta`, `direcciones`, `explorar`, `inicio`, `mi`, `oficios`, `opiniones`, `reportes`, `tecnico`, `tecnicos_confianza` y `visita`.

## Decisión propuesta
Hasta la fecha de vencimiento se permiten repositorios escritos a mano, solo si:
1. la ruta, el método y los campos salen del OpenAPI de la rama `contract/api-89d9be3`;
2. viven en `features/<función>/data` y usan `core/red` (transporte autenticado y lectura del contrato);
3. tienen pruebas con la API simulada;
4. la spec de la función está Aprobada.

No cambia ningún otro control: contrato, CI, seguridad y cobertura siguen igual.

## Consecuencias
- Un cambio del contrato no rompe la compilación en esas funciones: puede fallar al ejecutarse.
- Pendiente antes del vencimiento: vendorizar el contrato, regenerar el cliente y sustituir los repositorios escritos a mano.


## Enmienda 2026-11-29 — propuesta de reprogramación (KNOCK-119)
- **Estado de esta enmienda:** PROPUESTA SIN FIRMA; vale desde que se firma la línea «Enmienda 2026-11-29» de la sección Firma. La aprobación original se conserva. **No cambia la fecha de vencimiento (2026-12-15).**
- **Motivo:** el contrato `contract/api-89d9be3` solo trae `reprogramacionPendiente` en `VisitResponse`; la app no puede mostrar la fecha propuesta ni quién la propone. El campo existe en el backend desplegado y en `contract/api-b44f272` (PR #175, aún no fusionable).
- **Alcance, solo esto:** los repositorios escritos a mano pueden leer **un** campo más, `propuestaReprogramacion`, en la respuesta de `GET /api/v1/visitas/{id}`, contra el contrato del backend en el commit `7087f375` de `knock-backend` (archivo `docs/openapi.v1.json`, esquemas `VisitResponse` y `VisitRescheduleProposal`; spec 050, R-35 a R-37). Esquema exacto:
  - `propuestaReprogramacion`: opcional y anulable; cuando viene es `{ fechaHora, propuestaPor, venceEn }`, los tres obligatorios.
  - `fechaHora` y `venceEn`: cadena `date-time` en UTC; `propuestaPor`: cadena, `cliente` o `tecnico`.
  - El campo se omite si no hay propuesta vigente; `reprogramacionPendiente` es verdadero exactamente cuando viene. Las dos partes reciben lo mismo.
- **Uso en la app:** la app compara `propuestaPor` con `rol` (spec 050, R-37): la parte distinta de `propuestaPor` puede responder. El único 409 de `POST /api/v1/visitas/{id}/reprogramar/respuesta` es `no_pending_proposal` (spec 050, R-09 y CA-17); con él la app muestra el mensaje de propuesta cerrada.
- **Sin operaciones nuevas:** esta enmienda no agrega ninguna ruta ni método; las condiciones 2 a 4 de la decisión siguen iguales.
- **Retiro:** cuando el cliente generado incluya el campo (PR #175 u otro que vendorice un contrato con él), el repositorio lo lee del cliente generado y esta enmienda deja de aplicar; se anota en `Memoria.md`.

## Firma
La constitución (§11) pide la aprobación de al menos dos integrantes.

- [x] Aprobado por: Julián Hernández · Fecha: 2026-11-26
- [x] Aprobado por: Angel Alexis Blas Castillo· Fecha: 2026-11-26
- [x] Enmienda 2026-11-29 (propuesta de reprogramación) — aprobado por: Julián Hernández · Fecha: 2026-11-29
