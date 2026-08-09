//
//  StreakStore.swift
//  HaruFit
//
//  Owns the breathing-session streak: which days had a completed session,
//  the current consecutive-day count, and the current week's layout.
//  Persists to UserDefaults so the streak survives app restarts.
//

import Foundation
import Combine

/// One day in the streak card's Sun–Sat week row.
struct StreakDay: Identifiable, Hashable {
    let id: Int          // 0...6 offset from Sunday
    let label: String    // localized very-short weekday symbol (e.g. "S", "M")
    let isCompleted: Bool
    let isToday: Bool
    let isFuture: Bool
}

final class StreakStore: ObservableObject {

    static let shared = StreakStore()

    private static let storageKey = "streak.completedDays"

    /// Local calendar with an explicit Sunday-first week.
    private let calendar: Calendar = {
        var cal = Calendar.current
        cal.firstWeekday = 1 // Sunday
        return cal
    }()

    /// Fixed formatter for canonical "yyyy-MM-dd" day keys in the local timezone.
    private let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar.current
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    /// Set of "yyyy-MM-dd" keys for days that had a completed session.
    @Published private(set) var completedDays: Set<String>

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.stringArray(forKey: Self.storageKey) ?? []
        self.completedDays = Set(stored)
    }

    // MARK: - Mutations

    /// Marks the given day (default: today) as completed. Idempotent per day.
    func recordCompletion(on date: Date = Date()) {
        let key = dayKey(for: date)
        guard !completedDays.contains(key) else { return }
        completedDays.insert(key)
        persist()
    }

    private func persist() {
        defaults.set(Array(completedDays), forKey: Self.storageKey)
    }

    // MARK: - Derived state

    /// Consecutive-day streak counting back from today. Includes a one-day
    /// grace: if today isn't completed yet, counting starts from yesterday, so
    /// a returning user keeps their streak until the day actually lapses.
    var currentStreak: Int {
        let today = calendar.startOfDay(for: Date())
        var cursor = today
        if !completedDays.contains(dayKey(for: cursor)) {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: cursor) else {
                return 0
            }
            cursor = yesterday
        }

        var count = 0
        while completedDays.contains(dayKey(for: cursor)) {
            count += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor) else {
                break
            }
            cursor = previous
        }
        return count
    }

    /// The current calendar week (Sun–Sat) as 7 `StreakDay` values.
    func weekDays(reference: Date = Date()) -> [StreakDay] {
        let today = calendar.startOfDay(for: Date())
        guard let sunday = startOfWeek(for: reference) else { return [] }

        return (0..<7).compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: offset, to: sunday) else {
                return nil
            }
            let dayStart = calendar.startOfDay(for: day)
            return StreakDay(
                id: offset,
                // `veryShortWeekdaySymbols` is Sunday-first (index 0 = Sunday),
                // matching our `firstWeekday = 1` layout, and localizes itself.
                label: calendar.veryShortWeekdaySymbols[offset],
                isCompleted: completedDays.contains(dayKey(for: dayStart)),
                isToday: calendar.isDate(dayStart, inSameDayAs: today),
                isFuture: dayStart > today
            )
        }
    }

    // MARK: - Helpers

    private func dayKey(for date: Date) -> String {
        dayFormatter.string(from: date)
    }

    /// Start of the week (the Sunday) containing `date`.
    private func startOfWeek(for date: Date) -> Date? {
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return calendar.date(from: components).map { calendar.startOfDay(for: $0) }
    }
}
