//
//  SessionEndingView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//

import SwiftUI

struct SessionEndingView: View {
    
    @Binding var presentPlayer: Bool
    
    var body: some View {
        ZStack {
            
            Color.white.opacity(0.90)
                .ignoresSafeArea()
            
            VStack(spacing: 16) {
                
                Image("ContentCardComponent")
                    .frame(width: 361)
                    .padding(.bottom, -8)
                    .overlay(
                        Typewriter(String(localized: "Session complete"))
                            .font(
                                Font.system(size: 24, weight: .medium, design: .rounded)
                            )
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                    )
                
                Text("Tap to continue…")
                    .font(
                        Font.system(size: 16, weight: .medium, design: .rounded)
                    )
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
            }
            .phoneSizedContent()
            
        }
        .onTapGesture {
            presentPlayer = false
            
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            
            AudioManager.shared.playSFX(named: "ESM_HCGUI_fx_select_click_cute_fluttered_impact")
        }
    }
}

#Preview {
    SessionEndingView(presentPlayer: .constant(true))
}
