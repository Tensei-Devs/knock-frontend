# Knock — app móvil (Flutter)

App de Knock para clientes y técnicos. Base creada en TT-MOB-01 (KNOCK-24): Clean Architecture por función, Riverpod, go_router y la barra inferior de la maqueta. Tema claro y oscuro con la paleta de la maqueta y textos en español e inglés desde TT-MOB-02 (KNOCK-25).

## Requisitos
- **Flutter 3.47.7 (canal stable) · Dart 3.13.5.** Es la versión mínima (`pubspec.yaml`); el CI y la publicación usan Flutter 3.47.9.
- Android SDK con un emulador (la verificación de TT-MOB-01 es en Android). iOS se genera, pero compilarlo requiere macOS.
- Para llamar a la API: `--dart-define=KNOCK_API_URL=...` (ver «API y cliente generado»). Java 11+ solo si regeneras el cliente.

## Correr la app
```bash
cd app
flutter pub get
flutter emulators --launch <id_del_emulador>   # o abre uno desde Android Studio
flutter run
```
Por omisión la app se compila en modo maqueta (`MODO_MAQUETA`, spec 045), con la interfaz de la maqueta; lo que sigue describe la app con `--dart-define=MODO_MAQUETA=false`. La cuenta empieza como cliente (4 pestañas), en español y con el tema del sistema (Automático). En **Mi cuenta → Configuración** (`/cuenta/configuracion`, HU-052) se eligen el idioma (Español · English) y el tema (Automático · Claro · Oscuro); el cambio se ve al momento y se conserva al cerrar y abrir la app. Fuera de release (`!kReleaseMode`), Mi cuenta muestra además el interruptor «Modo técnico (prueba)», que agrega la pestaña **Trabajo** hasta que el rol llegue con la sesión real.

## Tema
- `lib/core/tema/colores.dart`: tokens de la maqueta (`css/knock.css`) en claro y oscuro, y los `ColorScheme` completos.
- `lib/core/tema/tema.dart`: `temaClaro` y `temaOscuro` (Material 3, fuente Nunito).
- `lib/core/tema/contraste.dart`: relación de contraste WCAG 2.x; `test/core/tema/contraste_test.dart` exige ≥ 4.5:1 en cada par `onX`/`X`.
- **Regla de contraste:** estos pares no llegan a 4.5:1 y **no** se usan para texto ni para botones: en claro, `amber` (#E9682D) como texto sobre crema o blanco, y blanco sobre `amber`; en oscuro, `mut`, `navy` o `amber` sobre `navybg`, y `amber` sobre `navy-soft`. Para texto naranja usa `ColoresClaro.amberInk`; sobre `amber` va tinta (`onPrimary`). Usa siempre los colores de `Theme.of(context).colorScheme`, no colores sueltos.
- **Fuente:** Nunito 400 a 900 empaquetada en `assets/fonts/nunito/` con su licencia (`OFL.txt`, SIL Open Font License 1.1). No se usa `google_fonts` ni se descarga nada en tiempo de ejecución.

## Preferencias guardadas (HU-052)
- `lib/core/preferencias/`: `preferenciasProvider` (estado) y `AlmacenPreferencias` (dónde se guarda). Tema e idioma se guardan en `knock.preferencias.tema` (`automatico`, `claro`, `oscuro`) y `knock.preferencias.idioma` (`es`, `en`) con `shared_preferences`, que **no está cifrado**: nunca guardes ahí tokens ni datos de la cuenta (van en almacenamiento seguro). `test/core/preferencias/arquitectura_preferencias_test.dart` falla si una carpeta de `lib/` distinta de `core/preferencias/` y `core/cache/` (spec 010) importa `shared_preferences`.
- `main()` espera `crearAlmacenDeArranque()` antes de `runApp` para que el primer cuadro ya tenga lo guardado. Un valor guardado inválido usa el valor por defecto (español, Automático) y un fallo del almacenamiento no rompe la app ni se registra.
- En pruebas: `SharedPreferences.setMockInitialValues({...})` en cada prueba. Sin override, `almacenPreferenciasProvider` es un almacén en memoria.

## Idiomas (ARB)
- Español es el idioma fuente (`lib/l10n/app_es.arb`, plantilla y respaldo) e inglés el segundo (`lib/l10n/app_en.arb`). Configuración en `l10n.yaml`.
- **Agregar un texto:** 1) agrega la clave en `app_es.arb` (camelCase con prefijo, p. ej. `tabInicio`, `configuracionTema`) con su `@clave.description`; 2) agrega la misma clave en `app_en.arb`; 3) corre `flutter gen-l10n`; 4) úsalo con `AppLocalizations.of(context).<clave>`. Nunca escribas un texto visible directo en un widget.
- `lib/l10n/generado/` es la salida de `flutter gen-l10n`: se versiona y **no se edita a mano**. Tras cambiar un ARB, `flutter gen-l10n` y `git status lib/l10n` deben quedar al día.
- `test/l10n/textos_desde_arb_test.dart` comprueba que ambos ARB tengan las mismas claves y que todo texto visible salga del ARB del idioma activo; al agregar una pantalla, agrégala a su recorrido.

