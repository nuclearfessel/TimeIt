// Native rewrite (Kotlin Multiplatform core + native apps).
// The Flutter app in app/ has its own Gradle project and is not part of this build.
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "timeit-native"

include(":shared")
include(":android:app")
