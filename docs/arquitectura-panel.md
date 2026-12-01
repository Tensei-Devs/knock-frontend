# Arquitectura del panel web

> Spec 003 (KNOCK-217). Panel interno Angular para el personal; vive en `panel/`.

## Estructura
```
panel/src/app/
├─ core/       shell y piezas únicas de la aplicación (layout, interceptores, configuración)
├─ shared/     componentes, pipes y modelos reutilizables sin lógica de una función
├─ features/   una carpeta por función (home, verificación, moderación…), con pages/, components/ y <función>.routes.ts
├─ app.routes.ts   solo declara rutas diferidas (loadChildren)
└─ app.config.ts   proveedores globales
```
- Componentes **standalone** con `ChangeDetectionStrategy.OnPush`.
- **Carga diferida (R-05):** `app.routes.ts` no importa ninguna página; cada función expone `<función>.routes.ts` y se descarga al navegar. El build genera un `chunk-*.js` por función.
- **Servicios (R-04):** solo los archivos `*.service.ts`, `*.interceptor.ts` y `app.config.ts` pueden importar `@angular/common/http`. Los componentes inyectan el servicio. Cuando exista el cliente TypeScript generado del contrato OpenAPI, los servicios lo envuelven.
- **Angular Material** con tema Material 3 en `src/styles.scss`.

## Reglas que hace cumplir el lint (`panel/eslint.config.js`)
| Regla | Efecto | Prueba |
|---|---|---|
| `no-restricted-imports` | Un componente que importa `HttpClient` falla (CA-02) | `src/app/architecture/lint-boundaries.spec.ts` |
| `no-restricted-syntax` | `bypassSecurityTrust*` e `innerHTML` en código y `[innerHTML]` en plantillas fallan (R-07) | `src/app/architecture/lint-boundaries.spec.ts` |
| TypeScript `strict` y `strictTemplates` | Modo estricto (R-06) | `npm run build` |

## Publicación en Railway (R-02, R-03)
- `panel/Dockerfile` construye con Node y sirve el resultado con Caddy (`panel/Caddyfile`); `panel/railway.json` apunta a ese Dockerfile.
- Railway termina el HTTPS; el servidor además envía `Strict-Transport-Security`.
- **No indexable:** `<meta name="robots" content="noindex, nofollow">`, `public/robots.txt` con `Disallow: /` y el encabezado `X-Robots-Tag`.
- **Encabezados de seguridad:** `Content-Security-Policy` (sin scripts en línea; por eso el build desactiva `inlineCritical`), `X-Frame-Options: DENY`, `X-Content-Type-Options`, `Referrer-Policy`, `Permissions-Policy`.
- Probar en local: `docker build -t knock-panel panel && docker run --rm -p 8080:8080 knock-panel` y `curl -i http://localhost:8080/`.
- Variables de Railway: `PORT` (la pone Railway) y las de «Configuración del despliegue».

## Acceso y sesión (spec 023)
- **Entrada:** celular con Firebase (SMS y reCAPTCHA), ID token a `POST /api/v1/panel/sesion/celular` y TOTP en `/totp`. `/activar#token=…` (o `/activacion#token=…`, que es lo que imprime hoy el backend) da de alta el segundo factor; el token se borra de la URL antes de arrancar Angular.
- **Sesión:** `core/auth/` guarda token y permisos solo en memoria; Firebase usa `inMemoryPersistence`. La renovación va con la cookie `HttpOnly` y se serializa entre pestañas con Web Locks; a los 15 minutos de inactividad se cierra.
- **Rutas:** `sessionGuard` exige sesión; `permisosGuard` exige `data.permiso` y **deniega** la ruta que no lo declara. El menú (`core/layout/menu.ts`) solo muestra lo permitido; una pantalla nueva pone ahí su `path`.
- **API:** los servicios usan el cliente generado en `src/app/api/` (`python panel/tool/generar_cliente_api.py`, Java 11+; `--check` compara). No se edita a mano: `test:architecture` verifica su manifiesto. Importa cada archivo directo (`api/api/…`, `api/model/…`), no el barril `api/index`, que mete todos los servicios en el paquete inicial.
- **Textos:** `src/locale/es.ts` y `en.ts` (misma forma), inyectados con `TEXTS`.

## Configuración del despliegue (la hace una persona)
El panel lee `/config.json` al arrancar; `Caddyfile` lo arma con variables de Railway (ninguna es un secreto):

| Variable | Valor |
|---|---|
| `KNOCK_API_URL` | Origen `https://…` del gateway, sin ruta |
| `KNOCK_FIREBASE_API_KEY`, `KNOCK_FIREBASE_AUTH_DOMAIN`, `KNOCK_FIREBASE_PROJECT_ID`, `KNOCK_FIREBASE_APP_ID` | Configuración de la app **web** del mismo proyecto de Firebase que valida el backend (`Firebase:ProjectId`) |

Además: en `knock-backend`, la variable de Terraform `panel_origin` (`Cors:Panel:Origen`) con el origen exacto del panel, y en Firebase el dominio del panel entre los dominios autorizados y el proveedor de teléfono activo.

## Pantallas de negocio
- **Revisión (spec 043):** `features/revision-de-verificaciones-y-reportes/` (`/revision/verificaciones` con `verification:review` y `/revision/reportes` con `reports:resolve`). **Las fotos** se piden una a una con «Ver foto» (backend 053, VER-06: el servidor las descifra y audita quién las ve) y viven solo en memoria como dirección `data:` hasta que vence el enlace de 5 minutos; el servicio descarta la ruta firmada y conserva solo el pase (enmienda 2026-11-30 de la spec 043, sin firma).
- **Catálogo (spec 044):** `features/catalogo-de-oficios/` (`/catalogo`, `/catalogo/pedidos` y `/catalogo/espera`, con `catalog:manage`). Al editar, un parámetro vacío significa «no cambiar», así que no se puede borrar uno ya puesto.
- **Piezas comunes (`shared/`):** `RequestState` (petición, fallo y espera por `Retry-After`), `CursorList` (páginas por cursor sin repetidos), `app-request-status` (carga, vacío, error, sin conexión y espera) y `confirmAction` (confirmación antes de cambiar estado).

## Lo que falta
- Pantallas de opiniones y métricas; ver las fotos de verificación (falta un paso de descifrado en el backend).
- E2E con Firebase y la API reales (cuenta de semilla con TOTP), mutación con StrykerJS y comprobación de los encabezados en el entorno desplegado.

## Comandos
```bash
cd panel && npm ci && npm run lint && npm test && npm run build
cd panel && npx playwright install chromium && npm run e2e
```
`npm test` corre las pruebas de Angular (Vitest) y las de las reglas de lint (`node --test`).
