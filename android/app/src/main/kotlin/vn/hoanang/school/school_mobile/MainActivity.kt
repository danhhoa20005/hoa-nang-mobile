package vn.hoanang.school.school_mobile

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// MainActivity bật edge-to-edge (HN-004), bật/tắt `FLAG_SECURE` theo trạng thái phiên (HN-R11)
/// và quản lý kênh thông báo hệ thống ngoài màn hình (`POST_NOTIFICATIONS` + deep-link vào cuộc trò chuyện).
class MainActivity : FlutterActivity() {
  private val privacyChannel = "vn.hoanang.school/privacy_shield"
  private val notificationsChannelName = "vn.hoanang.school/system_notifications"

  private var notificationsChannel: MethodChannel? = null
  private var pendingPermissionResult: MethodChannel.Result? = null
  private var pendingInitialRoute: String? = null

  companion object {
    private const val REQ_POST_NOTIFICATIONS = 90431
    private const val PREFS_NAME = "hn_system_notifications"
    private const val KEY_REQUESTED_ONCE = "requested_post_notifications"
    private const val EXTRA_ROUTE = "extra_hn_notification_route"
    private const val CHANNEL_CHAT = "hn_chat_v1"
    private const val CHANNEL_SCHOOL = "hn_general_v1"
    private const val LEGACY_CHANNEL_CHAT = "hn_chat_messages"
    private const val LEGACY_CHANNEL_SCHOOL = "hn_school_alerts"
  }

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    WindowCompat.setDecorFitsSystemWindows(window, false)
    ensureNotificationChannels()
    captureRouteFromIntent(intent, dispatchImmediately = false)
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    setIntent(intent)
    captureRouteFromIntent(intent, dispatchImmediately = true)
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

