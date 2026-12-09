import UserNotifications

enum ReportReminderManager {

    private static let identifier = "no.carolina.toll-app.report-reminder"

    // Call on app launch and whenever the picker changes.
    static func schedule(interval: String) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        guard interval != "off" else { return }

        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }

            let content = UNMutableNotificationContent()
            let lang = LanguageManager.shared
            content.title = lang.t(nb: "Kjørerapport", en: "Driving report")
            content.body  = lang.t(
                nb: "Husk å laste ned kjørerapporten din.",
                en: "Remember to download your driving report."
            )
            content.sound = .default
            content.userInfo = ["action": "openHistory"]

            var components = DateComponents()
            components.hour   = 18
            components.minute = 0

            switch interval {
            case "daily":
                break           // fires every day at 18:00
            case "weekly":
                components.weekday = 6      // Friday
            case "monthly":
                components.day = 28         // last safe day present in every month
            default:
                return
            }

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
            let request  = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }
}
