plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "dev.revenuewatch.revenuewatch"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Platzhalter-ID, endgültige ID siehe docs/SETUP.md.
        applicationId = "dev.revenuewatch.revenuewatch"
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

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
