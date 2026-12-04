# Evaluación en un teléfono físico

Comandos para repetir la evaluación (pregunta M26). Todo se ejecuta desde `app/`.

## Antes de empezar

1. Teléfono con depuración por USB, desbloqueado, con red y en zona horaria **America/Mexico_City**. Con otra zona las citas se desplazan y fallan los pasos de visita.
2. `git switch main && git pull`, y anotar el commit (`git rev-parse --short HEAD`).
3. Archivo `e2e.json` fuera del repositorio con la URL de la API, los interruptores y los tres números de prueba de Firebase (cliente, técnico y cuenta desechable). El formato lo define `integration_test/soporte/config_recorrido_real.dart`. No activa `NOTIFICACIONES_PUSH`: el diálogo de permiso detiene la prueba.
4. Sin emulador ni otra compilación abiertos.

```powershell
flutter devices
adb -s <id> shell getprop persist.sys.timezone
```

## 1. Suite de integración sin servidor

```powershell
flutter test integration_test -d <id>
```

El recorrido real y la medición de fluidez del mapa aparecen como omitidos sin su configuración.

## 2. Recorrido contra el backend desplegado

Solo las funciones principales (pasos 01–18, incluido 17b):

```powershell
flutter test integration_test\recorrido_real_test.dart -d <id> --dart-define-from-file=<ruta>\e2e.json --name "^(0[1-9]|1[0-8])b? "
```

Completo (01–28, 17b y 23b). Los pasos 25–28 registran y **eliminan** la cuenta desechable; 24 deja de ser técnico con la cuenta técnica de prueba:

```powershell
flutter test integration_test\recorrido_real_test.dart -d <id> --dart-define-from-file=<ruta>\e2e.json
```

Cada paso imprime `E2E [OK]`, `[FALLO]` u `[OMITIDO]` con su motivo. La salida de Gradle puede incluir los valores de `--dart-define` codificados: no se publica sin redactarlos.

El acceso por teléfono tiene un límite de intentos en el servidor. Si aparece «Hiciste muchos intentos», se espera antes de repetir; no se cambia el límite para la prueba.

## 3. Instalar la versión de la tienda

```powershell
flutter run --release -d <id> --dart-define=KNOCK_API_URL=<url de la API> --dart-define=SUBIDA_DE_FOTOS=true --dart-define=ASISTENTE_IA=true --dart-define=SUGERENCIA_OFICIO=true --dart-define=BLOQUEO_EN_CHAT=true --dart-define=ENVIO_DE_VERIFICACION=true --dart-define=EXPORTACION_DE_DATOS=true --dart-define=NOTIFICACIONES_PUSH=true --dart-define=APP_CHECK=true
```

En una instalación por USB la verificación de App Check puede no superarse; el servidor no la exige.

También se puede instalar desde la pista interna de Google Play con una cuenta de verificación.

## 4. Comprobaciones a mano

El recorrido no las cubre.

| Comprobación | Cómo | Resultado esperado |
|---|---|---|
| Push con la app en segundo plano | Conceder el permiso, dejar la app en segundo plano y enviar un mensaje desde la otra cuenta | Llega el aviso, sin códigos ni direcciones, y al tocarlo abre la pantalla |
| Recordatorio como push | Confirmar una visita cercana y cerrar la app | Llega y abre la visita |
| Sesión persistente | Cerrar la app y volver a abrirla | Sigue la sesión |
| Foto o texto indebido | Guardar un servicio con texto indebido | Mensaje de rechazo y nada guardado |
| SMS real | Entrar con un número propio | Llega el SMS y se entra |
| Verificación de identidad | Enviar fotos con la cámara | La app muestra el estado |

## 5. Evidencia a guardar

Commit, modelo y versión de Android, fecha, resumen de pasos y capturas tomadas solo con Knock en primer plano. Las pantallas sensibles bloquean la captura.
