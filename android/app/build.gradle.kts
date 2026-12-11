import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
}

// Single version source shared with iOS: <repo>/version.properties (bumped by scripts/bump_release_version.py).
val versionProps = Properties().apply {
    rootProject.file("version.properties").inputStream().use { load(it) }
}

android {
    namespace = "com.nuclearfessel.timeit"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.nuclearfessel.timeit"
        // Variable Material Symbols (fill / weight axes) need API 26 (owner kept Android 8+, 2026-12-10).
        minSdk = 26
        targetSdk = 36
        versionCode = versionProps.getProperty("versionCode").toInt()
        versionName = versionProps.getProperty("versionName")
    }

    buildTypes {
        debug {
            // Lets the debug build sit next to the real (release) install on a device.
            applicationIdSuffix = ".native"
            versionNameSuffix = "-native"
            resValue("string", "app_name", "TimeIt Native")
        }
        release {
            resValue("string", "app_name", "TimeIt")
            // Debug-key signing, same as the Flutter releases, so installs update in place (owner decision 2026-12-10).
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        compose = true
        resValues = true
    }
}

dependencies {
    implementation(project(":shared"))
    // Newest androidx needs compileSdk 37, which AGP 9.1 does not support yet;
    // pin to the last releases that compile against 36.
    implementation(platform("androidx.compose:compose-bom:2026.06.01"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.foundation:foundation")
    implementation("androidx.activity:activity-compose:1.12.0")
    implementation("androidx.lifecycle:lifecycle-runtime-compose:2.10.0")
    implementation("androidx.core:core") { version { strictly("1.17.0") } }
}
