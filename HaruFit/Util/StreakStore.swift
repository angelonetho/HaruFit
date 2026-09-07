//
//  StreakStore.swift
//  HaruFit
//
//  Owns the breathing-session history: every completed session, which days
//  had one, the current consecutive-day count, and the aggregates the history
//  screen shows. Persists to UserDefaults so it survives app restarts.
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
    private static let sessionsKey = "streak.sessions"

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

    /// Every completed session, oldest first.
    @Published private(set) var sessions: [SessionRecord]

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.stringArray(forKey: Self.storageKey) ?? []
        self.completedDays = Set(stored)

        if let data = defaults.data(forKey: Self.sessionsKey),
           let decoded = try? JSONDecoder().decode([SessionRecord].self, from: data) {
            self.sessions = decoded.sorted { $0.date < $1.date }
        } else {
            self.sessions = []
        }
    }

    // MARK: - Mutations

    /// Stores a finished session and marks its day as completed.
    func record(_ session: SessionRecord) {
        sessions.append(session)
        completedDays.insert(dayKey(for: session.date))
        persist()
    }

    /// Marks the given day (default: today) as completed. Idempotent per day.
    func recordCompletion(on date: Date = Date()) {
        let key = dayKey(for: date)
        guard !completedDays.contains(key) else { return }
        completedDays.insert(key)
        persist()
    }

    private func persist() {
        defaults.set(Array(completedDays), forKey: Self.storageKey)
        if let data = try? JSONEncoder().encode(sessions) {
            defaults.set(data, forKey: Self.sessionsKey)
        }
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

    // MARK: - Aggregates

    var totalSessions: Int { sessions.count }

    var totalSeconds: TimeInterval {
        sessions.reduce(0) { $0 + $1.duration }
    }

    /// Longest run of consecutive completed days ever recorded.
    var longestStreak: Int {
        let days = completedDays
            .compactMap { dayFormatter.date(from: $0) }
            .map { calendar.startOfDay(for: $0) }
            .sorted()

        var best = 0
        var run = 0
        var previous: Date?

        for day in days {
            if let previous, let next = calendar.date(byAdding: .day, value: 1, to: previous),
               calendar.isDate(next, inSameDayAs: day) {
                run += 1
            } else {
                run = 1
            }
            best = max(best, run)
            previous = day
        }
        return best
    }

    /// Start of the month holding the earliest recorded day, if there is one.
    /// The history calendar stops here going back — there is nothing before it.
    var firstRecordedMonth: Date? {
        completedDays
            .compactMap { dayFormatter.date(from: $0) }
            .min()
            .flatMap { calendar.date(from: calendar.dateComponents([.year, .month], from: $0)) }
    }

    /// Per-technique practice totals, most practiced first.
    var techniqueTotals: [TechniqueTotal] {
        Dictionary(grouping: sessions, by: \.techniqueId)
            .map { id, records in
                TechniqueTotal(
                    techniqueId: id,
                    title: records.last?.techniqueTitle ?? id,
                    sessions: records.count,
                    seconds: records.reduce(0) { $0 + $1.duration }
                )
            }
            .sorted { ($0.seconds, $0.title) > ($1.seconds, $1.title) }
    }

    /// The month containing `reference` as a Sunday-first grid of six weeks.
    /// The cells either side of the month are filled with its neighbours' days
    /// rather than left blank, so the grid is always the same height without
    /// leaving an empty band at the bottom of short months.
    func monthDays(for reference: Date) -> [MonthDay] {
        let today = calendar.startOfDay(for: Date())
        guard let monthStart = calendar.date(
            from: calendar.dateComponents([.year, .month], from: reference)
        ) else {
            return []
        }

        let leading = calendar.component(.weekday, from: monthStart) - calendar.firstWeekday
        let padding = (leading + 7) % 7

        guard let gridStart = calendar.date(byAdding: .day, value: -padding, to: monthStart) else {
            return []
        }

        let month = calendar.component(.month, from: monthStart)

        return (0..<42).compactMap { offset -> MonthDay? in
            guard let date = calendar.date(byAdding: .day, value: offset, to: gridStart) else {
                return nil
            }
            let start = calendar.startOfDay(for: date)
            return MonthDay(
                id: offset,
                date: start,
                dayNumber: calendar.component(.day, from: start),
                isCompleted: completedDays.contains(dayKey(for: start)),
                isToday: calendar.isDate(start, inSameDayAs: today),
                isFuture: start > today,
                isOutsideMonth: calendar.component(.month, from: start) != month
            )
        }
    }

    /// Sunday-first very-short weekday symbols, matching `monthDays`.
    var weekdaySymbols: [String] { calendar.veryShortWeekdaySymbols }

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
