# Tareas 050 — App Check en la app

> **Estado:** en curso (2026-11-30). Dependencia `firebase_app_check` agregada (EXC-002 ampliada con autorización de José); falta la configuración manual en Firebase y el recorrido con microG. 2026-12-02: con `DIAGNOSTICO_SEGURIDAD=true` la app anota en `knock.observacion` si hubo token (spec 050, §5; pruebas en `test/core/plataforma/integridad_dispositivo_test.dart`). El código de App Check no se reescribió; para activarlo basta `--dart-define=APP_CHECK=true` y que el servidor tenga `AppCheck__Modo`.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Revisar y agregar la dependencia | §9 | Aprobación | hecha: `firebase_app_check` 0.5.2 y sus dos paquetes (`_platform_interface`, `_web`), BSD-3; EXC-002 ampliada; falta su `pkg:pub` en `ci-pr.yml` (protegido) |
| T-02 | Puerto, interruptor, proveedores y encabezado | CA-01 a CA-03, CA-06, CA-08 | T-01 | hecha: interruptor, puerto, encabezado y proveedores (Play Integrity en publicación, depuración solo en depuración) con pruebas CA_050_01 a CA_050_03, CA_050_06 y CA_050_08 |
| T-03 | Falla abierta, tiempos y privacidad | CA-04, CA-05, CA-07 | T-02 | hecha contra un proveedor falso: pruebas CA_050_04, CA_050_05 y CA_050_07 |
| T-04 | Configuración manual (líder) | §10 | T-01 | pendiente |
| T-05 | Recorrido con microG, gates y `Memoria.md` | CA-09 · §11 | T-03, T-04 | pendiente |
