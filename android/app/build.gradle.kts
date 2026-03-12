plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.util.Properties


android {
    namespace = "com.example.basi_poa"
    compileSdk = flutter.compileSdkVersion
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
        applicationId = "com.example.basi_poa"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Read keystore properties from android/key.properties
            val keystorePropertiesFile = rootProject.file("key.properties")
            val keystoreProperties = Properties()
            if (keystorePropertiesFile.exists()) {
                keystoreProperties.load(keystorePropertiesFile.inputStream())
            }

            // Determine keystore path and whether it exists; fall back to debug signing if missing
            val candidateStore = keystoreProperties.getProperty("storeFile") ?: "app/my-release-key.jks"
            val candidateFile = rootProject.file(candidateStore)
            if (candidateFile.exists()) {
                signingConfig = signingConfigs.create("release") {
                    storeFile = file(candidateStore)
                    storePassword = keystoreProperties.getProperty("storePassword") ?: "flutterdev"
                    keyAlias = keystoreProperties.getProperty("keyAlias") ?: "my-key-alias"
                    keyPassword = keystoreProperties.getProperty("keyPassword") ?: "flutterdev"
                }
            } else {
                // Use debug signing for analysis/builds when no keystore is provided
                signingConfig = signingConfigs.getByName("debug")
            }

            // Enable code shrinking/minification for release and use proguard rules
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

flutter {
    source = "../.."
}
