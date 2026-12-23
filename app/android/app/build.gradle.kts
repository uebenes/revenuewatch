import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "org.smartdeer.revenuewatch"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Platzhalter-ID, endgültige ID siehe docs/SETUP.md.
        applicationId = "org.smartdeer.revenuewatch"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 24
        // AdMob-App-ID aus `.secrets/app.json` (ADMOB_APP_ID_ANDROID) oder `-PADMOB_APP_ID=...`
        // (docs/SETUP.md). Ohne Angabe: Googles offizielle Test-App-ID (nur Testanzeigen).
        manifestPlaceholders["admobAppId"] = admobAppId()
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Upload-Schlüssel für Play (docs/SETUP.md): zuerst die Codemagic-Variablen `CM_KEYSTORE_*`
    // (android_signing), sonst `.secrets/upload.properties` (lokal, ./do bundle). Ohne beides
    // werden Release-Builds mit dem Debug-Schlüssel signiert (nur Emulator/Tests) – in CI
    // (`CI=true`) bricht ein Release-Build stattdessen ab. `-PdebugSigning=true` (./do install)
    // erzwingt den Debug-Schlüssel, damit die APK die App aus `flutter run` aktualisieren kann.
    val upload = if (project.findProperty("debugSigning") == "true") null else uploadSigning()
    signingConfigs {
        if (upload != null) {
            create("upload") {
                storeFile = upload.storeFile
                storePassword = upload.storePassword
                keyAlias = upload.keyAlias
                keyPassword = upload.keyPassword
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (upload != null) "upload" else "debug")
        }
    }

    if (upload == null && System.getenv("CI") == "true") {
        gradle.taskGraph.whenReady {
            val releaseTasks = allTasks.filter {
                it.project == project && it.name.endsWith("Release") &&
                    (it.name.startsWith("bundle") || it.name.startsWith("assemble"))
            }
            if (releaseTasks.isNotEmpty()) {
                throw GradleException(
                    "Kein Upload-Schlüssel in CI (CI=true): weder CM_KEYSTORE_* (Codemagic android_signing) " +
                        "noch .secrets/upload.properties vorhanden. Release-Builds werden in CI nicht mit " +
                        "dem Debug-Schlüssel signiert (docs/SETUP.md, „Release über Codemagic“).",
                )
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

class UploadSigning(val storeFile: File, val storePassword: String, val keyAlias: String, val keyPassword: String)

/**
 * Upload-Signatur: Codemagic-Variablen `CM_KEYSTORE_PATH`, `CM_KEYSTORE_PASSWORD`, `CM_KEY_ALIAS`,
 * `CM_KEY_PASSWORD`, sonst `.secrets/upload.properties`, sonst null.
 */
fun uploadSigning(): UploadSigning? {
    val cmNames = listOf("CM_KEYSTORE_PATH", "CM_KEYSTORE_PASSWORD", "CM_KEY_ALIAS", "CM_KEY_PASSWORD")
    val cm = cmNames.associateWith { System.getenv(it) }
    if (!cm["CM_KEYSTORE_PATH"].isNullOrBlank()) {
        val missing = cmNames.filter { cm[it].isNullOrBlank() }
        if (missing.isNotEmpty()) throw GradleException("Codemagic-Signatur unvollständig, es fehlen $missing")
        val store = file(cm.getValue("CM_KEYSTORE_PATH")!!)
        if (!store.exists()) throw GradleException("CM_KEYSTORE_PATH zeigt auf keine Datei")
        return UploadSigning(store, cm.getValue("CM_KEYSTORE_PASSWORD")!!, cm.getValue("CM_KEY_ALIAS")!!, cm.getValue("CM_KEY_PASSWORD")!!)
    }
    val file = rootProject.file("../.secrets/upload.properties")
    if (!file.exists()) return null
    val props = Properties().apply { file.inputStream().use { load(it) } }
    val missing = listOf("storeFile", "storePassword", "keyAlias", "keyPassword").filter { props.getProperty(it).isNullOrBlank() }
    if (missing.isNotEmpty()) throw GradleException(".secrets/upload.properties: fehlende Werte $missing (docs/SETUP.md)")
    return UploadSigning(
        rootProject.file("../.secrets/${props.getProperty("storeFile")}"),
        props.getProperty("storePassword"),
        props.getProperty("keyAlias"),
        props.getProperty("keyPassword"),
    )
}

/** AdMob-App-ID: Gradle-Property, sonst `.secrets/app.json` (nur gültiges Format), sonst Test-ID. */
fun admobAppId(): String {
    val admobTestAppId = "ca-app-pub-3940256099942544~3347511713"
    val admobIdPattern = Regex("""ca-app-pub-\d{16}~\d{10}""")
    (project.findProperty("ADMOB_APP_ID") as String?)?.takeIf { it.isNotBlank() }?.let { return it }
    val secrets = rootProject.file("../.secrets/app.json")
    if (secrets.exists()) {
        @Suppress("UNCHECKED_CAST")
        val json = groovy.json.JsonSlurper().parse(secrets) as Map<String, Any?>
        (json["ADMOB_APP_ID_ANDROID"] as String?)?.trim()?.takeIf { it.isNotBlank() }?.let { id ->
            if (admobIdPattern.matches(id)) return id
            // Ein ungültiger Wert lässt das AdMob-SDK beim App-Start abstürzen.
            logger.warn(
                "WARNUNG: ADMOB_APP_ID_ANDROID in .secrets/app.json ist keine AdMob-App-ID " +
                    "(erwartet ca-app-pub-<16 Ziffern>~<10 Ziffern>) – verwende die Test-App-ID.",
            )
        }
    }
    return admobTestAppId
}
