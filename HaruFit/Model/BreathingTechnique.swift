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
        var parts: [String] = ["Inspire \(fmt(inhale))s"]
        if holdAfterInhale > 0 { parts.append("Segure \(fmt(holdAfterInhale))s") }
        parts.append("Expire \(fmt(exhale))s")
        if holdAfterExhale > 0 { parts.append("Descanse \(fmt(holdAfterExhale))s") }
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
        title: "Equilíbrio",
        description: "Relaxe seu corpo e esteja mais plenamente presente",
        imageName: "Mockup1",
        inhale: 5, holdAfterInhale: 0, exhale: 5, holdAfterExhale: 0,
        defaultCycles: 6
    )

    static let vigor = BreathingTechnique(
        id: "vigor",
        title: "Vigor",
        description: "Fortaleça seu corpo e restaure sua energia vital",
        imageName: "Mockup2",
        inhale: 6, holdAfterInhale: 0, exhale: 4, holdAfterExhale: 0,
        defaultCycles: 8
    )

    static let foco = BreathingTechnique(
        id: "foco",
        title: "Foco",
        description: "Concentre-se mais e melhore o seu desempenho",
        imageName: "Mockup3",
        inhale: 4, holdAfterInhale: 4, exhale: 4, holdAfterExhale: 4,
        defaultCycles: 5
    )

    static let relaxamento = BreathingTechnique(
        id: "relaxamento",
        title: "Relaxamento",
        description: "Acalme sua mente e alivie o estresse",
        imageName: "Mockup4",
        inhale: 4, holdAfterInhale: 7, exhale: 8, holdAfterExhale: 0,
        defaultCycles: 4
    )

    static let custom = BreathingTechnique(
        id: "custom",
        title: "Livre",
        description: "Crie seu próprio ritmo e explore como se sente",
        imageName: "Mockup1",
        inhale: 4, holdAfterInhale: 4, exhale: 4, holdAfterExhale: 4,
        defaultCycles: 6,
        isCustom: true
    )

    static let presets: [BreathingTechnique] = [equilibrio, vigor, foco, relaxamento]
}
