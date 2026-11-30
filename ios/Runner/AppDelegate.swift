import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let updateChannelName = "vn.hoanang.school/app_update"
  private static let trustedHosts: Set<String> = [
    "github.com",
    "objects.githubusercontent.com",
    "release-assets.githubusercontent.com",
  ]

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let channel = FlutterMethodChannel(
      name: Self.updateChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "getAppVersion":
        let info = Bundle.main.infoDictionary
        let versionName = (info?["CFBundleShortVersionString"] as? String) ?? "0.1.0"
        let buildStr = (info?["CFBundleVersion"] as? String) ?? "1"
        result([
          "versionName": versionName,
          "buildNumber": Int(buildStr) ?? 1,
        ])
      case "openExternalUrl":
        guard
          let args = call.arguments as? [String: Any],
          let raw = args["url"] as? String,
          let url = URL(string: raw),
          url.scheme?.lowercased() == "https",
          let host = url.host?.lowercased(),
          Self.trustedHosts.contains(host)
        else {
          result(FlutterError(code: "UNTRUSTED_URL", message: "Liên kết cập nhật không hợp lệ", details: nil))
          return
        }
        DispatchQueue.main.async {
          UIApplication.shared.open(url, options: [:]) { ok in
            result(ok)
          }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
