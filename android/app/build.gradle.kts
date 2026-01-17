plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.genie_mobile"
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
        applicationId = "com.example.genie_mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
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

flutter {
    source = "../.."
}

// Copy APK to Flutter's expected location after build
tasks.register("copyFlutterApk", Copy::class) {
    val apkFile = layout.buildDirectory.file("outputs/apk/debug/app-debug.apk").get().asFile
    val flutterApkDir = file("../../build/app/outputs/flutter-apk")
    
    from(apkFile)
    into(flutterApkDir)
    
    doFirst {
        flutterApkDir.mkdirs()
    }
}

// Make assembleDebug copy APK to Flutter location
afterEvaluate {
    tasks.named("assembleDebug") {
        finalizedBy("copyFlutterApk")
    }
}