## Pruebas y análisis
```bash
cd app
dart format --set-exit-if-changed lib test integration_test   # formato
flutter analyze --fatal-infos                   # análisis estático (debe decir «No issues found!»)
flutter test --coverage                         # unitarias y widget; cobertura en coverage/lcov.info (mínimo 50 %)
flutter test integration_test                   # E2E de humo; ver «Suite en un teléfono físico»
```

## Suite en un teléfono físico (KNOCK-293)

Corre los recorridos de `integration_test/` en un Android conectado por USB. No necesita cuenta, SMS ni backend.

**Requisitos**
- Windows con PowerShell, Flutter 3.47.7 y el SDK de Android (JDK incluido con Android Studio). `flutter doctor` sin errores en «Android toolchain».
- Teléfono con «Opciones de desarrollador» y «Depuración por USB» activadas, la computadora autorizada en el aviso del teléfono, pantalla encendida y desbloqueada durante toda la corrida. Si el teléfono pide confirmar la instalación por USB, hay que aceptarla.
- Cable USB de datos. `flutter devices` debe mostrar el teléfono.
- No hacen falta `google-services.json` ni `MAPS_API_KEY`: sin ellos compila y la suite usa una entrada ficticia (el mapa queda en blanco).

**Comandos** (desde la raíz del repositorio)
```powershell
cd app
flutter pub get
flutter devices                            # copia el id del teléfono
flutter test integration_test -d <id>
```
Debe terminar con `All tests passed!`: 7 pruebas aprobadas y 2 omitidas (`~2`): la medición de fluidez del mapa, que solo corre con `flutter drive --profile` (ver «Spike de Google Maps»), y el recorrido real (ver más abajo). No agregues `--dart-define`: cada recorrido fija lo que necesita. Cada archivo se compila e instala por separado, así que la corrida tarda varios minutos.

**Aviso:** la suite borra la sesión y las preferencias de Knock en ese dispositivo, y al terminar `flutter test` puede desinstalar la app (`app.knock.mobile`). No toca otras apps ni ajustes.

| Archivo | Qué recorre |
|---|---|
| `maqueta_recorrido_test.dart` | Previa, entrada con celular y código, pestañas, Configuración y aviso de privacidad |
| `flujos_ejemplo_test.dart` | Cliente con datos de ejemplo: comparar cotizaciones y confirmar la visita |
| `flujos_api_falsa_test.dart` | Con sesión en el almacenamiento seguro y API falsa: ver y elegir cotización, servidor caído y Reintentar, cerrar sesión |
| `tabs_navigation_test.dart` | App normal (sin maqueta): las pestañas, también la de técnico |
| `configuracion_test.dart` | App normal: idioma y tema guardados en el dispositivo |
| `mapa_rendimiento_test.dart` | Omitida con `flutter test` |
| `recorrido_real_test.dart` | Opcional, contra el backend de desarrollo: omitida sin sus `--dart-define` |

