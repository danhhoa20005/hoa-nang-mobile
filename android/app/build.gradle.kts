import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// SECURITY: Đọc khóa ký release từ android/key.properties (không commit vào git)
// hoặc biến môi trường CI (KEYSTORE_PATH, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}
val releaseStoreFilePath =
    keystoreProperties.getProperty("storeFile") ?: System.getenv("KEYSTORE_PATH")
val releaseStorePassword =
    keystoreProperties.getProperty("storePassword") ?: System.getenv("KEYSTORE_PASSWORD")
val releaseKeyAlias =
    keystoreProperties.getProperty("keyAlias") ?: System.getenv("KEY_ALIAS")
val releaseKeyPassword =
    keystoreProperties.getProperty("keyPassword") ?: System.getenv("KEY_PASSWORD")
val hasReleaseKeystore =
    !releaseStoreFilePath.isNullOrBlank() &&
        !releaseStorePassword.isNullOrBlank() &&
        !releaseKeyAlias.isNullOrBlank() &&
        !releaseKeyPassword.isNullOrBlank() &&
        file(releaseStoreFilePath).exists()
// SECURITY (HN-005): Chỉ cho phép fallback ký debug cho build kiểm chứng cục bộ
// khi truyền tường minh `-PallowDebugReleaseSigning=true`. Mặc định fail-closed.
val allowDebugReleaseSigning =
    (project.findProperty("allowDebugReleaseSigning")?.toString()?.equals("true", ignoreCase = true) == true)
val isPlayStoreBundleRequested =
    gradle.startParameter.taskNames.any { taskName -> taskName.lowercase().contains("bundle") }
val enableSelfUpdateInstaller =
    (project.findProperty("enableSelfUpdateInstaller")?.toString()?.lowercase())?.let { it == "true" }
        ?: !isPlayStoreBundleRequested

gradle.taskGraph.whenReady {
    val isReleaseTaskRequested = allTasks.any { task ->
        val name = task.name.lowercase()
        name.contains("release") && (name.contains("assemble") || name.contains("bundle") || name.contains("package"))
    }
    if (isReleaseTaskRequested && !hasReleaseKeystore && !allowDebugReleaseSigning) {
        throw GradleException(
            "SECURITY (HN-005): Bản build Android release bắt buộc có android/key.properties " +
                "hoặc biến môi trường KEYSTORE_PATH/KEYSTORE_PASSWORD/KEY_ALIAS/KEY_PASSWORD. " +
                "Không tự động ký bằng khóa debug. Nếu chỉ kiểm chứng cục bộ, truyền -PallowDebugReleaseSigning=true.",
        )
    }
}

android {
    namespace = "vn.hoanang.school.school_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "vn.hoanang.school.school_mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Android 15/16 (HN-004): đóng gói thư viện native không nén & căn chỉnh 16 KB trang nhớ.
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }

    if (enableSelfUpdateInstaller) {
        sourceSets {
            getByName("release") {
                manifest.srcFile("src/selfupdate/AndroidManifest.xml")
            }
        }
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = file(releaseStoreFilePath!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // SECURITY: Bật R8 minify + resource shrinking giảm kích thước & che mã.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // SECURITY (HN-005): Fail-closed — chỉ dùng khóa release thật; tuyệt đối không
            // tự fallback debug signing trừ khi lập trình viên truyền -PallowDebugReleaseSigning=true.
            if (hasReleaseKeystore) {
                signingConfig = signingConfigs.getByName("release")
            } else if (allowDebugReleaseSigning) {
                logger.warn(
                    "WARNING: Building release with -PallowDebugReleaseSigning=true for local verification only.",
                )
                signingConfig = signingConfigs.getByName("debug")
            }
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

// M2 (MF-13 / MF-16): Chỉ kích hoạt Google Services plugin khi có tệp google-services.json cục bộ (Dev/CI được cấp),
// giữ bản build mặc định hoạt động 100% mà không phụ thuộc khóa ngoài.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
