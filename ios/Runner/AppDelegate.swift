import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let sessionChannelName = "com.vbr.app/session_storage"
  private let keyPrefix = "vbr_session_"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: sessionChannelName,
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      let defaults = UserDefaults.standard
      let args = call.arguments as? [String: Any]

      switch call.method {
      case "write":
        if let key = args?["key"] as? String, let value = args?["value"] as? String {
          defaults.set(value, forKey: "\(self.keyPrefix)\(key)")
          defaults.synchronize()
          result(true)
        } else {
          result(FlutterError(code: "INVALID_ARGS", message: "Missing key or value", details: nil))
        }
      case "read":
        if let key = args?["key"] as? String {
          result(defaults.string(forKey: "\(self.keyPrefix)\(key)"))
        } else {
          result(nil)
        }
      case "delete":
        if let key = args?["key"] as? String {
          defaults.removeObject(forKey: "\(self.keyPrefix)\(key)")
          defaults.synchronize()
        }
        result(true)
      case "clear":
        for key in defaults.dictionaryRepresentation().keys where key.hasPrefix(self.keyPrefix) {
          defaults.removeObject(forKey: key)
        }
        defaults.synchronize()
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