La API falsa (`test/soporte/api_falsa.dart`) y la entrada ficticia sustituyen a la red de la app y a Firebase Phone Auth: la suite no escribe en dev. No prueba el SMS real, el backend desplegado, la cámara, la ubicación ni las notificaciones.

## Recorrido real contra el backend de desarrollo (KNOCK-100)

`integration_test/recorrido_real_test.dart` recorre la app en un teléfono contra el backend de **desarrollo**, sin reemplazos: cliente entra, edita su perfil, explora y busca, usa el asistente; el técnico entra, se registra si falta y enciende «Disponible hoy»; el cliente crea una solicitud con foto (en ese orden, porque el reparto solo llega a quien ya está disponible); el técnico la ve, chatea y cotiza; el cliente elige, ve el código, contesta el chat; el técnico confirma la llegada y termina; el cliente califica y se cancela lo que quede abierto.

Después (pasos 19 a 28) prueba lo agregado en la cuenta: preferencias de avisos por categoría y consentimiento de promociones (se cambian, se comprueban con una lectura nueva al servidor y se restauran), exportación de datos, «Usar en mi solicitud» del asistente, el recordatorio de visita en la bandeja (se omite con su motivo si el servidor no lo genera en 3 minutos) y «Dejar de ser técnico» con la cuenta de cliente conservada. Dentro de los pasos 10 y 14 se anotan aparte «Usar borrador» al cotizar y «Sugerir respuesta» en el chat. Los pasos 25 a 28 usan una **cuenta desechable** con un tercer número de prueba: registro sin datos precargados, eliminación programada y cancelada, «Eliminar ahora» (verifica que se cierra la sesión y se vuelve a la previa) y un inicio de sesión posterior que debe ser rechazado. Sin ese tercer número se omiten, nunca se simulan.

Es **opcional**: sin los cuatro `E2E_*` se omite (así queda en el CI) y se niega a correr si los números no son del rango ficticio `55555550..`, si la URL no es la de desarrollo o con `MODO_MAQUETA=false`.

**Requisitos**
- Los de «Suite en un teléfono físico» y `app/android/app/google-services.json` (no se versiona).
- Dos números de prueba de Firebase Phone Auth (`+52` y 10 dígitos del rango ficticio), uno para el cliente y otro para el técnico. `appVerificationDisabledForTesting` solo se activa en el arnés de la prueba.
- Un archivo JSON **fuera del repositorio** con `KNOCK_API_URL`, `E2E_CLIENTE_NUMERO`, `E2E_CLIENTE_CODIGO`, `E2E_TECNICO_NUMERO`, `E2E_TECNICO_CODIGO` y, si se quieren probar, `SUBIDA_DE_FOTOS`, `SUGERENCIA_OFICIO`, `ASISTENTE_IA` en `"true"`. `E2E_CP` (por omisión `42800`) es el código postal de ambas cuentas. `EXPORTACION_DE_DATOS` en `"true"` para el paso 21. Para los pasos 25 a 28, `E2E_NUEVO_NUMERO` y `E2E_NUEVO_CODIGO` (otro número del rango ficticio, distinto de los dos anteriores; si el servidor no deja volver a usar un número eliminado, cambia el número en cada corrida). No actives `NOTIFICACIONES_PUSH`: el diálogo de permiso del sistema detiene la prueba.

```powershell
cd app
flutter test integration_test/recorrido_real_test.dart -d <id> --dart-define-from-file=<ruta>\e2e.json
```

Puede correrse a cualquier hora, sin cruzar la medianoche entre los pasos 07 y 15 (la visita se pide y se confirma el mismo día). El paso 23 arma su propia visita con la cita poco más de 1 h adelante, hoy o mañana según la hora, espera en la bandeja el recordatorio de 1 h (spec 050) y la cancela al final. Corre con la pantalla encendida y sin conceder el permiso de ubicación. Al final se imprime el resumen `E2E [OK|FALLO|OMITIDO|DATO]` por paso; un paso se omite si falta lo que debía dejar otro. No se guardan capturas ni se imprimen números o códigos.

