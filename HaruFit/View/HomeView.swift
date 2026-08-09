//
//  HomeView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//

import SwiftUI

struct HomeView: View {
    
    @State private var opacity = 0.0
    @State private var hideView = false
    @State private var circleSize: CGFloat = 1000
    
    @Binding var presentPlayer: Bool
    @Binding var selectedTechnique: BreathingTechnique

    private func selectTechnique(_ technique: BreathingTechnique) {
        UIImpactFeedbackGenerator(style: .soft).impactOccurred()

        selectedTechnique = technique

        AudioManager.shared.playSFX(named: "Select")

        hideView = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            presentPlayer = true
        }
    }

    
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

                            ForEach(BreathingTechnique.presets) { technique in
                                Button() {
                                    selectTechnique(technique)
                                } label: {
                                    ContentCardComponent(
                                        imageName: technique.imageName,
                                        title: technique.title,
                                        description: technique.description
                                    )
                                }
                            }
                        }
                        .disabled(hideView)
                    }
                    .opacity(opacity)
                }
                .padding(16)
                .onAppear() {
                    
                    AudioManager.shared.playSound(named: "LazyAfternoons")
                    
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
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .center) {
            if hideView {
                InvertedCircleView(width: $circleSize, height: $circleSize)
                    .allowsHitTesting(false)
                    .ignoresSafeArea()
            }
        }
        .onChange(of: hideView) { oldValue, newValue in
            
            if newValue == true {
                
                let duration: TimeInterval = 1.0
                
                withAnimation(.easeInOut(duration: duration)) {
                    circleSize = newValue ? 0 : 512
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    
                    circleSize = 1000
                }
            }
            
        }
    }
}

#Preview {
    HomeView(presentPlayer: .constant(false), selectedTechnique: .constant(.equilibrio))
}
