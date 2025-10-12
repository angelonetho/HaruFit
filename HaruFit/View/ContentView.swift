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
    
    var body: some View {
        
        if presentPlayer {
            
            ZStack {
                StripedBackground()
                    .ignoresSafeArea()
                
                PlayerView(presentPlayer: $presentPlayer)
                    .opacity(opacity)
                    .onAppear() {
                        opacity = 0.0
                        
                        withAnimation(.easeInOut(duration: 0.7)) {
                            opacity = 1.0
                        }
                    }
                
            }
            
            
        } else {
            HomeView(presentPlayer: $presentPlayer)
        
        }
        
        
    }
}

#Preview {
    ContentView()
}