    notificationsChannel =
      MethodChannel(flutterEngine.dartExecutor.binaryMessenger, notificationsChannelName).also { ch ->
        ch.setMethodCallHandler { call, result -> handleNotificationCall(call, result) }
      }
  }

  private fun handleNotificationCall(call: MethodCall, result: MethodChannel.Result) {
    when (call.method) {
      "getPermissionStatus" -> result.success(resolvePermissionStatus())
      "requestPermission" -> requestPostNotificationsPermission(result)
      "openNotificationSettings" -> {
        openAppNotificationSettings()
        result.success(null)
      }
      "showNotification" -> {
        showSystemNotification(call)
        result.success(null)
      }
      "cancelByTag" -> {
        val tag = call.argument<String>("tag")
        val id = call.argument<Int>("id") ?: (tag?.hashCode() ?: 0)
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!tag.isNullOrBlank()) {
          manager.cancel(tag, id)
        } else {
          manager.cancel(id)
        }
        result.success(null)
      }
      "cancelAll" -> {
        NotificationManagerCompat.from(this).cancelAll()
        result.success(null)
      }
      "consumeInitialRoute" -> {
        val route = pendingInitialRoute
        pendingInitialRoute = null
        result.success(route)
      }
      else -> result.notImplemented()
    }
  }

  private fun resolvePermissionStatus(): String {
    val notificationsEnabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
      return if (notificationsEnabled) "granted" else "permanentlyDenied"
    }
    val granted =
      ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
        PackageManager.PERMISSION_GRANTED
    if (granted) {
      return if (notificationsEnabled) "granted" else "permanentlyDenied"
    }
    val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    val requestedBefore = prefs.getBoolean(KEY_REQUESTED_ONCE, false)
    if (!requestedBefore) {
      return "notDetermined"
    }
    val canShowRationale =
      ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.POST_NOTIFICATIONS)
    return if (canShowRationale) "denied" else "permanentlyDenied"
  }

  private fun requestPostNotificationsPermission(result: MethodChannel.Result) {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
      result.success(resolvePermissionStatus())
      return
    }
    val alreadyGranted =
      ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) ==
        PackageManager.PERMISSION_GRANTED
    if (alreadyGranted) {
      result.success(resolvePermissionStatus())
      return
    }
    if (pendingPermissionResult != null) {
      result.success(resolvePermissionStatus())
      return
    }
    pendingPermissionResult = result
    getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
      .edit()
      .putBoolean(KEY_REQUESTED_ONCE, true)
      .apply()
    ActivityCompat.requestPermissions(
      this,
      arrayOf(Manifest.permission.POST_NOTIFICATIONS),
      REQ_POST_NOTIFICATIONS,
    )
  }

  override fun onRequestPermissionsResult(
    requestCode: Int,
    permissions: Array<out String>,
    grantResults: IntArray,
  ) {
    super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    if (requestCode != REQ_POST_NOTIFICATIONS) return
    val callback = pendingPermissionResult ?: return
    pendingPermissionResult = null
    val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
    if (granted && NotificationManagerCompat.from(this).areNotificationsEnabled()) {
      ensureNotificationChannels()
      callback.success("granted")
    } else {
      callback.success(resolvePermissionStatus())
    }
  }

  private fun openAppNotificationSettings() {
    val settingsIntent =
      if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
          putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        }
      } else {
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
          data = Uri.fromParts("package", packageName, null)
        }
      }
    settingsIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
    runCatching { startActivity(settingsIntent) }.onFailure {
      val fallback =
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
          data = Uri.fromParts("package", packageName, null)
          addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
      runCatching { startActivity(fallback) }
    }
  }

  private fun ensureNotificationChannels() {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
    val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    runCatching {
      manager.deleteNotificationChannel(LEGACY_CHANNEL_CHAT)
      manager.deleteNotificationChannel(LEGACY_CHANNEL_SCHOOL)
    }
    val chatChannel =
      NotificationChannel(
        CHANNEL_CHAT,
        getString(R.string.hn_channel_chat_name),
        NotificationManager.IMPORTANCE_HIGH,
      ).apply {
        description = getString(R.string.hn_channel_chat_desc)
        enableVibration(true)
        lockscreenVisibility = Notification.VISIBILITY_PRIVATE
      }
    val schoolChannel =
      NotificationChannel(
        CHANNEL_SCHOOL,
        getString(R.string.hn_channel_general_name),
        NotificationManager.IMPORTANCE_HIGH,
      ).apply {
        description = getString(R.string.hn_channel_general_desc)
        enableVibration(true)
        lockscreenVisibility = Notification.VISIBILITY_PRIVATE
      }
    manager.createNotificationChannel(chatChannel)
    manager.createNotificationChannel(schoolChannel)
  }

  private fun showSystemNotification(call: MethodCall) {
    if (resolvePermissionStatus() != "granted") return
    ensureNotificationChannels()
    val rawChannel = call.argument<String>("channel") ?: "chat"
    val channelId = if (rawChannel == "chat") CHANNEL_CHAT else CHANNEL_SCHOOL
    val title = (call.argument<String>("title") ?: "").trim()
    val body = (call.argument<String>("body") ?: "").trim()
    if (title.isEmpty() && body.isEmpty()) return
    val tag = call.argument<String>("tag")?.takeIf { it.isNotBlank() }
    val id = call.argument<Int>("id") ?: (tag?.hashCode() ?: title.hashCode())
    val route = call.argument<String>("route")?.trim()

    val tapIntent =
      Intent(this, MainActivity::class.java).apply {
        flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        if (!route.isNullOrEmpty()) {
          putExtra(EXTRA_ROUTE, route)
        }
      }
    val pendingFlags =
      PendingIntent.FLAG_UPDATE_CURRENT or
        (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0)
    val contentIntent = PendingIntent.getActivity(this, id, tapIntent, pendingFlags)

    val notification =
      NotificationCompat.Builder(this, channelId)
        .setSmallIcon(R.drawable.ic_stat_hoanang)
        .setContentTitle(title)
        .setContentText(body)
        .setStyle(NotificationCompat.BigTextStyle().bigText(body))
        .setPriority(NotificationCompat.PRIORITY_HIGH)
        .setCategory(
          if (rawChannel == "chat") NotificationCompat.CATEGORY_MESSAGE else NotificationCompat.CATEGORY_STATUS,
        )
        .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
        .setAutoCancel(true)
        .setContentIntent(contentIntent)
        .build()

    val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    if (tag != null) {
      manager.notify(tag, id, notification)
    } else {
      manager.notify(id, notification)
    }
  }

  private fun captureRouteFromIntent(incoming: Intent?, dispatchImmediately: Boolean) {
    val route = incoming?.getStringExtra(EXTRA_ROUTE)?.trim()
    if (route.isNullOrEmpty()) return
    incoming.removeExtra(EXTRA_ROUTE)
    val channel = notificationsChannel
    if (dispatchImmediately && channel != null) {
      runOnUiThread { channel.invokeMethod("onNotificationTap", mapOf("route" to route)) }
    } else {
      pendingInitialRoute = route
    }
  }
}
