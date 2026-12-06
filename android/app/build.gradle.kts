plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val bazaarRelease = System.getenv("ROYAL_ONE_BAZAAR_RELEASE") == "true"

fun requiredSigningEnv(name: String): String =
    System.getenv(name)?.takeIf { it.isNotBlank() }
        ?: error("Missing required Bazaar signing configuration: $name")

android {
    namespace = "com.example.sahand_consortium"
    compileSdk = 35
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.sahand_consortium"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["appLabel"] = "ROYAL 1"
    }

    signingConfigs {
        if (bazaarRelease) {
            create("bazaarRelease") {
                storeFile = file(requiredSigningEnv("BAZAAR_KEYSTORE_PATH"))
                storePassword = requiredSigningEnv("BAZAAR_STORE_PASSWORD")
                keyAlias = requiredSigningEnv("BAZAAR_KEY_ALIAS")
                keyPassword = requiredSigningEnv("BAZAAR_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
        }
        release {
            // Preserve the original app/data: preview builds have a distinct ID.
            if (bazaarRelease) {
                manifestPlaceholders["appLabel"] = "ROYAL ONE"
            } else if (System.getenv("ROYAL_ONE_PREVIEW") == "true") {
                applicationIdSuffix = ".preview"
                manifestPlaceholders["appLabel"] = "ROYAL 1 Preview"
            }
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName(if (bazaarRelease) "bazaarRelease" else "debug")
            isMinifyEnabled = false
            isShrinkResources = false
            // Keep proguard configuration available if you decide to enable shrinking again.
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}
