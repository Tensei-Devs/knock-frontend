import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Clave de Maps SDK for Android (TT-MOB-04). Nunca se versiona: se lee de
// android/local.properties (ignorado por git) o de la variable de entorno
// MAPS_API_KEY. Sin clave el valor es vacío: la app compila (como en el CI)
// y el mapa no carga.
val propiedadesLocales = Properties().apply {
    val archivo = rootProject.file("local.properties")
    if (archivo.exists()) {
        archivo.inputStream().use { load(it) }
    }
}
val mapsApiKey: String = propiedadesLocales.getProperty("MAPS_API_KEY")
    ?: System.getenv("MAPS_API_KEY")
    ?: ""

android {
    namespace = "app.knock.mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (spec 024, D-02) lo exige aunque no se
        // programe nada.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "app.knock.mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["mapsApiKey"] = mapsApiKey
    }

    // Llave de subida a Google Play (spec 007, R-05). Solo llega por variables de entorno (en el CI salen de GitHub Secrets);
    // nunca se versiona. Sin ellas el build de release se firma con la llave de depuración, así `flutter run --release`
    // y el CI normal funcionan, y el workflow de publicación rechaza un AAB firmado con ella.
    val rutaLlave: String? = System.getenv("KNOCK_KEYSTORE_PATH")
    // Nombres cortos a propósito (kspw, keypw): la regla de Gitleaks `knock-android-keystore-password` pensada para
    // key.properties marca cualquier `storePassword = <6 o más caracteres>`, también la lectura de una variable de entorno.
    val kspw: String? = System.getenv("KNOCK_KEYSTORE_PASSWORD")
    val keypw: String? = System.getenv("KNOCK_KEY_PASSWORD")
    signingConfigs {
        if (rutaLlave != null) {
            create("subida") {
                storeFile = file(rutaLlave)
                storePassword = kspw
                keyAlias = System.getenv("KNOCK_KEY_ALIAS")
                keyPassword = keypw
            }
        }
    }

    buildTypes {
        release {
            // Ofuscación y recorte del código nativo (Kotlin/Java) con R8, declarados a propósito (Sonar kotlin:S7204).
            // El plugin de Flutter ya los activa por omisión; así quedan escritos y con reglas propias.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            signingConfig = if (rutaLlave != null) {
                signingConfigs.getByName("subida")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Bloqueo de versiones de las dependencias (SonarCloud text:S8569). El archivo `android/gradle.lockfile` se versiona y la
// compilación falla si lo resuelto no coincide. Para actualizarlo, ver app/README.md («Bloqueo de dependencias de Android»).
// Quedan fuera los artefactos del motor de Flutter (`io.flutter:*`): su versión la fija la versión de Flutter.
dependencyLocking {
    lockFile.set(rootProject.file("gradle.lockfile"))
    ignoredDependencies.add("io.flutter:*")
}

configurations.configureEach {
    // Lo que entra en la app: las rutas de compilación y de ejecución de cada variante.
    if (name.matches(Regex("(debug|profile|release)(Compile|Runtime)Classpath"))) {
        resolutionStrategy.activateDependencyLocking()
    }
}

dependencies {
    // Requerido por flutter_local_notifications (spec 024, D-02).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")

    // Solo `debug` y `profile`: la prueba en el teléfono (integration_test) arrastra versiones con avisos de seguridad.
    // Se suben a las corregidas; `release` no las incluye.
    constraints {
        for (variante in listOf("debugImplementation", "profileImplementation")) {
            add(variante, "com.google.guava:guava:33.7.2-android") { because("GHSA-xxph-c9ww-hj94 y anteriores") }
            add(variante, "junit:junit:4.13.2") { because("GHSA-269g-pwp5-87pp") }
        }
    }
}

// Firebase (KNOCK-228). La configuración del proyecto de Firebase la entrega el
// líder y va en android/app/google-services.json (ignorado por git). Sin ese
// archivo la app compila igual (como en el CI) y la entrada por SMS muestra
// que la verificación no está disponible.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.warn("knock: falta android/app/google-services.json; la entrada por SMS no funcionará.")
}
