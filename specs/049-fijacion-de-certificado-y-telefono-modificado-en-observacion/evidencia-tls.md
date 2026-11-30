# Spec 049 · Parte A · Evidencia TLS

El 2026-11-29 UTC, el gateway de staging presentó una hoja de Azure Container Apps firmada por Microsoft TLS G2 RSA CA OCSP 04. OpenSSL validó el nombre de host y la cadena con el juego candidato como única fuente de raíces. La raíz elegida fue Microsoft TLS RSA Root G2 y el código de verificación fue 0. La comprobación abrió TLS, sin enviar una solicitud HTTP.

## Raíces candidatas de T-01

Los archivos provienen de los distribuidores de las autoridades, corresponden a certificados autofirmados y pasaron `openssl verify -check_ss_sig`. La cadena podría variar con futuras renovaciones. [Lista oficial de autoridades de Azure](https://learn.microsoft.com/en-us/azure/security/fundamentals/azure-certificate-authority-details).

| Raíz | SHA-256 | Vence |
|---|---|---|
| [DigiCertGlobalRootG2](https://cacerts.digicert.com/DigiCertGlobalRootG2.crt) | `CB3CCBB76031E5E0138F8DD39A23F9DE47FFC35E43C1144CEA27D46A5AB1CB5F` | Jan 15 12:00:00 2038 GMT |
| [DigiCertGlobalRootG3](https://cacerts.digicert.com/DigiCertGlobalRootG3.crt) | `31AD6648F8104138C738F39EA4320133393E3A18CC02296EF97C2AC9EF6731D0` | Jan 15 12:00:00 2038 GMT |
| [DigiCertTLSECCP384RootG5](https://cacerts.digicert.com/DigiCertTLSECCP384RootG5.crt) | `018E13F0772532CF809BD1B17281867283FC48C6E13BE9C69812854A490C1B05` | Jan 14 23:59:59 2046 GMT |
| [DigiCertTLSRSA4096RootG5](https://cacerts.digicert.com/DigiCertTLSRSA4096RootG5.crt) | `371A00DC0533B3721A7EEB40E8419E70799D2B0A0F2C1D80693165F7CEC4AD75` | Jan 14 23:59:59 2046 GMT |
| [Microsoft ECC Root Certificate Authority 2017](https://www.microsoft.com/pkiops/certs/Microsoft%20ECC%20Root%20Certificate%20Authority%202017.crt) | `358DF39D764AF9E1B766E9C972DF352EE15CFAC227AF6AD1D70E8E4A6EDCBA02` | Jul 18 23:16:04 2042 GMT |
| [Microsoft RSA Root Certificate Authority 2017](https://www.microsoft.com/pkiops/certs/Microsoft%20RSA%20Root%20Certificate%20Authority%202017.crt) | `C741F70F4B2A8D88BF2E71C14122EF53EF10EBA0CFA5E64CFA20F418853073E0` | Jul 18 23:00:23 2042 GMT |
| [Microsoft TLS ECC Root G2](https://www.microsoft.com/pkiops/certs/Microsoft%20TLS%20ECC%20Root%20G2.crt) | `87755CFE88BDB0D1099DCDED3EAE114BA976E664B3248EE3DC649E357F17E8A7` | Apr 10 20:58:59 2040 GMT |
| [Microsoft TLS RSA Root G2](https://www.microsoft.com/pkiops/certs/Microsoft%20TLS%20RSA%20Root%20G2.crt) | `6A170583DB584151E1C454EECA2A64CC5D8E484A5BD1156E720B4458654EE9E5` | Apr 10 18:43:51 2040 GMT |

## Decisión pendiente para CA-03

CA-03 requiere distinguir `no_coincide` (la cadena es válida para el sistema pero falla con el juego fijado) de `sin_dato` (el sistema tampoco la consideraría válida o hubo un fallo de conexión). La spec prescribe un solo socket extra y un `SecurityContext` sin raíces del sistema. `SecureSocket.connect` usa un solo contexto por conexión. La API de Dart expone el certificado del par y no expone la cadena completa para revisarla con el otro conjunto de raíces. Devolver verdadero desde `onBadCertificate` eludiría la validación exigida por CA-05. [SecureSocket.connect](https://api.dart.dev/dart-io/SecureSocket/connect.html) · [peerCertificate](https://api.dart.dev/dart-io/SecureSocket/peerCertificate.html).

Julián debe decidir si se permite validar la misma cadena con ambos almacenes en una sola conexión nativa, o si se permite una segunda conexión solo después de que falle la validación con las raíces fijadas. La enmienda firmada de decisiones aceptadas confirma D-01 a D-05. El interruptor de observación queda apagado al publicar y el diagnóstico se reserva para compilaciones de prueba del equipo. La clasificación de CA-03 y la comprobación con microG siguen pendientes. [Enmienda firmada en #207](https://github.com/Tensei-Devs/knock-frontend/pull/207).

Las señales de teléfono modificado están en la parte B (CA-07 a CA-09). El alcance de esta evidencia se limita a parte A.
