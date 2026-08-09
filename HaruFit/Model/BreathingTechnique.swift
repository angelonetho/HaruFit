//
//  BreathingTechnique.swift
//  HaruFit
//
//  Modelo que descreve uma rotina de respiração. Cada técnica carrega o
//  padrão (inspirar / segurar / expirar / descansar) em segundos, além do
//  texto exibido no card da HomeView.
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

    /// Converte a técnica em `SessionDetails` para um dado número de ciclos.
    func details(cycles: Int) -> SessionDetails {
        SessionDetails(
            cycles: cycles,
            inhaleDuration: inhale,
            exhaleDuration: exhale,
            holdAfterInhaleDuration: holdAfterInhale,
            holdAfterExhaleDuration: holdAfterExhale
        )
    }

    /// Descrição do ritmo para o card de informação, ex.: "Inspire 4s · Segure 7s · Expire 8s".
    /// Fases com duração 0 são omitidas.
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

    // Coerente / Ressonante (5-5): ~6 respirações/min, equilíbrio e HRV.
    static let equilibrio = BreathingTechnique(
        id: "equilibrio",
        title: "Equilíbrio",
        description: "Relaxe seu corpo e esteja mais plenamente presente",
        imageName: "Mockup1",
        inhale: 5, holdAfterInhale: 0, exhale: 5, holdAfterExhale: 0,
        defaultCycles: 6
    )

    // Energizante (6-0-4): inspiração maior que a expiração, ativa o corpo.
    static let vigor = BreathingTechnique(
        id: "vigor",
        title: "Vigor",
        description: "Fortaleça seu corpo e restaure sua energia vital",
        imageName: "Mockup2",
        inhale: 6, holdAfterInhale: 0, exhale: 4, holdAfterExhale: 0,
        defaultCycles: 8
    )

    // Box breathing (4-4-4-4): foco e firmeza sob pressão.
    static let foco = BreathingTechnique(
        id: "foco",
        title: "Foco",
        description: "Concentre-se mais e melhore o seu desempenho",
        imageName: "Mockup3",
        inhale: 4, holdAfterInhale: 4, exhale: 4, holdAfterExhale: 4,
        defaultCycles: 5
    )

    // 4-7-8 (Dr. Weil): forte ação parasimpática, calma e sono.
    static let relaxamento = BreathingTechnique(
        id: "relaxamento",
        title: "Relaxamento",
        description: "Acalme sua mente e alivie o estresse",
        imageName: "Mockup4",
        inhale: 4, holdAfterInhale: 7, exhale: 8, holdAfterExhale: 0,
        defaultCycles: 4
    )

    // Modo Livre (experimental): o usuário configura o próprio ritmo.
    // Começa a partir do box breathing como ponto de partida neutro.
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
