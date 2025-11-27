plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin") // Flutter Plugin
    // Firebase Google Services plugin removed
}

android {
    namespace = "com.example.danhba"
    compileSdk = 35 // Äáº·t giÃ¡ trá»‹ compileSdkVersion (vÃ­ dá»¥: 35)

    compileOptions {
    // Upgrade Java source & target compatibility to Java 21 (LTS)
    sourceCompatibility = JavaVersion.VERSION_21
    targetCompatibility = JavaVersion.VERSION_21
    }

    kotlinOptions {
    // Set Kotlin JVM target to 21 (requires Kotlin 2.0+)
    jvmTarget = "21"
    }

    defaultConfig {
        applicationId = "com.example.danhba"
        minSdk = 23 // Äáº·t giÃ¡ trá»‹ minSdkVersion (vÃ­ dá»¥: 21)
        targetSdk = 35 // Äáº·t giÃ¡ trá»‹ targetSdkVersion (vÃ­ dá»¥: 35)
        versionCode = 1
        versionName = "1.0"
        manifestPlaceholders += mapOf(
            "applicationName" to "io.flutter.app.FlutterApplication"
        )
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
}

flutter {
    source = "../.."
}


