# Plan 043 — Panel web: revisión de verificaciones de identidad y reportes

> Parte de `spec.md` (estado Aprobada).

## Enfoque
1. Vendorizar el contrato de backend 053 y generar el cliente TypeScript.
2. Servicios, guardas por permiso y rutas.
3. Pantallas de lista, detalle y acción con confirmación.
4. Textos del catálogo de traducciones, accesibilidad y pruebas.
5. `Memoria.md` y humo en el panel.

## Archivos que se crean o cambian
- `panel/src/app/features/revision-de-verificaciones-y-reportes/`
- `panel/src/app/` (rutas y menú)
- `Memoria.md`

## Dependencias y orden
Depende del contrato de backend 053 y de la sesión del panel (spec 023).

## Enmienda firmada del 1 de diciembre

- Reusar el cliente TypeScript ya generado con el contrato de reportes, apelaciones y opiniones. El detalle de recuperación usa el mismo cliente de verificaciones.
- Proteger reportes y apelaciones con `reports:resolve`, y el detalle de opinión con `reviews:moderate`. El enlace a opinión se ofrece desde el detalle de reporte solo cuando el permiso está presente.
- Reusar los estados de petición, errores del catálogo, confirmación y paginación por cursor. Los textos y enlaces temporales viven en el estado de la pantalla y los enlaces HTTPS se abren sin enviar la referencia del panel.
- Probar permisos, respuestas de error, payloads, estado durante el envío, ausencia de persistencia y navegación por teclado con contraste AA en navegador.
