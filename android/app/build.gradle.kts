import java.util.Properties

plugins {
    id("com.android.application")
    id("dev.flutter.flutter-gradle-plugin")
}

val keyFile = rootProject.file("key.properties")
val upload = Properties()
if (keyFile.isFile) keyFile.inputStream().use { upload.load(it) }
val preview = providers.gradleProperty("preview").orNull == "true"

android {
    namespace = "app.gentlecues.learn"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "app.gentlecues.learn"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyFile.isFile && !preview) {
            create("upload") {
                storeFile = file(upload.getProperty("storeFile"))
                storePassword = upload.getProperty("storePassword")
                keyAlias = upload.getProperty("keyAlias")
                keyPassword = upload.getProperty("keyPassword")
            }
        }
    }
    buildTypes {
        release {
            if (preview) {
                // Keep the installable preview separate from the Play application.
                applicationIdSuffix = ".preview.cafe"
                // Use apksigner with a separate local test key for preview builds.
                signingConfig = null
            } else if (keyFile.isFile) {
                signingConfig = signingConfigs.getByName("upload")
            }
            // An unconfigured release is intentionally unsigned.
        }
    }
}
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}
flutter { source = "../.." }
