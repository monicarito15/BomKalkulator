import ActivityKit
import UIKit
import UserNotifications

class AppDelegate: NSObject, UIApplicationDelegate, UNUserNotificationCenterDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        UNUserNotificationCenter.current().delegate = self
        return true
    }

    func applicationWillTerminate(_ application: UIApplication) {
        let group = DispatchGroup()
        for activity in Activity<WorkTripActivityAttributes>.activities {
            group.enter()
            Task.detached {
                await activity.end(nil, dismissalPolicy: .immediate)
                group.leave()
            }
        }
        _ = group.wait(timeout: .now() + 2.0)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        switch response.notification.request.content.userInfo["action"] as? String {
        case "openWorkTrip":
            NotificationCenter.default.post(name: .openWorkTripTab, object: nil)
        case "openHistory":
            NotificationCenter.default.post(name: .openHistoryTab, object: nil)
        default:
            break
        }
        completionHandler()
    }
}

extension Notification.Name {
    static let openWorkTripTab = Notification.Name("openWorkTripTab")
    static let openHistoryTab  = Notification.Name("openHistoryTab")
}
