//
//  NotificationManager.swift
//  Coopplans
//
//  Thin wrapper around UNUserNotificationCenter for real local reminders.
//

import Foundation
import UserNotifications

final class NotificationManager {
    static let shared = NotificationManager()
    private init() {}

    /// Request authorization. Completion returns whether it's granted.
    func requestAuthorization(_ completion: ((Bool) -> Void)? = nil) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async { completion?(granted) }
        }
    }

    func authorizationStatus(_ completion: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            DispatchQueue.main.async { completion(settings.authorizationStatus) }
        }
    }

    /// Schedule (or reschedule) a reminder. Past dates are skipped.
    func schedule(_ reminder: ReminderItem) {
        guard reminder.isOn, reminder.date > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = reminder.title.isEmpty ? "Coop reminder" : reminder.title
        content.body = reminder.note.isEmpty ? "Time to check your coop plan." : reminder.note
        content.sound = .default

        let comps = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
        let request = UNNotificationRequest(identifier: reminder.notifID, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }

    func cancel(_ reminder: ReminderItem) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [reminder.notifID])
    }

    func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
