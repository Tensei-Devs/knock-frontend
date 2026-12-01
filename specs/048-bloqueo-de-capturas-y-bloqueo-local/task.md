# Tareas 048 — Capturas y bloqueo local

> **Estado:** parte A (T-01 y T-02) hecha en la rama `feature/KNOCK-266-secure-window-screens`; la parte B (T-03 a T-05) y T-06 siguen pendientes.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Puerto, contador y método `ventanaSegura` del canal `knock/pantalla`, con su interruptor | CA-03 a CA-06 | Aprobación y enmiendas 016 y 018 firmadas | hecha (`core/plataforma/ventana_segura.dart`, `core/config/bloqueo_de_capturas.dart`; pruebas `test/core/plataforma/ventana_segura_test.dart`, `test/core/widgets/pantalla_sensible_test.dart` y `CA_048_06` en `visita_test.dart`) |
| T-02 | Aplicarlo a las pantallas de §7 | CA-01, CA-02 | T-01 | hecha (`core/widgets/pantalla_sensible.dart` en la app y en la maqueta; prueba `test/features/maqueta/ventana_segura_maqueta_test.dart`) |
| T-03 | Revisar `local_auth` (licencias, OSV, mantenimiento) y preparar Android | §9 · CA-15 | Aprobación y enmienda 028 firmada | pendiente |
| T-04 | Autenticador, ajuste y pantalla de bloqueo | CA-07 a CA-10, CA-12 | T-03 | pendiente |
| T-05 | Cierre de sesión, privacidad y accesibilidad | CA-11, CA-13, CA-14 | T-04 | pendiente |
| T-06 | Recorrido en teléfono, compilación de demostración, gates y `Memoria.md` | §8, §11 | T-02, T-05 | pendiente |
