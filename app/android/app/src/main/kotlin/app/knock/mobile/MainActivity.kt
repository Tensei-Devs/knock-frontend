package app.knock.mobile

import android.app.UiModeManager
import android.os.Build
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: lo exige local_auth para mostrar el diálogo del
// sistema (spec 048, parte B). Los canales siguen igual.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Spec 049, parte B: señales locales en su propio canal.
        IntegridadDeDispositivo.registrar(this, flutterEngine.dartExecutor.binaryMessenger)
        // Spec 016, R-18: la pantalla de la visita apaga la miniatura de la vista
        // de tareas recientes (Android 13+) para que el código no quede ahí.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "knock/pantalla")
            .setMethodCallHandler { llamada, resultado ->
                when (llamada.method) {
                    "capturaEnRecientes" -> {
                        val permitir = llamada.arguments as? Boolean ?: true
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            setRecentsScreenshotEnabled(permitir)
                        }
                        resultado.success(null)
                    }
                    // Spec 048, parte A: las pantallas sensibles marcan la
                    // ventana como segura (sin capturas, grabaciones ni vista
                    // previa en recientes). Dart lleva la cuenta de pantallas y
                    // solo manda `true` al entrar a la primera y `false` al
                    // salir de la última.
                    "ventanaSegura" -> {
                        val segura = llamada.arguments as? Boolean
                        if (segura == null) {
                            resultado.error("argumento", "se esperaba un booleano", null)
                            return@setMethodCallHandler
                        }
                        if (segura) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        resultado.success(null)
                    }
                    // El modo de noche de ESTA app (no el del teléfono): 0 sigue
                    // al sistema, 1 claro y 2 oscuro. Así el mapa nativo, que se
                    // oscurece con el modo de noche de Android, sigue el ajuste
                    // «Apariencia» de la app. Android 12 o superior.
                    "modoNoche" -> {
                        val modo = llamada.arguments as? Int ?: 0
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                            getSystemService(UiModeManager::class.java)
                                ?.setApplicationNightMode(
                                    when (modo) {
                                        1 -> UiModeManager.MODE_NIGHT_NO
                                        2 -> UiModeManager.MODE_NIGHT_YES
                                        else -> UiModeManager.MODE_NIGHT_AUTO
                                    },
                                )
                        }
                        resultado.success(null)
                    }
                    else -> resultado.notImplemented()
                }
            }
    }
}
