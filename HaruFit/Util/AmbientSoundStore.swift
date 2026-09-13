//
//  AmbientSoundStore.swift
//  HaruFit
//
//  Whether the home screen's ambient track plays. On by default — the music is
//  part of the app's character, not an opt-in.
//

import Foundation
import Combine

final class AmbientSoundStore: ObservableObject {

    static let shared = AmbientSoundStore()

    /// The looping track the home screen plays.
    static let track = "The_Last_Sliver_of_Day"

    private static let enabledKey = "ambient.enabled"

    @Published var isEnabled: Bool {
        didSet {
            defaults.set(isEnabled, forKey: Self.enabledKey)
            // Take effect now rather than on the next launch: the switch lives
            // one screen away from the music it controls.
            if isEnabled {
                AudioManager.shared.playSound(named: Self.track)
            } else {
                AudioManager.shared.stopBGM()
            }
        }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // `bool(forKey:)` returns false for a missing key, which would silence
        // a fresh install; only an explicit stored value should turn it off.
        self.isEnabled = defaults.object(forKey: Self.enabledKey) as? Bool ?? true
    }

    /// Starts the track when the home screen appears, if it is wanted.
    func startIfEnabled() {
        guard isEnabled else { return }
        AudioManager.shared.playSound(named: Self.track)
    }
}
