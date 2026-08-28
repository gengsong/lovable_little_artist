import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing credentials live in android/key.properties, which is git-ignored.
// Copy android/key.properties.example and fill in the real values before building a
// release bundle. When the file is absent (CI, fresh clone, debug-only work) the
// release build falls back to the debug signing config so `flutter run --release`
// still works locally, but such an artifact must never be uploaded to a store.
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.lovableartist.littleartist"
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
        applicationId = "com.lovableartist.littleartist"
        // minSdk is pinned to 30 (Android 11) rather than using flutter.minSdkVersion (24).
        //
        // Reason: from API 30 the gal plugin writes to the shared gallery through
        // MediaStore RELATIVE_PATH, which requires NO runtime permission. That lets
        // AndroidManifest.xml declare zero permissions - a meaningful trust signal for
        // a children's app under Google Play Families review.
        //
        // Supporting API 24-29 would force us to declare WRITE_EXTERNAL_STORAGE and
        // requestLegacyExternalStorage="true" again. If you decide the older-device
        // market matters more, lower this value AND restore both entries in
        // AndroidManifest.xml (see the comment there).
        minSdk = 30
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                logger.warn(
                    "WARNING: android/key.properties not found. The release build is " +
                        "signed with the debug key and CANNOT be published to any store."
                )
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
