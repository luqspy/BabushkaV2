import Flutter
import GoogleMaps
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Medicine reminders (flutter_local_notifications): show them while the
    // app is open and pass "Taken" / "Remind me in 10 min" taps to Flutter.
    UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    // Google Maps key from ios/Flutter/MapsKey.xcconfig (not committed; see
    // docs/SETUP.md). Without it the app shows "map not set up" instead.
    if let key = Bundle.main.object(forInfoDictionaryKey: "MapsApiKey") as? String,
       !key.isEmpty {
      GMSServices.provideAPIKey(key)
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
