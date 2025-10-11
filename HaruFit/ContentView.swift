//
//  ContentView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 11/10/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        
        ZStack {
            StripedBackground()
                .ignoresSafeArea()
            
            VStack {
                Image(systemName: "globe")
                    .imageScale(.large)
                    .foregroundStyle(.tint)
                Text("Hello, world!")
            }
            .padding()
        }
        
        
    }
}

#Preview {
    ContentView()
}
