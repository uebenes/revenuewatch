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

    // Upload-Schlüssel für Play: `.secrets/upload.properties` (docs/SETUP.md). Ohne Datei
    // werden Release-Builds mit dem Debug-Schlüssel signiert (nur für Emulator/Tests).
    val upload = uploadSigning()
    signingConfigs {
        if (upload != null) {
            create("upload") {
                storeFile = rootProject.file("../.secrets/${upload.getProperty("storeFile")}")
                storePassword = upload.getProperty("storePassword")
                keyAlias = upload.getProperty("keyAlias")
                keyPassword = upload.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (upload != null) "upload" else "debug")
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

/** Upload-Signatur aus `.secrets/upload.properties` oder null, wenn die Datei fehlt. */
fun uploadSigning(): Properties? {
    val file = rootProject.file("../.secrets/upload.properties")
    if (!file.exists()) return null
    val props = Properties().apply { file.inputStream().use { load(it) } }
    val missing = listOf("storeFile", "storePassword", "keyAlias", "keyPassword").filter { props.getProperty(it).isNullOrBlank() }
    if (missing.isNotEmpty()) throw GradleException(".secrets/upload.properties: fehlende Werte $missing (docs/SETUP.md)")
    return props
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
