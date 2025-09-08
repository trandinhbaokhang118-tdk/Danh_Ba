plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin") // Flutter Plugin
    id("com.google.gms.google-services") // Google Services Plugin
}

android {
    namespace = "com.example.danhba"
    compileSdk = 35 // Äáº·t giÃ¡ trá»‹ compileSdkVersion (vÃ­ dá»¥: 35)

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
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
    implementation("com.google.firebase:firebase-analytics-ktx:21.3.0") // Firebase Analytics SDK
}

flutter {
    source = "../.."
}


