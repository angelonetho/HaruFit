//
//  WelcomeView.swift
//  HaruFit
//
//  Created by Angelo Andrioli Netho on 12/10/25.
//

import SwiftUI

struct WelcomeView: View {
    
    @State private var opacity = 0.0
    
    var body: some View {
        Text("Bem-vindo")
            .font(Font.custom("Chillax Regular", size: 24))
            .opacity(opacity)
    }
}

#Preview {
    WelcomeView()
}
