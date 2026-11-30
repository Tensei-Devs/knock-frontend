# Tareas 050 — App Check en la app

> **Estado:** en curso (2026-11-30). Falta la dependencia `firebase_app_check`: necesita autorización para ampliar la excepción de licencias. Sin ella, `APP_CHECK` encendido no manda nada.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Revisar y agregar la dependencia | §9 | Aprobación | pendiente: `firebase_app_check` 0.5.2 agrega tres paquetes (`firebase_app_check`, `_platform_interface`, `_web`) fuera de la lista de EXC-002 |
| T-02 | Puerto, interruptor, proveedores y encabezado | CA-01 a CA-03, CA-06, CA-08 | T-01 | parcial: interruptor, puerto y encabezado con pruebas CA_050_01 a CA_050_03 y CA_050_08; faltan los proveedores (Play Integrity y depuración, CA-06) |
| T-03 | Falla abierta, tiempos y privacidad | CA-04, CA-05, CA-07 | T-02 | hecha contra un proveedor falso: pruebas CA_050_04, CA_050_05 y CA_050_07 |
| T-04 | Configuración manual (líder) | §10 | T-01 | pendiente |
| T-05 | Recorrido con microG, gates y `Memoria.md` | CA-09 · §11 | T-03, T-04 | pendiente |
