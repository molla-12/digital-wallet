//import Flutter
//import UIKit

//@main
//@objc class AppDelegate: FlutterAppDelegate {
//  // ✅ Create a shared Flutter engine that SceneDelegate can access
//  var flutterEngine: FlutterEngine?

import Flutter
//  override func application(
//    _ application: UIApplication,
//    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
//  ) -> Bool {
//    self.flutterEngine = FlutterEngine(name: "my_engine")
//    self.flutterEngine?.run()
//    GeneratedPluginRegistrant.register(with: self.flutterEngine!)
//    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
//  }
//}
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  static let shared = AppDelegate()  // Singleton reference
  var flutterEngine: FlutterEngine?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if flutterEngine == nil {
      flutterEngine = FlutterEngine(name: "my_engine")
      flutterEngine?.run()
      GeneratedPluginRegistrant.register(with: flutterEngine!)
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func applicationWillEnterForeground(_ application: UIApplication) {
    if flutterEngine?.run() == nil {
      flutterEngine = FlutterEngine(name: "my_engine")
      flutterEngine?.run()
      GeneratedPluginRegistrant.register(with: flutterEngine!)
    }
  }
}
