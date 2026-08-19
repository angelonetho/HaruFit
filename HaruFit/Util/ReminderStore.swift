//
//  ReminderStore.swift
//  HaruFit
//
//  Owns the optional daily practice reminder: whether it is on, at what time,
//  and the single pending local notification that backs it.
//

import Foundation
import Combine
import UserNotifications

final class ReminderStore: ObservableObject {

    static let shared = ReminderStore()

    private static let enabledKey = "reminder.enabled"
    private static let hourKey = "reminder.hour"
    private static let minuteKey = "reminder.minute"
    private static let requestIdentifier = "haru.daily.reminder"

    @Published var isEnabled: Bool {
        didSet { apply() }
    }

    @Published var hour: Int {
        didSet { apply() }
    }

    @Published var minute: Int {
        didSet { apply() }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.isEnabled = defaults.bool(forKey: Self.enabledKey)
        self.hour = defaults.object(forKey: Self.hourKey) as? Int ?? 20
        self.minute = defaults.object(forKey: Self.minuteKey) as? Int ?? 0
    }

    /// The reminder time as a `Date` today, for a SwiftUI `DatePicker`.
    var time: Date {
        get {
            Calendar.current.date(
                bySettingHour: hour, minute: minute, second: 0, of: Date()
            ) ?? Date()
        }
        set {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = parts.hour ?? hour
            minute = parts.minute ?? minute
        }
    }

    private func persist() {
        defaults.set(isEnabled, forKey: Self.enabledKey)
        defaults.set(hour, forKey: Self.hourKey)
        defaults.set(minute, forKey: Self.minuteKey)
    }

    private func apply() {
        persist()

        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [Self.requestIdentifier])
        guard isEnabled else { return }

        center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, _ in
            guard let self else { return }
            guard granted else {
                DispatchQueue.main.async {
                    // Reflect the system's answer instead of showing a toggle
                    // that promises a notification the user will never get.
                    if self.isEnabled { self.isEnabled = false }
                }
                return
            }
            self.schedule()
        }
    }

    private func schedule() {
        let content = UNMutableNotificationContent()
        content.title = String(localized: "Time to breathe")
        content.body = String(localized: "A few minutes of breathing is enough to reset your day.")
        content.sound = .default

        var components = DateComponents()
        components.hour = hour
        components.minute = minute

        let request = UNNotificationRequest(
            identifier: Self.requestIdentifier,
            content: content,
            trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        )
        UNUserNotificationCenter.current().add(request)
    }
}
