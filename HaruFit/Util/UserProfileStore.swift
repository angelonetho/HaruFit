//
//  UserProfileStore.swift
//  HaruFit
//
//  Owns the user's chosen display name and whether they've been asked for it.
//  Persists to UserDefaults so the name survives app restarts, and exposes the
//  time-of-day greeting shown on the home pill.
//

import Foundation
import Combine

final class UserProfileStore: ObservableObject {

    static let shared = UserProfileStore()

    static let maxNameLength = 9

    private static let nameKey = "profile.name"
    private static let promptedKey = "profile.hasBeenPrompted"

    /// The user's display name, or nil when they skipped / haven't set one.
    @Published private(set) var name: String?

    /// Whether the name prompt has already been shown once. Skipping still sets
    /// this, so the popup doesn't reappear on every launch.
    @Published private(set) var hasBeenPrompted: Bool

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = defaults.string(forKey: Self.nameKey)
        self.name = (stored?.isEmpty == false) ? stored : nil
        self.hasBeenPrompted = defaults.bool(forKey: Self.promptedKey)
    }

    // MARK: - Mutations

    /// Stores a trimmed, length-capped name. Empty input clears the name.
    func save(name: String) {
        let cleaned = String(
            name.trimmingCharacters(in: .whitespacesAndNewlines).prefix(Self.maxNameLength)
        )
        self.name = cleaned.isEmpty ? nil : cleaned
        defaults.set(self.name, forKey: Self.nameKey)
        markPrompted()
    }

    /// Dismisses the prompt without setting a name.
    func skip() {
        markPrompted()
    }

    private func markPrompted() {
        hasBeenPrompted = true
        defaults.set(true, forKey: Self.promptedKey)
    }

    // MARK: - Derived state

    /// Time-of-day greeting, with the name appended when one is set.
    var greeting: String {
        let prefix = greetingPrefix
        if let name, !name.isEmpty {
            return "\(prefix), \(name)!"
        }
        return "\(prefix)!"
    }

    private var greetingPrefix: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return String(localized: "Good morning")
        case 12..<18: return String(localized: "Good afternoon")
        default: return String(localized: "Good evening")
        }
    }
}
