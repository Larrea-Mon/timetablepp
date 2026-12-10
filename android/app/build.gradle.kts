import java.util.Properties

plugins {
    id("com.android.application")
    // Compose compiler, for the Jetpack Glance home-screen widgets.
    id("org.jetbrains.kotlin.plugin.compose")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing. android/key.properties (never committed) points at the
// upload keystore; see README.md "Building a release".
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.larreadev.timetablepp"
    // flutter_local_notifications requires compileSdk 37 (Flutter's default is 36).
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications for scheduled notifications.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "com.larreadev.timetablepp"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        compose = true
    }

    signingConfigs {
        create("release") {
            if (!keystoreProperties.isEmpty) {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Fail early instead of producing a release signed with nothing (or with the
// debug key, which could never be updated by a properly signed build).
tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    doFirst {
        if (keystoreProperties.isEmpty) {
            throw GradleException(
                "Release signing is not set up: create android/key.properties " +
                    "(see README.md, \"Building a release\").",
            )
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Home-screen widgets.
    implementation("androidx.glance:glance-appwidget:1.2.0")
    // Glance only requires WorkManager 2.7.1 (with Room 2.2.5), whose R8 rules
    // are too old for R8 full mode: release builds crashed on startup.
    implementation("androidx.work:work-runtime:2.12.0")
}
