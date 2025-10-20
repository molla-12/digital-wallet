//import UIKit
//import Flutter

//class SceneDelegate: UIResponder, UIWindowSceneDelegate {
//  var window: UIWindow?

//  func scene(
//    _ scene: UIScene,
//    willConnectTo session: UISceneSession,
//    options connectionOptions: UIScene.ConnectionOptions
//  ) {
//    guard let windowScene = (scene as? UIWindowScene) else { return }

//    // ✅ Access the flutterEngine from AppDelegate
//    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate,
//          let flutterEngine = appDelegate.flutterEngine else {
//      return
//    }

//    let flutterViewController = FlutterViewController(engine: flutterEngine, nibName: nil, bundle: nil)

import Flutter
//    window = UIWindow(windowScene: windowScene)
//    window?.rootViewController = flutterViewController
//    window?.makeKeyAndVisible()
//  }
//}
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = (scene as? UIWindowScene) else { return }

    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    if appDelegate.flutterEngine == nil {
      appDelegate.flutterEngine = FlutterEngine(name: "my_engine")
      appDelegate.flutterEngine?.run()
      GeneratedPluginRegistrant.register(with: appDelegate.flutterEngine!)
    }

    let flutterVC = FlutterViewController(
      engine: appDelegate.flutterEngine!, nibName: nil, bundle: nil)

    window = UIWindow(windowScene: windowScene)
    window?.rootViewController = flutterVC
    window?.makeKeyAndVisible()
  }

  func sceneDidEnterBackground(_ scene: UIScene) {
    // Optionally pause or save state here
  }

  func sceneWillEnterForeground(_ scene: UIScene) {
    // Reattach to engine when app comes back
    if let flutterVC = window?.rootViewController as? FlutterViewController {
      flutterVC.setInitialRoute("/")
    }
  }
}
