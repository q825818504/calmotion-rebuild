import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ── Release 签名 ────────────────────────────────────────────────
// `android/key.properties` 不入库（.gitignore 已排除 key.properties 与 *.jks）。
// 本地存在则使用自己的 keystore；CI 或他人 clone 后不存在时回退 debug 签名，
// 保证 `flutter build apk --release` 在任何环境都能跑通。
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseKeystore = keystorePropertiesFile.exists()
if (hasReleaseKeystore) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.jk.fitness"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.jk.fitness"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // 混淆 + 资源裁剪：debug 包 227 MB → release 单 ABI 约 40 MB
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
        getByName("debug") {
            // 保持与原应用一致的 applicationId，便于逐项对照
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    // ABI 由构建命令决定：
    //   flutter build apk --release --split-per-abi  → 每个 ABI 一个包
    //   flutter build apk --release                 → 合成一个包
    // 这里不设 abiFilters，否则与 --split-per-abi 冲突。

    // AGP 9 的 lintVitalAnalyzeRelease 在本工程的依赖组合下会内部崩溃
    // （LintDriver$Companion.handleDetectorError），与代码无关。
    // release 构建跳过 lint；静态检查由 CI 的 `dart analyze` 与本地 analyze 覆盖。
    lint {
        checkReleaseBuilds = false
        abortOnError = false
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
