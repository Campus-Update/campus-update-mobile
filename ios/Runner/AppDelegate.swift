import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  // iOS 27 refuses to launch apps without the UIScene lifecycle, so the engine
  // lives here and SceneDelegate attaches it to the scene's window.
  lazy var flutterEngine = FlutterEngine(name: "main")

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    flutterEngine.run()
    GeneratedPluginRegistrant.register(with: flutterEngine)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
  var window: UIWindow?

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    guard let windowScene = scene as? UIWindowScene,
      let appDelegate = UIApplication.shared.delegate as? AppDelegate
    else { return }

    let window = UIWindow(windowScene: windowScene)
    let controller = FlutterViewController(
      engine: appDelegate.flutterEngine, nibName: nil, bundle: nil)
    window.rootViewController = controller
    window.makeKeyAndVisible()
    self.window = window

    // The app was started by tapping a shared post link. Flutter can only
    // route it once its first frame is up.
    if let link = connectionOptions.userActivities.compactMap(Self.webLink).first {
      controller.setFlutterViewDidRenderCallback { [weak self] in
        DispatchQueue.main.async { self?.open(link) }
      }
    }
  }

  // A shared post link tapped while the app was already running. With the
  // scene lifecycle iOS hands links to the scene, not the app delegate, so
  // Flutter never sees them unless they are passed on here.
  func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    if let link = Self.webLink(userActivity) { open(link) }
  }

  /// Tells Flutter's router to go to [link], the same message the engine
  /// sends for a link it receives itself.
  private func open(_ link: URL) {
    guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
    appDelegate.flutterEngine.navigationChannel.invokeMethod(
      "pushRouteInformation", arguments: ["location": link.absoluteString])
  }

  private static func webLink(_ activity: NSUserActivity) -> URL? {
    activity.activityType == NSUserActivityTypeBrowsingWeb ? activity.webpageURL : nil
  }
}
