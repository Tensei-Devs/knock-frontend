# Tareas 048 — Capturas y bloqueo local

> **Estado:** parte A (T-01 y T-02) hecha en la rama `feature/KNOCK-266-secure-window-screens`; parte B (T-03 a T-05) hecha en `feature/KNOCK-288-seguridad-movil` (2026-12-02); T-06 (recorrido en teléfono) sigue pendiente.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Puerto, contador y método `ventanaSegura` del canal `knock/pantalla`, con su interruptor | CA-03 a CA-06 | Aprobación y enmiendas 016 y 018 firmadas | hecha (`core/plataforma/ventana_segura.dart`, `core/config/bloqueo_de_capturas.dart`; pruebas `test/core/plataforma/ventana_segura_test.dart`, `test/core/widgets/pantalla_sensible_test.dart` y `CA_048_06` en `visita_test.dart`) |
| T-02 | Aplicarlo a las pantallas de §7 | CA-01, CA-02 | T-01 | hecha (`core/widgets/pantalla_sensible.dart` en la app y en la maqueta; prueba `test/features/maqueta/ventana_segura_maqueta_test.dart`) |
| T-03 | Revisar `local_auth` (licencias, OSV, mantenimiento) y preparar Android | §9 · CA-15 | Aprobación y enmienda 028 firmada | hecha: `local_auth` 3.0.2 (BSD-3-Clause) y sus 4 paquetes de plataforma, `FlutterFragmentActivity`, tema AppCompat y `USE_BIOMETRIC`; en `Memoria.md`; su `pkg:pub` en `ci-pr.yml` (protegido) queda por autorizar |
| T-04 | Autenticador, ajuste y pantalla de bloqueo | CA-07 a CA-10, CA-12 | T-03 | hecha (`core/plataforma/autenticador_local.dart`, `core/sesion/bloqueo_local.dart`, `features/cuenta/presentation/bloqueo/` y `widgets/seccion_bloqueo.dart`; pruebas `CA_048_07` a `CA_048_12` en `test/features/cuenta/bloqueo_local_test.dart`) |
| T-05 | Cierre de sesión, privacidad y accesibilidad | CA-11, CA-13, CA-14 | T-04 | hecha (pruebas `CA_048_11`, `CA_048_13` y `CA_048_14`; falta la mención en el aviso de privacidad de la landing, spec 004) |
| T-06 | Recorrido en teléfono, compilación de demostración, gates y `Memoria.md` | §8, §11 | T-02, T-05 | pendiente |
