import Foundation
import UserNotifications

final class NotificationService {
    static let shared = NotificationService()

    private init() {}

    func requestAuthorization(completion: @escaping (Bool) -> Void = { _ in }) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }

    func scheduleDoseReminders(for doses: [DoseRecord]) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        let pendingUpcoming = doses.filter { $0.status.uppercased() == "PENDING" && $0.scheduledTime > Date() }

        // iOS has a limit of 64 scheduled notifications. We take the next 30 upcoming doses.
        for dose in pendingUpcoming.prefix(30) {
            let content = UNMutableNotificationContent()
            content.title = "Time for your medication"
            content.body = "Take \(dose.medicineName) (\(dose.dosage) \(dose.dosageUnit))"
            content.sound = .default
            content.userInfo = ["doseId": dose.id]

            let triggerDate = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: dose.scheduledTime)
            let trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)

            let request = UNNotificationRequest(
                identifier: "dose_\(dose.id)",
                content: content,
                trigger: trigger
            )

            center.add(request) { error in
                if let error = error {
                    print("Error scheduling notification for dose \(dose.id): \(error)")
                }
            }
        }
    }

    func cancelReminder(for doseId: Int64) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["dose_\(doseId)"])
    }
}
