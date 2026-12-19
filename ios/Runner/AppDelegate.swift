import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private let storeChannel = "wallet_app/local_store"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    let controller = window?.rootViewController as! FlutterViewController
    let channel = FlutterMethodChannel(name: storeChannel, binaryMessenger: controller.binaryMessenger)
    channel.setMethodCallHandler { call, result in
      guard let arguments = call.arguments as? [String: Any], let key = arguments["key"] as? String else {
        result(FlutterError(code: "missing_key", message: "A storage key is required.", details: nil))
        return
      }
      switch call.method {
      case "read":
        result(UserDefaults.standard.string(forKey: key))
      case "write":
        UserDefaults.standard.set(arguments["value"] as? String ?? "", forKey: key)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
