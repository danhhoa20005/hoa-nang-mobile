import java.io.FileInputStream
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Giải mã `--dart-define` do Flutter CLI truyền xuống dạng danh sách Base64 ngăn cách dấu phẩy (`AUD-01`).
fun parseFlutterDartDefines(rawProperty: Any?): Map<String, String> {
    val raw = rawProperty?.toString()?.trim().orEmpty()
    if (raw.isEmpty()) return emptyMap()
    val out = mutableMapOf<String, String>()
    for (token in raw.split(",")) {
        val trimmed = token.trim()
        if (trimmed.isEmpty()) continue
        val decoded = runCatching { String(Base64.getDecoder().decode(trimmed), Charsets.UTF_8) }.getOrNull() ?: continue
        val eqIdx = decoded.indexOf('=')
        if (eqIdx <= 0) continue
        val key = decoded.substring(0, eqIdx).trim()
        val value = decoded.substring(eqIdx + 1).trim()
        out[key] = value
    }
    return out
}

val dartDefines = parseFlutterDartDefines(project.findProperty("dart-defines"))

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

val requestedTaskNamesLower = gradle.startParameter.taskNames.map { it.lowercase() }
val isPlayStoreBundleRequested = requestedTaskNamesLower.any { it.contains("bundle") }
val isReleaseFlavorRequested =
    isPlayStoreBundleRequested || requestedTaskNamesLower.any { it.contains("release") }

val propChannel = project.findProperty("appDistributionChannel")?.toString()?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }
val dartChannel = dartDefines["APP_CHANNEL"]?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }
if (propChannel != null && dartChannel != null && propChannel != dartChannel) {
    throw GradleException(
        "SECURITY (AUD-01): Xung đột kênh phân phối giữa -PappDistributionChannel=$propChannel và --dart-define=APP_CHANNEL=$dartChannel.",
    )
}
val effectiveChannel = when (val rawChannel = propChannel ?: dartChannel) {
    null -> if (isReleaseFlavorRequested) "store" else "dev"
    "store", "internal" -> rawChannel
    "dev", "development" -> {
        if (isReleaseFlavorRequested) {
            throw GradleException(
                "SECURITY (AUD-01): Không được phép dùng kênh 'dev' cho bản build release hoặc App Bundle.",
            )
        }
        "dev"
    }
    else -> throw GradleException("SECURITY (AUD-01): Kênh phân phối không hợp lệ '$rawChannel' (chỉ nhận store | internal | dev).")
}

val explicitInstallerProp =
    project.findProperty("enableSelfUpdateInstaller")?.toString()?.trim()?.lowercase()?.takeIf { it.isNotEmpty() }
if (explicitInstallerProp != null && explicitInstallerProp != "true" && explicitInstallerProp != "false") {
    throw GradleException("SECURITY (AUD-01): Giá trị -PenableSelfUpdateInstaller không hợp lệ: '$explicitInstallerProp'.")
}
val dartSelfUpdateEnabled = dartDefines["ENABLE_GITHUB_SELF_UPDATE"]?.trim()?.lowercase() in setOf("true", "1", "yes")
val dartFcmEnabled = dartDefines["FCM_ENABLED"]?.trim()?.lowercase() in setOf("true", "1", "yes")

if (isReleaseFlavorRequested && dartFcmEnabled && !file("google-services.json").exists()) {
    throw GradleException(
        "SECURITY (KX-10): Bản build Android release bật FCM_ENABLED=true bắt buộc có android/app/google-services.json hợp lệ.",
    )
}

if (isPlayStoreBundleRequested && (effectiveChannel != "store" || explicitInstallerProp == "true" || dartSelfUpdateEnabled)) {
    throw GradleException(
        "SECURITY (AUD-01): Play Store App Bundle (.aab) bắt buộc thuộc kênh 'store' và cấm bật self-update installer / ENABLE_GITHUB_SELF_UPDATE.",
    )
}
if (effectiveChannel == "store" && (explicitInstallerProp == "true" || dartSelfUpdateEnabled)) {
    throw GradleException(
        "SECURITY (AUD-01): Kênh 'store' cấm tuyệt đối enableSelfUpdateInstaller=true hoặc ENABLE_GITHUB_SELF_UPDATE=true.",
    )
}

val enableSelfUpdateInstaller =
    effectiveChannel != "store" &&
        !isPlayStoreBundleRequested &&
        (explicitInstallerProp?.let { it == "true" } ?: true)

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
    namespace = "vn.kindexa.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    buildFeatures {
        buildConfig = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "vn.kindexa.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        buildConfigField("String", "DISTRIBUTION_CHANNEL", "\"$effectiveChannel\"")
        buildConfigField("boolean", "SELF_UPDATE_INSTALLER_ENABLED", enableSelfUpdateInstaller.toString())
    }

    // Android 15/16 (HN-004): đóng gói thư viện native không nén & căn chỉnh 16 KB trang nhớ.
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }

    if (enableSelfUpdateInstaller) {
        sourceSets {
            getByName("debug") {
                manifest.srcFile("src/selfupdate/AndroidManifest.xml")
                res.srcDir("src/selfupdate/res")
            }
            if (effectiveChannel == "internal") {
                getByName("release") {
                    manifest.srcFile("src/selfupdate/AndroidManifest.xml")
                    res.srcDir("src/selfupdate/res")
                }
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