**Deja en desarrollo:** el nombre y la colonia de las dos cuentas, una dirección ficticia, el perfil de técnico y, según hasta dónde llegue, la solicitud (con la marca «[prueba automatizada]»), mensajes, cotización, visita y opinión. Una visita en curso o terminada ya no se puede cancelar.

**No automatiza:** el SMS real y reCAPTCHA/Play Integrity, la cámara y el selector de fotos del sistema (se entrega una imagen generada; la subida sí es real), los permisos del sistema, ubicación y mapa, notificaciones push (también la suscripción a los temas de FCM y el recordatorio como push), abrir mapas, teléfono o WhatsApp y la verificación de identidad (selfie e INE). Esas verificaciones se hacen a mano; `_herramientas\evaluacion\ejecutar_evaluacion.ps1 -Interactivo` las guía y anota el resultado.

## Bloqueo de dependencias de Android

Las versiones que entran en la app están fijadas en `android/gradle.lockfile` (rutas de compilación y de ejecución de `debug`, `profile` y `release`). Si lo que resuelve Gradle no coincide, la compilación falla. El archivo guarda solo grupo, nombre y versión, así que sirve igual en Windows y en Linux. Los artefactos del motor de Flutter (`io.flutter:*`) quedan fuera: los fija la versión de Flutter.

Hay que actualizarlo cuando cambia `pubspec.lock` (un complemento puede traer otras dependencias), la versión de Flutter, la de los complementos de Gradle o las dependencias de `android/app/build.gradle.kts`:

```bash
cd app && flutter pub get && flutter build apk --debug --config-only
cd android && ./gradlew :app:dependencies --write-locks   # en Windows: .\gradlew.bat
cd .. && flutter build apk --debug                        # comprobación
```

Se revisa el cambio de `android/gradle.lockfile` y se versiona junto con lo que lo provocó.

## API y cliente generado (spec 006)
- El contrato vive en `../contracts/openapi.v1.json` (copiado de knock-backend) y el cliente Dart en `packages/knock_api/`. **Ninguno se edita a mano.**
- Regenerar tras actualizar el contrato (desde la raíz del repositorio; Python 3.11+ y Java 11+):
  ```bash
  python app/tool/generar_cliente_api.py          # escribe app/packages/knock_api/
  python app/tool/generar_cliente_api.py --check  # exit 1 si el cliente no corresponde al contrato
  python -m unittest app/tool/test_generar_cliente_api.py
  ```
  El script descarga openapi-generator-cli 7.27.0 (verificado por SHA-256) y normaliza el contrato de OpenAPI 3.2 a 3.1 en memoria, porque el generador no acepta 3.2.
- `test/api/cliente_generado_test.dart` falla en `flutter test` si el cliente se editó a mano o el contrato cambió sin regenerar.
- La URL base se pasa al compilar; sin ella las llamadas fallan con un error claro:
  ```bash
  flutter run --dart-define=KNOCK_API_URL=https://knock-gateway.happyground-f62473c9.westus.azurecontainerapps.io
  ```
  Solo se acepta `https` (o `http` hacia `localhost`, `127.0.0.1` o `10.0.2.2` para el backend local). HTTP solo por `lib/core/red/` (`clienteApiProvider`, `authApiProvider`).

## Entrada con celular (KNOCK-228)
Flujo: «Escribe tu celular» (10 dígitos, +52 fijo, aviso aceptado) → Firebase Phone Auth envía el SMS → «Escribe el código» (6 dígitos, reenviar a los 60 s) → Firebase verifica y entrega el ID token → la app lo canjea con el **cliente generado** en `POST /api/v1/auth/firebase` con `{ firebaseIdToken, deviceId, aceptaAviso: true, dispositivo }` → los tokens se guardan **solo** en `flutter_secure_storage` (Keystore/Keychain) → Inicio.

