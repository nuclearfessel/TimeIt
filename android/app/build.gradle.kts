plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.plugin.compose")
}

android {
    namespace = "com.nuclearfessel.timeit"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.nuclearfessel.timeit"
        // Variable Material Symbols (fill / weight axes) need API 26. The
        // Flutter app's floor is lower, so this is a pending owner decision.
        minSdk = 26
        targetSdk = 36
        versionCode = 36
        versionName = "1.2.3"
    }

    buildTypes {
        debug {
            // Lets the native build sit next to the Flutter app on a device.
            applicationIdSuffix = ".native"
            versionNameSuffix = "-native"
            resValue("string", "app_name", "TimeIt Native")
        }
        release {
            resValue("string", "app_name", "TimeIt")
            // Same debug-key signing the Flutter app uses until release signing is set up.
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
