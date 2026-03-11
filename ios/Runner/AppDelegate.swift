import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // Platform channel for loading QCF2 font files from the app bundle.
    // Fonts are in Runner/UthmaniFont/*.ttf, copied as a folder reference.
    let controller = window?.rootViewController as! FlutterViewController
    let fontChannel = FlutterMethodChannel(
      name: "com.sofiiiaaan.furqan/fonts",
      binaryMessenger: controller.binaryMessenger
    )
    fontChannel.setMethodCallHandler { (call, result) in
      guard call.method == "loadFont" else {
        result(FlutterMethodNotImplemented)
        return
      }
      guard let args = call.arguments as? [String: Any],
            let fileName = args["fileName"] as? String else {
        result(FlutterError(code: "INVALID_ARG", message: "fileName is required", details: nil))
        return
      }

      // Strip .ttf extension for Bundle path lookup
      let name = (fileName as NSString).deletingPathExtension

      guard let url = Bundle.main.url(forResource: name, withExtension: "ttf", subdirectory: "UthmaniFont"),
            let data = try? Data(contentsOf: url) else {
        result(FlutterError(code: "LOAD_FAILED", message: "Font not found: \(fileName)", details: nil))
        return
      }
      result(FlutterStandardTypedData(bytes: data))
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
