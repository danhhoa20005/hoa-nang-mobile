package vn.hoanang.school.school_mobile

import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// MainActivity bật edge-to-edge (HN-004) và bật/tắt `FLAG_SECURE` theo trạng thái phiên
/// từ Flutter (HN-R11) nhằm ngăn hệ điều hành chụp ảnh thu nhỏ màn hình gần đây (Recents) khi đã đăng nhập.
class MainActivity : FlutterActivity() {
  private val privacyChannel = "vn.hoanang.school/privacy_shield"

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    WindowCompat.setDecorFitsSystemWindows(window, false)
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, privacyChannel)
      .setMethodCallHandler { call, result ->
        if (call.method == "setProtected") {
          val enabled = call.argument<Boolean>("protected") ?: false
          runOnUiThread {
            if (enabled) {
              window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
              window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            }
            result.success(null)
          }
        } else {
          result.notImplemented()
        }
      }
  }
}
