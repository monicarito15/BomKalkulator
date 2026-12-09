import UserNotifications

enum RestAlertManager {

    private static let identifier = "no.carolina.toll-app.rest-alert"

    // Call when trip starts or resumes.
    static func schedule() {
        let interval = UserDefaults.standard.string(forKey: "restAlertInterval") ?? "3"
        guard interval != "off", let hours = Double(interval) else { return }

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        center.requestAuthorization(options: [.alert, .sound]) { granted, _ in
            guard granted else { return }

            let lang = LanguageManager.shared
            let hoursInt = Int(hours)
            let content = UNMutableNotificationContent()
            content.title = lang.t(nb: "Tid for en pause", en: "Time for a break")
            content.body  = lang.t(
                nb: "Du har kjørt i \(hoursInt) time\(hoursInt > 1 ? "r" : "") uten pause. Ta en pause.",
                en: "You have been driving for \(hoursInt) hour\(hoursInt > 1 ? "s" : "") without a break."
            )
            content.sound = .default

            let trigger = UNTimeIntervalNotificationTrigger(timeInterval: hours * 3600, repeats: false)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            center.add(request)
        }
    }

    // Call when trip pauses or ends.
    static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
