# Tareas 049 — Certificado y dispositivo en observación

> **Estado:** T-01 a T-03 hechas y T-04 parcial en `feature/KNOCK-288-seguridad-movil` (2026-12-02); falta la pantalla de diagnóstico (CA-11) y T-05. Lo que agrega la enmienda «fijación activable y política de teléfono modificado» está sin firmar.

| Tarea | Qué se hace | Cubre | Depende de | Estado |
|---|---|---|---|---|
| T-01 | Confirmar el supuesto, anotar la cadena y armar el juego de raíces | CA-06 | Aprobación | hecha: cadena del 2026-12-02 (hoja, Microsoft TLS G2 RSA CA OCSP 04, Microsoft TLS RSA Root G2, DigiCert Global Root G2) cubierta por 8 raíces (`core/red/raices_de_confianza.dart`); prueba `CA_049_06`; comprobación en vivo `coincide` |
| T-02 | Comprobación aparte e interruptor | CA-01 a CA-05 | T-01 | hecha (`core/red/fijacion_tls.dart`, `observacion_tls.dart`; pruebas `CA_049_01` a `CA_049_04`; la fijación activable es CA-E01 a CA-E08 de la enmienda) |
| T-03 | Señales de teléfono o app modificados | CA-07 a CA-09 | Aprobación | hecha (`IntegridadDeDispositivo.kt`, canal `knock/integridad`, `core/plataforma/integridad_dispositivo.dart`; pruebas `CA_049_07` y `CA_049_08`; la política es CA-E09 a CA-E11) |
| T-04 | Almacén local, diagnóstico y prueba de que no cambia nada fuera de la comprobación | CA-10 a CA-12 | T-02, T-03 | parcial: almacén `knock.observacion` y su borrado al cerrar sesión; falta la pantalla de diagnóstico (CA-11) |
| T-05 | Recorrido en teléfono, resultados, gates y `Memoria.md` | §11 | T-04 | pendiente |
