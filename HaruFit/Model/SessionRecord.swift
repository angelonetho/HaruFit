//
//  SessionRecord.swift
//  HaruFit
//
//  One completed breathing session, kept so the app can show a practice
//  history instead of only "did you breathe today".
//

import Foundation

struct SessionRecord: Codable, Identifiable, Hashable {

    let id: UUID
    let date: Date
    let techniqueId: String
    let techniqueTitle: String
    let cycles: Int
    /// Seconds actually spent breathing.
    let duration: TimeInterval

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        techniqueId: String,
        techniqueTitle: String,
        cycles: Int,
        duration: TimeInterval
    ) {
        self.id = id
        self.date = date
        self.techniqueId = techniqueId
        self.techniqueTitle = techniqueTitle
        self.cycles = cycles
        self.duration = duration
    }
}

/// Aggregated practice for a single technique, for the history screen.
struct TechniqueTotal: Identifiable, Hashable {
    var id: String { techniqueId }
    let techniqueId: String
    let title: String
    let sessions: Int
    let seconds: TimeInterval
}

/// One cell in the history screen's month grid. The grid always spans six
/// weeks, so the cells either side of the month belong to its neighbours and
/// are marked `isOutsideMonth` rather than left blank.
struct MonthDay: Identifiable, Hashable {
    let id: Int
    let date: Date?
    let dayNumber: Int
    let isCompleted: Bool
    let isToday: Bool
    let isFuture: Bool
    let isOutsideMonth: Bool
}
