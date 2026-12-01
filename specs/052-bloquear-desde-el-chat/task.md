# Tareas 052 — Bloquear desde el chat

> **Estado:** pendientes; se activan cuando la spec esté Aprobada, backend 066 también y una persona lo indique.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Repositorio y errores de bloquear, deshacer y listar bloqueos de chat | §4 · CA-04, CA-06 a CA-08 | Aprobación y backend 066 | hecha contra el contrato (2026-11-28): `ReportesRepositoryApi` implementa `BloqueosDeChatRepository` (`bloquearConversacion`, `desbloquearPorId`, `bloqueadosDesdeChat` con 20 por página); 404 y 422 dan el mismo `NoEncontradoFailure`. Pruebas: `test/features/reportes/bloqueos_de_chat_test.dart`. Sin backend 066 desplegado |
| T-02 | Interruptor y menú del chat con confirmación | CA-01 a CA-03, CA-12 | T-01 | hecha: interruptor `BLOQUEO_EN_CHAT` en `core/config/bloqueo_en_chat.dart`; «Bloquear» para los dos roles en el menú de `conversacion_real.dart` y confirmación con «Sí, bloquear» deshabilitado mientras responde (`bloqueo_de_chat_real.dart`). Apagado, el menú es el de la 047 |
| T-03 | Aviso con «Deshacer», relectura y sección de chat en la lista | CA-05, CA-09 | T-02 | hecha: aviso con «Deshacer» de 10 s (`SnackBar` con `persist: false`), relectura única de la conversación y sección «Bloqueadas desde un chat» en el Centro de ayuda (`BloqueadosDesdeChatReales`) |
| T-04 | Privacidad, textos es/en y accesibilidad | CA-10, CA-11 | T-02 | hecha: sin disco, registros ni caché (`/me/bloqueos` fuera de la caché de respuestas), textos es/en en el ARB (`bloqueoChat*` y las `bloqueos*` que ya existían), accesibilidad y 200 % en la lista |
| T-05 | Gates, `Memoria.md` y recorrido con dos cuentas | §11 | T-03, T-04 | parcial: `flutter analyze`, `dart format`, `flutter test`, `sdd_lint --trace 052` y `codemap.py --check` en verde; `Memoria.md` al día. Falta el recorrido con dos cuentas contra backend 066 desplegado |