- `deviceId`: UUID v4 que genera la app la primera vez y guarda en almacenamiento seguro. `dispositivo`: solo el sistema («Android», «iOS»), nunca el nombre que la persona le puso al teléfono.
- Respuestas: 200/201 (`esNuevo`, `perfilCompleto`), 403 `account_suspended`, 409, 422 y 429 se muestran con su texto del ARB (es/en). Código en `lib/core/sesion/` y `lib/features/entrada/`.
- **Configuración de Firebase (la entrega el líder; no se versiona):** copia el archivo a `app/android/app/google-services.json` (está en `.gitignore`). Gradle aplica el plugin `com.google.gms.google-services` solo si el archivo existe; sin él la app compila igual y la entrada muestra «La verificación por SMS no está disponible en esta versión de la app». En la consola de Firebase debe estar registrada la app `app.knock.mobile` con tu SHA-1 de depuración (comando en el spike de Maps, abajo) y Phone Auth activado; para no gastar SMS usa los **números de prueba** de Firebase.
- Probar en el emulador (imagen con Google Play):
  ```bash
  cd app
  # 1) coloca android/app/google-services.json  2) emulador encendido
  flutter run --dart-define=KNOCK_API_URL=https://knock-gateway.happyground-f62473c9.westus.azurecontainerapps.io
  ```
  Escribe el número de prueba (10 dígitos) y su código fijo. Si el backend responde 401, revisa que el proyecto de Firebase de la app sea el mismo que valida la API.

## Spike de Google Maps (TT-MOB-04, desechable)
Pantalla de prueba con 50 pines ficticios alrededor de Tula de Allende, agrupación nativa y botón «Mi ubicación». No está en el router ni en `main.dart`: tiene su propio punto de entrada.

1. **Clave (solo Android).** La crea y custodia el líder en el proyecto de Firebase (restringida a `app.knock.mobile` + tu SHA-1 de depuración y solo a Maps SDK for Android) y te la pasa por un canal privado. Agrégala a `app/android/local.properties` (ignorado por git) en una línea `MAPS_API_KEY=<tu clave>`, o expórtala como variable de entorno `MAPS_API_KEY`. **Nunca** la escribas en el manifiesto, en Dart, en un PR ni en un chat con IA. Tu SHA-1: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`.
2. **Correr.** Emulador con imagen «Google APIs» o «Google Play» (sin Play services el mapa no carga):
   ```bash
   cd app
   flutter run -t lib/main_spike_mapa.dart
   ```
3. **Medir la fluidez (TC-TT-MOB-04-01).** Solo en un Android físico (el modo *profile* no corre en emulador):
   ```bash
   flutter drive --profile --driver=test_driver/perf_driver.dart --target=integration_test/mapa_rendimiento_test.dart
   ```
   El resumen queda en `build/mapa_rendimiento.timeline_summary.json`.

Sin clave la app compila igual (`flutter build apk --debug`, como en el CI); solo el mapa queda en blanco. Resultados: `docs/spikes/TT-MOB-04-google-maps.md`.

## Estructura
```
lib/
  main.dart            arranque con ProviderScope
  app.dart             MaterialApp.router con tema, idioma y delegados
  core/
    router/            GoRouter con StatefulShellRoute, barra inferior y redirect por rol
    preferencias/      preferenciasProvider (tema e idioma, en memoria)
    sesion/            sesión: Firebase Phone Auth, canje con la API, tokens en almacenamiento seguro (KNOCK-228) y esTecnicoProvider
    tema/              paleta, ThemeData claro y oscuro, contraste WCAG
    widgets/           widgets compartidos entre features
    errores/           Failure tipados (incluye los errores de la API)
    red/               cliente generado, URL base y mapeo de errores (spec 006)
  l10n/                ARB es/en y generado/ (salida de gen-l10n)
  features/<función>/  inicio, explorar, actividad, trabajo, cuenta, entrada, visita y las demás
    presentation/      pantallas y controladores
    domain/            Dart puro (entidades, casos de uso, interfaces)
    data/              repositorios con el cliente generado
assets/fonts/nunito/   Nunito 400-900 y OFL.txt
test/                  pruebas unitarias y de widget (soporte/: arnés compartido)
integration_test/      recorridos en dispositivo (el CI no los ejecuta)
```
Reglas de capas y convenciones: `AGENTS.md` y la skill `flutter-clean-architecture`. Una feature no importa `data/` ni `domain/` de otra; lo compartido va a `core/`.
