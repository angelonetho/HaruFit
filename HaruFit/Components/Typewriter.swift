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
    @State private var text: String = ""
    @State private var typingSessionID = UUID()
    
    let finalText: String

    init(_ content: String) {
        self.finalText = content
    }

    func type(at position: Int = 0, sessionID: UUID) {
        if position < finalText.count && sessionID == typingSessionID {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.025) {
                if sessionID == typingSessionID {
                    text.append(finalText[position])
                    type(at: position + 1, sessionID: sessionID)
                }
            }
        }
    }

    var body: some View {
        Text(text)
            .onAppear {
                typingSessionID = UUID()
                text = ""
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    type(sessionID: typingSessionID)
                }
            }
            .onChange(of: finalText, initial: false) { _, _ in
                typingSessionID = UUID()
                text = ""
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    type(sessionID: typingSessionID)
                    
                    AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_positive_item_unlocked_bright_bellish_04")
                }
            }
    }
}
