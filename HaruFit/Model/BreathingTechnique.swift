//
//  BreathingTechnique.swift
//  HaruFit
//

import Foundation

struct BreathingTechnique: Identifiable, Equatable {
    let id: String
    let title: String
    let description: String
    let imageName: String
    let inhale: Double
    let holdAfterInhale: Double
    let exhale: Double
    let holdAfterExhale: Double
    let defaultCycles: Int
    var isCustom: Bool = false

    func details(cycles: Int) -> SessionDetails {
        SessionDetails(
            cycles: cycles,
            inhaleDuration: inhale,
            exhaleDuration: exhale,
            holdAfterInhaleDuration: holdAfterInhale,
            holdAfterExhaleDuration: holdAfterExhale
        )
    }

    var patternText: String {
        var parts: [String] = [String(localized: "Inhale \(fmt(inhale))s")]
        if holdAfterInhale > 0 { parts.append(String(localized: "Hold \(fmt(holdAfterInhale))s")) }
        parts.append(String(localized: "Exhale \(fmt(exhale))s"))
        if holdAfterExhale > 0 { parts.append(String(localized: "Rest \(fmt(holdAfterExhale))s")) }
        return parts.joined(separator: " · ")
    }

    private func fmt(_ value: Double) -> String {
        value.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(value))
            : String(value)
    }
}

extension BreathingTechnique {

    static let equilibrio = BreathingTechnique(
        id: "equilibrio",
        title: String(localized: "Balance"),
        description: String(localized: "Relax your body and be more fully present"),
        imageName: "TropicalBeach",
        inhale: 5, holdAfterInhale: 0, exhale: 5, holdAfterExhale: 0,
        defaultCycles: 6
    )

    static let vigor = BreathingTechnique(
        id: "vigor",
        title: String(localized: "Vigor"),
        description: String(localized: "Strengthen your body and restore your vital energy"),
        imageName: "Bellflower",
        inhale: 6, holdAfterInhale: 0, exhale: 4, holdAfterExhale: 0,
        defaultCycles: 8
    )

    static let foco = BreathingTechnique(
        id: "foco",
        title: String(localized: "Focus"),
        description: String(localized: "Concentrate more and improve your performance"),
        imageName: "DesertDusk",
        inhale: 4, holdAfterInhale: 4, exhale: 4, holdAfterExhale: 4,
        defaultCycles: 5
    )

    static let relaxamento = BreathingTechnique(
        id: "relaxamento",
        title: String(localized: "Relaxation"),
        description: String(localized: "Calm your mind and relieve stress"),
        imageName: "MountainMoonrise",
        inhale: 4, holdAfterInhale: 7, exhale: 8, holdAfterExhale: 0,
        defaultCycles: 4
    )

    static let custom = BreathingTechnique(
        id: "custom",
        title: String(localized: "Free"),
        description: String(localized: "Create your own rhythm and explore how you feel"),
        imageName: "TropicalBeach",
        inhale: 4, holdAfterInhale: 4, exhale: 4, holdAfterExhale: 4,
        defaultCycles: 6,
        isCustom: true
    )

    static let presets: [BreathingTechnique] = [equilibrio, vigor, foco, relaxamento]
}
