import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase (FCM push, Crashlytics). google-services.json maxfiy va
// .gitignore'da — fayl bo'lmasa debug build to'xtamaydi (ilova Firebase'siz
// ishga tushadi, main.dart buni ko'taradi), lekin release build xato beradi.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
} else {
    logger.warn("OGOHLANTIRISH: android/app/google-services.json yo'q — Firebase o'chiq.")
    gradle.taskGraph.whenReady {
        if (allTasks.any { it.name.contains("Release") }) {
            throw GradleException(
                "android/app/google-services.json yo'q — release build Firebase'siz bo'lardi.",
            )
        }
    }
}

// Keystore faylini yuklash
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
var releaseKeystoreFile: java.io.File? = null

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
    val storeFilePath = keystoreProperties["storeFile"] as String?
    if (!storeFilePath.isNullOrBlank()) {
        val candidate = file(storeFilePath)
        val rootCandidate = rootProject.file(storeFilePath)
        if (candidate.exists()) {
            releaseKeystoreFile = candidate
        } else if (rootCandidate.exists()) {
            releaseKeystoreFile = rootCandidate
        } else {
            logger.warn("OGOHLANTIRISH: key.properties dagi keystore fayli topilmadi: $storeFilePath")
        }
    }
}

val hasReleaseSigning = releaseKeystoreFile != null &&
    !keystoreProperties.getProperty("keyAlias").isNullOrBlank()

android {
    namespace = "uz.prohome.prohome_b2c"
    compileSdk = 37

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "uz.prohome.b2c"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = releaseKeystoreFile
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseSigning) {
                signingConfig = signingConfigs.getByName("release")
            }
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Play Integrity API — ilova/qurilma asl ekanini backend tomonda
    // tekshirish uchun (hamyon/bonus tizimidagi firibgarlikka qarshi).
    implementation("com.google.android.play:integrity:1.6.0")
}
