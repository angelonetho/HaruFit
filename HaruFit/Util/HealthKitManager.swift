//
//  HealthKitManager.swift
//  HaruFit
//
//  Writes finished breathing sessions to Health as Mindful Minutes, so the
//  practice counts towards the user's mindfulness data across the system.
//

import Foundation
import HealthKit

final class HealthKitManager {

    static let shared = HealthKitManager()

    private let store = HKHealthStore()

    private var mindfulType: HKCategoryType? {
        HKObjectType.categoryType(forIdentifier: .mindfulSession)
    }

    var isAvailable: Bool { HKHealthStore.isHealthDataAvailable() }

    /// Whether the user has already granted (or denied) write access, so the
    /// app can avoid prompting on every session.
    var hasBeenAsked: Bool {
        guard let mindfulType else { return false }
        return store.authorizationStatus(for: mindfulType) != .notDetermined
    }

    var canWrite: Bool {
        guard let mindfulType else { return false }
        return store.authorizationStatus(for: mindfulType) == .sharingAuthorized
    }

    func requestAuthorization(completion: ((Bool) -> Void)? = nil) {
        guard isAvailable, let mindfulType else {
            completion?(false)
            return
        }
        store.requestAuthorization(toShare: [mindfulType], read: [mindfulType]) { granted, _ in
            DispatchQueue.main.async { completion?(granted) }
        }
    }

    /// Saves a mindful session. Silently does nothing when Health is
    /// unavailable or the user declined — breathing still works either way.
    func saveMindfulSession(start: Date, end: Date) {
        guard canWrite, let mindfulType, end > start else { return }

        let sample = HKCategorySample(
            type: mindfulType,
            value: HKCategoryValue.notApplicable.rawValue,
            start: start,
            end: end
        )
        store.save(sample) { _, _ in }
    }
}
