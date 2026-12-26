import java.io.FileInputStream
import java.util.Properties
import org.gradle.api.GradleException

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeystoreProperties = keystorePropertiesFile.exists()
if (hasKeystoreProperties) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

val isReleaseTaskRequested = gradle.startParameter.taskNames.any {
    it.contains("Release", ignoreCase = true)
}
val requiredKeystoreFields = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
val hasValidReleaseKeystore = hasKeystoreProperties && requiredKeystoreFields.all { field ->
    !keystoreProperties.getProperty(field).isNullOrBlank()
}

if (isReleaseTaskRequested && !hasValidReleaseKeystore) {
    throw GradleException(
        """
        Release derlemesi için geçerli `android/key.properties` dosyası bulunamadı!
        Release derlemesi güvenlik nedeniyle debug imzasına düşürülmez.

        Çözüm:
        1. `android/key.properties.example` dosyasını `android/key.properties` olarak kopyalayın.
        2. Kendi keystore dosyanızı oluşturun (keytool -genkey ... -keystore android/upload-keystore.jks).
        3. `storePassword`, `keyPassword`, `keyAlias` ve `storeFile` alanlarını doldurun.
        Ayrıntılı adımlar için proje kökündeki README.md dosyasına bakın.
        """.trimIndent()
    )
}

android {
    namespace = "com.simitchi.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.simitchi.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasValidReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            if (hasValidReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }
            // AGP 9.x R8'in AdMob/UMP/audioplayers eklenti siniflarini silmesini onler.
            isMinifyEnabled = false
            isShrinkResources = false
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
