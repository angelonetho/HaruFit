//
//  ContentView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var opacity = 0.0
    
    var body: some View {
        
        ZStack {
            StripedBackground()
                .ignoresSafeArea()
            
            ScrollView() {
                VStack(spacing: 24) {
                    WelcomeCardPillComponent()
                        .frame(height: 48)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Sua sequência")
                            .font(
                                Font.system(size: 24, weight: .semibold, design: .rounded)
                            )
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                            .padding(.horizontal, 5)
                        
                        StreakCardComponent()
                        
                    }
                    .opacity(opacity)
                    
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Técnicas de respiração")
                            .font(
                                Font.system(size: 24, weight: .semibold, design: .rounded)
                            )
                            .foregroundColor(Color(red: 0.31, green: 0.31, blue: 0.31))
                            .padding(.horizontal, 5)
                        
                        LazyVStack(spacing: 16) {
                            ContentCardComponent()
                            ContentCardComponent(imageName: "Mockup2")
                            ContentCardComponent(imageName: "Mockup3")
                            ContentCardComponent(imageName: "Mockup4")
                        }
                    }
                    .opacity(opacity)
                }
                .padding(16)
                .onAppear() {
                    withAnimation(.easeInOut(duration: 0.7)) {
                        opacity = 1.0
                    }
                }
            }
            
            LinearGradient(
                stops: [
                    Gradient.Stop(color: .white, location: 0.00),
                    Gradient.Stop(color: Color(red: 0.85, green: 0.85, blue: 0.85).opacity(0), location: 0.10),
                    Gradient.Stop(color: Color(red: 0.85, green: 0.85, blue: 0.85).opacity(0), location: 0.90),
                    Gradient.Stop(color: .white, location: 1.00),
                ],
                startPoint: UnitPoint(x: 0.5, y: 0),
                endPoint: UnitPoint(x: 0.5, y: 1)
            )
            .allowsHitTesting(false)
            .ignoresSafeArea()
        }
        
    }
    
}

#Preview {
    ContentView()
}
