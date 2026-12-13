import Flutter
import Intents
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  static let engine = FlutterEngine(name: "main", project: nil, allowHeadlessExecution: true)

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    Self.engine.run()
    GeneratedPluginRegistrant.register(with: Self.engine)
    CarPlayBridge.shared.setup(messenger: Self.engine.binaryMessenger)
    SiriBridge.shared.setup(messenger: Self.engine.binaryMessenger)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  override func application(_ application: UIApplication, handlerFor intent: INIntent) -> Any? {
    switch intent {
    case is INPlayMediaIntent: return PlayMediaHandler()
    case is INUpdateMediaAffinityIntent: return MediaAffinityHandler()
    case is INAddMediaIntent: return AddMediaHandler()
    default: return nil
    }
  }

  override func application(
    _ application: UIApplication,
    handle intent: INIntent,
    completionHandler: @escaping (INIntentResponse) -> Void
  ) {
    guard let intent = intent as? INPlayMediaIntent else {
      completionHandler(INPlayMediaIntentResponse(code: .failure, userActivity: nil))
      return
    }
    SiriMedia.play(intent) { code in
      completionHandler(INPlayMediaIntentResponse(code: code, userActivity: nil))
    }
  }
}
