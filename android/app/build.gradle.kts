plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // 🔥 Firebase
}

android {
    namespace = "com.example.smartfruit"
    compileSdk = 36
    ndkVersion = "28.2.13676358"  // ✅ AJOUT: Requis par speech_to_text

    defaultConfig {
        applicationId = "com.example.smartfruit"
        minSdk = 24  // ✅ IMPORTANT: speech_to_text nécessite minSdk 24
        targetSdk = 34  // ✅ Version fixe
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true  // ✅ AJOUT pour éviter les erreurs de dépendances
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // Firebase
    implementation(platform("com.google.firebase:firebase-bom:34.7.0"))
    implementation("com.google.firebase:firebase-auth")
    implementation("com.google.firebase:firebase-firestore")
    
    // MultiDex support
    implementation("androidx.multidex:multidex:2.0.1")
}

flutter {
    source = "../.."
}
