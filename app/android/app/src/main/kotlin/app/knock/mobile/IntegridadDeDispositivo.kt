package app.knock.mobile

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

/**
 * Spec 049, parte B: señales locales de teléfono o app modificados, en su propio
 * canal `knock/integridad` (no se mezcla con `knock/pantalla`, de la spec 048).
 * Todo sale de `PackageManager`, `ApplicationInfo` y `Build`: sin permisos
 * nuevos y sin enviar nada fuera del teléfono. Cada señal vale `si`, `no` o
 * `sin_dato`; son heurísticas que se pueden evadir.
 */
object IntegridadDeDispositivo {
    private const val TIENDA = "com.android.vending"

    private val rutasDeSu = listOf(
        "/system/bin/su",
        "/system/xbin/su",
        "/sbin/su",
        "/vendor/bin/su",
        "/system/sd/xbin/su",
        "/data/local/bin/su",
        "/data/local/xbin/su",
    )

    fun registrar(contexto: Context, mensajero: BinaryMessenger) {
        MethodChannel(mensajero, "knock/integridad").setMethodCallHandler { llamada, resultado ->
            if (llamada.method == "senales") {
                resultado.success(senales(contexto, llamada.argument<String>("firmaEsperada")))
            } else {
                resultado.notImplemented()
            }
        }
    }

    private fun senales(contexto: Context, firmaEsperada: String?): Map<String, String> = mapOf(
        "claves_de_prueba" to siONo { Build.TAGS?.contains("test-keys") },
        "binario_su" to siONo { rutasDeSu.any { File(it).exists() } },
        "app_depurable" to siONo {
            (contexto.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        },
        "firma_distinta" to firmaDistinta(contexto, firmaEsperada),
        "instalador" to instalador(contexto),
    )

    /** `si` / `no`; `sin_dato` si el bloque no se pudo calcular. */
    private fun siONo(bloque: () -> Boolean?): String = try {
        when (bloque()) {
            true -> "si"
            false -> "no"
            null -> "sin_dato"
        }
    } catch (e: Exception) {
        "sin_dato"
    }

    @Suppress("DEPRECATION")
    private fun firmaDistinta(contexto: Context, esperada: String?): String {
        val buscada = esperada?.replace(":", "")?.trim()?.lowercase()
        if (buscada.isNullOrEmpty()) return "sin_dato"
        return try {
            val paquete = contexto.packageName
            val firmas = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                contexto.packageManager
                    .getPackageInfo(paquete, PackageManager.GET_SIGNING_CERTIFICATES)
                    .signingInfo
                    ?.apkContentsSigners
            } else {
                contexto.packageManager
                    .getPackageInfo(paquete, PackageManager.GET_SIGNATURES)
                    .signatures
            }
            if (firmas == null || firmas.isEmpty()) return "sin_dato"
            val huellas = firmas.map { huellaSha256(it.toByteArray()) }
            if (huellas.contains(buscada)) "no" else "si"
        } catch (e: Exception) {
            "sin_dato"
        }
    }

    private fun huellaSha256(bytes: ByteArray): String =
        MessageDigest.getInstance("SHA-256").digest(bytes)
            .joinToString("") { "%02x".format(it) }

    /** `tienda`, `otro` o `sin_dato` (una instalación por adb no trae instalador). */
    @Suppress("DEPRECATION")
    private fun instalador(contexto: Context): String = try {
        val paquete = contexto.packageName
        val origen = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            contexto.packageManager.getInstallSourceInfo(paquete).installingPackageName
        } else {
            contexto.packageManager.getInstallerPackageName(paquete)
        }
        when {
            origen == null -> "sin_dato"
            origen == TIENDA -> "tienda"
            else -> "otro"
        }
    } catch (e: Exception) {
        "sin_dato"
    }
}
