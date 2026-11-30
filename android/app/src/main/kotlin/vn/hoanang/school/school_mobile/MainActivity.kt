package vn.hoanang.school.school_mobile

import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    companion object {
        private const val UPDATE_CHANNEL = "vn.hoanang.school/app_update"
        private val TRUSTED_HOSTS = setOf(
            "github.com",
            "objects.githubusercontent.com",
            "release-assets.githubusercontent.com",
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppVersion" -> handleGetAppVersion(result)
                    "getUpdateCacheDir" -> handleGetUpdateCacheDir(result)
                    "sha256File" -> handleSha256File(call.argument<String>("path"), result)
                    "installApk" -> handleInstallApk(call.argument<String>("path"), result)
                    "openExternalUrl" -> handleOpenExternalUrl(call.argument<String>("url"), result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleGetAppVersion(result: MethodChannel.Result) {
        try {
            val info = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(0))
            } else {
                @Suppress("DEPRECATION")
                packageManager.getPackageInfo(packageName, 0)
            }
            val code = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                info.longVersionCode.toInt()
            } else {
                @Suppress("DEPRECATION")
                info.versionCode
            }
            result.success(
                mapOf(
                    "versionName" to (info.versionName ?: "0.1.0"),
                    "buildNumber" to code,
                ),
            )
        } catch (e: Exception) {
            result.error("VERSION_ERROR", e.message, null)
        }
    }

    private fun handleGetUpdateCacheDir(result: MethodChannel.Result) {
        try {
            val dir = File(cacheDir, "updates")
            if (!dir.exists()) dir.mkdirs()
            result.success(dir.canonicalPath)
        } catch (e: Exception) {
            result.error("CACHE_DIR_ERROR", e.message, null)
        }
    }

    private fun handleSha256File(path: String?, result: MethodChannel.Result) {
        val file = validateUpdateFile(path)
        if (file == null) {
            result.error("INVALID_PATH", "Đường dẫn tệp cập nhật không hợp lệ", null)
            return
        }
        Thread {
            try {
                val digest = MessageDigest.getInstance("SHA-256")
                val buffer = ByteArray(64 * 1024)
                FileInputStream(file).use { input ->
                    var read = input.read(buffer)
                    while (read > 0) {
                        digest.update(buffer, 0, read)
                        read = input.read(buffer)
                    }
                }
                val hex = digest.digest().joinToString("") { "%02x".format(it) }
                runOnUiThread { result.success(hex) }
            } catch (e: Exception) {
                runOnUiThread { result.error("HASH_ERROR", e.message, null) }
            }
        }.start()
    }

    private fun handleInstallApk(path: String?, result: MethodChannel.Result) {
        // SECURITY: Chỉ cho phép cài file .apk nằm đúng bên trong cacheDir/updates/.
        val file = validateUpdateFile(path)
        if (file == null || !file.name.endsWith(".apk", ignoreCase = true)) {
            result.error("INVALID_APK", "Tệp APK không hợp lệ", null)
            return
        }
        try {
            val uri = FileProvider.getUriForFile(this, "$packageName.update_provider", file)
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, "application/vnd.android.package-archive")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("INSTALL_ERROR", e.message, null)
        }
    }

    private fun handleOpenExternalUrl(rawUrl: String?, result: MethodChannel.Result) {
        val uri = rawUrl?.let { Uri.parse(it) }
        val host = uri?.host?.lowercase()
        // SECURITY: Chỉ mở liên kết HTTPS thuộc máy chủ GitHub Releases tin cậy.
        if (uri == null || uri.scheme != "https" || host == null || !TRUSTED_HOSTS.contains(host)) {
            result.error("UNTRUSTED_URL", "Liên kết cập nhật không thuộc nguồn tin cậy", null)
            return
        }
        try {
            val intent = Intent(Intent.ACTION_VIEW, uri).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("OPEN_URL_ERROR", e.message, null)
        }
    }

    private fun validateUpdateFile(path: String?): File? {
        if (path.isNullOrBlank()) return null
        return try {
            val updatesRoot = File(cacheDir, "updates").canonicalFile
            val target = File(path).canonicalFile
            val rootPrefix = updatesRoot.path + File.separator
            if (target.exists() && target.isFile && target.path.startsWith(rootPrefix)) target else null
        } catch (_: Exception) {
            null
        }
    }
}
