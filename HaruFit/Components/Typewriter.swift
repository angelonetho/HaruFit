//
//  Typewriter.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//


import SwiftUI

extension String {
    subscript(offset: Int) -> Character {
        self[index(startIndex, offsetBy: offset)]
    }
}

struct Typewriter: View {
    @State private var text = AttributedString()
    @State private var typingSessionID = UUID()

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let finalText: AttributedString

    init(_ content: String) {
        self.finalText = AttributedString(content)
    }

    /// Types out styled text, keeping each run's own font and color as it lands.
    init(_ content: AttributedString) {
        self.finalText = content
    }

    private func prefix(_ length: Int) -> AttributedString {
        let end = finalText.index(finalText.startIndex, offsetByCharacters: length)
        return AttributedString(finalText[finalText.startIndex..<end])
    }

    func type(at position: Int = 0, sessionID: UUID) {
        if position < finalText.characters.count && sessionID == typingSessionID {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.025) {
                if sessionID == typingSessionID {
                    text = prefix(position + 1)
                    type(at: position + 1, sessionID: sessionID)
                }
            }
        }
    }

    var body: some View {
        Text(text)
            // VoiceOver should read the finished sentence, not whatever the
            // animation has typed out so far.
            .accessibilityLabel(Text(finalText))
            .onAppear {
                typingSessionID = UUID()

                guard !reduceMotion else {
                    text = finalText
                    return
                }

                text = AttributedString()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    type(sessionID: typingSessionID)
                }
            }
            .onChange(of: finalText, initial: false) { _, _ in
                typingSessionID = UUID()

                guard !reduceMotion else {
                    text = finalText
                    return
                }

                text = AttributedString()
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    type(sessionID: typingSessionID)
                    
                    AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                }
            }
    }
}
