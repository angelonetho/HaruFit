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
            
            Color.white.opacity(0.75)
                .ignoresSafeArea()
            
            
            
            VStack(spacing: 16) {
                
                
                
                Image("ContentCardComponent")
                    .frame(width: 361)
                    .padding(.bottom, -8)
                    .overlay(
                        Typewriter("Sessão concluída")
                            .font(
                                Font.system(size: 24, weight: .medium, design: .rounded)
                            )
                            .multilineTextAlignment(.leading)
                            .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                    )
                
                
                
                
                
                Text("Toque para continuar...")
                    .font(
                        Font.system(size: 16, weight: .medium, design: .rounded)
                    )
                    .multilineTextAlignment(.leading)
                    .foregroundStyle(Color(red: 0.31, green: 0.31, blue: 0.31))
                
            }
            
            
        }
        .onTapGesture {
            presentPlayer = false
        }
        
    }
}

#Preview {
    SessionEndingView(presentPlayer: .constant(true))
}
