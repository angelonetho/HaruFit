//
//  ContentView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct ContentView: View {
    
    @State private var opacity = 0.0
    @State private var hideView = false
    @State private var circleSize: CGFloat = 1000
    @State private var presentPlayer: Bool = false
    
    @State private var selectedTechnique: BreathingTechnique = .equilibrio

    var body: some View {

        if presentPlayer {

            ZStack {
                Color.white
                    .ignoresSafeArea()

                PlayerView(technique: selectedTechnique, presentPlayer: $presentPlayer)
                    .opacity(opacity)
                    .onAppear() {
                        opacity = 0.0
                        
                        withAnimation(.easeInOut(duration: 0.7)) {
                            opacity = 1.0
                        }
                    }
            }
            
        } else {
            HomeView(presentPlayer: $presentPlayer, selectedTechnique: $selectedTechnique)
            
        }
        
    }
}

#Preview {
    ContentView()
}
