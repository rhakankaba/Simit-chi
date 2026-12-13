import AppTrackingTransparency
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SimitchiAttBridge") {
      let channel = FlutterMethodChannel(
        name: "com.simitchi.app/att",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        guard call.method == "requestTrackingAuthorization" else {
          result(FlutterMethodNotImplemented)
          return
        }
        if #available(iOS 14, *) {
          let current = ATTrackingManager.trackingAuthorizationStatus
          if current == .notDetermined {
            DispatchQueue.main.async {
              ATTrackingManager.requestTrackingAuthorization { status in
                result(Int(status.rawValue))
              }
            }
          } else {
            result(Int(current.rawValue))
          }
        } else {
          result(3) // authorized on pre-iOS 14
        }
      }
    }
  }
}
