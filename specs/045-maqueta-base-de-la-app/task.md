# Tareas 045 — Maqueta base de la app (reconstrucción visual simulada)

> **Estado:** en curso (estado al 2026-11-29). La capa existe, se fusionó con el PR #66 (2026-11-17) y la enmienda 2 la dejó encendida por defecto y sin franja de ejemplo; quedan T-06 (evidencia completa), T-07 y T-10. `docs/demo-maqueta/ESTADO.md` es la tabla pantalla → spec → estado.
> **Responsable por omisión:** José Julián Hernández Hernández.

| Tarea | Qué se hace | Depende de | Cubre | Estado |
|---|---|---|---|---|
| T-01 | Base común: componentes, estado simulado, textos `tr()`, rutas `/m/...`, transiciones y dependencias (KNOCK-274) | — | R-01, R-03 | hecha (fusionada en `sprint-05` con el PR #66, 2026-11-17) |
| T-02 | Pantallas del cliente (KNOCK-275) | T-01 | R-01, R-03 · CA-01 | hecha (fusionada en `sprint-05` con el PR #66, 2026-11-17) |
| T-03 | Pantallas del técnico (KNOCK-276) | T-01 | R-01, R-03 · CA-01 | hecha (fusionada en `sprint-05` con el PR #66, 2026-11-17) |
| T-04 | Mapa real, cobertura y animaciones (KNOCK-277) | T-01 | R-02, R-07 · CA-07 | hecha (fusionada en `sprint-05` con el PR #66, 2026-11-17) |
| T-05 | Bandera `MODO_MAQUETA` (encendida por defecto desde la enmienda 2, E-07), router condicionado y rótulo fijo de datos de ejemplo (retirado por E-08) | T-01 a T-04 | R-02 · CA-02, CA-03 | hecha (bandera y pruebas `CA_045_02`; `app/lib/core/config/modo_maqueta.dart` con `defaultValue: true`) |
| P-1 | Pruebas del diseño anterior: con la bandera apagada pasan sin tocarlas (95 regresiones, 0 preexistentes) | T-01 a T-04 | R-06 · CA-09 | hecha: 796 de 796 en checkout limpio |
| P-2 | Prueba de arquitectura: fuera de `features/maqueta/` solo se importa la fachada, y solo el router y la raíz | T-05 | R-01 · CA-04 | hecha (`maqueta_aislada_test.dart`) |
| P-3 | Pruebas de CA-06 (oscuro e inglés en 12 rutas, una por función) y CA-07 («reducir movimiento»: espera con fotograma fijo, mensajes sin fundido, app en modo maqueta) | T-04 | R-07 · CA-06, CA-07 | hecha (`maqueta_a11y_test.dart`; se comprobó que 3 de las 4 de CA-07 fallan si el código ignora el ajuste) |
| P-4 | Prueba de que el rótulo no tapa ningún texto ni elemento tocable (45 rutas × 5 escenarios de pantalla) | T-08 | CA-03 | retirada por la enmienda 2 (E-08): `rotulo_no_tapa_test.dart` ya no existe porque la franja de ejemplo se quitó de la maqueta |
| T-06 | Evidencia: recorrido de las 52 pantallas, gitleaks y CI en verde | P-1, P-2, P-3 | CA-01, CA-08, CA-09 | parcial (2026-11-16): 45 rutas montadas por prueba; builds debug con y sin la bandera compilan; gitleaks 8.30.1 sin hallazgos en `sprint-04..HEAD`; CI del PR #66 en `aab92ac`: App (formato, análisis, 830 pruebas, cobertura 67,7 % y build), gobernanza, contrato, SAST, Semgrep, Gitleaks y landing en verde; fallan solo puntos y SCA. **CA-01 sigue pendiente del recorrido físico en teléfono** |
| T-07 | `Memoria.md`, mapa de arquitectura y tabla pantalla → spec → estado (R-05) | T-06 | R-05 | pendiente |
| T-08 | Rótulo «Datos de ejemplo» sin tapar cabeceras ni acciones | T-05 | R-02 · CA-03 | retirada por la enmienda 2 (E-08): hecha el 2026-11-16 con una franja fija superior que la enmienda 2 quitó; `rotulo_no_tapa_test.dart` ya no existe |
| T-09 | Licencias de las dependencias nuevas en la lista del CI | T-01 | R-06 · CA-09 | aplicada (2026-11-16, autorizada por el Tech Lead): 6 paquetes añadidos a `allow-dependencies-licenses` y al alcance de EXC-002 (57 a 63), sin cambiar `creada` ni `vence`; falta confirmar el SCA en el CI |
| T-10 | Enmienda 1: conectar las pantallas de la maqueta a los endpoints reales, por fases (oficios y colonias, zona, sesiones; solicitudes; cotizaciones, elegir y visita) y mantener `ESTADO.md` como tabla pantalla → spec → estado | T-05 | R-05 · CA-10 a CA-12 | pendiente de aprobar la enmienda |
| T-11 | Enmienda 2026-12-01 (modo real sin simulación, KNOCK-288): REAL-02 alta de técnico sin sesión (`CA_288_01` a `CA_288_03`); REAL-03 insignias de Trabajo y Actividad del servidor y sin siembra (`CA_045_E03`); REAL-04 oficios del servidor con icono y color por defecto (`CA_045_E04`); REAL-05 foto del cliente con `PUT /me`, etiqueta de verificación y contactos en el almacén seguro (`CA_045_E05`); REAL-06 asistente sin sesión, push a la maqueta y versión del paquete (`CA_045_E06`); REAL-01 y REAL-07 prueba del router en modo tienda (`CA_045_E01` y `CA_045_E07`, `modo_tienda_test.dart`) | T-05, T-10 | R-02 · REAL-01 a REAL-07 · CA-E01 a CA-E07 | hecha en la rama `feature/KNOCK-288-modo-real-app` (2026-12-01); la versión de Mi cuenta usa `KNOCK_APP_VERSION` y el flujo de publicación (protegido) debe pasarla; falta el recorrido real contra el backend de desarrollo (`integration_test/recorrido_real_test.dart`) y el humo en teléfono |

## Definición de terminado
- Casos CA-01 a CA-09 cubiertos y CI en verde con resultados reales en el PR.
- Un par revisó el cambio, el PR usa la plantilla completa y `Memoria.md` está al día.
